#!/usr/bin/env python3
"""
FIGULEXORA - PERSONIFICATION storybook adventure map (original project art).

Output:
  assets/art/backgrounds/bg_map_personification_adventure.svg (1920x1080)

Illustrated fantasy kingdom in the reference direction: purple snow-capped
mountains (Crying Mountain), a central castle village (Talking Castle), a
winding singing river with bridge, waterfall and lake with ship, a lush
Whispering Forest and a flower Dancing Meadow, joined by a sandy adventure
trail. The five destination button centers in mission_map_screen.gd
(PERSON_DESTINATIONS) frame the painted landmarks below:

  Whispering Forest  ring center (720, 722)   Singing River (338, 657)
  Dancing Meadow     ring center (1382, 722)  Crying Mountain (338, 301)
  Talking Castle     ring center (1267, 328)

Level node points MUST stay in sync with MissionMapScreen.NODE_LAYOUT["repair"].

Run: python tools/personification_map_art_gen.py
"""
from __future__ import annotations

import math
import os
import random

W, H = 1920, 1080
OUT = "assets/art/backgrounds/bg_map_personification_adventure.svg"
R = random.Random(20261218)

# Node trail points (fractions). Keep in sync with mission_map_screen.gd.
NODE_POINTS = [
    (0.295, 0.560), (0.375, 0.505), (0.460, 0.575), (0.545, 0.515),
    (0.630, 0.585), (0.715, 0.525), (0.795, 0.595), (0.865, 0.535),
    (0.885, 0.650), (0.825, 0.695),
]
TRAIL_START = (0.250, 0.625)
TRAIL_END = (0.905, 0.715)


def f(v: float) -> str:
    return f"{v:.1f}"


def circle(cx, cy, r, fill, opacity=1.0, stroke="none", width=0.0):
    s = f'<circle cx="{f(cx)}" cy="{f(cy)}" r="{f(r)}" fill="{fill}"'
    if stroke != "none":
        s += f' stroke="{stroke}" stroke-width="{f(width)}"'
    if opacity < 1.0:
        s += f' opacity="{opacity:.2f}"'
    return s + "/>"


def ellipse(cx, cy, rx, ry, fill, opacity=1.0, stroke="none", width=0.0, rot=0):
    s = (f'<ellipse cx="{f(cx)}" cy="{f(cy)}" rx="{f(rx)}" ry="{f(ry)}" fill="{fill}"')
    if stroke != "none":
        s += f' stroke="{stroke}" stroke-width="{f(width)}"'
    if rot:
        s += f' transform="rotate({rot} {f(cx)} {f(cy)})"'
    if opacity < 1.0:
        s += f' opacity="{opacity:.2f}"'
    return s + "/>"


def rect(x, y, w, h, fill, rx=0.0, opacity=1.0, stroke="none", width=0.0):
    s = (f'<rect x="{f(x)}" y="{f(y)}" width="{f(w)}" height="{f(h)}" '
         f'rx="{f(rx)}" fill="{fill}"')
    if stroke != "none":
        s += f' stroke="{stroke}" stroke-width="{f(width)}"'
    if opacity < 1.0:
        s += f' opacity="{opacity:.2f}"'
    return s + "/>"


def poly(points, fill, stroke="none", width=0.0, opacity=1.0):
    pts = " ".join(f"{f(x)},{f(y)}" for x, y in points)
    s = f'<polygon points="{pts}" fill="{fill}"'
    if stroke != "none":
        s += f' stroke="{stroke}" stroke-width="{f(width)}" stroke-linejoin="round"'
    if opacity < 1.0:
        s += f' opacity="{opacity:.2f}"'
    return s + "/>"


def path(d, stroke, width, fill="none", opacity=1.0, dash=""):
    s = (f'<path d="{d}" stroke="{stroke}" stroke-width="{f(width)}" '
         f'fill="{fill}" stroke-linecap="round" stroke-linejoin="round"')
    if dash:
        s += f' stroke-dasharray="{dash}"'
    if opacity < 1.0:
        s += f' opacity="{opacity:.2f}"'
    return s + "/>"


