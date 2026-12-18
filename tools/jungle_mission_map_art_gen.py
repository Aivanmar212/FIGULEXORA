#!/usr/bin/env python3
"""
FIGULEXORA - JUNGLE MISSION storybook map (original project art).

Outputs:
  assets/art/backgrounds/bg_map_jungle_storybook.svg   (1920x1080 backdrop)
  assets/art/world_map/ui/jungle_marker_*.png          (level marker faces)
  assets/art/world_map/ui/jungle_marker_glow.png       (current-level glow)

The map is a warm parchment treasure map: dense tropical canopy, a winding
sand trail through ten level clearings, a river with a waterfall and rope
bridge, thatched huts, mossy ruins, flowers, animals and an ornate compass.
No third-party art. Everything is generated from primitives.

Run: python tools/jungle_mission_map_art_gen.py
"""
from __future__ import annotations

import math
import os
import random

W, H = 1920, 1080
OUT_BG = "assets/art/backgrounds/bg_map_jungle_storybook.svg"
OUT_UI = "assets/art/world_map/ui"

R = random.Random(20261119)

# ------------------------------------------------------------------ palette
PARCH_LIGHT = "#F4E4BE"
PARCH = "#E9D1A0"
PARCH_DEEP = "#D8B87E"
INK = "#3B2412"
WOOD_DARK = "#422812"
WOOD = "#6B4423"
WOOD_LIGHT = "#8C5E33"
GOLD = "#D6A84E"
GOLD_LIGHT = "#F1D394"
JUNGLE_DARK = "#1E4A2D"
JUNGLE = "#2F6B3C"
JUNGLE_MID = "#3F8248"
JUNGLE_LIGHT = "#5E9E52"
JUNGLE_BRIGHT = "#7FB663"
RIVER_DEEP = "#1F6478"
RIVER = "#2E8FA6"
RIVER_LIGHT = "#63BEC8"
FOAM = "#D9F3EE"
THATCH = "#B98645"
THATCH_LIGHT = "#D8AA63"
STONE = "#8E8E79"
STONE_DARK = "#5E6354"
MOSS = "#6E8A4A"
CORAL = "#E06A4E"
MAGENTA = "#D45C8C"
SUNFLOWER = "#F2C14E"
SKYBLUE = "#6BA6D9"

# The ten level clearings (fractions of 1920x1080). These MUST stay in sync
# with MissionMapScreen.NODE_LAYOUT["jungle"].
NODE_POINTS = [
    (0.155, 0.835), (0.225, 0.755), (0.295, 0.800), (0.365, 0.700),
    (0.435, 0.735), (0.500, 0.620), (0.560, 0.655), (0.615, 0.540),
    (0.660, 0.450), (0.630, 0.320),
]
PTS = [(x * W, y * H) for x, y in NODE_POINTS]


# ------------------------------------------------------------------ helpers
def f(v: float) -> str:
    return f"{v:.1f}"


def poly(points, fill, stroke="none", width=0.0, opacity=1.0, extra=""):
    pts = " ".join(f"{f(x)},{f(y)}" for x, y in points)
    s = f'<polygon points="{pts}" fill="{fill}"'
    if stroke != "none":
        s += f' stroke="{stroke}" stroke-width="{f(width)}" stroke-linejoin="round"'
    if opacity < 1.0:
        s += f' opacity="{opacity:.2f}"'
    return s + f" {extra}/>"


def circle(cx, cy, r, fill, stroke="none", width=0.0, opacity=1.0):
    s = f'<circle cx="{f(cx)}" cy="{f(cy)}" r="{f(r)}" fill="{fill}"'
    if stroke != "none":
        s += f' stroke="{stroke}" stroke-width="{f(width)}"'
    if opacity < 1.0:
        s += f' opacity="{opacity:.2f}"'
    return s + "/>"


def ellipse(cx, cy, rx, ry, fill, stroke="none", width=0.0, opacity=1.0, rot=0.0):
    s = (f'<ellipse cx="{f(cx)}" cy="{f(cy)}" rx="{f(rx)}" ry="{f(ry)}" '
         f'fill="{fill}"' + (f' stroke="{stroke}" stroke-width="{f(width)}"' if stroke != "none" else "")
         + (f' opacity="{opacity:.2f}"' if opacity < 1.0 else "")
         + (f' transform="rotate({f(rot)} {f(cx)} {f(cy)})"' if rot else "") + "/>")
    return s


