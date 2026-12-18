#!/usr/bin/env python3
"""
FIGULEXORA - METAPHOR MISSION storybook map (original project art).

Outputs:
  assets/art/backgrounds/bg_map_metaphor_storybook.svg   (1920x1080 parchment
      treasure map with the winding river that holds the ten metaphor levels)
  assets/art/world_map/ui/river_marker_{open,next,cleared,locked}.png
  assets/art/world_map/ui/river_marker_glow.png

The ten level nodes are drawn as a winding river from the START board at the
river mouth toward the "PROCEED TO PERSONIFICATION" sign at the river's end.

All shapes are original project primitives; no third-party assets.

Run: python tools/river_map_art_gen.py
"""
from __future__ import annotations

import math
import os
import random

W, H = 1920, 1080
OUT_BG = "assets/art/backgrounds/bg_map_metaphor_storybook.svg"

R = random.Random(20260606)

# Palette — parchment, river greens/cyans, ruins, wood, gold, paper creases.
PAPER = "#F2EAD8"
PAPER_DEEP = "#DFD3B2"
PAPER_OUTLINE = "#C7B28A"
RIVER_DEEP = "#1D7A8D"
RIVER_MAIN = "#4AB3C2"
RIVER_LIGHT = "#8EE0F1"
RIVER_FOAM = "#E5FAFF"
RUIN = "#9D7B4C"
RUIN_DARK = "#5D5D3E"
WOOD = "#8C4E28"
WOOD_DARK = "#5A3315"
MOUNTAIN = "#576460"
TREE = "#2E6B2E"
TREE_TRUNK = "#7A4C28"
FLOWER = "#E36B77"
BUSH = "#5F9A66"
OCEAN_TEAL = "#B7E2E8"
FOAM2 = "#D8F0F5"

# Node coordinates (fractions of 1920x1080). MUST be kept in sync with
# MissionMapScreen.NODE_LAYOUT["river"].
NODE_POINTS = [
    (0.162, 0.620),
    (0.250, 0.545),
    (0.340, 0.685),
    (0.430, 0.565),
    (0.520, 0.420),
    (0.610, 0.545),
    (0.690, 0.635),
    (0.775, 0.505),
    (0.845, 0.625),
    (0.700, 0.775),
]
# Center of the winding river band (visually on the river line).
PATH_EXTRA = [(0.112, 0.515), (0.720, 0.885)]


def f(v: float) -> str:
    return f"{v:.2f}"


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


def ellipse(cx, cy, rx, ry, fill, stroke="none", width=0.0, opacity=1.0):
    s = (f'<ellipse cx="{f(cx)}" cy="{f(cy)}" rx="{f(rx)}" ry="{f(ry)}" '
         f'fill="{fill}"' + (f' stroke="{stroke}" stroke-width="{f(width)}"' if stroke != "none" else "")
         + (f' opacity="{opacity:.2f}"' if opacity < 1.0 else "") + "/>")
    return s


def rounded(x, y, w, h, r, fill, stroke="none", width=0.0, opacity=1.0):
    s = (f'<rect x="{f(x)}" y="{f(y)}" width="{f(w)}" height="{f(h)}" rx="{f(r)}" fill="{fill}"'
         + (f' stroke="{stroke}" stroke-width="{f(width)}"' if stroke != "none" else "")
         + (f' opacity="{opacity:.2f}"' if opacity < 1.0 else "") + "/>")
    return s