def smooth_path(pts):
    """Catmull-Rom -> cubic bezier path through pixel points."""
    if len(pts) < 3:
        d = "M" + " L".join(f"{f(x)} {f(y)}" for x, y in pts)
        return d
    d = f"M{f(pts[0][0])} {f(pts[0][1])}"
    for i in range(len(pts) - 1):
        p0 = pts[max(0, i - 1)]
        p1 = pts[i]
        p2 = pts[i + 1]
        p3 = pts[min(len(pts) - 1, i + 2)]
        c1 = (p1[0] + (p2[0] - p0[0]) / 6.0, p1[1] + (p2[1] - p0[1]) / 6.0)
        c2 = (p2[0] - (p3[0] - p1[0]) / 6.0, p2[1] - (p3[1] - p1[1]) / 6.0)
        d += f" C{f(c1[0])} {f(c1[1])}, {f(c2[0])} {f(c2[1])}, {f(p2[0])} {f(p2[1])}"
    return d


def px(frac):
    return (frac[0] * W, frac[1] * H)


# ------------------------------------------------------------------- decor
def tree(x, y, s=1.0, dark="#1E6B34", mid="#2E8B47", light="#57B368"):
    """Round storybook tree: trunk at (x,y) base, canopy above."""
    parts = [rect(x - 9 * s, y - 70 * s, 18 * s, 72 * s, "#7A4A28", rx=7 * s)]
    parts.append(path(f"M{f(x-9*s)} {f(y-30*s)} Q{f(x-38*s)} {f(y-52*s)}, {f(x-30*s)} {f(y-78*s)}",
                      "#7A4A28", 9 * s))
    parts.append(path(f"M{f(x+9*s)} {f(y-34*s)} Q{f(x+36*s)} {f(y-56*s)}, {f(x+28*s)} {f(y-80*s)}",
                      "#7A4A28", 9 * s))
    for cx, cy, r, col in [(-34, -108, 46, dark), (34, -112, 48, dark), (0, -138, 58, dark),
                           (-22, -122, 40, mid), (24, -126, 42, mid), (-4, -140, 44, light)]:
        parts.append(circle(x + cx * s, y + cy * s, r * s, col))
    parts.append(circle(x - 16 * s, y - 150 * s, 13 * s, light))
    parts.append(circle(x + 20 * s, y - 156 * s, 10 * s, light))
    return "\n".join(parts)


def pine(x, y, s=1.0):
    parts = [rect(x - 7 * s, y - 26 * s, 14 * s, 28 * s, "#6E4222", rx=5 * s)]
    for dy, wdt in [(0, 78), (42, 60), (82, 42)]:
        parts.append(poly([(x - wdt * s / 2, y - dy * s - 8 * s),
                           (x + wdt * s / 2, y - dy * s - 8 * s),
                           (x, y - dy * s - 62 * s)], "#205C33"))
    parts.append(poly([(x - 18 * s, y - 118 * s), (x + 18 * s, y - 118 * s),
                       (x, y - 172 * s)], "#2E7D46"))
    return "\n".join(parts)


def bush(x, y, s=1.0, col="#3E9B4F"):
    parts = [circle(x - 22 * s, y, 20 * s, col), circle(x + 22 * s, y - 4 * s, 22 * s, col),
             circle(x, y - 14 * s, 26 * s, col), circle(x - 6 * s, y - 22 * s, 16 * s, "#5DBB6E")]
    return "\n".join(parts)


def flower(x, y, col, s=1.0):
    parts = [path(f"M{f(x)} {f(y+12*s)} L{f(x)} {f(y-2*s)}", "#2E7D46", 3 * s)]
    for dx, dy in [(-7, -8), (7, -8), (-7, 2), (7, 2)]:
        parts.append(circle(x + dx * s, y + dy * s, 5.5 * s, col))
    parts.append(circle(x, y - 3 * s, 4 * s, "#FFD94D"))
    return "\n".join(parts)


def cloud(x, y, s=1.0, opacity=0.95):
    parts = [ellipse(x, y, 74 * s, 30 * s, "#FFFFFF", opacity),
             ellipse(x - 44 * s, y + 6 * s, 44 * s, 22 * s, "#FFFFFF", opacity),
             ellipse(x + 46 * s, y + 6 * s, 48 * s, 24 * s, "#FFFFFF", opacity),
             ellipse(x, y + 12 * s, 80 * s, 22 * s, "#EAF6FF", opacity)]
    return "\n".join(parts)