def rounded(x, y, w, h, r, fill, stroke="none", width=0.0, opacity=1.0):
    s = (f'<rect x="{f(x)}" y="{f(y)}" width="{f(w)}" height="{f(h)}" '
         f'rx="{f(r)}" fill="{fill}"' + (f' stroke="{stroke}" stroke-width="{f(width)}"' if stroke != "none" else "")
         + (f' opacity="{opacity:.2f}"' if opacity < 1.0 else "") + "/>")
    return s


def line(x1, y1, x2, y2, stroke, width=2.0, opacity=1.0, cap="round", dash=None):
    s = (f'<line x1="{f(x1)}" y1="{f(y1)}" x2="{f(x2)}" y2="{f(y2)}" '
         f'stroke="{stroke}" stroke-width="{f(width)}" stroke-linecap="{cap}"'
         + (f' stroke-dasharray="{dash}"' if dash else "")
         + (f' opacity="{opacity:.2f}"' if opacity < 1.0 else "") + "/>")
    return s


def path(d, fill="none", stroke="none", width=0.0, opacity=1.0,
         cap="round", join="round", dash=None):
    s = f'<path d="{d}" fill="{fill}"'
    if stroke != "none":
        s += f' stroke="{stroke}" stroke-width="{f(width)}" stroke-linecap="{cap}" stroke-linejoin="{join}"'
    if dash:
        s += f' stroke-dasharray="{dash}"'
    if opacity < 1.0:
        s += f' opacity="{opacity:.2f}"'
    return s + "/>"


def catmull(points):
    """Catmull-Rom -> cubic bezier path through every point."""
    d = f"M {f(points[0][0])} {f(points[0][1])}"
    for i in range(len(points) - 1):
        p0 = points[i - 1] if i > 0 else points[i]
        p1 = points[i]
        p2 = points[i + 1]
        p3 = points[i + 2] if i + 2 < len(points) else p2
        c1x = p1[0] + (p2[0] - p0[0]) / 6.0
        c1y = p1[1] + (p2[1] - p0[1]) / 6.0
        c2x = p2[0] - (p3[0] - p1[0]) / 6.0
        c2y = p2[1] - (p3[1] - p1[1]) / 6.0
        d += f" C {f(c1x)} {f(c1y)}, {f(c2x)} {f(c2y)}, {f(p2[0])} {f(p2[1])}"
    return d


# ------------------------------------------------------------------ backdrop
def defs() -> str:
    return f"""<defs>
  <linearGradient id="parch" x1="0" y1="0" x2="1" y2="1">
    <stop offset="0" stop-color="{PARCH_LIGHT}"/>
    <stop offset="0.48" stop-color="{PARCH}"/>
    <stop offset="1" stop-color="{PARCH_DEEP}"/>
  </linearGradient>
  <radialGradient id="warmlight" cx="0.28" cy="0.18" r="0.85">
    <stop offset="0" stop-color="#FFF8DA" stop-opacity="0.55"/>
    <stop offset="0.55" stop-color="#FFF3CE" stop-opacity="0.12"/>
    <stop offset="1" stop-color="#FFF3CE" stop-opacity="0"/>
  </radialGradient>
  <radialGradient id="vignette" cx="0.5" cy="0.48" r="0.75">
    <stop offset="0" stop-color="#2A1A0B" stop-opacity="0"/>
    <stop offset="0.72" stop-color="#2A1A0B" stop-opacity="0.06"/>
    <stop offset="1" stop-color="#2A1A0B" stop-opacity="0.34"/>
  </radialGradient>
  <linearGradient id="water" x1="0" y1="0" x2="1" y2="1">
    <stop offset="0" stop-color="{RIVER_LIGHT}"/>
    <stop offset="0.45" stop-color="{RIVER}"/>
    <stop offset="1" stop-color="{RIVER_DEEP}"/>
  </linearGradient>
  <linearGradient id="waterfall" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="{FOAM}" stop-opacity="0.95"/>
    <stop offset="0.7" stop-color="#B7EAEC" stop-opacity="0.8"/>
    <stop offset="1" stop-color="{FOAM}" stop-opacity="0.35"/>
  </linearGradient>
  <linearGradient id="trail" x1="0" y1="0" x2="1" y2="1">
    <stop offset="0" stop-color="#E8CF96"/>
    <stop offset="0.5" stop-color="#D9B97C"/>
    <stop offset="1" stop-color="#C9A468"/>
  </linearGradient>
  <linearGradient id="roof" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="{THATCH_LIGHT}"/>
    <stop offset="1" stop-color="{THATCH}"/>
  </linearGradient>
  <linearGradient id="wood" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="{WOOD_LIGHT}"/>
    <stop offset="1" stop-color="{WOOD}"/>
  </linearGradient>
</defs>"""