def line(x1, y1, x2, y2, stroke, width=2.0, opacity=1.0, cap="round", dash=None):
    s = (f'<line x1="{f(x1)}" y1="{f(y1)}" x2="{f(x2)}" y2="{f(y2)}" stroke="{stroke}" '
         f'stroke-width="{f(width)}" stroke-linecap="{cap}"'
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
    d = f"M {f(points[0][0])} {f(points[0][1])}"
    for i in range(len(points) - 1):
        p0 = points[i - 1] if i > 0 else points[i]
        p1 = points[i]
        p2 = points[i + 1]
        p3 = points[i + 2] if i + 2 < len(points) else p2
        d += (f" C {f((p1[0] + (p2[0] - p0[0]) / 6.0))} {f((p1[1] + (p2[1] - p0[1]) / 6.0))}, "
              f"{f((p2[0] - (p3[0] - p1[0]) / 6.0))} {f((p2[1] - (p3[1] - p1[1]) / 6.0))}, "
              f"{f(p2[0])} {f(p2[1])}")
    return d


# ------------------------------------------------------------------ map pieces
def parchment_base() -> list[str]:
    out = [f'<rect width="{W}" height="{H}" fill="{PAPER}"/>']
    # parchment paper grain (subtle yellowish wisps)
    for _ in range(80):
        x, y = R.uniform(0, W), R.uniform(0, H)
        rx, ry = R.uniform(8, 90), R.uniform(4, 40)
        col = R.choice([PAPER_DEEP, "#C8B7A0", "#D3C4A8"])
        out.append(ellipse(x, y, rx, ry, col, opacity=R.uniform(0.03, 0.10)))
    # faint horizontal grain lines (like old map paper)
    for k in range(40):
        yy = R.uniform(0, H)
        out.append(line(0, yy, W, yy, PAPER_OUTLINE, 0.8, 0.06))
    out.append(f'<rect width="{W}" height="{H}" fill="{PAPER_OUTLINE}" opacity="0.15"/>')
    return out


def frame() -> list[str]:
    return [
        rounded(10, 10, W - 20, H - 20, 14, "none", PAPER_DEEP, 6, 0.9),
        rounded(20, 20, W - 40, H - 40, 9, "none", RIVER_MAIN, 3, 0.5),
    ]


def mountains() -> list[str]:
    out = []
    out.append(path("M 100 510 L 420 380 L 740 330 L 1070 400 L 1400 440 L 1750 390 L 1920 460 L 1920 640 L 100 640 Z",
                   fill=MOUNTAIN, opacity=0.35))
    out.append(path("M 180 530 L 460 450 L 850 410 L 1150 460 L 1440 430 L 1750 500 L 1920 560 L 1920 690 L 180 690 Z",
                   fill=MOUNTAIN, opacity=0.25))
    return out


def clouds() -> list[str]:
    out = []
    for cx, cy, s in [(300, 90, 1.0), (700, 60, 0.9), (1250, 110, 1.1),
                      (1600, 70, 0.8), (500, 190, 1.05), (1100, 210, 0.95),
                      (1700, 180, 1.1), (800, 250, 0.85)]:
        out.append(circle(cx, cy - 10 * s, 70 * s, RIVER_LIGHT, opacity=0.55))
        out.append(circle(cx - 32 * s, cy, 90 * s, RIVER_LIGHT, opacity=0.5))
        out.append(circle(cx + 28 * s, cy, 100 * s, RIVER_LIGHT, opacity=0.5))
    return out


def river_body(points: list[tuple]) -> list[str]:
    out = []
    d = catmull(points)
    out.append(path(d, stroke="#8E4C26", width=16, opacity=0.35))
    out.append(path(d, stroke=RIVER_MAIN, width=11))
    out.append(path(d, stroke=RIVER_LIGHT, width=5, opacity=0.7))
    # subtle ripples parallel to the river line
    for k in range(1, len(points)):
        p0 = points[k - 1]
        p1 = points[k]
        t = (p0[0] + p1[0]) / 2.0
        u = (p0[1] + p1[1]) / 2.0 + 20
        out.append(circle(t, u, 5, FOAM2, opacity=0.5))
    return out


def river_surface(points: list[tuple]) -> list[str]:
    """Thin cream-white strip running parallel above the dark river band."""
    out = []
    d = catmull(points)
    # slightly lower/lighter band overlapping the dark line's top edge
    out.append(path(d, stroke=FOAM2, width=7, opacity=0.62))
    out.append(path(d, stroke=RIVER_FOAM, width=3, opacity=0.4))
    return out


def river_stones(points) -> list[str]:
    out = []
    rr = random.Random(20260606)
    for i in range(0, len(points) - 1):
        a, b = points[i], points[i + 1]
        for t in (0.3, 0.75):
            x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
            if rr.random() < 0.8:
                cx, cy = x + rr.uniform(-20, 20), y + rr.uniform(0, 12)
                out.append(circle(cx, cy, rr.uniform(12, 20), "#E8E2D8", "#A89C8F", 1.8, 0.9))
    return out


def ruins() -> list[str]:
    out = []
    # Two ruined columns with a broken archway.
    out.append(path("M 640 560 L 640 740 L 760 740 L 760 560 Z",
                   fill=RUIN, stroke=RUIN_DARK, width=2.5))
    out.append(path("M 880 600 L 880 740 L 1000 740 L 1000 600 Z",
                   fill=RUIN, stroke=RUIN_DARK, width=2.5))
    out.append(path("M 640 740 L 640 810 L 880 810 L 880 740 Z",
                   fill=RUIN, stroke=RUIN_DARK, width=2.5))
    out.append(path("M 640 690 L 700 690 L 700 720 L 640 720 Z", fill="#C9A46A"))
    # occasional pillar-like rock stacks along the river banks
    for x, y, h in [(150, 450, 70), (180, 620, 50), (260, 430, 60),
                    (1300, 470, 65), (1760, 360, 75), (1560, 620, 55),
                    (1840, 420, 60)]:
        out.append(ellipse(x, y, 40, h, RUIN_DARK))
    return out


def trees() -> list[str]:
    out = []
    for cx, cy, s in [(280, 470, 0.9), (440, 350, 1.0), (700, 300, 1.1),
                      (520, 640, 0.8), (800, 560, 0.7), (900, 380, 1.0),
                      (1080, 300, 0.9), (1160, 420, 0.7), (1340, 330, 0.8),
                      (1550, 380, 0.7), (1700, 240, 0.8), (350, 660, 0.8),
                      (1500, 700, 0.7), (600, 780, 0.8)]:
        out.append(tree(cx, cy, s))
    # Poplar-like reeds near the water's edge.
    for cx, cy, h in [(930, 330, 60), (960, 340, 70), (1020, 310, 55),
                      (1060, 290, 60), (1120, 350, 65)]:
        out.append(reed(cx, cy, h))
    return out


def tree(cx, cy, s):
    out = []
    out.append(path(f"M {f(cx)} {f(cy + 30)} C {f(cx - 18)} {f(cy - 10)}, "
                    f"{f(cx + 18)} {f(cy - 10)}, {f(cx)} {f(cy - 40)}"
                    f" L {f(cx - 14)} {f(cy - 40)} C {f(cx - 6)} {f(cy + 8)}, "
                    f"{f(cx + 6)} {f(cy + 8)}, {f(cx)} {f(cy - 40)} Z",
                    fill=BUSH, stroke=TREE_TRUNK, width=2))
    out.append(ellipse(cx, cy - 24, 22 * s, 34 * s, TREE, "none", 1.5))
    out.append(ellipse(cx, cy - 40, 16 * s, 24 * s, "#5D7E5D", opacity=0.8))
    return "".join(out)


def reed(cx, cy, h):
    return (line(cx, cy, cx, cy - h, TREE_TRUNK, 2)
            + ellipse(cx, cy - h + 6, 8, 8, TREE, "none", 1.4))


def flowers() -> list[str]:
    out = []
    for _ in range(14):
        x = R.uniform(100, 1830)
        y = R.uniform(120, 470)
        out.append(flower(x, y, R.uniform(6, 10)))
    for _ in range(8):
        x = R.uniform(1100, 1750)
        y = R.uniform(300, 500)
        out.append(flower(x, y, R.uniform(5, 8)))
    return out


def flower(cx, cy, r):
    out = [circle(cx, cy, r * 0.45, FLOWER)]
    for i in range(6):
        a = -math.pi / 2 + i * math.tau / 6
        out.append(circle(cx + math.cos(a) * r * 0.85, cy + math.sin(a) * r * 0.85,
                          r * 0.5, "#E8C5C0", opacity=0.8))
    out.append(circle(cx, cy - r * 0.3, r * 0.3, "#F5E8A6"))
    return "".join(out)


def crystal_caves() -> list[str]:
    out = []
    # Arches & tops of cave entrances, left of the river.
    for x, y, w, h in [(100, 520, 140, 120), (620, 650, 160, 90), (760, 660, 100, 70)]:
        out.append(rounded(x, y, w, h, 10, "#EBEEF4", "#B3D9D7", 2))
    # Small gem literal in a cluster of pool of white stones.
    out.append(ellipse(860, 640, 45, 18, "#E6E6E0", "#A0A097", 2))
    out.append(circle(890, 640, 14, "#4FBED7", "#2D7A85", 2))
    out.append(circle(845, 648, 8, "#E3D9A6", "#9E8438", 2))
    return out


def compass() -> list[str]:
    out = []
    out.append(circle(1460, 250, 96, PAPER_DEEP, PAPER_OUTLINE, 2))
    out.append(circle(1460, 250, 74, RIVER_MAIN))
    out.append(circle(1460, 250, 54, "#F5EBD1", RIVER_MAIN, 2))
    out.append(circle(1460, 250, 12, "#A3ABB8", RIVER_MAIN))
    for k in range(8):
        a = -math.pi / 2 + k * math.tau / 8
        l = 60 if k % 2 == 0 else 40
        out.append(line(1460 + math.cos(a) * 34, 250 + math.sin(a) * 34,
                        1460 + math.cos(a) * l, 250 + math.sin(a) * l,
                        RIVER_MAIN, 3))
        out.append(line(1460 + math.cos(a) * 34, 250 + math.sin(a) * 34,
                        1460 + math.cos(a) * 34 - math.cos(a) * 12, 250 + math.sin(a) * 34 + math.sin(a) * 12,
                        RIVER_MAIN, 1.5))
    for a, d in [(-math.pi / 2, 38), (math.pi / 2, 38), (math.pi, 38), (0, 38)]:
        out.append(circle(1460 + math.cos(a) * d, 250 + math.sin(a) * d,
                          11, RIVER_MAIN))
    return "".join(out)


def build_svg() -> str:
    # The river centerline: TOP → left, first shown location on the river.
    pts = [(0.112 * W, 0.515 * H)]
    for px, py in NODE_POINTS:
        # offset each node slightly DOWN into the river so it reads as "along the river"
        pts.append((px * W, py * H + 7))
    pts.append((0.720 * W, 0.885 * H))
    pts.append((0.875 * W, 0.845 * H))

    parts = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">']
    parts.append(f'<rect width="{W}" height="{H}" fill="{PAPER}" opacity="0.9"/>')
    parts.append("".join(parchment_base()))
    parts.append("".join(mountains()))
    parts.append("".join(clouds()))
    parts.append("".join(crystal_caves()))
    parts.append("".join(river_body(pts)))
    parts.append("".join(river_surface(pts)))
    parts.append("".join(river_stones(pts)))
    parts.append("".join(ruins()))
    parts.append("".join(trees()))
    parts.append("".join(flowers()))
    # fish swimming across the river
    for cx, cy in [(700, 540), (920, 480), (1130, 600), (1300, 420)]:
        parts.append(path(f"M {f(cx + 30)} {f(cy)} Q {f(cx + 60)} {f(cy + 30)}, "
                          f"{f(cx - 30)} {f(cy)} Q {f(cx - 60)} {f(cy - 30)}, {f(cx + 30)} {f(cy)}",
                          fill="none", stroke=RIVER_DEEP, width=6))
    # compass top right
    parts.append(compass())
    # frame + finish
    parts.append("".join(frame()))
    parts.append('<rect width="1920" height="1080" fill="#FFFFFF" opacity="0"/>')
    parts.append("</svg>")
    return "\n".join(parts)


# ------------------------------------------------------------------ markers
def make_markers() -> None:
    """River-map medallion discs (mirrors jungle_marker_* style, river palette)."""
    from PIL import Image, ImageDraw, ImageFilter
    import math as _math

    OUT_UI = "assets/art/world_map/ui"
    os.makedirs(OUT_UI, exist_ok=True)
    S = 3
    size = 256
    big = size * S

    def disc(state: str) -> Image.Image:
        im = Image.new("RGBA", (big, big), (0, 0, 0, 0))
        d = ImageDraw.Draw(im, "RGBA")
        cx = cy = big // 2
        # soft blurred shadow
        shadow = Image.new("RGBA", (big, big), (0, 0, 0, 0))
        sd = ImageDraw.Draw(shadow, "RGBA")
        sd.ellipse([cx - 104 * S, cy - 96 * S, cx + 104 * S, cy + 116 * S],
                   fill=(40, 30, 16, 110))
        shadow = shadow.filter(ImageFilter.GaussianBlur(10 * S))
        im.alpha_composite(shadow)
        d = ImageDraw.Draw(im, "RGBA")
        # wood outer rim
        d.ellipse([cx - 106 * S, cy - 106 * S, cx + 106 * S, cy + 106 * S],
                  fill=(66, 40, 18, 255), outline=(36, 20, 8, 255), width=4 * S)
        d.ellipse([cx - 98 * S, cy - 98 * S, cx + 98 * S, cy + 98 * S],
                  fill=(112, 70, 35, 255), outline=(66, 40, 18, 255), width=3 * S)
        # face
        if state == "locked":
            face, face2 = (229, 214, 184, 255), (218, 201, 170, 255)
            rim = (160, 137, 101, 255)
        elif state == "cleared":
            face, face2 = (47, 107, 60, 255), (37, 86, 48, 255)
            rim = (214, 168, 78, 255)
        elif state == "next":
            face, face2 = (255, 226, 148, 255), (247, 205, 111, 255)
            rim = (255, 201, 60, 255)
        else:
            face, face2 = (246, 227, 184, 255), (235, 211, 160, 255)
            rim = (201, 162, 75, 255)
        d.ellipse([cx - 84 * S, cy - 84 * S, cx + 84 * S, cy + 84 * S],
                  fill=face, outline=rim, width=6 * S)
        d.ellipse([cx - 72 * S, cy - 72 * S, cx + 72 * S, cy + 72 * S], fill=face2)
        # faint parchment grain
        rr = random.Random(20260606)
        for _ in range(20):
            px = cx + rr.randint(-58, 58) * S
            py = cy + rr.randint(-58, 58) * S
            pr = rr.randint(2, 7) * S
            d.ellipse([px - pr, py - pr, px + pr, py + pr], fill=(255, 255, 255, 9))
        # top highlight
        d.arc([cx - 78 * S, cy - 78 * S, cx + 78 * S, cy + 78 * S],
              start=200, end=330, fill=(255, 250, 225, 110), width=4 * S)
        # studs
        for ang in (0, 90, 180, 270):
            rad = _math.radians(ang)
            sx = cx + _math.cos(rad) * 92 * S
            sy = cy + _math.sin(rad) * 92 * S
            d.ellipse([sx - 6 * S, sy - 6 * S, sx + 6 * S, sy + 6 * S],
                      fill=(241, 211, 148, 255), outline=(66, 40, 18, 255), width=2 * S)
        if state == "next":
            d.ellipse([cx - 100 * S, cy - 100 * S, cx + 100 * S, cy + 100 * S],
                      outline=(255, 226, 140, 180), width=4 * S)
        return im.resize((size, size), Image.LANCZOS)

    for state in ("open", "next", "cleared", "locked"):
        disc(state).save(f"{OUT_UI}/river_marker_{state}.png")

    gsz = 256
    glow = Image.new("RGBA", (gsz, gsz), (0, 0, 0, 0))
    px = glow.load()
    c = (gsz - 1) / 2.0
    for y in range(gsz):
        for x in range(gsz):
            dist = _math.hypot(x - c, y - c) / c
            if dist >= 1.0:
                continue
            a = int(max(0.0, (1.0 - dist) ** 1.8) * 150)
            px[x, y] = (255, 218, 120, a)
    glow.save(f"{OUT_UI}/river_marker_glow.png")


def main() -> None:
    import os
    os.makedirs(os.path.dirname(OUT_BG), exist_ok=True)
    with open(OUT_BG, "w", encoding="utf-8") as fh:
        fh.write(build_svg())
    print("wrote", OUT_BG)
    make_markers()
    print("wrote river marker faces to assets/art/world_map/ui")


if __name__ == "__main__":
    main()