def rock(x, y, s=1.0):
    return poly([(x - 26 * s, y), (x - 12 * s, y - 22 * s), (x + 10 * s, y - 28 * s),
                 (x + 26 * s, y - 8 * s), (x + 22 * s, y)], "#9AA5AD",
                stroke="#6E7B84", width=2.5 * s)


def mushroom(x, y, s=1.0):
    parts = [rect(x - 7 * s, y - 20 * s, 14 * s, 22 * s, "#FFF3DC", rx=6 * s),
             poly([(x - 26 * s, y - 16 * s), (x + 26 * s, y - 16 * s),
                   (x + 15 * s, y - 44 * s), (x - 15 * s, y - 44 * s)], "#E34C4C")]
    parts.append(circle(x - 9 * s, y - 32 * s, 4.5 * s, "#FFFFFF"))
    parts.append(circle(x + 8 * s, y - 26 * s, 3.5 * s, "#FFFFFF"))
    return "\n".join(parts)


def mountain(cx, base_y, apex_y, half_w, main="#8E6FB8", shade="#7456A3", snow="#FFFFFF"):
    parts = []
    # left shadow face + right lit face
    parts.append(poly([(cx - half_w, base_y), (cx, apex_y), (cx, base_y)], shade))
    parts.append(poly([(cx, apex_y), (cx + half_w, base_y), (cx, base_y)], main))
    # snow cap (jagged)
    drop = (base_y - apex_y) * 0.30
    pts = [(cx - half_w * 0.30, apex_y + drop), (cx - half_w * 0.13, apex_y + drop * 0.62),
           (cx - half_w * 0.04, apex_y + drop * 0.88), (cx, apex_y),
           (cx + half_w * 0.05, apex_y + drop * 0.80), (cx + half_w * 0.16, apex_y + drop * 0.58),
           (cx + half_w * 0.30, apex_y + drop)]
    parts.append(poly(pts, snow))
    # rock shading strokes
    parts.append(path(f"M{f(cx-half_w*0.45)} {f(apex_y+drop*1.7)} L{f(cx-half_w*0.30)} {f(base_y-40)}",
                      shade, 7, opacity=0.55))
    parts.append(path(f"M{f(cx+half_w*0.40)} {f(apex_y+drop*1.5)} L{f(cx+half_w*0.55)} {f(base_y-70)}",
                      snow, 6, opacity=0.35))
    return "\n".join(parts)


def castle(cx, base_y, s=1.0):
    """Central castle centered near cx; towers top ~base_y-250*s."""
    roof = "#3E7CB1"
    wall = "#E8B98A"
    wall_dark = "#D8A068"
    parts = [ellipse(cx, base_y + 14 * s, 215 * s, 34 * s, "#2B6CB0", opacity=0.85)]  # moat
    # side towers
    for dx, tw, th in [(-150, 62, 190), (150, 62, 190), (-84, 52, 150), (84, 52, 150)]:
        x = cx + dx * s - tw * s / 2
        top = base_y - th * s
        parts.append(rect(x, top, tw * s, th * s, wall, rx=8 * s, stroke="#9C6B43", width=3 * s))
        parts.append(poly([(x - 12 * s, top), (x + tw * s + 12 * s, top),
                           (x + tw * s / 2, top - 58 * s)], roof, stroke="#2C5A84", width=3 * s))
        parts.append(poly([(x + tw * s / 2 - 4 * s, top - 58 * s), (x + tw * s / 2 + 4 * s, top - 58 * s),
                           (x + tw * s / 2, top - 84 * s)], "#F28C28"))
        parts.append(rect(x + tw * s / 2 - 9 * s, top + 34 * s, 18 * s, 28 * s, "#FFF3D4",
                          rx=8 * s, stroke="#9C6B43", width=2.5 * s))
    # central keep
    kw, kh = 150 * s, 210 * s
    kx = cx - kw / 2
    ky = base_y - kh
    parts.append(rect(kx, ky, kw, kh, wall, rx=10 * s, stroke="#9C6B43", width=3.5 * s))
    parts.append(rect(kx, ky, kw, 34 * s, wall_dark, rx=8 * s))
    for i in range(5):
        parts.append(rect(kx + 10 * s + i * 30 * s, ky - 18 * s, 16 * s, 20 * s, wall_dark))
    # big central roof + flag
    parts.append(poly([(kx - 16 * s, ky), (kx + kw + 16 * s, ky),
                       (cx, ky - 92 * s)], roof, stroke="#2C5A84", width=3.5 * s))
    parts.append(rect(cx - 3 * s, ky - 128 * s, 6 * s, 40 * s, "#6E4222"))
    parts.append(poly([(cx + 3 * s, ky - 128 * s), (cx + 42 * s, ky - 114 * s),
                       (cx + 3 * s, ky - 100 * s)], "#E34C4C"))
    # windows + gate
    for wx, wy in [(-44, -150), (28, -150), (-44, -104), (28, -104), (0, -176)]:
        parts.append(rect(cx + wx * s - 11 * s, base_y + wy * s, 22 * s, 32 * s, "#FFF3D4",
                          rx=10 * s, stroke="#9C6B43", width=2.5 * s))
    parts.append(path(f"M{f(cx-30*s)} {f(base_y)} L{f(cx-30*s)} {f(base_y-52*s)} "
                      f"A{30*s} {30*s} 0 0 1 {f(cx+30*s)} {f(base_y-52*s)} L{f(cx+30*s)} {f(base_y)} Z",
                      "#7A4A28", 3 * s, fill="#7A4A28"))
    return "\n".join(parts)


