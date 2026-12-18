"""
FIGULEXORA - main-menu fantasy-jungle background generator (v2).

A single layered 1920x1080 storybook scene, authored as original vector art:

  * warm sunset sky with soft clouds and birds
  * three ranges of misty mountains
  * ancient vine-covered ruins with a glowing rune portal
  * a tall two-tier waterfall feeding a winding river
  * dense jungle banks, palms, ferns and flowers
  * a broad rock stage on the left where the selected adventurer stands
  * a rope bridge, fireflies, sun rays and a soft vignette

The composition deliberately keeps the left third calm for the hero and the
right side quiet for the menu panel, with the ruins/waterfall framed in the
centre gap. No SVG filters are used, so Godot's ThorVG importer renders it.

Usage: python tools/menu_art_gen.py
"""
from __future__ import annotations

import math
import os
import random

W, H = 1920, 1080
rng = random.Random(20261121)
OUT = "assets/art/backgrounds/bg_fantasy_menu.svg"

# ------------------------------------------------------------------ palette
SKY_TOP = "#0B4E78"
SKY_MID = "#3E9BC4"
SKY_LOW = "#A9DFEF"
HORIZON = "#FFE6B8"

SUN = "#FFF6D2"
WARM = "#FFE2A0"
WARM_DEEP = "#FFC978"

FAR = "#A6CBD9"
FAR2 = "#86B4C7"
MID = "#5F97A8"
MID2 = "#427E8E"
RIDGE = "#2F6B5C"
RIDGE_D = "#1D4A42"

JUNGLE_FAR = "#3C7A62"
JUNGLE_MID = "#2A624E"
JUNGLE_DARK = "#194738"
JUNGLE_DEEP = "#0E3127"

STONE_L = "#C6C2A2"
STONE = "#9C9C80"
STONE_M = "#747A62"
STONE_D = "#4F5847"
STONE_SH = "#333B31"

MOSS_L = "#83B152"
MOSS = "#4E7F3B"
MOSS_D = "#2F5A2C"

WATER_L = "#E4FFFF"
WATER = "#8DEBF0"
WATER_M = "#3AC4D8"
WATER_D = "#1585A6"
WATER_DEEP = "#0B5A78"

PORTAL_CORE = "#E9FFFF"
PORTAL_L = "#8DF7FF"
PORTAL_M = "#31C8F0"
PORTAL_D = "#1476B8"

GOLD = "#FFD98A"
GOLD_D = "#D9A24A"
PINK = "#FF7FA6"
PINK_D = "#E8558A"
CREAM = "#FFF6E4"


# ------------------------------------------------------------------ primitives
def n(v: float) -> str:
    s = f"{v:.1f}"
    if s.endswith(".0"):
        s = s[:-2]
    return s


def path(d: str, fill: str, opacity: float = 1.0, stroke: str | None = None,
         sw: float = 0.0, extra: str = "") -> str:
    s = f'<path d="{d}" fill="{fill}"'
    if opacity < 1.0:
        s += f' opacity="{n(opacity)}"'
    if stroke:
        s += (f' stroke="{stroke}" stroke-width="{n(sw)}"'
              ' stroke-linejoin="round" stroke-linecap="round"')
    if extra:
        s += " " + extra
    return s + "/>"


def poly(points: list[tuple[float, float]], fill: str, opacity: float = 1.0,
         stroke: str | None = None, sw: float = 0.0, extra: str = "") -> str:
    p = " ".join(f"{n(x)},{n(y)}" for x, y in points)
    s = f'<polygon points="{p}" fill="{fill}"'
    if opacity < 1.0:
        s += f' opacity="{n(opacity)}"'
    if stroke:
        s += (f' stroke="{stroke}" stroke-width="{n(sw)}"'
              ' stroke-linejoin="round" stroke-linecap="round"')
    if extra:
        s += " " + extra
    return s + "/>"


def ellipse(cx: float, cy: float, rx: float, ry: float, fill: str,
            opacity: float = 1.0, stroke: str | None = None, sw: float = 0.0,
            extra: str = "") -> str:
    s = (f'<ellipse cx="{n(cx)}" cy="{n(cy)}" rx="{n(rx)}" ry="{n(ry)}"'
         f' fill="{fill}"')
    if opacity < 1.0:
        s += f' opacity="{n(opacity)}"'
    if stroke:
        s += f' stroke="{stroke}" stroke-width="{n(sw)}"'
    if extra:
        s += " " + extra
    return s + "/>"


def circle(cx: float, cy: float, r: float, fill: str, opacity: float = 1.0,
           stroke: str | None = None, sw: float = 0.0, extra: str = "") -> str:
    return ellipse(cx, cy, r, r, fill, opacity, stroke, sw, extra)


def rect(x: float, y: float, w: float, h: float, rx: float, fill: str,
         opacity: float = 1.0, stroke: str | None = None, sw: float = 0.0,
         extra: str = "") -> str:
    s = (f'<rect x="{n(x)}" y="{n(y)}" width="{n(w)}" height="{n(h)}"'
         f' rx="{n(rx)}" fill="{fill}"')
    if opacity < 1.0:
        s += f' opacity="{n(opacity)}"'
    if stroke:
        s += f' stroke="{stroke}" stroke-width="{n(sw)}"'
    if extra:
        s += " " + extra
    return s + "/>"


def lin_grad(gid: str, stops: list[tuple[float, str, float]],
             x1=0, y1=0, x2=0, y2=1) -> str:
    s = f'<linearGradient id="{gid}" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}">'
    for off, col, op in stops:
        s += f'<stop offset="{off}" stop-color="{col}" stop-opacity="{n(op)}"/>'
    return s + "</linearGradient>"


def rad_grad(gid: str, stops: list[tuple[float, str, float]],
             cx=0.5, cy=0.5, r=0.5) -> str:
    s = f'<radialGradient id="{gid}" cx="{cx}" cy="{cy}" r="{r}">'
    for off, col, op in stops:
        s += f'<stop offset="{off}" stop-color="{col}" stop-opacity="{n(op)}"/>'
    return s + "</radialGradient>"


def leaf(cx: float, cy: float, length: float, width: float, angle: float,
         fill: str, opacity: float = 1.0, vein: str | None = None,
         curl: float = 0.35) -> str:
    """Pointed tropical leaf pointing along `angle` (radians)."""
    dx, dy = math.cos(angle), math.sin(angle)
    px, py = -dy, dx
    tipx, tipy = cx + dx * length, cy + dy * length
    mx, my = cx + dx * length * 0.52, cy + dy * length * 0.52
    out = [path(
        f"M{n(cx)},{n(cy)} "
        f"Q{n(mx + px * width)},{n(my + py * width)} {n(tipx)},{n(tipy)} "
        f"Q{n(mx - px * width * curl)},{n(my - py * width * curl)} "
        f"{n(cx)},{n(cy)} Z", fill, opacity)]
    if vein:
        out.append(path(
            f"M{n(cx)},{n(cy)} Q{n(mx)},{n(my)} {n(tipx)},{n(tipy)}",
            "none", stroke=vein, sw=max(1.0, width * 0.10)))
    return "".join(out)


def fern(cx: float, cy: float, length: float, angle: float, fill: str,
         dark: str, leaflets: int = 7, opacity: float = 1.0) -> str:
    """Arching fern frond with paired leaflets."""
    out = []
    ex = cx + math.cos(angle) * length
    ey = cy + math.sin(angle) * length
    ctrlx = cx + math.cos(angle - 0.28) * length * 0.55
    ctrly = cy + math.sin(angle - 0.28) * length * 0.55
    out.append(path(f"M{n(cx)},{n(cy)} Q{n(ctrlx)},{n(ctrly)} {n(ex)},{n(ey)}",
                    "none", stroke=dark, sw=max(1.6, length * 0.03), opacity=opacity))
    for i in range(leaflets):
        t = (i + 0.8) / (leaflets + 0.6)
        # quadratic point along the spine
        qx = (1 - t) ** 2 * cx + 2 * (1 - t) * t * ctrlx + t * t * ex
        qy = (1 - t) ** 2 * cy + 2 * (1 - t) * t * ctrly + t * t * ey
        side = -1 if i % 2 == 0 else 1
        ll = length * (0.30 - 0.10 * t)
        a = angle + side * (1.12 - 0.30 * t)
        out.append(leaf(qx, qy, ll, ll * 0.22, a, fill, opacity, dark, 0.55))
    return "".join(out)