def parchment_base() -> list[str]:
    out = [f'<rect width="{W}" height="{H}" fill="url(#parch)"/>']
    # mottled paper
    for _ in range(150):
        cx, cy = R.uniform(0, W), R.uniform(0, H)
        rx, ry = R.uniform(10, 70), R.uniform(6, 34)
        col = R.choice(["#9C7748", "#FFF4D2", "#B98D58", "#E8CF9C"])
        out.append(ellipse(cx, cy, rx, ry, col, opacity=R.uniform(0.025, 0.075),
                           rot=R.uniform(-30, 30)))
    # faint topographic contours
    for k in range(7):
        y0 = 330 + k * 52
        d = (f"M -80 {f(y0)} C 260 {f(y0 - 55)}, 470 {f(y0 + 45)}, 760 {f(y0 - 12)} "
             f"S 1290 {f(y0 + 60)}, 1600 {f(y0 - 20)} S 1880 {f(y0 + 30)}, 2000 {f(y0 - 18)}")
        out.append(path(d, stroke="#8A683E", width=1.5, opacity=0.085))
    out.append('<rect width="1920" height="1080" fill="url(#warmlight)"/>')
    return out


def frame() -> list[str]:
    out = []
    # outer driftwood frame
    out.append(rounded(8, 8, W - 16, H - 16, 18, "none", WOOD_DARK, 16))
    out.append(rounded(20, 20, W - 40, H - 40, 13, "none", WOOD, 5, 0.85))
    out.append(rounded(29, 29, W - 58, H - 58, 11, "none", GOLD, 2, 0.65))
    # corner brackets + rivets
    for cx, cy, sx, sy in [(28, 28, 1, 1), (W - 28, 28, -1, 1),
                           (28, H - 28, 1, -1), (W - 28, H - 28, -1, -1)]:
        out.append(path(
            f"M {f(cx)} {f(cy + sy * 92)} L {f(cx)} {f(cy)} L {f(cx + sx * 92)} {f(cy)}",
            stroke=WOOD_DARK, width=18, cap="square"))
        out.append(path(
            f"M {f(cx)} {f(cy + sy * 92)} L {f(cx)} {f(cy)} L {f(cx + sx * 92)} {f(cy)}",
            stroke=GOLD, width=3, opacity=0.8, cap="square"))
        for dx, dy in [(20, 20), (52, 20), (20, 52)]:
            out.append(circle(cx + sx * dx, cy + sy * dy, 4.2, GOLD_LIGHT,
                              WOOD_DARK, 1.6))
    return out


def mountains() -> list[str]:
    out = []
    # distant blue-green ridges
    out.append(path(
        "M 0 438 L 150 330 L 260 392 L 390 300 L 520 400 L 650 330 L 790 410 "
        "L 940 318 L 1080 402 L 1220 330 L 1360 408 L 1510 344 L 1660 414 "
        "L 1780 360 L 1920 420 L 1920 560 L 0 560 Z",
        fill="#708866", opacity=0.44))
    out.append(path(
        "M 0 476 L 190 390 L 330 458 L 480 372 L 620 466 L 780 398 L 940 478 "
        "L 1100 404 L 1260 480 L 1420 410 L 1580 486 L 1740 422 L 1920 490 "
        "L 1920 610 L 0 610 Z",
        fill="#557651", opacity=0.5))
    # faint volcano and plume
    out.append(path(
        "M 760 450 L 900 286 L 940 286 L 1070 450 Z", fill="#4A6650", opacity=0.55))
    out.append(path(
        "M 900 292 C 890 250, 930 236, 918 202 C 936 224, 950 238, 940 270",
        fill="none", stroke="#EFE1BD", width=18, opacity=0.32))
    # mist bands
    for cx, cy, rx, ry, op in [
        (260, 470, 290, 38, 0.34), (700, 455, 250, 32, 0.3),
        (1120, 470, 300, 36, 0.32), (1540, 452, 250, 30, 0.26),
        (430, 520, 230, 26, 0.22), (1300, 520, 280, 28, 0.2),
    ]:
        out.append(ellipse(cx, cy, rx, ry, "#FFF4D7", opacity=op))
    return out


