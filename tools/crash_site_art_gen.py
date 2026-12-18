"""
FIGULEXORA — Crash Site backdrop (flat storybook style).

Outputs assets/art/backgrounds/bg_crash_site.svg (1920x1080, full-bleed).
Style matches the illustrated world map / menu art: warm twilight gradient,
hard-edged flat shapes, dark leather outlines, soft fold shading.
Run: python tools/crash_site_art_gen.py
"""
from __future__ import annotations
import math
import os

W, H = 1920, 1080
OUTLINE = "#241811"

def svg() -> str:
    parts: list[str] = []
    parts.append(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">')
    # defs: gradients
    parts.append('<defs>')
    parts.append('<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">'
                 '<stop offset="0" stop-color="#0E2C3F"/>'
                 '<stop offset="0.42" stop-color="#1D4B57"/>'
                 '<stop offset="0.74" stop-color="#3F5B4E"/>'
                 '<stop offset="0.93" stop-color="#8A5A33"/>'
                 '<stop offset="1" stop-color="#C98A3E"/>'
                 '</linearGradient>')
    parts.append('<radialGradient id="sun" cx="0.5" cy="0.5" r="0.5">'
                 '<stop offset="0" stop-color="#FFE8A8"/>'
                 '<stop offset="0.55" stop-color="#F5C56A" stop-opacity="0.85"/>'
                 '<stop offset="1" stop-color="#F5C56A" stop-opacity="0"/>'
                 '</radialGradient>')
    parts.append('<linearGradient id="river" x1="0" y1="0" x2="1" y2="0">'
                 '<stop offset="0" stop-color="#2E5F63"/>'
                 '<stop offset="0.5" stop-color="#6FA8A4"/>'
                 '<stop offset="1" stop-color="#2E5F63"/>'
                 '</linearGradient>')
    parts.append('<linearGradient id="mist" x1="0" y1="0" x2="1" y2="0">'
                 '<stop offset="0" stop-color="#D9E4E0" stop-opacity="0"/>'
                 '<stop offset="0.5" stop-color="#D9E4E0" stop-opacity="0.28"/>'
                 '<stop offset="1" stop-color="#D9E4E0" stop-opacity="0"/>'
                 '</linearGradient>')
    parts.append('</defs>')

    # sky
    parts.append(f'<rect width="{W}" height="{H}" fill="url(#sky)"/>')
    # stars (sparse, faint)
    stars = [(140,70),(330,140),(520,60),(720,180),(890,90),(1030,150),(1180,60),(1330,170),(1500,80),(1700,140),(1830,60),(260,230),(980,220),(1600,230),(70,180)]
    for sx, sy in stars:
        parts.append(f'<circle cx="{sx}" cy="{sy}" r="2.4" fill="#EAF2EC" opacity="0.72"/>')
    # low sun behind ridge
    parts.append(f'<circle cx="1020" cy="700" r="330" fill="url(#sun)"/>')

    # far ridge
    parts.append('<path d="M0 640 L150 468 L300 618 L430 470 L610 640 L760 520 L905 652 L1060 505 '
                 'L1230 648 L1380 520 L1550 650 L1705 540 L1830 640 L1920 600 L1920 1080 L0 1080 Z" '
                 'fill="#16303A" opacity="0.9"/>')
    # near ridge (warmer, lower)
    parts.append('<path d="M0 752 L180 652 L330 742 L470 628 L640 748 L820 668 L990 756 L1160 650 L1335 748 '
                 'L1510 668 L1690 756 L1830 700 L1920 742 L1920 1080 L0 1080 Z" fill="#1E3C3C"/>')

    # mist band
    parts.append(f'<rect x="0" y="560" width="{W}" height="180" fill="url(#mist)"/>')

    # river glint in the mid-ground
    parts.append('<path d="M760 830 C900 780 1035 815 1165 778 C1300 742 1420 800 1520 780 L1520 880 C1375 905 1230 838 1085 878 C930 915 818 872 760 884 Z" fill="url(#river)" opacity="0.9"/>')
    parts.append('<path d="M830 830 C960 800 1080 826 1200 795" stroke="#9FD3CE" stroke-width="6" fill="none" opacity="0.55" stroke-linecap="round"/>')

    # jungle canopy — left wall
    parts.append(canopy(0, 470, 430, flip=False))
    # jungle canopy — right wall
    parts.append(canopy(1460, 440, 460, flip=True))

    # distant palm silhouettes near the river
    for px, py, sc in [(690, 730, 1.0), (1395, 735, 0.9), (1250, 762, 0.72)]:
        parts.append(palm(px, py, sc))

    # ---------------------------------------------------------------- clearing
    parts.append('<path d="M0 880 C260 845 520 868 760 852 C1040 832 1300 868 1560 852 C1740 842 1860 868 1920 858 L1920 1080 L0 1080 Z" fill="#2B2418"/>')
    parts.append('<path d="M0 920 C300 895 560 920 840 900 C1120 882 1400 918 1680 902 L1920 914 L1920 1080 L0 1080 Z" fill="#33291C"/>')

    # ---------------------------------------------------------------- the wreck
    parts.append(wreck())

    # ---------------------------------------------------------------- smoke & embers
    parts.append('<ellipse cx="1170" cy="470" rx="86" ry="34" fill="#C8CDD2" opacity="0.34"/>')
    parts.append('<ellipse cx="1220" cy="362" rx="110" ry="40" fill="#C8CDD2" opacity="0.26"/>')
    parts.append('<ellipse cx="1275" cy="242" rx="136" ry="46" fill="#C8CDD2" opacity="0.18"/>')
    embers = [(1136, 560, 4), (1168, 505, 3), (1210, 605, 3.4), (1108, 640, 2.6), (1246, 540, 2.2)]
    for ex, ey, er in embers:
        parts.append(f'<circle cx="{ex}" cy="{ey}" r="{er}" fill="#FFB45C" opacity="0.9"/>')
        parts.append(f'<circle cx="{ex}" cy="{ey}" r="{er*2.4}" fill="#FFB45C" opacity="0.22"/>')

    # fireflies
    fireflies = [(240, 700, 3.2), (430, 640, 2.4), (350, 800, 2.8), (640, 690, 2.0), (1580, 700, 3.0), (1740, 640, 2.3), (1520, 810, 2.4), (860, 730, 1.8)]
    for fx, fy, fr in fireflies:
        parts.append(f'<circle cx="{fx}" cy="{fy}" r="{fr}" fill="#FFE98A" opacity="0.95"/>')
        parts.append(f'<circle cx="{fx}" cy="{fy}" r="{fr*3.1}" fill="#FFE98A" opacity="0.16"/>')

    # foreground grass silhouettes
    parts.append(grass(0, 1010, 300, 1.0))
    parts.append(grass(1600, 1015, 320, 1.1))
    parts.append(grass(760, 1030, 200, 0.8))

    # subtle vignette
    parts.append('<rect width="1920" height="1080" fill="#000000" opacity="0.16"/>')
    parts.append('</svg>')
    return "\n".join(parts)

def canopy(x0: int, y: int, w: int, flip: bool) -> str:
    """Dense dark canopy mass on one edge."""
    parts: list[str] = []
    dirx = -1 if flip else 1
    # trunk wall
    parts.append(f'<path d="M{x0 if not flip else x0+w} {y-160} L{x0+ (w if not flip else 0)} {1080} L{x0 if not flip else x0+w} {1080} Z" fill="#0F2420"/>')
    blobs = [(60,120,120),(170,60,150),(300,150,135),(110,260,140),(250,300,150),(330,60,110),(10,170,120),(390,220,110),(150,392,130),(300,410,140),(60,472,110)]
    for bx, by, br in blobs:
        cx = x0 + bx if not flip else x0 + w - bx
        # keep canopies hugging edges
        parts.append(f'<ellipse cx="{cx}" cy="{y+by}" rx="{br}" ry="{br*0.78}" fill="#17302B"/>')
        parts.append(f'<ellipse cx="{cx-8}" cy="{y+by-14}" rx="{br*0.62}" ry="{br*0.45}" fill="#1E3A30"/>')
    return "".join(parts)

def palm(x: float, y: float, s: float) -> str:
    parts: list[str] = []
    parts.append(f'<path d="M{x-8*s:.1f} {y} C{x-14*s:.1f} {y-90*s:.1f} {x+6*s:.1f} {y-150*s:.1f} {x+2*s:.1f} {y-205*s:.1f}" stroke="#12261F" stroke-width="{14*s:.1f}" fill="none" stroke-linecap="round"/>')
    for ang, ln in [(-158, 92), (-118, 104), (-75, 108), (-28, 98), (8, 84)]:
        a = math.radians(ang)
        ex = x + 2*s + math.cos(a) * ln * s
        ey = (y - 205*s) + math.sin(a) * ln * s * 0.62
        parts.append(f'<path d="M{x+2*s:.1f} {y-205*s:.1f} Q{(x+2*s+ex)/2:.1f} {y-252*s:.1f} {ex:.1f} {ey:.1f}" stroke="#173029" stroke-width="{11*s:.1f}" fill="none" stroke-linecap="round"/>')
    return "".join(parts)

def wreck() -> str:
    """Half-buried expedition aircraft + scattered cargo."""
    parts: list[str] = []
    # fuselage (broken nose half) — buried right of center
    parts.append('<path d="M1040 820 L1180 700 C1260 640 1420 640 1520 720 L1565 812 C1420 850 1200 852 1060 838 Z" fill="#5A4632" stroke="#241811" stroke-width="6" stroke-linejoin="round"/>')
    # fuselage shading + rivets
    parts.append('<path d="M1120 792 L1220 726 C1290 686 1400 686 1475 736 L1510 792 C1380 818 1250 820 1120 792 Z" fill="#6E5840"/>')
    for rx, ry in [(1160,770),(1240,740),(1330,726),(1420,736),(1495,780)]:
        parts.append(f'<circle cx="{rx}" cy="{ry}" r="4" fill="#33241A" opacity="0.8"/>')
    # canopy glass (cracked)
    parts.append('<path d="M1230 726 L1310 672 C1370 640 1438 648 1490 692 L1440 726 L1320 736 Z" fill="#1E3E46" stroke="#241811" stroke-width="6" stroke-linejoin="round"/>')
    parts.append('<path d="M1312 676 L1352 726 M1390 662 L1396 722" stroke="#0C2027" stroke-width="5"/>')
    parts.append('<path d="M1264 712 L1330 668 L1400 662" fill="none" stroke="#7FB0B4" stroke-width="4" opacity="0.7"/>')
    # wing jutting from ground, left of fuselage
    parts.append('<path d="M880 846 L1150 796 L1178 846 L900 884 Z" fill="#4A3A2C" stroke="#241811" stroke-width="6" stroke-linejoin="round"/>')
    parts.append('<path d="M920 856 L1120 812 L1136 834 L930 872 Z" fill="#574634"/>')
    # wing strut + torn fabric
    parts.append('<path d="M960 848 L905 760 L940 754 L1005 846 Z" fill="#3E3226" stroke="#241811" stroke-width="6" stroke-linejoin="round"/>')
    parts.append('<path d="M905 760 L836 726 L856 700 L935 752 Z" fill="#6E5840" stroke="#241811" stroke-width="6" stroke-linejoin="round"/>')
    # propeller fragment
    parts.append('<path d="M770 806 L860 838 L848 872 L758 838 Z" fill="#3E3226" stroke="#241811" stroke-width="6" stroke-linejoin="round"/>')
    # cargo crates
    parts.append('<path d="M1480 838 L1560 838 L1560 902 L1480 902 Z" fill="#4A3826" stroke="#241811" stroke-width="6"/>')
    parts.append('<path d="M1492 856 L1548 856 M1492 880 L1548 880" stroke="#2E2115" stroke-width="5"/>')
    parts.append('<path d="M1568 864 L1636 864 L1636 910 L1568 910 Z" fill="#54432E" stroke="#241811" stroke-width="6"/>')
    # torn map pinned to crate
    parts.append('<path d="M1510 824 L1526 778 L1548 786 L1534 830 Z" fill="#EDE0BE" stroke="#241811" stroke-width="4"/>')
    parts.append('<path d="M1522 792 L1540 797" stroke="#B8493C" stroke-width="3"/>')
    # scorch mark
    parts.append('<ellipse cx="1200" cy="845" rx="210" ry="36" fill="#14100B" opacity="0.66"/>')
    return "".join(parts)

def grass(x0: int, y: int, w: int, s: float) -> str:
    parts: list[str] = []
    for i in range(26):
        gx = x0 + (i * 37 % w)
        gh = (26 + (i * 53 % 44)) * s
        sway = ((i * 29 % 18) - 9) * s
        parts.append(f'<path d="M{gx} {y} Q{gx+sway:.1f} {y-gh*0.6:.1f} {gx+sway*1.8:.1f} {y-gh:.1f}" stroke="#141F16" stroke-width="7" fill="none" stroke-linecap="round" opacity="0.9"/>')
    return "".join(parts)

def main() -> None:
    out = "assets/art/backgrounds/bg_crash_site.svg"
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "w", encoding="utf-8") as f:
        f.write(svg())
    print("wrote", out)

if __name__ == "__main__":
    main()