def palm_frond(cx: float, cy: float, length: float, angle: float, fill: str,
               dark: str, leaflets: int = 16, droop: float = 0.5) -> str:
    """Long palm frond with many thin leaflets and a drooping tip."""
    out = []
    ex = cx + math.cos(angle) * length
    ey = cy + math.sin(angle) * length + length * droop * 0.55
    ctrlx = cx + math.cos(angle) * length * 0.55
    ctrly = cy + math.sin(angle) * length * 0.55 - length * 0.10
    out.append(path(f"M{n(cx)},{n(cy)} Q{n(ctrlx)},{n(ctrly)} {n(ex)},{n(ey)}",
                    "none", stroke=dark, sw=max(2.0, length * 0.026)))
    for i in range(leaflets):
        t = (i + 1) / (leaflets + 1)
        qx = (1 - t) ** 2 * cx + 2 * (1 - t) * t * ctrlx + t * t * ex
        qy = (1 - t) ** 2 * cy + 2 * (1 - t) * t * ctrly + t * t * ey
        side = -1 if i % 2 == 0 else 1
        ll = length * (0.38 - 0.15 * t)
        a = angle + side * (1.28 - 0.34 * t) + droop * t * 0.55
        out.append(leaf(qx, qy, ll, ll * 0.17, a, fill, 0.98, dark, 0.5))
    return "".join(out)