def house(x, y, s=1.0, roof_col="#C25E4A"):
    parts = [rect(x - 30 * s, y - 36 * s, 60 * s, 38 * s, "#F3E2C2", rx=5 * s,
                  stroke="#9C6B43", width=2.5 * s),
             poly([(x - 40 * s, y - 34 * s), (x + 40 * s, y - 34 * s), (x, y - 66 * s)], roof_col,
                  stroke="#8A3B2E", width=2.5 * s),
             rect(x - 8 * s, y - 24 * s, 16 * s, 24 * s, "#7A4A28", rx=6 * s),
             rect(x + 14 * s, y - 28 * s, 13 * s, 13 * s, "#FFE9A8", stroke="#9C6B43", width=2 * s)]
    return "\n".join(parts)


def stone_tower(cx, base_y, s=1.0):
    parts = [rect(cx - 34 * s, base_y - 150 * s, 68 * s, 152 * s, "#CBB8D8", rx=10 * s,
                  stroke="#7A5F96", width=3 * s),
             rect(cx - 44 * s, base_y - 166 * s, 88 * s, 20 * s, "#B79FD1", rx=8 * s,
                  stroke="#7A5F96", width=3 * s),
             poly([(cx - 52 * s, base_y - 164 * s), (cx + 52 * s, base_y - 164 * s),
                   (cx, base_y - 256 * s)], "#8E6FB8", stroke="#6C4F99", width=3 * s),
             circle(cx, base_y - 256 * s, 8 * s, "#FFD94D"),
             rect(cx - 11 * s, base_y - 118 * s, 22 * s, 34 * s, "#FFF3D4", rx=10 * s,
                  stroke="#7A5F96", width=2.5 * s),
             rect(cx - 14 * s, base_y - 46 * s, 28 * s, 48 * s, "#7A4A28", rx=12 * s)]
    return "\n".join(parts)


def ship(x, y, s=1.0):
    parts = [poly([(x - 62 * s, y), (x + 62 * s, y), (x + 44 * s, y + 34 * s),
                   (x - 40 * s, y + 34 * s)], "#8A5A30", stroke="#5F3B1C", width=3 * s),
             rect(x - 5 * s, y - 86 * s, 10 * s, 88 * s, "#6E4222"),
             poly([(x + 6 * s, y - 84 * s), (x + 58 * s, y - 30 * s), (x + 6 * s, y - 26 * s)], "#FFF6E0",
                  stroke="#C9B78F", width=2.5 * s),
             poly([(x - 6 * s, y - 76 * s), (x - 48 * s, y - 26 * s), (x - 6 * s, y - 22 * s)], "#F3E7CE",
                  stroke="#C9B78F", width=2.5 * s),
             poly([(x - 5 * s, y - 86 * s), (x + 30 * s, y - 74 * s), (x - 5 * s, y - 62 * s)], "#E34C4C")]
    return "\n".join(parts)


