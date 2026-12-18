"""
FIGULEXORA — Chapter 1 storm backdrop (flat storybook style).

Outputs assets/art/backgrounds/bg_story_storm.svg (1920x1080, full-bleed).
Scene: the expedition plane flying into the storm over Tagongon — lightning,
rain, a dark wall of cloud, the last amber light behind the ridge.
Run: python tools/story_storm_art_gen.py
"""
from __future__ import annotations
import math
import os

W, H = 1920, 1080

def svg() -> str:
    parts: list[str] = []
    parts.append(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">')
    parts.append('<defs>')
    parts.append('<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">'
                 '<stop offset="0" stop-color="#0C1524"/>'
                 '<stop offset="0.35" stop-color="#1B2A3D"/>'
                 '<stop offset="0.62" stop-color="#2D3B4A"/>'
                 '<stop offset="0.85" stop-color="#4E4030"/>'
                 '<stop offset="1" stop-color="#8A5F2F"/>'
                 '</linearGradient>')
    parts.append('<radialGradient id="beam" cx="0.5" cy="0.42" r="0.75">'
                 '<stop offset="0" stop-color="#FFE9A6" stop-opacity="0.9"/>'
                 '<stop offset="0.4" stop-color="#F0C46A" stop-opacity="0.42"/>'
                 '<stop offset="1" stop-color="#F0C46A" stop-opacity="0"/>'
                 '</radialGradient>')
    parts.append('<linearGradient id="bolt" x1="0" y1="0" x2="0.35" y2="1">'
                 '<stop offset="0" stop-color="#FFFDF2"/>'
                 '<stop offset="0.55" stop-color="#F7E28B"/>'
                 '<stop offset="1" stop-color="#FFFDF2" stop-opacity="0.9"/>'
                 '</linearGradient>')
    parts.append('<linearGradient id="rain" x1="0" y1="0" x2="0.22" y2="1">'
                 '<stop offset="0" stop-color="#BCD0D8" stop-opacity="0.5"/>'
                 '<stop offset="1" stop-color="#BCD0D8" stop-opacity="0"/>'
                 '</linearGradient>')
    parts.append('</defs>')

    # sky
    parts.append(f'<rect width="{W}" height="{H}" fill="url(#sky)"/>')
    # last light at the horizon behind the ridge
    parts.append('<circle cx="980" cy="800" r="300" fill="url(#beam)"/>')

    # ------------------------------------------------------------ canopy/forked storm wall
    parts.append('<path d="M0 560 C180 480 260 380 430 420 C560 452 620 330 760 352 C880 370 920 300 1060 318 '
                 'C1200 335 1245 258 1390 285 C1560 315 1625 235 1780 265 L1920 280 L1920 1080 L0 1080 Z" fill="#131E2E" opacity="0.95"/>')
    parts.append('<path d="M0 668 C240 622 360 560 520 592 C680 622 720 520 900 548 C1080 576 1160 492 1330 522 '
                 'C1500 552 1620 470 1920 512 L1920 1080 L0 1080 Z" fill="#1A2636"/>')

    # ------------------------------------------------------------ lightning
    bolt = 'M1255 236 L1135 430 L1225 425 L1090 668 L1215 640 L1168 815 L1310 570 L1218 575 L1330 350 L1235 358 L1298 236 Z'
    parts.append(f'<path d="{bolt}" fill="url(#bolt)" stroke="#FFFDF2" stroke-width="7" stroke-linejoin="round"/>')
    parts.append(f'<path d="{bolt}" fill="none" stroke="#FFFFFF" stroke-opacity="0.5" stroke-width="20" stroke-linejoin="round"/>')
    # small fork
    parts.append('<path d="M1180 470 L1085 600 L1152 600 L1062 700 L1152 668" fill="none" stroke="#FFFDF2" stroke-width="10" stroke-linejoin="round" opacity="0.85"/>')

    # ------------------------------------------------------------ rain streaks
    rain = [(180, 240, 92), (300, 180, 120), (420, 300, 88), (540, 210, 96), (660, 320, 76),
            (760, 190, 110), (880, 300, 84), (1020, 220, 96), (1560, 250, 104), (1680, 330, 88),
            (1790, 210, 96), (1240, 175, 120), (1420, 320, 92)]
    for rx, ry, rl in rain:
        parts.append(f'<line x1="{rx}" y1="{ry}" x2="{rx-34}" y2="{ry+rl}" stroke="url(#rain)" stroke-width="7" stroke-linecap="round"/>')

    # ------------------------------------------------------------ far ridge + jungle
    parts.append('<path d="M0 806 L170 720 L330 800 L470 738 L640 810 L820 745 L1000 812 L1170 748 L1345 810 '
                 'L1520 760 L1690 812 L1830 766 L1920 790 L1920 1080 L0 1080 Z" fill="#101C22"/>')
    parts.append('<path d="M0 906 C240 880 470 902 720 892 C980 884 1230 905 1490 890 L1920 906 L1920 1080 L0 1080 Z" fill="#151E1A"/>')

    # ------------------------------------------------------------ the expedition plane (small, high)
    parts.append(plane())

    # ------------------------------------------------------------ fireflies (start to disappear)
    parts.append('<circle cx="420" cy="770" r="2.4" fill="#FFE98A" opacity="0.5"/>')
    parts.append('<circle cx="760" cy="720" r="2.0" fill="#FFE98A" opacity="0.42"/>')
    parts.append('<circle cx="1520" cy="742" r="2.4" fill="#FFE98A" opacity="0.5"/>')

    # ------------------------------------------------------------ foreground grass
    parts.append(grass(0, 1014, 320, 1.0))
    parts.append(grass(1580, 1018, 330, 1.1))

    # vignette
    parts.append('<rect width="1920" height="1080" fill="#000000" opacity="0.14"/>')
    parts.append('</svg>')
    return "\n".join(parts)

def plane() -> str:
    """Small expedition aircraft seen from the side, high over the ridge."""
    x, y, s = 905, 610, 1.0
    parts: list[str] = []
    # fuselage
    parts.append(f'<path d="M{x-150} {y} L{x+96} {y-14} C{x+150} {y-18} {x+168} {y-2} {x+150} {y+10} L{x-132} {y+26} C{x-162} {y+20} {x-166} {y+6} {x-150} {y} Z" fill="#2E3A40" stroke="#0A0E12" stroke-width="5" stroke-linejoin="round"/>')
    # wing (far)
    parts.append(f'<path d="M{x-30} {y-8} L{x+6} {y-78} L{x+34} {y-72} L{x+18} {y-4} Z" fill="#26313A" stroke="#0A0E12" stroke-width="4" stroke-linejoin="round"/>')
    # wing (near)
    parts.append(f'<path d="M{x-38} {y+14} L{x-2} {y+82} L{x+30} {y+74} L{x+8} {y+10} Z" fill="#26313A" stroke="#0A0E12" stroke-width="4" stroke-linejoin="round"/>')
    # tail
    parts.append(f'<path d="M{x-150} {y} L{x-196} {y-46} L{x-168} {y+4} L{x-190} {y+22} Z" fill="#26313A" stroke="#0A0E12" stroke-width="4" stroke-linejoin="round"/>')
    # windows
    for wx in (-96, -48, 0, 48):
        parts.append(f'<rect x="{x+wx}" y="{y-8}" width="16" height="11" rx="3" fill="#F5D889" stroke="#0A0E12" stroke-width="2"/>')
    # engine glow (weak)
    parts.append(f'<path d="M{x+168} {y-4} L{x+208} {y-2} L{x+168} {y+6} Z" fill="#F5C56A" opacity="0.7"/>')
    return "".join(parts)

def grass(x0: int, y: int, w: int, s: float) -> str:
    parts: list[str] = []
    for i in range(22):
        gx = x0 + (i * 41 % w)
        gh = (24 + (i * 53 % 40)) * s
        sway = ((i * 29 % 16) - 8) * s
        parts.append(f'<path d="M{gx} {y} Q{gx+sway:.1f} {y-gh*0.6:.1f} {gx+sway*1.8:.1f} {y-gh:.1f}" stroke="#0E1712" stroke-width="7" fill="none" stroke-linecap="round" opacity="0.9"/>')
    return "".join(parts)

def main() -> None:
    out = "assets/art/backgrounds/bg_story_storm.svg"
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "w", encoding="utf-8") as f:
        f.write(svg())
    print("wrote", out)

if __name__ == "__main__":
    main()