def bush(cx: float, cy: float, w: float, h: float, tones: list[str],
         count: int = 16, opacity: float = 1.0, seed: int = 0) -> str:
    """Layered foliage mound with lit caps and dark undersides."""
    r = random.Random(seed or int(cx * 7 + cy * 13))
    out = []
    out.append(ellipse(cx, cy + h * 0.30, w * 0.52, h * 0.30, tones[0], opacity * 0.9))
    for i in range(count):
        a = r.uniform(0, math.tau)
        rr = math.sqrt(r.uniform(0, 1))
        x = cx + math.cos(a) * rr * w * 0.48
        y = cy + math.sin(a) * rr * h * 0.36
        rx = r.uniform(w * 0.10, w * 0.20)
        ry = r.uniform(h * 0.10, h * 0.22)
        col = r.choice(tones[1:])
        out.append(ellipse(x, y, rx, ry, col, opacity))
        if r.random() < 0.6:
            out.append(ellipse(x - rx * 0.16, y - ry * 0.38, rx * 0.52, ry * 0.34,
                               tones[-1], opacity * 0.40))
    # break the egg silhouette with a crown of broad leaves
    for i in range(max(5, count // 3)):
        a = r.uniform(-2.75, -0.35)
        rr = r.uniform(0.16, 0.40)
        x = cx + math.cos(a) * w * rr
        y = cy + math.sin(a) * h * rr * 0.52
        ll = r.uniform(w * 0.09, w * 0.17)
        out.append(leaf(x, y, ll, ll * 0.28, a + r.uniform(-0.22, 0.22),
                        r.choice(tones[1:]), opacity * 0.95, tones[0], 0.5))
    return "".join(out)


def flower(x: float, y: float, s: float, petal: str, center: str,
           petals: int = 5, angle0: float = 0.0) -> str:
    out = []
    for i in range(petals):
        a = angle0 + math.tau * i / petals
        px = x + math.cos(a) * 13 * s
        py = y + math.sin(a) * 10 * s
        out.append(ellipse(px, py, 14 * s, 10 * s, petal,
                           extra=f'transform="rotate({n(math.degrees(a))} {n(px)} {n(py)})"'))
        out.append(ellipse(px - 2 * s, py - 2 * s, 7 * s, 4 * s, "#FFFFFF", 0.18))
    out.append(circle(x, y, 6.5 * s, center))
    out.append(circle(x - 2 * s, y - 2 * s, 2.4 * s, "#FFF3B0", 0.85))
    return "".join(out)


def sparkle(x: float, y: float, s: float, col: str, opacity: float = 1.0) -> str:
    d = (f"M{n(x)},{n(y - s)} Q{n(x + s * 0.20)},{n(y - s * 0.20)} {n(x + s)},{n(y)} "
         f"Q{n(x + s * 0.20)},{n(y + s * 0.20)} {n(x)},{n(y + s)} "
         f"Q{n(x - s * 0.20)},{n(y + s * 0.20)} {n(x - s)},{n(y)} "
         f"Q{n(x - s * 0.20)},{n(y - s * 0.20)} {n(x)},{n(y - s)} Z")
    return path(d, col, opacity)


def stone_block(x: float, y: float, w: float, h: float, fill: str,
                light: str, dark: str, moss: str | None = None,
                cracks: bool = True, seed: int = 0) -> str:
    r = random.Random(seed or int(x * 3 + y * 5))
    out = [rect(x, y, w, h, 1.5, fill)]
    out.append(rect(x + 1, y + 1, w - 2, max(2.0, h * 0.15), 1, light, 0.55))
    out.append(rect(x + 1, y + h - max(2.0, h * 0.13), w - 2,
                    max(2.0, h * 0.13), 1, dark, 0.5))
    if cracks and r.random() < 0.6:
        cx = x + r.uniform(0.2, 0.8) * w
        out.append(path(
            f"M{n(cx)},{n(y + 3)} l{n(r.uniform(-7, 7))},{n(h * 0.30)} "
            f"l{n(r.uniform(-6, 6))},{n(h * 0.26)}",
            "none", stroke=dark, sw=1.5, opacity=0.55))
    if moss and r.random() < 0.55:
        out.append(ellipse(x + r.uniform(0.15, 0.85) * w, y + h * 0.90,
                           r.uniform(0.18, 0.36) * w, max(2.0, h * 0.12), moss, 0.85))
    return "".join(out)


def rock(cx: float, cy: float, w: float, h: float, fill: str, light: str,
         dark: str, seed: int = 0, opacity: float = 1.0) -> str:
    r = random.Random(seed or int(cx + cy))
    pts = []
    steps = 9
    for i in range(steps):
        a = math.pi + math.pi * i / (steps - 1)
        px = cx + math.cos(a) * w * r.uniform(0.72, 1.0)
        py = cy + math.sin(a) * h * r.uniform(0.80, 1.05)
        pts.append((px, py))
    pts.append((cx + w * 0.55, cy + h * 0.42))
    pts.append((cx - w * 0.52, cy + h * 0.40))
    out = [poly(pts, fill, opacity)]
    out.append(path(
        f"M{n(cx - w * 0.42)},{n(cy - h * 0.18)} "
        f"Q{n(cx - w * 0.10)},{n(cy - h * 0.62)} {n(cx + w * 0.34)},{n(cy - h * 0.34)}",
        "none", stroke=light, sw=max(2.0, w * 0.055), opacity=opacity * 0.55))
    out.append(path(
        f"M{n(cx - w * 0.30)},{n(cy + h * 0.05)} "
        f"Q{n(cx - w * 0.05)},{n(cy - h * 0.15)} {n(cx + w * 0.20)},{n(cy + h * 0.02)}",
        "none", stroke=dark, sw=max(1.6, w * 0.035), opacity=opacity * 0.45))
    return "".join(out)


# ------------------------------------------------------------------ defs
def defs() -> str:
    d = ["<defs>"]
    d.append(lin_grad("sky", [
        (0.00, SKY_TOP, 1), (0.24, SKY_MID, 1), (0.50, SKY_LOW, 1),
        (0.66, "#F6E7C6", 1), (0.74, HORIZON, 1), (1.00, "#F3D9A6", 1),
    ]))
    d.append(rad_grad("sunGlow", [
        (0.00, "#FFFBE0", 0.95), (0.16, "#FFF0B8", 0.72),
        (0.42, WARM, 0.30), (0.72, WARM_DEEP, 0.10), (1.00, WARM_DEEP, 0.0),
    ], 0.5, 0.5, 0.5))
    d.append(lin_grad("cloud", [
        (0.0, "#FFFFFF", 0.98), (0.55, "#F7FBFF", 0.94), (1.0, "#D5EAF7", 0.78),
    ], 0, 0, 0, 1))
    d.append(lin_grad("cloudShade", [
        (0.0, "#C9E2F2", 0.85), (1.0, "#EDF8FF", 0.0),
    ], 0, 0, 0, 1))
    d.append(lin_grad("mtnFar", [
        (0.0, FAR, 1), (0.55, FAR2, 1), (1.0, "#6C9DB2", 1),
    ]))
    d.append(lin_grad("mtnMid", [
        (0.0, MID, 1), (0.55, MID2, 1), (1.0, "#2F6577", 1),
    ]))
    d.append(lin_grad("ridge", [
        (0.0, RIDGE, 1), (0.55, RIDGE_D, 1), (1.0, "#143831", 1),
    ]))
    d.append(lin_grad("mist", [
        (0.0, "#F2FCFF", 0.0), (0.45, "#EAF9FF", 0.55), (1.0, "#EAF9FF", 0.0),
    ]))
    d.append(lin_grad("waterfall", [
        (0.0, WATER_L, 0.98), (0.24, WATER, 0.95),
        (0.62, WATER_M, 0.92), (1.0, WATER_D, 0.82),
    ], 0, 0, 0, 1))
    d.append(lin_grad("river", [
        (0.0, "#B8F7F7", 0.98), (0.18, WATER, 1), (0.48, WATER_M, 1),
        (0.78, WATER_D, 1), (1.0, WATER_DEEP, 1),
    ], 0, 0, 0, 1))
    d.append(lin_grad("riverDeep", [
        (0.0, "#1C8FB2", 0.0), (0.55, "#0F6C8E", 0.45), (1.0, "#06425E", 0.85),
    ], 0, 0, 0, 1))
    d.append(rad_grad("portalGlow", [
        (0.0, "#FFFFFF", 0.98), (0.18, PORTAL_L, 0.86),
        (0.44, PORTAL_M, 0.42), (0.72, PORTAL_D, 0.14), (1.0, PORTAL_D, 0.0),
    ], 0.5, 0.5, 0.5))
    d.append(lin_grad("portalCore", [
        (0.0, PORTAL_CORE, 1), (0.28, PORTAL_L, 1),
        (0.62, PORTAL_M, 1), (1.0, "#0E5E9C", 1),
    ], 0, 0, 0, 1))
    d.append(lin_grad("stone", [
        (0.0, STONE_L, 1), (0.38, STONE, 1), (1.0, STONE_M, 1),
    ], 0, 0, 0, 1))
    d.append(lin_grad("stoneDark", [
        (0.0, STONE_M, 1), (1.0, STONE_D, 1),
    ], 0, 0, 0, 1))
    d.append(lin_grad("stoneLight", [
        (0.0, "#E1D9B8", 1), (0.55, STONE_L, 1), (1.0, "#B3AC8D", 1),
    ], 0, 0, 0, 1))
    d.append(lin_grad("moss", [
        (0.0, MOSS_L, 1), (0.55, MOSS, 1), (1.0, MOSS_D, 1),
    ]))
    d.append(lin_grad("trunk", [
        (0.0, "#7A5334", 1), (0.45, "#533722", 1), (1.0, "#2B1B12", 1),
    ], 0, 0, 1, 0))
    d.append(lin_grad("cliff", [
        (0.0, "#6E7A60", 1), (0.40, "#4C5848", 1), (0.78, "#303C33", 1), (1.0, "#1B2620", 1),
    ], 0, 0, 0, 1))
    d.append(lin_grad("cliffLight", [
        (0.0, "#9AA482", 1), (0.55, "#6E7A60", 1), (1.0, "#414D3F", 1),
    ], 0, 0, 0, 1))
    d.append(lin_grad("dock", [
        (0.0, "#D3A868", 1), (0.45, "#A2763F", 1), (1.0, "#6B4526", 1),
    ]))
    d.append(rad_grad("vignette", [
        (0.0, "#02070D", 0.0), (0.55, "#02070D", 0.04),
        (0.80, "#02070D", 0.24), (1.0, "#02070D", 0.62),
    ], 0.5, 0.48, 0.72))
    d.append(rad_grad("goldenHaze", [
        (0.0, WARM, 0.30), (0.55, WARM, 0.10), (1.0, WARM, 0.0),
    ], 0.66, 0.40, 0.62))
    d.append("</defs>")
    return "".join(d)


# ------------------------------------------------------------------ sky
def sky() -> str:
    out = [rect(0, 0, W, H, 0, "url(#sky)")]
    # sunset bloom and sun
    out.append(ellipse(1230, 270, 700, 520, "url(#sunGlow)"))
    out.append(ellipse(1230, 270, 900, 620, "url(#goldenHaze)"))
    out.append(circle(1230, 270, 108, "#FFF7D6", 0.20))
    out.append(circle(1230, 270, 76, "#FFF9E0", 0.85))
    out.append(circle(1230, 270, 54, "#FFFFFF", 0.50))

    # clouds (warm-lit underside)
    clouds = [
        (300, 170, 1.20, 0.95), (760, 104, 0.85, 0.85), (1120, 196, 0.62, 0.7),
        (1690, 138, 1.05, 0.9), (1720, 320, 0.70, 0.65), (430, 330, 0.58, 0.6),
        (980, 292, 0.45, 0.5), (150, 430, 0.42, 0.45),
    ]
    for cx, cy, s, op in clouds:
        out.append(f'<g transform="translate({n(cx)} {n(cy)}) scale({n(s)})" opacity="{n(op)}">')
        out.append(ellipse(0, 20, 156, 30, "url(#cloudShade)", 0.85))
        for dx, dy, rx, ry in [(-94, 8, 78, 32), (-30, -18, 96, 50),
                               (46, -6, 84, 38), (112, 10, 58, 24),
                               (8, 20, 124, 26)]:
            out.append(ellipse(dx, dy, rx, ry, "url(#cloud)"))
        out.append(ellipse(-26, -34, 66, 26, "#FFFFFF", 0.72))
        out.append(ellipse(40, 26, 80, 12, WARM, 0.20))
        out.append("</g>")
    # wispy streaks
    for x, y, w, op in [(160, 92, 280, 0.28), (800, 62, 230, 0.22),
                        (1510, 92, 310, 0.26), (430, 236, 190, 0.18)]:
        out.append(path(f"M{n(x)},{n(y)} Q{n(x + w * 0.45)},{n(y - 20)} {n(x + w)},{n(y)}",
                        "none", stroke="#FFFFFF", sw=7, opacity=op))
    # birds
    for x, y, s in [(1080, 236, 1.0), (1132, 214, 0.78), (1540, 250, 0.9),
                    (1600, 274, 0.66), (690, 286, 0.55), (740, 270, 0.44)]:
        out.append(path(
            f"M{n(x - 21 * s)},{n(y)} Q{n(x - 10 * s)},{n(y - 13 * s)} {n(x)},{n(y)} "
            f"Q{n(x + 10 * s)},{n(y - 13 * s)} {n(x + 21 * s)},{n(y)}",
            "none", stroke="#21445A", sw=2.4 * s, opacity=0.5))
    return "".join(out)


# ------------------------------------------------------------------ mountains
def mountains() -> str:
    out = []
    far = [(-40, 660), (70, 606), (150, 638), (260, 552), (340, 602), (430, 566),
           (520, 636), (620, 584), (710, 640), (820, 566), (920, 626), (1030, 574),
           (1140, 640), (1240, 590), (1350, 650), (1470, 596), (1590, 656),
           (1710, 606), (1820, 660), (1970, 616), (1970, 780), (-40, 780)]
    out.append(poly(far, "url(#mtnFar)", 0.80))
    # snow-lit ridgelines
    for pts in [
        [(260, 552), (286, 584), (306, 572), (330, 600), (340, 602), (300, 602)],
        [(820, 566), (844, 596), (864, 584), (888, 612), (900, 614), (856, 614)],
        [(1470, 596), (1492, 624), (1512, 612), (1534, 640), (1546, 642), (1508, 642)],
    ]:
        out.append(poly(pts, "#EAF9FF", 0.28))

    mid = [(-40, 720), (90, 664), (210, 706), (330, 646), (450, 712), (580, 656),
           (700, 720), (820, 662), (950, 724), (1080, 668), (1210, 726),
           (1340, 672), (1470, 730), (1600, 678), (1730, 736), (1850, 690),
           (1970, 732), (1970, 840), (-40, 840)]
    out.append(poly(mid, "url(#mtnMid)", 0.94))
    for pts in [
        [(330, 646), (354, 678), (376, 666), (398, 696), (410, 698), (366, 698)],
        [(1080, 668), (1102, 696), (1122, 684), (1146, 714), (1158, 716), (1114, 716)],
    ]:
        out.append(poly(pts, "#F2FCFF", 0.20))

    near = [(-40, 780), (100, 730), (240, 774), (380, 724), (520, 782),
            (660, 736), (800, 792), (940, 744), (1080, 800), (1220, 752),
            (1360, 806), (1500, 760), (1640, 812), (1780, 766), (1970, 816),
            (1970, 900), (-40, 900)]
    out.append(poly(near, "url(#ridge)", 0.96))

    # jungle bumps along the near ridge
    for i in range(30):
        x = -20 + i * 68 + rng.uniform(-16, 16)
        y = 800 + math.sin(i * 0.7) * 24 + rng.uniform(-8, 12)
        r = rng.uniform(28, 56)
        out.append(ellipse(x, y, r, r * 0.55, rng.choice([RIDGE, RIDGE_D, "#24564A"]), 0.92))

    # mist bands
    out.append(rect(0, 660, W, 210, 0, "url(#mist)"))
    out.append(rect(0, 730, W, 150, 0, "url(#mist)", 0.55))
    return "".join(out)


# ------------------------------------------------------------------ cliff + falls
def cliff_and_falls() -> str:
    out = []
    # --- cliff mass behind the falls
    out.append(path(
        "M1058 848 L1066 720 L1078 600 L1088 500 L1104 448 L1132 420 "
        "L1160 428 L1186 408 L1214 420 L1240 404 L1272 416 L1300 400 "
        "L1332 412 L1360 402 L1392 416 L1420 408 L1444 440 L1456 500 "
        "L1464 600 L1472 720 L1480 848 Z", "url(#cliff)"))
    # sunlit right face and dark recesses
    out.append(path("M1420 408 L1444 440 L1456 500 L1464 600 L1472 720 L1480 848 "
                    "L1432 848 L1428 700 L1424 560 L1420 470 Z", "#6C7860", 0.38))
    out.append(path("M1088 520 L1150 500 L1130 640 L1074 680 Z", "#3A463B", 0.45))
    out.append(path("M1370 470 L1424 490 L1430 650 L1382 690 Z", "#55614E", 0.30))
    out.append(path("M1110 700 L1190 670 L1170 830 L1090 848 Z", "#232F27", 0.50))
    out.append(path("M1330 690 L1410 720 L1430 848 L1340 848 Z", "#2C382F", 0.45))
    # mossy ledges
    for x, y, w, h in [(1092, 548, 52, 12), (1110, 668, 46, 11),
                       (1398, 520, 48, 12), (1408, 700, 52, 12)]:
        out.append(ellipse(x, y, w, h, "url(#moss)", 0.9))

    # --- stream on the cliff top feeding the lip
    out.append(path("M1190 426 Q1300 412 1420 428 L1420 442 Q1300 428 1190 442 Z",
                    WATER_L, 0.62))
    out.append(path("M1206 432 Q1300 420 1404 434", "none",
                    stroke="#FFFFFF", sw=2.6, opacity=0.5))
    out.append(bush(1120, 420, 190, 84, [JUNGLE_DARK, JUNGLE_MID, JUNGLE_FAR, "#4E9169"], 14, 1.0, 11))
    out.append(bush(1400, 424, 210, 90, [JUNGLE_DARK, JUNGLE_MID, JUNGLE_FAR, "#4E9169"], 16, 1.0, 12))
    for x in (1118, 1160, 1360, 1410):
        out.append(leaf(x, 430, rng.uniform(34, 60), rng.uniform(10, 17),
                        rng.uniform(1.9, 2.8), rng.choice([JUNGLE_MID, JUNGLE_FAR, "#3E7C5C"]),
                        0.95, JUNGLE_DEEP))

    # --- upper fall (wavy, widening)
    out.append(path("M1168 442 C1162 492 1158 544 1146 606 Q1250 630 1352 606 "
                    "C1340 544 1332 492 1322 442 Z", "url(#waterfall)", 0.96))
    out.append(path("M1194 446 C1190 500 1184 552 1178 600 Q1250 616 1322 600 "
                    "C1316 552 1310 500 1304 446 Z", "#FFFFFF", 0.16))
    for i in range(18):
        x = 1172 + i * 10
        out.append(path(
            f"M{n(x)},448 C{n(x + rng.uniform(-10, 10))},496 "
            f"{n(x + rng.uniform(-14, 14))},552 {n(x + rng.uniform(-18, 18))},604",
            "none", stroke=rng.choice(["#FFFFFF", "#D8FFFF", "#B6F6FF"]),
            sw=rng.uniform(1.4, 3.8), opacity=rng.uniform(0.20, 0.60)))
    # dark water edges
    out.append(path("M1168 442 C1162 492 1158 544 1146 606", "none",
                    stroke="#1C86A4", sw=5, opacity=0.30))
    out.append(path("M1322 442 C1332 492 1340 544 1352 606", "none",
                    stroke="#1C86A4", sw=5, opacity=0.30))
    # lip foam
    out.append(ellipse(1246, 444, 82, 12, "#DFFFFF", 0.75))
    out.append(ellipse(1246, 444, 58, 7, "#FFFFFF", 0.65))

    # --- mid ledge and pool
    out.append(path("M1116 604 Q1250 632 1384 604 L1394 648 Q1250 682 1106 648 Z",
                    "url(#cliffLight)", 0.98))
    out.append(path("M1130 612 Q1250 638 1370 612", "none", stroke=MOSS, sw=6, opacity=0.5))
    out.append(path("M1140 606 Q1250 634 1360 606 L1364 642 Q1250 672 1136 642 Z",
                    "url(#waterfall)", 0.95))
    out.append(ellipse(1250, 618, 92, 16, "#C8FBFF", 0.50))
    out.append(ellipse(1250, 616, 58, 9, "#FFFFFF", 0.55))
    for i in range(10):
        x = 1160 + i * 19
        out.append(ellipse(x, 628 + (i % 3) * 4, rng.uniform(9, 20), rng.uniform(4, 8),
                           "#FFFFFF", rng.uniform(0.18, 0.44)))

    # --- lower fall (wider, with foam edges)
    out.append(path("M1136 642 C1128 700 1114 760 1102 814 Q1250 856 1398 814 "
                    "C1386 760 1372 700 1364 642 Z", "url(#waterfall)", 0.96))
    out.append(path("M1176 648 C1168 706 1158 762 1148 808 Q1250 838 1352 808 "
                    "C1342 762 1332 706 1324 648 Z", "#FFFFFF", 0.13))
    for i in range(24):
        x = 1132 + i * 11
        out.append(path(
            f"M{n(x)},650 C{n(x + rng.uniform(-14, 14))},704 "
            f"{n(x + rng.uniform(-18, 18))},764 {n(x + rng.uniform(-24, 24))},814",
            "none", stroke=rng.choice(["#FFFFFF", "#D8FFFF", "#B6F6FF"]),
            sw=rng.uniform(1.4, 4.2), opacity=rng.uniform(0.18, 0.58)))
    out.append(path("M1136 642 C1128 700 1114 760 1102 814", "none",
                    stroke="#1C86A4", sw=6, opacity=0.30))
    out.append(path("M1364 642 C1372 700 1386 760 1398 814", "none",
                    stroke="#1C86A4", sw=6, opacity=0.30))

    # --- splash pool
    out.append(ellipse(1250, 824, 190, 56, "#4FCBDD", 0.85))
    out.append(ellipse(1250, 818, 150, 36, "#B9FBFF", 0.45))
    out.append(ellipse(1250, 812, 104, 18, "#FFFFFF", 0.28))
    for i in range(18):
        x = 1078 + rng.uniform(0, 344)
        y = 806 + rng.uniform(-10, 38)
        out.append(ellipse(x, y, rng.uniform(14, 42), rng.uniform(4, 12),
                           "#FFFFFF", rng.uniform(0.12, 0.38)))
    # side boulders
    out.append(rock(1080, 816, 62, 42, "url(#cliffLight)", "#B9C4A4", "#334037", 21, 0.98))
    out.append(rock(1428, 820, 72, 48, "url(#cliffLight)", "#C4CFAC", "#334037", 22, 0.98))
    # mist puffs
    for cx, cy, rx, ry, op in [(1130, 806, 104, 40, 0.22), (1260, 790, 140, 48, 0.20),
                               (1380, 812, 96, 36, 0.16), (1210, 768, 78, 28, 0.18)]:
        out.append(ellipse(cx, cy, rx, ry, "#F2FFFF", op))
    return "".join(out)


# ------------------------------------------------------------------ ruins
def ruins() -> str:
    out = []
    # plateau the ruins stand on
    out.append(poly([(540, 830), (600, 784), (1140, 784), (1210, 838),
                     (1200, 900), (548, 900)], "url(#stoneDark)"))
    out.append(poly([(570, 812), (620, 776), (1120, 776), (1178, 816),
                     (1168, 842), (578, 842)], "url(#stone)"))
    for i in range(10):
        out.append(stone_block(600 + i * 54, 786, 46, 30, STONE_M, STONE_L, STONE_D,
                               "url(#moss)", True, seed=30 + i))

    # --- left wing wall
    out.append(rect(588, 642, 202, 150, 2, "url(#stoneDark)"))
    out.append(rect(598, 652, 182, 132, 2, "url(#stone)"))
    for row in range(3):
        for col in range(3):
            out.append(stone_block(606 + col * 58, 660 + row * 40, 52, 34,
                                   STONE, STONE_L, STONE_D, "url(#moss)",
                                   row != 1, seed=40 + row * 3 + col))
    # arched niches in the left wing
    for i in range(2):
        x = 620 + i * 76
        out.append(path(f"M{x} 782 L{x} 716 Q{x + 20} 686 {x + 40} 716 L{x + 40} 782 Z",
                        "#173A38"))
        out.append(path(f"M{x + 6} 780 L{x + 6} 720 Q{x + 20} 698 {x + 34} 720 L{x + 34} 780 Z",
                        "#3E8C86", 0.30))
    # broken top edge
    out.append(poly([(588, 642), (620, 620), (648, 642), (690, 614), (720, 646),
                     (760, 622), (790, 642), (790, 660), (588, 660)], "url(#stoneLight)", 0.95))

    # --- right wing wall
    out.append(rect(1016, 620, 196, 172, 2, "url(#stoneDark)"))
    out.append(rect(1026, 630, 176, 154, 2, "url(#stone)"))
    for row in range(4):
        for col in range(3):
            out.append(stone_block(1034 + col * 56, 638 + row * 38, 50, 32,
                                   STONE, STONE_L, STONE_D, "url(#moss)",
                                   row % 2 == 0, seed=60 + row * 3 + col))
    out.append(poly([(1016, 620), (1048, 598), (1080, 622), (1118, 596),
                     (1152, 626), (1188, 604), (1212, 626), (1212, 646),
                     (1016, 646)], "url(#stoneLight)", 0.92))

    # --- central gatehouse
    out.append(rect(778, 506, 306, 292, 4, "url(#stoneDark)"))
    out.append(rect(790, 518, 282, 272, 3, "url(#stone)"))
    for row in range(7):
        for col in range(5):
            out.append(stone_block(798 + col * 54, 526 + row * 38, 48, 32,
                                   STONE, STONE_L, STONE_D, "url(#moss)",
                                   row % 2 == 0, seed=80 + row * 5 + col))
    # stepped crown
    out.append(rect(800, 474, 262, 38, 2, "url(#stoneLight)"))
    out.append(rect(836, 446, 190, 32, 2, "url(#stone)"))
    out.append(rect(874, 420, 114, 30, 2, "url(#stoneLight)"))
    for i in range(5):
        out.append(rect(806 + i * 52, 462, 34, 22, 1, "url(#stoneLight)"))
        out.append(rect(811 + i * 52, 466, 24, 8, 1, "#E9E0BE", 0.45))

    # carved sun crest above the portal
    out.append(circle(932, 476, 26, "url(#stoneLight)"))
    out.append(circle(932, 476, 19, GOLD_D, 0.9))
    out.append(circle(932, 476, 13, GOLD, 0.95))
    out.append(circle(932, 476, 6, "#FFF6C8", 0.95))
    for i in range(8):
        a = math.tau * i / 8
        out.append(path(
            f"M{n(932 + math.cos(a) * 23)},{n(476 + math.sin(a) * 23)} "
            f"L{n(932 + math.cos(a) * 32)},{n(476 + math.sin(a) * 32)}",
            "none", stroke=GOLD, sw=2.5, opacity=0.8))

    # --- portal arch (narrow doorway, deep carved frame)
    out.append(path("M816 810 L816 616 Q816 500 932 500 Q1048 500 1048 616 L1048 810 Z",
                    "url(#stoneLight)"))
    out.append(path("M838 810 L838 624 Q838 522 932 522 Q1026 522 1026 624 L1026 810 Z",
                    "url(#stoneDark)"))
    out.append(path("M854 810 L854 632 Q854 542 932 542 Q1010 542 1010 632 L1010 810 Z",
                    "#0B2429"))
    # carved archivolts
    for r in (108, 100, 92):
        out.append(path(
            f"M{n(932 - r)} 810 L{n(932 - r)} 618 "
            f"Q{n(932 - r)} {n(618 - r)} 932 {n(618 - r)} "
            f"Q{n(932 + r)} {n(618 - r)} {n(932 + r)} 618 L{n(932 + r)} 810",
            "none", stroke=STONE_D, sw=2.2, opacity=0.55))
    # gold rune studs along the outer arch
    for i in range(9):
        a = math.pi + math.pi * i / 8
        x = 932 + math.cos(a) * 116
        y = 616 + math.sin(a) * 116
        out.append(circle(x, y, 3.6, GOLD, 0.65))
    # glow + membrane
    out.append(ellipse(932, 700, 190, 220, "url(#portalGlow)", 0.78))
    out.append(path("M866 810 L866 640 Q866 562 932 562 Q998 562 998 640 L998 810 Z",
                    "url(#portalCore)"))
    out.append(path("M884 810 L884 646 Q884 582 932 582 Q980 582 980 646 L980 810 Z",
                    "#E9FFFF", 0.22))
    # swirl ribbons
    for i in range(5):
        x = 878 + i * 22
        out.append(path(
            f"M{n(x)},800 C{n(x + 18)},730 {n(932 + (i - 2) * 14)},690 "
            f"{n(x + 6)},612",
            "none", stroke="#FFFFFF", sw=2.0, opacity=0.22))
    # rune rings
    out.append(circle(932, 690, 78, "none", 0.60, PORTAL_L, 2.4))
    out.append(circle(932, 690, 62, "none", 0.30, "#FFFFFF", 1.4))
    for i in range(12):
        a = math.tau * i / 12
        x = 932 + math.cos(a) * 78
        y = 690 + math.sin(a) * 78
        out.append(sparkle(x, y, 6 if i % 2 else 9, "#D6FFFF", 0.85))
    # keystone
    out.append(poly([(908, 496), (956, 496), (964, 530), (900, 530)], "url(#stoneLight)"))
    out.append(circle(932, 512, 6, PORTAL_L, 0.95))

    # --- flanking columns
    for cx, top in [(768, 600), (1096, 570)]:
        out.append(rect(cx - 24, top, 48, 240, 3, "url(#stoneLight)"))
        out.append(rect(cx - 32, top - 16, 64, 22, 2, "url(#stoneLight)"))
        out.append(rect(cx - 30, 812, 60, 26, 2, "url(#stoneDark)"))
        for i in range(5):
            out.append(path(f"M{n(cx - 14 + (i % 2) * 14)},{n(top + 34 + i * 42)} l0 18",
                            "none", stroke=STONE_D, sw=2, opacity=0.55))
        # broken capital
        out.append(poly([(cx - 30, top - 16), (cx - 10, top - 34), (cx + 12, top - 22),
                         (cx + 30, top - 16), (cx + 30, top - 8), (cx - 30, top - 8)],
                        "url(#stoneLight)", 0.95))
    # fallen drum
    out.append(ellipse(1130, 824, 44, 20, STONE_M, 0.95))
    out.append(ellipse(1130, 818, 44, 16, STONE_L, 0.8))
    out.append(ellipse(1130, 818, 30, 9, STONE, 0.8))

    # --- guardian braziers flanking the stair
    for cx in (792, 1072):
        out.append(rect(cx - 26, 792, 52, 32, 3, "url(#stoneDark)"))
        out.append(rect(cx - 20, 778, 40, 18, 3, "url(#stoneLight)"))
        out.append(path(f"M{cx - 30} 778 Q{cx} 798 {cx + 30} 778 L{cx + 22} 762 "
                        f"Q{cx} 772 {cx - 22} 762 Z", "url(#stoneLight)"))
        out.append(circle(cx, 748, 38, GOLD, 0.10))
        out.append(path(f"M{cx} 726 Q{cx + 14} 748 {cx + 7} 764 Q{cx} 772 {cx - 8} 762 "
                        f"Q{cx - 13} 746 {cx} 726 Z", "#FFC15E", 0.95))
        out.append(path(f"M{cx} 738 Q{cx + 7} 750 {cx + 3} 760 Q{cx} 765 {cx - 4} 758 "
                        f"Q{cx - 6} 748 {cx} 738 Z", "#FFF2B8", 0.95))
        out.append(sparkle(cx, 732, 8, "#FFE9A0", 0.75))

    # --- stairs down toward the river
    for i in range(7):
        y = 812 + i * 11
        w = 300 + i * 22
        out.append(poly([(932 - w / 2, y), (932 + w / 2, y),
                         (932 + w / 2 + 10, y + 11), (932 - w / 2 - 10, y + 11)],
                        "url(#stoneLight)" if i % 2 == 0 else "url(#stone)", 0.96))
        out.append(path(f"M{n(932 - w / 2)},{n(y + 11)} L{n(932 + w / 2)},{n(y + 11)}",
                        "none", stroke=STONE_D, sw=1.2, opacity=0.5))

    # --- vines, moss and weathering
    for x in (806, 880, 990, 1044):
        out.append(path(f"M{n(x)},470 C{n(x - 16)},560 {n(x + 14)},640 {n(x - 4)},760",
                        "none", stroke="#2E6A35", sw=4.2, opacity=0.85))
        for i in range(7):
            y = 500 + i * 38
            out.append(leaf(x - 4 + (i % 2) * 7, y, 18, 6.5,
                            0.6 if i % 2 else 2.5, "#4D8B39", 0.9, "#24512A"))
    # thick vines spilling over the portal arch
    for x in (824, 846, 1010, 1036):
        out.append(path(f"M{n(x)},520 C{n(x - 10)},570 {n(x + 12)},600 {n(x + 2)},660",
                        "none", stroke="#2E6A35", sw=3.4, opacity=0.8))
        for i in range(4):
            out.append(leaf(x, 536 + i * 30, 15, 5.5, 0.8 if i % 2 else 2.6,
                            "#4D8B39", 0.85, "#24512A"))
    for x, y, w, h in [(610, 770, 90, 16), (730, 790, 70, 14), (1030, 790, 86, 15),
                       (1110, 780, 60, 14), (860, 452, 64, 13), (1000, 456, 54, 12),
                       (780, 590, 42, 12), (1084, 610, 40, 11)]:
        out.append(ellipse(x, y, w, h, "url(#moss)", 0.85))
    # warm rim light on the right edges (sun is upper-right)
    out.append(path("M1084 520 L1084 800", "none", stroke=WARM, sw=4, opacity=0.24))
    out.append(path("M1204 628 L1204 792", "none", stroke=WARM, sw=4, opacity=0.18))
    out.append(path("M1048 616 L1048 800", "none", stroke=WARM, sw=3, opacity=0.20))
    return "".join(out)


# ------------------------------------------------------------------ river
def river() -> str:
    out = []
    # main flow: pool -> bottom-left bend
    out.append(path("M1100 818 C1040 856 1010 894 968 936 C912 990 858 1032 806 1080 "
                    "L1320 1080 C1262 1010 1210 960 1180 906 C1150 852 1188 828 1220 812 Z",
                    "url(#river)"))
    out.append(path("M1120 840 C1074 874 1046 908 1006 950 C958 1000 916 1040 880 1080 "
                    "L1210 1080 C1174 1020 1144 972 1122 926 C1102 884 1122 858 1140 842 Z",
                    "url(#riverDeep)", 0.55))
    # shoreline foam
    out.append(path("M1100 818 C1040 856 1010 894 968 936 C912 990 858 1032 806 1080",
                    "none", stroke="#E8FFFF", sw=9, opacity=0.30))
    out.append(path("M1220 812 C1188 828 1150 852 1180 906 C1210 960 1262 1010 1320 1080",
                    "none", stroke="#E8FFFF", sw=8, opacity=0.26))
    # ripples
    for i in range(30):
        x = rng.uniform(830, 1300)
        y = rng.uniform(840, 1068)
        w = rng.uniform(26, 110)
        out.append(path(
            f"M{n(x)},{n(y)} q{n(w * 0.5)},{-rng.uniform(3, 9)} {n(w)},0",
            "none", stroke=rng.choice(["#C8FBFF", "#9BEEF5", "#FFFFFF"]),
            sw=rng.uniform(1.4, 3.6), opacity=rng.uniform(0.14, 0.48)))
    # sun reflection
    for i in range(7):
        y = 856 + i * 30
        out.append(ellipse(1210, y, 88 - i * 8, 6, WARM, 0.15 - i * 0.014))

    # boulders in the flow
    for x, y, w, h, s in [(1040, 884, 58, 26, 1.0), (1150, 958, 66, 30, 1.1),
                          (930, 1000, 54, 24, 0.9), (1260, 1010, 72, 30, 1.2),
                          (860, 1050, 50, 22, 0.8)]:
        out.append(ellipse(x, y + h * 0.7, w * 1.15, h * 0.6, "#0A3B4A", 0.30))
        out.append(rock(x, y, w, h, "url(#cliffLight)", "#B9C4A4", "#3A463C", int(x), 0.95))
        out.append(ellipse(x, y + h * 0.72, w * 1.05, h * 0.28, "#FFFFFF", 0.22))
    # lily pads
    for x, y, s in [(1090, 880, 0.9), (980, 1020, 1.0), (1240, 900, 0.75)]:
        out.append(ellipse(x, y, 24 * s, 11 * s, "#2F7D4B", 0.95))
        out.append(path(f"M{n(x)},{n(y)} L{n(x + 22 * s)},{n(y - 3 * s)}", "none",
                        stroke="#1E5A36", sw=2))
        out.append(flower(x + 4, y - 5, 0.42 * s, PINK, "#FFD45E", 5, 0.3))

    # stepping stones / small ford
    for i, (x, y) in enumerate([(910, 926), (972, 944), (1038, 958)]):
        out.append(ellipse(x, y, 34, 15, STONE_M, 0.95))
        out.append(ellipse(x, y - 4, 32, 12, STONE_L, 0.85))
        out.append(ellipse(x, y + 9, 34, 6, "#FFFFFF", 0.18))
    return "".join(out)


# ------------------------------------------------------------------ mid jungle
def jungle_mid() -> str:
    out = []
    # left bank behind the hero stage
    out.append(bush(260, 846, 620, 240, [JUNGLE_DEEP, JUNGLE_DARK, JUNGLE_MID, JUNGLE_FAR], 24, 1.0, 101))
    out.append(bush(620, 848, 360, 190, [JUNGLE_DARK, JUNGLE_MID, JUNGLE_FAR], 16, 0.95, 102))
    # around ruins base
    out.append(bush(560, 800, 300, 150, [JUNGLE_DARK, JUNGLE_MID, "#3E7C5C"], 14, 0.9, 103))
    out.append(bush(1160, 806, 300, 160, [JUNGLE_DARK, JUNGLE_MID, "#3E7C5C"], 14, 0.9, 104))
    # right bank
    out.append(bush(1390, 876, 520, 260, [JUNGLE_DEEP, JUNGLE_DARK, JUNGLE_MID, JUNGLE_FAR], 22, 1.0, 105))
    out.append(bush(1580, 930, 620, 280, [JUNGLE_DEEP, JUNGLE_DARK, JUNGLE_MID], 24, 1.0, 106))

    # palm cluster on the right (mostly behind the menu panel)
    for x, y, s, lean in [(1620, 1030, 0.95, 0.25), (1730, 1050, 1.10, 0.15),
                          (1830, 1020, 0.85, 0.30)]:
        topx = x + 70 * s * lean
        topy = y - 330 * s
        out.append(path(
            f"M{n(x - 22 * s)},{n(y)} C{n(x - 8 * s)},{n(y - 140 * s)} "
            f"{n(topx - 22 * s)},{n(y - 250 * s)} {n(topx - 10 * s)},{n(topy)} "
            f"L{n(topx + 12 * s)},{n(topy)} "
            f"C{n(topx + 18 * s)},{n(y - 240 * s)} {n(x + 26 * s)},{n(y - 130 * s)} "
            f"{n(x + 24 * s)},{n(y)} Z", "url(#trunk)"))
        for k in range(6):
            yy = y - 38 * s - k * 52 * s
            out.append(path(f"M{n(x - 18 * s)},{n(yy)} Q{n(x + 2 * s)},{n(yy - 7 * s)} "
                            f"{n(x + 20 * s)},{n(yy - 2 * s)}",
                            "none", stroke="#2B1B12", sw=2.4 * s, opacity=0.45))
        # outer crown
        for k in range(11):
            a = -2.95 + k * 0.32
            out.append(palm_frond(topx, topy, 190 * s, a,
                                  "#2E7D4B" if k % 2 else "#3C9255", "#17452C", 16, 0.55))
        # inner shorter crown
        for k in range(6):
            a = -2.55 + k * 0.48
            out.append(palm_frond(topx, topy, 122 * s, a,
                                  "#3C9255" if k % 2 else "#4C9E60", "#17452C", 12, 0.35))
        out.append(circle(topx, topy, 12 * s, "#4C8C54", 0.95))
        out.append(circle(topx - 4 * s, topy - 4 * s, 7 * s, "#6AAE6C", 0.55))

    # fern fans along the river bank
    for x, y, s in [(720, 860, 1.0), (760, 890, 0.8), (1320, 860, 0.9),
                    (1360, 900, 1.0), (1230, 900, 0.7)]:
        for k in range(5):
            out.append(fern(x, y, 74 * s, -2.5 + k * 0.30,
                            "#2E7D4B" if k % 2 else "#3C9255", "#17452C", 6, 0.92))
    return "".join(out)


# ------------------------------------------------------------------ hero stage
def hero_stage() -> str:
    out = []
    # --- front face of the rock shelf
    out.append(path("M-40 918 Q120 898 300 906 Q470 914 620 898 Q690 908 722 956 "
                    "L744 1080 L-40 1080 Z", "url(#cliff)"))
    # --- lit top surface (the hero's stage)
    out.append(path("M-40 894 Q80 870 200 878 Q330 886 448 872 Q540 862 620 884 "
                    "Q678 898 700 928 Q620 932 540 918 Q420 902 300 912 "
                    "Q160 922 20 914 Q-20 910 -40 904 Z", "url(#cliffLight)"))
    # lip shadow + warm rim
    out.append(path("M-40 918 Q120 898 300 906 Q470 914 620 898 Q690 908 722 956",
                    "none", stroke="#26332B", sw=10, opacity=0.50))
    out.append(path("M620 884 Q678 898 700 928", "none", stroke=WARM, sw=6, opacity=0.38))
    out.append(path("M-30 896 Q90 872 210 880", "none", stroke="#CBD6B0", sw=4, opacity=0.28))

    # --- front-face facets and cracks
    out.append(path("M40 940 L180 928 L230 1020 L90 1048 Z", "#3B473C", 0.45))
    out.append(path("M250 930 L390 928 L430 1020 L280 1036 Z", "#59654F", 0.30))
    out.append(path("M470 920 L600 930 L630 1010 L500 1024 Z", "#2A362D", 0.45))
    for x, y, ln in [(120, 950, 44), (330, 946, 56), (520, 936, 38), (660, 960, 30)]:
        out.append(path(f"M{n(x)},{n(y)} l{n(rng.uniform(-10, 10))},{n(ln)} "
                        f"l{n(rng.uniform(-8, 8))},{n(ln * 0.6)}",
                        "none", stroke="#1E2A23", sw=2.2, opacity=0.5))

    # --- mossy top
    out.append(path("M-20 898 Q100 874 220 882 Q340 890 460 876 Q540 866 610 886 "
                    "Q560 898 470 892 Q350 884 230 896 Q110 908 0 902 Z",
                    "url(#moss)", 0.88))
    for i in range(12):
        x = rng.uniform(0, 690)
        y = 904 + rng.uniform(0, 10)
        out.append(path(f"M{n(x)},{n(y)} q{n(rng.uniform(-6, 6))},{n(rng.uniform(12, 28))} "
                        f"{n(rng.uniform(-8, 8))},{n(rng.uniform(18, 38))}",
                        "none", stroke=rng.choice([MOSS_D, "#3F7034"]),
                        sw=rng.uniform(2.0, 4.0), opacity=0.55))

    # --- grass tufts on the stage
    for i in range(30):
        x = rng.uniform(10, 690)
        y = rng.uniform(884, 916)
        for k in range(3):
            out.append(leaf(x, y, rng.uniform(12, 26), 4.5,
                            -1.9 + k * 0.35 + rng.uniform(-0.15, 0.15),
                            rng.choice(["#4C8B3B", "#5FA346", "#77B84F"]), 0.92))

    # --- flowers on the stage edges (not centre)
    for x, y, s in [(70, 918, 0.85), (130, 930, 0.65), (590, 910, 0.9),
                    (650, 936, 0.75), (20, 950, 0.7)]:
        out.append(leaf(x - 18, y + 14, 34, 10, -2.4, "#2F6B35", 0.9))
        out.append(leaf(x + 18, y + 14, 34, 10, -0.7, "#3C7D45", 0.9))
        out.append(flower(x, y, s, PINK, "#FFD45E", 5, 0.3))
        out.append(flower(x + 22, y + 12, s * 0.6, "#FF9EC0", "#FFE08A", 5, 0.8))

    # --- boulder cluster at the right end of the stage
    out.append(rock(676, 918, 62, 40, "url(#cliffLight)", "#C4CFAC", "#3A463C", 7, 1.0))
    out.append(rock(716, 956, 48, 30, "url(#cliff)", "#9AA482", "#26332B", 8, 1.0))
    out.append(ellipse(696, 900, 40, 10, "url(#moss)", 0.8))

    # --- small fern bed front-left, kept below the hero's feet
    for x, y, s in [(30, 1010, 1.1), (110, 1040, 0.9), (210, 1050, 1.0)]:
        for k in range(5):
            out.append(fern(x, y, 84 * s, -2.6 + k * 0.28,
                            "#2E7D4B" if k % 2 else "#3C9255", "#123A25", 6, 0.95))

    # --- a weathered waystone at the edge of the stage
    out.append(poly([(612, 830), (640, 818), (668, 832), (664, 900), (616, 900)],
                    "url(#stoneLight)"))
    out.append(path("M626 842 L654 842 L652 860 L628 860 Z", "#3B5C50", 0.75))
    out.append(path("M630 868 L650 868", "none", stroke=PORTAL_L, sw=2.5, opacity=0.7))
    out.append(path("M632 878 L648 878", "none", stroke=PORTAL_L, sw=2.0, opacity=0.45))
    out.append(ellipse(640, 900, 34, 8, "url(#moss)", 0.85))
    return "".join(out)


# ------------------------------------------------------------------ foreground
def foreground() -> str:
    out = []
    # far-left framing trunk
    out.append(path("M-20 0 L86 0 Q74 200 82 420 Q90 650 60 900 L-20 900 Z",
                    "url(#trunk)"))
    for i in range(7):
        y = 60 + i * 120
        out.append(path(f"M{n(8 + (i % 2) * 6)},{n(y)} Q{n(38)},{n(y + 16)} {n(64)},{n(y + 4)}",
                        "none", stroke="#24170F", sw=4, opacity=0.45))
    # top-left canopy
    out.append(bush(120, 40, 560, 240, [JUNGLE_DEEP, JUNGLE_DARK, JUNGLE_MID, "#2A6339"], 22, 1.0, 201))
    for i in range(14):
        out.append(leaf(rng.uniform(-20, 500), rng.uniform(30, 250),
                        rng.uniform(56, 130), rng.uniform(16, 32),
                        rng.uniform(0.1, 2.8),
                        rng.choice([JUNGLE_DARK, JUNGLE_MID, "#357443"]), 0.92, JUNGLE_DEEP))
    # hanging vines
    for x, y, ln in [(150, 210, 250), (250, 240, 190), (350, 200, 310), (430, 240, 160)]:
        out.append(path(
            f"M{n(x)},{n(y)} C{n(x + 26)},{n(y + ln * 0.35)} "
            f"{n(x - 20)},{n(y + ln * 0.7)} {n(x + 6)},{n(y + ln)}",
            "none", stroke="#2E6A35", sw=4, opacity=0.82))
        for i in range(5):
            yy = y + 26 + i * ln / 6
            out.append(leaf(x + 4, yy, 18, 7, 0.7 if i % 2 else 2.4, "#4D8B39", 0.85))
    # a few top-right leaves to frame the profile chip
    out.append(bush(1840, 30, 260, 140, [JUNGLE_DEEP, JUNGLE_DARK, JUNGLE_MID], 12, 0.95, 202))
    for i in range(7):
        out.append(leaf(rng.uniform(1700, 1920), rng.uniform(10, 120),
                        rng.uniform(44, 88), rng.uniform(14, 24),
                        rng.uniform(1.6, 3.0),
                        rng.choice([JUNGLE_DARK, JUNGLE_MID]), 0.9, JUNGLE_DEEP))

    # bottom-left foliage, below the hero stage surface
    out.append(bush(80, 1060, 520, 180, [JUNGLE_DEEP, JUNGLE_DARK, JUNGLE_MID], 18, 1.0, 203))
    for i in range(14):
        out.append(leaf(rng.uniform(-20, 480), rng.uniform(980, 1080),
                        rng.uniform(60, 130), rng.uniform(18, 34),
                        rng.uniform(-2.9, -0.2),
                        rng.choice([JUNGLE_DARK, JUNGLE_MID, "#357443"]), 0.95, JUNGLE_DEEP))
    # bottom-right foliage
    out.append(bush(1700, 1060, 620, 200, [JUNGLE_DEEP, JUNGLE_DARK, JUNGLE_MID], 22, 1.0, 204))
    for i in range(14):
        out.append(leaf(rng.uniform(1400, 1920), rng.uniform(960, 1080),
                        rng.uniform(70, 140), rng.uniform(20, 36),
                        rng.uniform(-2.9, -0.4),
                        rng.choice([JUNGLE_DARK, JUNGLE_MID, "#357443"]), 0.95, JUNGLE_DEEP))
    for x, y, s in [(1450, 1010, 0.9), (1810, 1000, 1.1), (1880, 1050, 0.8)]:
        out.append(leaf(x - 20, y + 16, 42, 12, -2.4, "#2F6B35", 0.9))
        out.append(leaf(x + 20, y + 16, 42, 12, -0.7, "#3C7D45", 0.9))
        out.append(flower(x, y, s, PINK, "#FFD45E", 5, 0.4))

    # rope bridge across the river
    out.append(path("M840 934 Q980 902 1120 928 L1124 952 Q980 926 844 958 Z",
                    "url(#dock)"))
    for i in range(9):
        t = i / 8
        x = 844 + t * 278
        y = 934 - math.sin(t * math.pi) * 26 + 6
        out.append(rect(x - 4, y, 9, 30, 3, "#6B4526"))
    out.append(path("M840 906 Q980 872 1120 900", "none", stroke="#D8B77A", sw=3, opacity=0.85))
    out.append(path("M840 984 Q980 950 1120 976", "none", stroke="#D8B77A", sw=3, opacity=0.85))
    for x in (842, 1118):
        out.append(rect(x - 6, 900, 12, 86, 3, "#6B4526"))
        out.append(ellipse(x, 898, 9, 5, "#8A5E34"))

    # fireflies
    for x, y, s in [(470, 820, 1.0), (540, 900, 0.7), (620, 760, 0.6),
                    (700, 690, 0.5), (760, 640, 0.45), (1080, 720, 0.55),
                    (1180, 760, 0.5), (1260, 700, 0.6), (420, 700, 0.45),
                    (330, 760, 0.4), (1380, 820, 0.55), (960, 850, 0.45)]:
        out.append(circle(x, y, 9 * s, "#FFE9A0", 0.12))
        out.append(circle(x, y, 3.4 * s, "#FFF4C0", 0.95))
        out.append(sparkle(x, y, 9 * s, "#FFF4C0", 0.7))
    return "".join(out)


# ------------------------------------------------------------------ finish
def atmosphere() -> str:
    out = []
    # god rays from the sun
    for i in range(8):
        x = 880 + i * 92
        out.append(poly([(x, 270), (x + 44, 270), (x + 330, 1080), (x + 120, 1080)],
                        "#FFF3C4", 0.030))
    # low warm haze over the river
    out.append(ellipse(1120, 900, 520, 150, WARM, 0.06))
    # vignette
    out.append(rect(0, 0, W, H, 0, "url(#vignette)"))
    # gentle darkening at the very bottom for the dock
    out.append(rect(0, 940, W, 140, 0, "#061A18", 0.16))
    return "".join(out)


def build() -> str:
    body = [
        '<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" '
        'viewBox="0 0 1920 1080">',
        defs(),
        sky(),
        mountains(),
        cliff_and_falls(),
        ruins(),
        river(),
        jungle_mid(),
        hero_stage(),
        foreground(),
        atmosphere(),
        "</svg>",
    ]
    return "".join(body)


def main() -> None:
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    svg = build()
    with open(OUT, "w", encoding="utf-8") as f:
        f.write(svg)
    print(f"wrote {OUT} ({len(svg) / 1024:.1f} KB)")


if __name__ == "__main__":
    main()