def bridge(x, y, s=1.0):
    parts = []
    for i in range(7):
        bx = x - 78 * s + i * 26 * s
        parts.append(rect(bx, y - 8 * s + abs(i - 3) * 2.2 * s, 23 * s, 15 * s, "#A8743A",
                          rx=4 * s, stroke="#6E4A22", width=2 * s))
    parts.append(path(f"M{f(x-82*s)} {f(y-14*s)} Q{f(x)} {f(y-44*s)}, {f(x+82*s)} {f(y-14*s)}",
                      "#7A4A28", 7 * s))
    parts.append(path(f"M{f(x-82*s)} {f(y-14*s)} L{f(x-70*s)} {f(y+16*s)} M{f(x+82*s)} {f(y-14*s)} L{f(x+70*s)} {f(y+16*s)}",
                      "#7A4A28", 6 * s))
    return "\n".join(parts)


def grass_tuft(x, y, s=1.0):
    return path(f"M{f(x-10*s)} {f(y)} Q{f(x-6*s)} {f(y-16*s)}, {f(x-12*s)} {f(y-22*s)} "
                f"M{f(x)} {f(y)} Q{f(x+2*s)} {f(y-20*s)}, {f(x)} {f(y-26*s)} "
                f"M{f(x+10*s)} {f(y)} Q{f(x+8*s)} {f(y-16*s)}, {f(x+14*s)} {f(y-20*s)}",
                "#2E7D46", 3.5 * s)