def river() -> list[str]:
    out = []
    # river body, right side of the map
    d = ("M 1690 0 C 1650 130, 1605 260, 1630 390 C 1650 500, 1590 590, "
         "1610 700 C 1630 820, 1540 940, 1580 1080 L 1910 1080 L 1910 0 Z")
    out.append(path(d, fill="url(#water)"))
    # banks
    out.append(path(d, stroke="#1A4E5A", width=7, opacity=0.35))
    # bank sand
    out.append(path(
        "M 1664 0 C 1624 132, 1578 260, 1604 390 C 1624 500, 1564 590, "
        "1584 700 C 1604 820, 1514 940, 1554 1080",
        stroke="#D2B57C", width=16, opacity=0.7))
    # flow lines
    for offset, op, wid in [(0, 0.5, 3), (34, 0.35, 2.5), (-32, 0.4, 2.5),
                            (70, 0.28, 2), (-68, 0.25, 2)]:
        xd = 1730 + offset
        out.append(path(
            f"M {f(xd)} 40 C {f(xd - 38)} 190, {f(xd - 18)} 320, {f(xd + 6)} 430 "
            f"C {f(xd + 24)} 520, {f(xd - 32)} 620, {f(xd - 8)} 750 "
            f"C {f(xd + 10)} 860, {f(xd - 52)} 980, {f(xd - 26)} 1060",
            stroke=FOAM, width=wid, opacity=op))
    # waterfall cliff shelf
    out.append(path(
        "M 1540 520 L 1600 492 L 1690 486 L 1760 500 L 1830 486 L 1908 508 "
        "L 1908 590 L 1826 566 L 1766 582 L 1690 566 L 1600 584 L 1540 566 Z",
        fill="#776B52", opacity=0.9))
    out.append(path(
        "M 1540 566 L 1600 584 L 1690 566 L 1766 582 L 1826 566 L 1908 590",
        stroke="#4E4839", width=5, opacity=0.5))
    # cliff shoulders framing the falls
    out.append(path(
        "M 1548 500 C 1582 474, 1618 482, 1632 520 L 1632 596 "
        "C 1604 574, 1580 586, 1560 616 Z", fill="#6E6550", stroke="#4E4839", width=4, opacity=0.95))
    out.append(path(
        "M 1848 490 C 1880 476, 1902 496, 1908 528 L 1908 626 "
        "C 1884 604, 1868 612, 1844 640 Z", fill="#6E6550", stroke="#4E4839", width=4, opacity=0.95))
    out.append(path(
        "M 1562 512 C 1584 496, 1606 502, 1618 522", stroke=MOSS, width=7, opacity=0.8))
    out.append(path(
        "M 1864 518 C 1880 506, 1896 512, 1902 528", stroke=MOSS, width=6, opacity=0.75))
    # falling water
    out.append(path(
        "M 1624 566 C 1632 610, 1618 660, 1640 706 L 1818 706 "
        "C 1836 656, 1820 606, 1836 566 Z", fill="url(#waterfall)"))
    out.append(path(
        "M 1640 566 C 1648 604, 1636 650, 1652 694 L 1808 694 "
        "C 1824 650, 1812 604, 1822 566 Z", fill="#EAFBFA", opacity=0.32))
    for x in (1648, 1682, 1714, 1748, 1778, 1806):
        out.append(path(
            f"M {x} 570 C {x - 6} 616, {x + 6} 660, {x - 2} 700",
            stroke="#FFFFFF", width=4, opacity=R.uniform(0.45, 0.8)))
    # three foam ledges
    for yy, w, op in [(612, 58, 0.5), (660, 72, 0.55), (700, 88, 0.65)]:
        out.append(path(
            f"M {1730 - w} {yy} Q 1730 {yy + 14}, {1730 + w} {yy}",
            stroke=FOAM, width=6, opacity=op))
    # pool + foam
    out.append(ellipse(1730, 724, 120, 34, FOAM, opacity=0.45))
    for cx, cy, r in [(1646, 714, 12), (1684, 730, 16), (1728, 738, 13),
                      (1772, 728, 17), (1810, 714, 11), (1698, 704, 8),
                      (1756, 706, 9)]:
        out.append(circle(cx, cy, r, "#FFFFFF", opacity=0.55))
    # mist
    for cx, cy, rx, ry in [(1668, 742, 46, 16), (1732, 756, 60, 20), (1798, 742, 44, 14)]:
        out.append(ellipse(cx, cy, rx, ry, "#F2FFFC", opacity=0.22))
    # rocks at the falls
    for x, y, s in [(1560, 610, 1.0), (1880, 586, 0.8), (1590, 700, 0.7),
                    (1878, 700, 0.9)]:
        out.append(rock(x, y, s))
    # lily pads / fish
    for cx, cy, rx, ry in [(1810, 930, 18, 8), (1852, 966, 14, 6), (1766, 972, 12, 5)]:
        out.append(ellipse(cx, cy, rx, ry, "#4E9A55", opacity=0.9))
        out.append(path(f"M {f(cx)} {f(cy)} L {f(cx + rx * 0.6)} {f(cy)}",
                        stroke="#2F6B3C", width=2))
    return out