# ------------------------------------------------------------------- build
def build() -> str:
    p: list[str] = []
    p.append(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">')
    p.append("""<defs>
  <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#7FD4F2"/><stop offset="0.55" stop-color="#BDEBFA"/>
    <stop offset="1" stop-color="#E8FAFF"/>
  </linearGradient>
  <linearGradient id="land" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#7ED491"/><stop offset="0.45" stop-color="#54B96A"/>
    <stop offset="1" stop-color="#2E8B47"/>
  </linearGradient>
  <linearGradient id="river" x1="0" y1="0" x2="1" y2="1">
    <stop offset="0" stop-color="#63C7E8"/><stop offset="0.5" stop-color="#3AA7D6"/>
    <stop offset="1" stop-color="#1F7FB8"/>
  </linearGradient>
  <linearGradient id="sand" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#F0DCA8"/><stop offset="1" stop-color="#E3C98D"/>
  </linearGradient>
  <radialGradient id="sun" cx="0.5" cy="0.5" r="0.5">
    <stop offset="0" stop-color="#FFF3B0"/><stop offset="1" stop-color="#FFF3B0" stop-opacity="0"/>
  </radialGradient>
  <linearGradient id="vig" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#06381F" stop-opacity="0.30"/>
    <stop offset="0.18" stop-color="#06381F" stop-opacity="0"/>
    <stop offset="0.82" stop-color="#06381F" stop-opacity="0"/>
    <stop offset="1" stop-color="#06381F" stop-opacity="0.34"/>
  </linearGradient>
</defs>""")

    # sky + sun + clouds
    p.append(rect(0, 0, W, 330, "url(#sky)"))
    p.append(circle(1330, 86, 150, "url(#sun)"))
    p.append(circle(1330, 86, 46, "#FFDF6B", stroke="#F2B33C", width=5))
    p.append(cloud(620, 84, 1.0))
    p.append(cloud(1520, 120, 0.8))
    p.append(cloud(180, 92, 0.75))

    # distant hills + dunes
    p.append(ellipse(1020, 330, 620, 130, "#9ADBB4"))
    p.append(ellipse(760, 350, 480, 110, "#86CD9E"))
    p.append(poly([(1420, 330), (1620, 196), (1760, 250), (1920, 210), (1920, 360), (1420, 380)],
                  "#F2D894", stroke="#DDBB6E", width=4))
    p.append(poly([(1500, 330), (1660, 250), (1800, 290), (1920, 262), (1920, 360), (1500, 370)],
                  "#EAC97E", opacity=0.8))
    for dx, dy in [(1560, 292), (1660, 318), (1770, 286), (1850, 322)]:
        p.append(circle(dx, dy, 7, "#C9A75A"))

    # land base
    p.append(rect(0, 300, W, H - 300, "url(#land)"))
    p.append(ellipse(420, 560, 520, 300, "#6CC47E", opacity=0.55))
    p.append(ellipse(1450, 620, 560, 320, "#4DA85E", opacity=0.55))
    p.append(ellipse(1000, 900, 900, 260, "#3E9B4F", opacity=0.5))

    # ---- Crying Mountain (left, ring center 338,301) ----
    p.append(mountain(150, 540, 330, 210))
    p.append(mountain(338, 560, 262, 235))
    p.append(mountain(520, 545, 320, 185))
    p.append(mountain(700, 520, 392, 130, main="#7FB069", shade="#5E9152", snow="#DFF5E2"))
    # cave in main peak (the mountain "cries" — waterfall below)
    p.append(path(f"M{296} {470} L{296} {436} A42 42 0 0 1 {380} {436} L{380} {470} Z",
                  "#3E2B52", 4, fill="#3E2B52"))
    # waterfall from cave stream to river bend
    p.append(path(f"M{392} {462} Q{430} {530}, {418} {640}", "#BDEBFA", 22, opacity=0.9))
    p.append(path(f"M{392} {462} Q{430} {530}, {418} {640}", "#FFFFFF", 8, opacity=0.9))
    p.append(ellipse(420, 652, 52, 16, "#E5FAFF"))

    # ---- river: mountain -> bend -> lake (bottom-left) ----
    river_pts = [(470, 560), (430, 650), (360, 720), (320, 810), (340, 900)]
    p.append(path(smooth_path(river_pts), "#1F7FB8", 118))
    p.append(path(smooth_path(river_pts), "url(#river)", 104))
    p.append(path(smooth_path([(470, 560), (430, 650), (360, 720), (320, 810), (340, 900)]),
                  "#BDEBFA", 10, opacity=0.65, dash="4 26"))
    # lake with island + ship
    p.append(ellipse(330, 905, 330, 175, "#1F7FB8"))
    p.append(ellipse(330, 895, 318, 162, "url(#river)"))
    p.append(ellipse(300, 860, 140, 36, "#BDEBFA", opacity=0.5))
    p.append(ellipse(440, 868, 105, 42, "#E8C87E", stroke="#B98F4E", width=4))  # island sand
    p.append(tree(440, 872, 0.8))
    p.append(ship(218, 928, 1.05))
    # wooden bridge over the river bend (Singing River ring center 338,657)
    p.append(bridge(405, 668, 1.15))

    # ---- Talking Castle (right-center, ring center 1267,328) + village ----
    p.append(castle(1267, 530, 1.25))
    p.append(house(778, 548, 0.95))
    p.append(house(1592, 562, 0.95, roof_col="#4A7FB5"))
    p.append(house(700, 562, 0.75, roof_col="#7A9B4E"))
    p.append(house(980, 486, 0.7))
    # (beanstalk/cloud-castle echo removed: cluttered the goal-sign corner)

    # right stone tower (reference echo)
    p.append(stone_tower(1728, 560, 1.0))
    p.append(bush(1640, 566, 1.1))
    p.append(bush(1818, 572, 0.9))

    # ---- adventure trail through node points ----
    trail = [px(TRAIL_START)] + [px(q) for q in NODE_POINTS] + [px(TRAIL_END)]
    p.append(path(smooth_path(trail), "#C9A75A", 58))
    p.append(path(smooth_path(trail), "url(#sand)", 48))
    p.append(path(smooth_path(trail), "#FFF3D4", 5, opacity=0.7, dash="2 30"))

    # ---- Whispering Forest (ring center 720,722) ----
    for bx, by, br, bc in [(652, 714, 72, "#1E6B34"), (788, 710, 76, "#1E6B34"),
                           (720, 668, 80, "#2E8B47"), (688, 694, 52, "#3E9B4F"),
                           (756, 690, 54, "#3E9B4F")]:
        p.append(circle(bx, by, br, bc))
    p.append(tree(640, 838, 1.25))
    p.append(tree(800, 852, 1.35))
    p.append(tree(722, 812, 1.05, dark="#17542B", mid="#256B3A", light="#3E9B4F"))
    p.append(pine(560, 820, 1.1))
    p.append(pine(892, 836, 1.0))
    p.append(bush(612, 856, 1.2))
    p.append(bush(852, 868, 1.0))
    # rosy apples / fireflies sparkle in forest
    for ax, ay in [(640, 712), (668, 742), (800, 728), (832, 764), (722, 700)]:
        p.append(circle(ax, ay, 9, "#E34C4C"))
        p.append(circle(ax - 3, ay - 3, 3, "#FFB3B3"))

    # ---- Dancing Meadow (ring center 1382,722) ----
    p.append(ellipse(1382, 770, 250, 110, "#8FE08A", opacity=0.85))
    p.append(tree(1262, 760, 0.9))
    p.append(mushroom(1506, 806, 1.1))
    p.append(mushroom(1536, 822, 0.8))
    # rainbow arc over meadow tree
    for col, wd, op in [("#E34C4C", 13, 0.75), ("#F28C28", 13, 0.75), ("#FFD94D", 13, 0.75),
                        ("#57B368", 13, 0.75), ("#3AA7D6", 13, 0.75)]:
        p.append(path(f"M{1180} {700} A{170} {170} 0 0 1 {1520} {700}", col, wd, opacity=op))

    # scattered bushes / pines / rocks / grass (deterministic, off trail landmarks)
    spots = [(560, 380, "pine"), (652, 420, "bush"), (880, 392, "pine"), (1180, 400, "bush"),
             (1420, 420, "pine"), (1580, 460, "bush"), (1860, 430, "pine"), (120, 640, "bush"),
             (180, 760, "rock"), (980, 800, "bush"), (1080, 860, "pine"), (1180, 780, "rock"),
             (1640, 800, "bush"), (1760, 880, "pine"), (520, 940, "bush"), (620, 980, "rock"),
             (960, 960, "bush"), (1290, 940, "pine"), (1500, 960, "bush"), (80, 520, "pine")]
    for sx, sy, kind in spots:
        if kind == "pine":
            p.append(pine(sx, sy, R.uniform(0.75, 1.05)))
        elif kind == "bush":
            p.append(bush(sx, sy, R.uniform(0.8, 1.2)))
        else:
            p.append(rock(sx, sy, R.uniform(0.8, 1.2)))

    # flowers: dense in meadow, sprinkled elsewhere
    flower_cols = ["#FF6B9D", "#FF8C42", "#FFD94D", "#C77DFF", "#FF5D5D", "#FFFFFF"]
    for _ in range(90):
        fx = R.uniform(1180, 1620)
        fy = R.uniform(690, 900)
        p.append(flower(fx, fy, R.choice(flower_cols), R.uniform(0.8, 1.25)))
    for _ in range(70):
        fx = R.uniform(60, 1860)
        fy = R.uniform(560, 1020)
        if math.hypot(fx - 338, fy - 905) < 260:  # keep lake clear-ish
            continue
        p.append(flower(fx, fy, R.choice(flower_cols), R.uniform(0.65, 1.0)))
    for _ in range(80):
        gx = R.uniform(60, 1860)
        gy = R.uniform(540, 1040)
        p.append(grass_tuft(gx, gy, R.uniform(0.8, 1.3)))

    # ---- tree frame vignette (reference-style border trees, edges only) ----
    p.append(tree(38, 300, 1.5, dark="#14532A", mid="#1E6B34", light="#2E8B47"))
    p.append(tree(1882, 300, 1.5, dark="#14532A", mid="#1E6B34", light="#2E8B47"))
    p.append(pine(30, 1080, 2.2))
    p.append(pine(1890, 1080, 2.2))
    p.append(ellipse(60, 1040, 150, 80, "#17542B", opacity=0.9))
    p.append(ellipse(1860, 1040, 150, 80, "#17542B", opacity=0.9))
    for lx, ly in [(70, 60), (150, 30), (1850, 60), (1770, 30)]:
        p.append(circle(lx, ly, 52, "#1E6B34"))
        p.append(circle(lx + 20, ly + 22, 34, "#2E8B47"))

    p.append(rect(0, 0, W, H, "url(#vig)"))
    p.append("</svg>")
    return "\n".join(p) + "\n"


def main() -> None:
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(build())
    print(f"Wrote {OUT} ({os.path.getsize(OUT)} bytes)")


if __name__ == "__main__":
    main()
