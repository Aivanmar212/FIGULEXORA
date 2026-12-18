"""
FIGULEXORA - original adventurer illustrations (8 survivors), v2.

Eight consistent full-body storybook adventurers drawn as SVG: natural
proportions, layered clothing, expressive faces, readable gear and a shared
warm flat-fill / dark-outline style. No external assets.

Canvas 560x1000, feet at y=940, head top near y=122 (about 7.5 heads tall).

Usage: python tools/adventurer_art_gen.py
"""
from __future__ import annotations

import math
import os

W, H = 560, 1000
OUTLINE = "#2B1B12"
SW = 7.0
SW_SOFT = 4.0


# ------------------------------------------------------------------ colour
def hex_rgb(h: str) -> tuple[int, int, int]:
    h = h.lstrip("#")
    return int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)


def rgb_hex(r: int, g: int, b: int) -> str:
    return f"#{max(0, min(255, r)):02X}{max(0, min(255, g)):02X}{max(0, min(255, b)):02X}"


def darken(h: str, f: float = 0.72) -> str:
    r, g, b = hex_rgb(h)
    return rgb_hex(int(r * f), int(g * f), int(b * f))


def lighten(h: str, f: float = 1.15) -> str:
    r, g, b = hex_rgb(h)
    return rgb_hex(int(r + (255 - r) * (f - 1.0)),
                   int(g + (255 - g) * (f - 1.0)),
                   int(b + (255 - b) * (f - 1.0)))


def mix(a: str, b: str, t: float = 0.5) -> str:
    ar, ag, ab = hex_rgb(a)
    br, bg, bb = hex_rgb(b)
    return rgb_hex(int(ar + (br - ar) * t), int(ag + (bg - ag) * t),
                   int(ab + (bb - ab) * t))


# ------------------------------------------------------------------ svg
def path(d: str, fill: str, stroke: str | None = OUTLINE,
         sw: float = SW, opacity: float = 1.0) -> str:
    s = f'<path d="{d}" fill="{fill}"'
    if stroke:
        s += (f' stroke="{stroke}" stroke-width="{sw:.1f}"'
              ' stroke-linejoin="round" stroke-linecap="round"')
    if opacity < 1.0:
        s += f' opacity="{opacity:.3f}"'
    return s + "/>"


def poly(points: list[tuple[float, float]], fill: str,
         stroke: str | None = OUTLINE, sw: float = SW,
         opacity: float = 1.0) -> str:
    p = " ".join(f"{x:.1f},{y:.1f}" for x, y in points)
    s = f'<polygon points="{p}" fill="{fill}"'
    if stroke:
        s += (f' stroke="{stroke}" stroke-width="{sw:.1f}"'
              ' stroke-linejoin="round" stroke-linecap="round"')
    if opacity < 1.0:
        s += f' opacity="{opacity:.3f}"'
    return s + "/>"


def ellipse(cx: float, cy: float, rx: float, ry: float, fill: str,
            stroke: str | None = OUTLINE, sw: float = SW,
            opacity: float = 1.0) -> str:
    s = (f'<ellipse cx="{cx:.1f}" cy="{cy:.1f}" rx="{rx:.1f}" ry="{ry:.1f}"'
         f' fill="{fill}"')
    if stroke:
        s += f' stroke="{stroke}" stroke-width="{sw:.1f}"'
    if opacity < 1.0:
        s += f' opacity="{opacity:.3f}"'
    return s + "/>"


def circle(cx: float, cy: float, r: float, fill: str,
           stroke: str | None = OUTLINE, sw: float = SW,
           opacity: float = 1.0) -> str:
    return ellipse(cx, cy, r, r, fill, stroke, sw, opacity)


def rect(x: float, y: float, w: float, h: float, rx: float, fill: str,
         stroke: str | None = OUTLINE, sw: float = SW,
         opacity: float = 1.0) -> str:
    s = (f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}"'
         f' rx="{rx:.1f}" fill="{fill}"')
    if stroke:
        s += f' stroke="{stroke}" stroke-width="{sw:.1f}"'
    if opacity < 1.0:
        s += f' opacity="{opacity:.3f}"'
    return s + "/>"


def line(x1: float, y1: float, x2: float, y2: float, color: str,
         w: float = SW_SOFT, opacity: float = 1.0) -> str:
    s = (f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}"'
         f' stroke="{color}" stroke-width="{w:.1f}" stroke-linecap="round"/>')
    if opacity < 1.0:
        s = s.replace("/>", f' opacity="{opacity:.3f}"/>')
    return s


def fold(points: list[tuple[float, float]], color: str, w: float = SW_SOFT,
         opacity: float = 0.65) -> str:
    p = " ".join(f"{x:.1f},{y:.1f}" for x, y in points)
    return (f'<polyline points="{p}" fill="none" stroke="{color}"'
            f' stroke-width="{w:.1f}" stroke-linecap="round"'
            f' stroke-linejoin="round" opacity="{opacity:.3f}"/>')


def svg_open() -> str:
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}"'
            f' width="{W}" height="{H}">'
            '<g stroke-linejoin="round" stroke-linecap="round">')


def svg_close() -> str:
    return "</g></svg>"


# ------------------------------------------------------------------ skeleton
def skeleton(c: dict) -> dict:
    h = c.get("height", 1.0)
    feet = 940.0

    def Y(y: float) -> float:
        return feet - (feet - y) * h

    hx = 280.0
    head_cy = Y(186.0)
    head_rx = c.get("head_rx", 44.0)
    head_ry = c.get("head_ry", 54.0)
    shoulder_y = Y(288.0)
    chest_y = Y(368.0)
    waist_y = Y(524.0)
    hip_y = Y(604.0)
    knee_y = Y(782.0)
    ankle_y = Y(912.0)

    female = c.get("gender", "m") == "f"
    build = c.get("build", "athletic")
    if build == "stocky":
        sh, ch, wa, hi = 124.0, 108.0, 100.0, 96.0
    elif build == "slim":
        sh, ch, wa, hi = 86.0, 76.0, 62.0, 80.0
    elif female:
        sh, ch, wa, hi = 92.0, 80.0, 64.0, 84.0
    else:
        sh, ch, wa, hi = 114.0, 98.0, 82.0, 86.0

    sh = c.get("shoulder_half", sh)
    ch = c.get("chest_half", ch)
    wa = c.get("waist_half", wa)
    hi = c.get("hip_half", hi)

    return dict(hx=hx, head_cy=head_cy, head_rx=head_rx, head_ry=head_ry,
                shoulder_y=shoulder_y, chest_y=chest_y, waist_y=waist_y,
                hip_y=hip_y, knee_y=knee_y, ankle_y=ankle_y, feet=feet,
                sh=sh, ch=ch, wa=wa, hi=hi, female=female, Y=Y)


# ------------------------------------------------------------------ body parts
def limb(pts: list[tuple[float, float]], widths: list[float], fill: str,
         stroke: str | None = OUTLINE, sw: float = SW,
         highlight: str | None = None, hl_side: int = 1) -> str:
    """Tapered, round-capped limb along a polyline (2-3 points)."""
    n = len(pts)
    subs = []
    for i in range(n - 1):
        x1, y1 = pts[i]
        x2, y2 = pts[i + 1]
        w1, w2 = widths[i], widths[i + 1]
        steps = 4
        for k in range(steps):
            t0 = k / steps
            t1 = (k + 1) / steps
            subs.append((x1 + (x2 - x1) * t0, y1 + (y2 - y1) * t0,
                         x1 + (x2 - x1) * t1, y1 + (y2 - y1) * t1,
                         w1 + (w2 - w1) * t0, w1 + (w2 - w1) * t1))
    out = []
    if stroke:
        for x1, y1, x2, y2, w1, w2 in subs:
            out.append(line(x1, y1, x2, y2, stroke, 2 * max(w1, w2) + sw))
        for i, (x, y) in enumerate(pts):
            out.append(circle(x, y, widths[i] + sw * 0.5, stroke, None))
    for x1, y1, x2, y2, w1, w2 in subs:
        out.append(line(x1, y1, x2, y2, fill, 2 * max(w1, w2)))
    for i, (x, y) in enumerate(pts):
        out.append(circle(x, y, widths[i], fill, None))
    if highlight:
        hp = [(x + widths[i] * 0.30 * hl_side, y) for i, (x, y) in enumerate(pts)]
        d = "M" + " L".join(f"{x:.1f} {y:.1f}" for x, y in hp)
        out.append(path(d, "none", highlight, 4.0, 0.35))
    return "".join(out)


def hand(x: float, y: float, angle: float, skin: str, size: float = 1.0,
         flip: float = 1.0) -> str:
    deg = math.degrees(angle)
    out = [f'<g transform="translate({x:.1f} {y:.1f}) rotate({deg:.1f}) '
           f'scale({size * flip:.2f} {size:.2f})">']
    out.append(path("M-14 -10 Q-18 6 -9 17 Q0 24 10 16 Q17 8 15 -8 "
                    "Q13 -20 0 -22 Q-12 -21 -14 -10 Z", skin))
    out.append(path("M-13 -4 Q-24 0 -23 11 Q-21 18 -14 14 Q-11 7 -9 3 Z", skin))
    out.append(path("M-7 -14 Q-2 -6 4 -13", "none", darken(skin), 2.2, 0.55))
    out.append(path("M2 -14 Q6 -4 10 -11", "none", darken(skin), 2.2, 0.55))
    out.append(path("M-10 -2 Q-4 6 8 2", "none", darken(skin), 2.0, 0.35))
    out.append("</g>")
    return "".join(out)


def boot(x: float, y: float, direction: int, color: str,
         scale: float = 1.0) -> str:
    out = [f'<g transform="translate({x:.1f} {y:.1f}) '
           f'scale({direction * scale:.2f} {scale:.2f})">']
    # shaft
    out.append(path("M-22 -62 L20 -62 L23 4 L-20 4 Z", color))
    # folded cuff
    out.append(path("M-27 -66 Q0 -58 25 -66 L25 -50 Q0 -42 -27 -50 Z",
                    darken(color)))
    # foot
    out.append(path("M-20 0 L23 0 Q32 2 40 12 L54 22 Q60 28 55 34 "
                    "Q50 40 40 38 L-23 38 Q-31 38 -31 30 L-29 8 Q-27 0 -20 0 Z",
                    color))
    # toe cap + sole
    out.append(path("M31 10 Q40 15 46 23 Q48 29 42 31", "none",
                    darken(color), 3.0, 0.55))
    out.append(path("M-27 32 Q0 42 55 30 L56 38 Q0 50 -29 40 Z",
                    "#2B1B12", None))
    # laces
    for i in range(3):
        out.append(line(-8, -34 + i * 12, 10, -38 + i * 12,
                        "#E8D9B0", 2.2, 0.7))
    out.append("</g>")
    return "".join(out)


def legs(c: dict, s: dict) -> str:
    out = []
    pants = c.get("pants", "#46566A")
    for side in (-1, 1):
        hip = (s["hx"] + side * s["hi"] * 0.46, s["hip_y"] + 4)
        knee = (s["hx"] + side * s["hi"] * 0.64, s["knee_y"])
        ankle = (s["hx"] + side * s["hi"] * 0.60, s["ankle_y"])
        out.append(limb([hip, knee, ankle],
                        [s["hi"] * 0.46, s["hi"] * 0.33, 20],
                        darken(pants, 0.88),
                        highlight=lighten(pants, 1.08), hl_side=side))
        # outer seam
        out.append(path(
            f"M{hip[0] + side * 26:.1f} {hip[1] + 20:.1f} "
            f"Q{knee[0] + side * 20:.1f} {knee[1] - 40:.1f} "
            f"{ankle[0] + side * 12:.1f} {ankle[1] - 20:.1f}",
            "none", darken(pants, 0.66), 3.0, 0.45))
        # knee folds
        for i in range(2):
            out.append(fold([
                (knee[0] - 14, knee[1] - 10 + i * 13),
                (knee[0], knee[1] - 4 + i * 13),
                (knee[0] + 14, knee[1] - 12 + i * 13),
            ], darken(pants), 3.0, 0.50))
        out.append(boot(ankle[0], ankle[1], side, c.get("boots", "#5A3820")))
    return "".join(out)


def torso(c: dict, s: dict) -> str:
    hx = s["hx"]
    sh, ch, wa, hi = s["sh"], s["ch"], s["wa"], s["hi"]
    sy, cy, wy, hy = (s["shoulder_y"], s["chest_y"],
                      s["waist_y"], s["hip_y"])
    shirt = c.get("shirt", "#C7A96B")
    d = (f"M{hx - sh:.1f} {sy:.1f} "
         f"C{hx - sh - 6:.1f} {sy + 50:.1f} {hx - ch - 2:.1f} {cy - 10:.1f} "
         f"{hx - ch:.1f} {cy + 20:.1f} "
         f"C{hx - wa - 4:.1f} {wy - 40:.1f} {hx - wa:.1f} {wy - 20:.1f} "
         f"{hx - wa:.1f} {wy:.1f} "
         f"L{hx - hi:.1f} {hy:.1f} "
         f"Q{hx:.1f} {hy + 14:.1f} {hx + hi:.1f} {hy:.1f} "
         f"L{hx + wa:.1f} {wy:.1f} "
         f"C{hx + wa:.1f} {wy - 20:.1f} {hx + wa + 4:.1f} {wy - 40:.1f} "
         f"{hx + ch:.1f} {cy + 20:.1f} "
         f"C{hx + ch + 2:.1f} {cy - 10:.1f} {hx + sh + 6:.1f} {sy + 50:.1f} "
         f"{hx + sh:.1f} {sy:.1f} "
         f"Q{hx + sh - 16:.1f} {sy - 16:.1f} {hx + 28:.1f} {sy - 16:.1f} "
         f"L{hx - 28:.1f} {sy - 16:.1f} "
         f"Q{hx - sh + 16:.1f} {sy - 16:.1f} {hx - sh:.1f} {sy:.1f} Z")
    out = [path(d, shirt)]
    # side shading + lit edge
    out.append(path(
        f"M{hx - sh + 7:.1f} {sy + 12:.1f} "
        f"C{hx - sh + 2:.1f} {sy + 62:.1f} {hx - ch + 6:.1f} {cy:.1f} "
        f"{hx - ch + 8:.1f} {cy + 30:.1f}",
        "none", darken(shirt), 8.0, 0.42))
    out.append(path(
        f"M{hx + sh - 7:.1f} {sy + 12:.1f} "
        f"C{hx + sh - 2:.1f} {sy + 62:.1f} {hx + ch - 6:.1f} {cy:.1f} "
        f"{hx + ch - 8:.1f} {cy + 30:.1f}",
        "none", lighten(shirt, 1.12), 5.0, 0.35))
    # centre seam
    out.append(path(f"M{hx:.1f} {sy + 20:.1f} L{hx:.1f} {wy - 10:.1f}",
                    "none", darken(shirt), 2.5, 0.35))
    # hem split so the shirt tail does not read as a skirt
    out.append(path(f"M{hx:.1f} {wy + 14:.1f} L{hx:.1f} {hy - 2:.1f}",
                    "none", darken(shirt), 2.6, 0.45))
    for side in (-1, 1):
        out.append(path(
            f"M{hx + side * (wa - 10):.1f} {hy - 4:.1f} "
            f"L{hx + side * (wa - 22):.1f} {hy - 34:.1f}",
            "none", darken(shirt), 2.2, 0.35))
    out.append(path(f"M{hx - wa + 4:.1f} {hy - 2:.1f} Q{hx:.1f} {hy + 16:.1f} "
                    f"{hx + wa - 4:.1f} {hy - 2:.1f}",
                    "none", darken(shirt), 3.0, 0.4))
    return "".join(out)


# ------------------------------------------------------------------ outfits
def outfit(c: dict, s: dict) -> str:
    typ = c.get("outfit", "tunic")
    if typ == "vest":
        return _vest(c, s)
    if typ == "jacket":
        return _jacket(c, s)
    if typ == "robe":
        return _robe(c, s)
    if typ == "coat":
        return _coat(c, s)
    return _tunic(c, s)


def _vest(c: dict, s: dict) -> str:
    hx, sy, wy = s["hx"], s["shoulder_y"], s["waist_y"]
    sh, wa = s["sh"], s["wa"]
    col = c.get("vest", "#6B4426")
    out = []
    out.append(path(
        f"M{hx - sh + 6:.1f} {sy - 2:.1f} "
        f"C{hx - sh + 2:.1f} {sy + 50:.1f} {hx - wa + 6:.1f} {wy - 60:.1f} "
        f"{hx - wa + 2:.1f} {wy + 6:.1f} "
        f"L{hx - 18:.1f} {wy + 8:.1f} L{hx - 22:.1f} {sy + 28:.1f} Z", col))
    out.append(path(
        f"M{hx + sh - 6:.1f} {sy - 2:.1f} "
        f"C{hx + sh - 2:.1f} {sy + 50:.1f} {hx + wa - 6:.1f} {wy - 60:.1f} "
        f"{hx + wa - 2:.1f} {wy + 6:.1f} "
        f"L{hx + 18:.1f} {wy + 8:.1f} L{hx + 22:.1f} {sy + 28:.1f} Z", col))
    # lapels
    out.append(path(
        f"M{hx - sh + 8:.1f} {sy - 2:.1f} L{hx - 26:.1f} {sy + 20:.1f} "
        f"L{hx - 16:.1f} {sy + 56:.1f} L{hx - 12:.1f} {sy + 24:.1f} Z",
        lighten(col, 1.10)))
    out.append(path(
        f"M{hx + sh - 8:.1f} {sy - 2:.1f} L{hx + 26:.1f} {sy + 20:.1f} "
        f"L{hx + 16:.1f} {sy + 56:.1f} L{hx + 12:.1f} {sy + 24:.1f} Z",
        lighten(col, 1.10)))
    # inner edges
    out.append(path(f"M{hx - 18:.1f} {sy + 28:.1f} L{hx - 18:.1f} {wy + 8:.1f}",
                    "none", darken(col, 0.55), 4.0, 0.60))
    out.append(path(f"M{hx + 18:.1f} {sy + 28:.1f} L{hx + 18:.1f} {wy + 8:.1f}",
                    "none", darken(col, 0.55), 4.0, 0.60))
    # stitching
    for side in (-1, 1):
        x = hx + side * (sh - 18)
        out.append(path(
            f"M{x:.1f} {sy + 30:.1f} Q{x - side * 10:.1f} {sy + 100:.1f} "
            f"{x - side * 22:.1f} {wy - 20:.1f}",
            "none", "#E8D9B0", 1.8, 0.55))
    for i in range(3):
        out.append(circle(hx - 24, sy + 70 + i * 36, 4.5, "#C9A24B", sw=2))
    return "".join(out)


def _jacket(c: dict, s: dict) -> str:
    hx, sy, wy, hy = s["hx"], s["shoulder_y"], s["waist_y"], s["hip_y"]
    sh, ch, wa, hi = s["sh"], s["ch"], s["wa"], s["hi"]
    col = c.get("jacket", "#3E6F5B")
    out = [path(
        f"M{hx - sh - 2:.1f} {sy:.1f} "
        f"C{hx - sh - 8:.1f} {sy + 50:.1f} {hx - ch - 4:.1f} {s['chest_y'] - 10:.1f} "
        f"{hx - ch - 4:.1f} {s['chest_y'] + 20:.1f} "
        f"C{hx - wa - 6:.1f} {wy - 40:.1f} {hx - wa - 2:.1f} {wy - 18:.1f} "
        f"{hx - wa - 2:.1f} {wy:.1f} L{hx - hi - 2:.1f} {hy:.1f} "
        f"Q{hx:.1f} {hy + 16:.1f} {hx + hi + 2:.1f} {hy:.1f} "
        f"L{hx + wa + 2:.1f} {wy:.1f} "
        f"C{hx + wa + 2:.1f} {wy - 18:.1f} {hx + wa + 6:.1f} {wy - 40:.1f} "
        f"{hx + ch + 4:.1f} {s['chest_y'] + 20:.1f} "
        f"C{hx + ch + 4:.1f} {s['chest_y'] - 10:.1f} {hx + sh + 8:.1f} {sy + 50:.1f} "
        f"{hx + sh + 2:.1f} {sy:.1f} "
        f"Q{hx + sh - 14:.1f} {sy - 18:.1f} {hx + 28:.1f} {sy - 18:.1f} "
        f"L{hx - 28:.1f} {sy - 18:.1f} "
        f"Q{hx - sh + 14:.1f} {sy - 18:.1f} {hx - sh - 2:.1f} {sy:.1f} Z", col)]
    # collar
    out.append(poly([(hx - 32, sy - 12), (hx - 4, sy + 30), (hx, sy + 2)],
                    lighten(col, 1.15)))
    out.append(poly([(hx + 32, sy - 12), (hx + 4, sy + 30), (hx, sy + 2)],
                    lighten(col, 1.15)))
    # centre seam + buttons
    out.append(path(f"M{hx:.1f} {sy + 30:.1f} L{hx:.1f} {wy - 4:.1f}",
                    "none", darken(col, 0.60), 3.0, 0.65))
    for i in range(4):
        out.append(circle(hx + 9, sy + 72 + i * 44, 4.0, "#C9A24B", sw=2))
    # pockets
    out.append(path(
        f"M{hx - wa + 10:.1f} {wy - 56:.1f} L{hx - wa + 44:.1f} {wy - 56:.1f} "
        f"L{hx - wa + 40:.1f} {wy - 20:.1f}",
        "none", darken(col), 3.0, 0.55))
    out.append(path(
        f"M{hx + wa - 10:.1f} {wy - 56:.1f} L{hx + wa - 44:.1f} {wy - 56:.1f} "
        f"L{hx + wa - 40:.1f} {wy - 20:.1f}",
        "none", darken(col), 3.0, 0.55))
    return "".join(out)


def _robe(c: dict, s: dict) -> str:
    hx, sy, wy = s["hx"], s["shoulder_y"], s["waist_y"]
    sh, ch, wa, hi = s["sh"], s["ch"], s["wa"], s["hi"]
    cy = s["chest_y"]
    ankle = s["ankle_y"]
    hem = ankle - 64
    col = c.get("robe", "#6E4FA0")
    front = c.get("robe_front", "#A98FD0")
    trim = c.get("trim", "#C9A24B")
    out = []
    # full upper robe so the shirt does not read as suspenders
    out.append(path(
        f"M{hx - sh + 2:.1f} {sy:.1f} "
        f"C{hx - sh - 4:.1f} {sy + 50:.1f} {hx - ch:.1f} {cy - 10:.1f} "
        f"{hx - ch:.1f} {cy + 20:.1f} "
        f"C{hx - wa - 2:.1f} {wy - 40:.1f} {hx - wa:.1f} {wy - 18:.1f} "
        f"{hx - wa:.1f} {wy:.1f} L{hx + wa:.1f} {wy:.1f} "
        f"C{hx + wa:.1f} {wy - 18:.1f} {hx + wa + 2:.1f} {wy - 40:.1f} "
        f"{hx + ch:.1f} {cy + 20:.1f} "
        f"C{hx + ch:.1f} {cy - 10:.1f} {hx + sh + 4:.1f} {sy + 50:.1f} "
        f"{hx + sh - 2:.1f} {sy:.1f} "
        f"Q{hx + sh - 14:.1f} {sy - 14:.1f} {hx + 26:.1f} {sy - 14:.1f} "
        f"L{hx - 26:.1f} {sy - 14:.1f} "
        f"Q{hx - sh + 14:.1f} {sy - 14:.1f} {hx - sh + 2:.1f} {sy:.1f} Z", col))
    # skirt
    out.append(path(
        f"M{hx - wa - 2:.1f} {wy:.1f} L{hx + wa + 2:.1f} {wy:.1f} "
        f"L{hx + hi + 40:.1f} {hem:.1f} "
        f"Q{hx:.1f} {hem + 18:.1f} {hx - hi - 40:.1f} {hem:.1f} Z", col))
    # front panel
    out.append(path(
        f"M{hx - 34:.1f} {wy:.1f} L{hx + 34:.1f} {wy:.1f} "
        f"L{hx + 52:.1f} {hem - 16:.1f} "
        f"Q{hx:.1f} {hem + 4:.1f} {hx - 52:.1f} {hem - 16:.1f} Z", front))
    # gold trim
    out.append(path(f"M{hx - 34:.1f} {wy:.1f} L{hx - 52:.1f} {hem - 16:.1f}",
                    "none", trim, 5.0, 0.95))
    out.append(path(f"M{hx + 34:.1f} {wy:.1f} L{hx + 52:.1f} {hem - 16:.1f}",
                    "none", trim, 5.0, 0.95))
    out.append(path(f"M{hx - 52:.1f} {hem - 16:.1f} Q{hx:.1f} {hem + 4:.1f} "
                    f"{hx + 52:.1f} {hem - 16:.1f}",
                    "none", trim, 5.0, 0.95))
    # folds
    for i in range(4):
        t = i / 3
        out.append(path(
            f"M{hx - wa + 16 + t * (wa * 2 - 32):.1f} {wy + 20:.1f} "
            f"Q{hx - wa + 24 + t * (wa * 2 - 48):.1f} {wy + 120:.1f} "
            f"{hx - hi - 22 + t * (hi * 2 + 44):.1f} {hem - 18:.1f}",
            "none", darken(col), 2.6, 0.38))
    # chest panel
    out.append(path(
        f"M{hx - 36:.1f} {sy + 10:.1f} L{hx + 36:.1f} {sy + 10:.1f} "
        f"L{hx + 44:.1f} {wy:.1f} L{hx - 44:.1f} {wy:.1f} Z", front))
    out.append(path(f"M{hx - 36:.1f} {sy + 10:.1f} L{hx - 6:.1f} {sy + 54:.1f} "
                    f"L{hx + 36:.1f} {sy + 10:.1f}", "none", trim, 4.5, 0.9))
    # shoulder drape
    out.append(path(
        f"M{hx - sh + 2:.1f} {sy:.1f} "
        f"Q{hx - 56:.1f} {sy + 30:.1f} {hx - 34:.1f} {sy + 92:.1f}",
        "none", darken(col), 7.0, 0.35))
    out.append(path(
        f"M{hx + sh - 2:.1f} {sy:.1f} "
        f"Q{hx + 56:.1f} {sy + 30:.1f} {hx + 34:.1f} {sy + 92:.1f}",
        "none", darken(col), 7.0, 0.35))
    return "".join(out)


def _tunic(c: dict, s: dict) -> str:
    hx, sy, wy = s["hx"], s["shoulder_y"], s["waist_y"]
    sh, ch, wa, hi, hy = (s["sh"], s["ch"], s["wa"], s["hi"], s["hip_y"])
    col = c.get("tunic", "#8FAE86")
    out = [path(
        f"M{hx - sh + 2:.1f} {sy:.1f} "
        f"C{hx - sh - 4:.1f} {sy + 50:.1f} {hx - ch:.1f} {s['chest_y'] - 10:.1f} "
        f"{hx - ch:.1f} {s['chest_y'] + 20:.1f} "
        f"C{hx - wa - 2:.1f} {wy - 40:.1f} {hx - wa:.1f} {wy - 18:.1f} "
        f"{hx - wa:.1f} {wy:.1f} L{hx - hi:.1f} {hy:.1f} "
        f"Q{hx:.1f} {hy + 12:.1f} {hx + hi:.1f} {hy:.1f} "
        f"L{hx + wa:.1f} {wy:.1f} "
        f"C{hx + wa:.1f} {wy - 18:.1f} {hx + wa + 2:.1f} {wy - 40:.1f} "
        f"{hx + ch:.1f} {s['chest_y'] + 20:.1f} "
        f"C{hx + ch:.1f} {s['chest_y'] - 10:.1f} {hx + sh + 4:.1f} {sy + 50:.1f} "
        f"{hx + sh - 2:.1f} {sy:.1f} "
        f"Q{hx + sh - 14:.1f} {sy - 14:.1f} {hx + 26:.1f} {sy - 14:.1f} "
        f"L{hx - 26:.1f} {sy - 14:.1f} "
        f"Q{hx - sh + 14:.1f} {sy - 14:.1f} {hx - sh + 2:.1f} {sy:.1f} Z", col)]
    # V-neck
    out.append(poly([(hx - 26, sy - 10), (hx, sy + 54), (hx + 26, sy - 10)],
                    c.get("shirt", "#F0E6CF")))
    out.append(path(f"M{hx - 26:.1f} {sy - 10:.1f} L{hx:.1f} {sy + 54:.1f} "
                    f"L{hx + 26:.1f} {sy - 10:.1f}", "none", darken(col), 3.0, 0.6))
    # hem
    out.append(path(f"M{hx - wa:.1f} {wy - 4:.1f} Q{hx:.1f} {wy + 18:.1f} "
                    f"{hx + wa:.1f} {wy - 4:.1f}", "none", darken(col), 5.0, 0.55))
    out.append(path(f"M{hx:.1f} {wy + 12:.1f} L{hx:.1f} {hy - 4:.1f}",
                    "none", darken(col), 2.4, 0.4))
    # apron
    if c.get("apron"):
        ap = c["apron"]
        out.append(path(
            f"M{hx - 30:.1f} {wy - 10:.1f} L{hx + 30:.1f} {wy - 10:.1f} "
            f"L{hx + 36:.1f} {wy + 112:.1f} "
            f"Q{hx:.1f} {wy + 132:.1f} {hx - 36:.1f} {wy + 112:.1f} Z", ap))
        out.append(path(f"M{hx - 26:.1f} {wy + 30:.1f} L{hx + 26:.1f} {wy + 30:.1f}",
                        "none", darken(ap), 3.0, 0.5))
        out.append(path(f"M{hx - 32:.1f} {wy + 82:.1f} L{hx + 32:.1f} {wy + 82:.1f}",
                        "none", darken(ap), 2.0, 0.35))
    return "".join(out)


def _coat(c: dict, s: dict) -> str:
    hx, sy, wy = s["hx"], s["shoulder_y"], s["waist_y"]
    sh, ch, wa, hi = s["sh"], s["ch"], s["wa"], s["hi"]
    cy = s["chest_y"]
    knee = s["knee_y"]
    hem = knee - 30
    col = c.get("coat", "#2E7D8C")
    out = [path(
        f"M{hx - sh + 2:.1f} {sy:.1f} "
        f"C{hx - sh - 4:.1f} {sy + 50:.1f} {hx - ch:.1f} {cy - 10:.1f} "
        f"{hx - ch:.1f} {cy + 20:.1f} "
        f"C{hx - wa - 4:.1f} {wy - 40:.1f} {hx - wa:.1f} {wy - 18:.1f} "
        f"{hx - wa:.1f} {wy:.1f} L{hx + wa:.1f} {wy:.1f} "
        f"C{hx + wa:.1f} {wy - 18:.1f} {hx + wa + 4:.1f} {wy - 40:.1f} "
        f"{hx + ch:.1f} {cy + 20:.1f} "
        f"C{hx + ch:.1f} {cy - 10:.1f} {hx + sh + 4:.1f} {sy + 50:.1f} "
        f"{hx + sh - 2:.1f} {sy:.1f} "
        f"Q{hx + sh - 14:.1f} {sy - 16:.1f} {hx + 26:.1f} {sy - 16:.1f} "
        f"L{hx - 26:.1f} {sy - 16:.1f} "
        f"Q{hx - sh + 14:.1f} {sy - 16:.1f} {hx - sh + 2:.1f} {sy:.1f} Z", col)]
    # two open front panels so the trousers and stride read clearly
    out.append(path(
        f"M{hx - wa:.1f} {wy - 2:.1f} L{hx - 14:.1f} {wy - 2:.1f} "
        f"L{hx - 26:.1f} {hem:.1f} "
        f"Q{hx - hi - 2:.1f} {hem + 10:.1f} {hx - hi - 16:.1f} {hem - 4:.1f} Z", col))
    out.append(path(
        f"M{hx + wa:.1f} {wy - 2:.1f} L{hx + 14:.1f} {wy - 2:.1f} "
        f"L{hx + 26:.1f} {hem:.1f} "
        f"Q{hx + hi + 2:.1f} {hem + 10:.1f} {hx + hi + 16:.1f} {hem - 4:.1f} Z", col))
    # lining edges
    out.append(path(f"M{hx - 14:.1f} {wy:.1f} L{hx - 26:.1f} {hem - 2:.1f}",
                    "none", lighten(col, 1.25), 3.0, 0.55))
    out.append(path(f"M{hx + 14:.1f} {wy:.1f} L{hx + 26:.1f} {hem - 2:.1f}",
                    "none", lighten(col, 1.25), 3.0, 0.55))
    # lapels
    out.append(poly([(hx - 28, sy - 12), (hx - 4, sy + 40), (hx - 14, sy + 78)],
                    lighten(col, 1.16)))
    out.append(poly([(hx + 28, sy - 12), (hx + 4, sy + 40), (hx + 14, sy + 78)],
                    lighten(col, 1.16)))
    # centre seam + buttons
    out.append(path(f"M{hx:.1f} {sy + 42:.1f} L{hx:.1f} {wy - 4:.1f}",
                    "none", darken(col, 0.60), 3.0, 0.65))
    for i in range(3):
        out.append(circle(hx + 9, sy + 92 + i * 44, 4.0, "#C9A24B", sw=2))
    # coat folds
    for side in (-1, 1):
        out.append(path(
            f"M{hx + side * (wa - 14):.1f} {wy + 20:.1f} "
            f"Q{hx + side * (hi + 4):.1f} {knee - 60:.1f} "
            f"{hx + side * (hi + 12):.1f} {hem - 16:.1f}",
            "none", darken(col), 4.0, 0.45))
    return "".join(out)


def belt(c: dict, s: dict) -> str:
    hx, wy, wa = s["hx"], s["waist_y"], s["wa"]
    col = c.get("belt", "#4A3220")
    out = [rect(hx - wa - 4, wy - 8, (wa + 4) * 2, 26, 6, col, sw=6)]
    out.append(rect(hx - 16, wy - 4, 32, 20, 4, "#C9A24B", sw=4))
    out.append(rect(hx - 7, wy, 14, 12, 2, darken(col), sw=2))
    if c.get("pouches"):
        for px in (-1.0, -0.35, 0.35, 1.0):
            bx = hx + px * (wa - 14)
            out.append(rect(bx - 11, wy + 16, 22, 26, 4, "#6B4426", sw=4))
            out.append(line(bx - 7, wy + 20, bx + 7, wy + 20, "#C9A24B", 2, 0.6))
    if c.get("satchel"):
        out.append(rect(hx + wa - 24, wy + 10, 38, 46, 6, "#7A5230", sw=5))
        out.append(path(f"M{hx + wa - 20:.1f} {wy + 22:.1f} "
                        f"Q{hx + wa - 4:.1f} {wy + 16:.1f} "
                        f"{hx + wa + 8:.1f} {wy + 24:.1f}",
                        "none", "#C9A24B", 3, 0.6))
    return "".join(out)


def neck(c: dict, s: dict) -> str:
    """Skin column only; drawn behind the torso so the collar overlaps it."""
    hx, hy = s["hx"], s["head_cy"]
    ry = s["head_ry"]
    sy = s["shoulder_y"]
    skin = c["skin"]
    out = [path(f"M{hx - 19:.1f} {hy + ry - 18:.1f} L{hx + 19:.1f} {hy + ry - 18:.1f} "
                f"L{hx + 25:.1f} {sy + 4:.1f} L{hx - 25:.1f} {sy + 4:.1f} Z", skin)]
    out.append(path(f"M{hx - 19:.1f} {hy + ry - 18:.1f} Q{hx:.1f} {hy + ry - 2:.1f} "
                    f"{hx + 19:.1f} {hy + ry - 18:.1f} L{hx + 16:.1f} {hy + ry + 4:.1f} "
                    f"Q{hx:.1f} {hy + ry + 12:.1f} {hx - 16:.1f} {hy + ry + 4:.1f} Z",
                    darken(skin), None, 0, 0.35))
    return "".join(out)


def collar(c: dict, s: dict) -> str:
    """Scarf or shirt collar, drawn over the outfit."""
    hx = s["hx"]
    sy = s["shoulder_y"]
    out = []
    scarf = c.get("scarf")
    if scarf:
        out.append(path(f"M{hx - 29:.1f} {sy - 8:.1f} Q{hx:.1f} {sy - 20:.1f} "
                        f"{hx + 29:.1f} {sy - 8:.1f} L{hx + 26:.1f} {sy + 14:.1f} "
                        f"Q{hx:.1f} {sy + 2:.1f} {hx - 26:.1f} {sy + 14:.1f} Z", scarf))
        out.append(path(f"M{hx + 14:.1f} {sy + 6:.1f} Q{hx + 26:.1f} {sy + 38:.1f} "
                        f"{hx + 16:.1f} {sy + 66:.1f} L{hx + 6:.1f} {sy + 54:.1f} "
                        f"Q{hx + 14:.1f} {sy + 28:.1f} {hx + 6:.1f} {sy + 8:.1f} Z",
                        darken(scarf, 0.85)))
        out.append(path(f"M{hx - 27:.1f} {sy:.1f} Q{hx:.1f} {sy + 10:.1f} "
                        f"{hx + 27:.1f} {sy:.1f}", "none",
                        darken(scarf, 0.7), 2.6, 0.55))
    else:
        collar_col = c.get("collar", c.get("shirt", "#C7A96B"))
        out.append(poly([(hx - 26, sy - 10), (hx - 3, sy + 20), (hx - 29, sy + 8)],
                        lighten(collar_col, 1.08)))
        out.append(poly([(hx + 26, sy - 10), (hx + 3, sy + 20), (hx + 29, sy + 8)],
                        lighten(collar_col, 1.08)))
    return "".join(out)


# ------------------------------------------------------------------ arms
def arm_points(c: dict, s: dict, side: int, pose: str):
    hx = s["hx"]
    sy = s["shoulder_y"] + 18
    sx = hx + side * (s["sh"] - 16)
    if pose == "hip":
        elbow = (sx + side * 58, sy + 140)
        wrist = (hx + side * (s["wa"] + 12), s["waist_y"] + 4)
        hand_pos = (hx + side * (s["wa"] - 4), s["waist_y"] + 18)
    elif pose == "raised":
        elbow = (sx + side * 46, sy + 80)
        wrist = (sx + side * 26, sy - 40)
        hand_pos = (sx + side * 20, sy - 66)
    elif pose == "hold_chest":
        elbow = (sx + side * 38, sy + 150)
        wrist = (hx + side * 34, s["chest_y"] + 80)
        hand_pos = (hx + side * 30, s["chest_y"] + 98)
    elif pose == "staff":
        elbow = (sx + side * 34, sy + 170)
        wrist = (sx + side * 54, sy + 300)
        hand_pos = (sx + side * 60, sy + 320)
    elif pose == "spyglass":
        elbow = (sx + side * 54, sy + 80)
        wrist = (hx + side * 32, s["head_cy"] + 8)
        hand_pos = (hx + side * 24, s["head_cy"] + 8)
    elif pose == "bow":
        elbow = (sx + side * 30, sy + 180)
        wrist = (sx + side * 54, sy + 300)
        hand_pos = (sx + side * 60, sy + 322)
    elif pose == "map":
        elbow = (sx + side * 40, sy + 160)
        wrist = (hx + side * 56, s["chest_y"] + 100)
        hand_pos = (hx + side * 52, s["chest_y"] + 116)
    else:  # down
        elbow = (sx + side * 22, sy + 170)
        wrist = (sx + side * 12, sy + 310)
        hand_pos = (sx + side * 16, sy + 332)
    return sx, sy, elbow, wrist, hand_pos


def arm(c: dict, s: dict, side: int, pose: str) -> str:
    sx, sy, elbow, wrist, hand_pos = arm_points(c, s, side, pose)
    sleeve = c.get("sleeve", c.get("shirt", "#C7A96B"))
    if side < 0:
        sleeve = darken(sleeve, 0.84)
    skin = c["skin"] if side > 0 else darken(c["skin"], 0.86)
    out = []
    short = c.get("sleeve_length") == "short"
    rolled = c.get("sleeve_length") == "rolled"
    hl = lighten(sleeve, 1.10) if side > 0 else None
    if short or rolled:
        out.append(limb([(sx, sy), elbow], [21, 17], sleeve,
                        highlight=hl, hl_side=side))
        out.append(limb([elbow, wrist], [17, 14], skin))
        if rolled:
            out.append(ellipse(elbow[0], elbow[1], 18, 11, darken(sleeve), sw=4))
    else:
        out.append(limb([(sx, sy), elbow, wrist], [21, 17, 14], sleeve,
                        highlight=hl, hl_side=side))
        # elbow fold so long sleeves do not read as a single tube
        out.append(path(
            f"M{elbow[0] - 10:.1f} {elbow[1] - 2:.1f} "
            f"Q{elbow[0]:.1f} {elbow[1] + 6:.1f} {elbow[0] + 10:.1f} {elbow[1] - 4:.1f}",
            "none", darken(sleeve, 0.72), 2.6, 0.5))
    # cuff
    out.append(ellipse(wrist[0], wrist[1], 12, 8.5, darken(sleeve, 0.78), sw=3.2))
    # bracer: lower forearm only, so the sleeve stays visible
    if c.get("bracers") and not short:
        mx = elbow[0] + (wrist[0] - elbow[0]) * 0.38
        my = elbow[1] + (wrist[1] - elbow[1]) * 0.38
        out.append(limb([(mx, my), wrist], [16, 13], "#5A3A22"))
        out.append(limb([(mx, my), wrist], [12, 10], "#7A5230", stroke=None))
        out.append(line(mx, my, wrist[0], wrist[1], "#C9A24B", 1.8, 0.45))
        out.append(line(mx - 2, my + 8, mx + 10, my + 4, "#3A2416", 2.2, 0.7))
    ang = math.atan2(hand_pos[1] - wrist[1], hand_pos[0] - wrist[0]) - math.pi / 2
    out.append(hand(hand_pos[0], hand_pos[1], ang, skin, 0.96, side))
    return "".join(out)


# ------------------------------------------------------------------ head
def eye(cx: float, cy: float, color: str, open_eye: bool = True) -> str:
    out = []
    if open_eye:
        out.append(path(
            f"M{cx - 11:.1f} {cy:.1f} Q{cx:.1f} {cy - 8:.1f} "
            f"{cx + 11:.1f} {cy:.1f} Q{cx:.1f} {cy + 8:.1f} "
            f"{cx - 11:.1f} {cy:.1f} Z", "#FFF9EC", sw=2.6))
        out.append(circle(cx, cy + 1, 5.0, color, stroke=None))
        out.append(circle(cx, cy + 1, 2.6, "#1A1410", stroke=None))
        out.append(circle(cx - 1.5, cy - 1.3, 1.5, "#FFFFFF", stroke=None))
        out.append(path(
            f"M{cx - 11:.1f} {cy:.1f} Q{cx:.1f} {cy - 9:.1f} "
            f"{cx + 11:.1f} {cy:.1f}", "none", OUTLINE, 3.0))
    else:
        out.append(path(
            f"M{cx - 11:.1f} {cy + 1:.1f} Q{cx:.1f} {cy + 6:.1f} "
            f"{cx + 11:.1f} {cy + 1:.1f}", "none", OUTLINE, 3.2))
        out.append(path(
            f"M{cx - 9:.1f} {cy - 2:.1f} L{cx + 9:.1f} {cy - 2:.1f}",
            "none", "#E8C8A8", 2.0, 0.40))
    return "".join(out)


def head(c: dict, s: dict, eyes_open: bool = True) -> str:
    hx, hy = s["hx"], s["head_cy"]
    rx, ry = s["head_rx"], s["head_ry"]
    skin = c["skin"]
    out = []
    # ears
    for side in (-1, 1):
        out.append(ellipse(hx + side * (rx - 1), hy + 4, 9, 13, skin))
        out.append(ellipse(hx + side * (rx - 1), hy + 4, 4, 7,
                           darken(skin), stroke=None, opacity=0.55))
    # face
    d = (f"M{hx - rx + 2:.1f} {hy - 12:.1f} "
         f"C{hx - rx + 2:.1f} {hy - ry + 8:.1f} "
         f"{hx - rx * 0.55:.1f} {hy - ry:.1f} {hx:.1f} {hy - ry:.1f} "
         f"C{hx + rx * 0.55:.1f} {hy - ry:.1f} {hx + rx - 2:.1f} {hy - ry + 8:.1f} "
         f"{hx + rx - 2:.1f} {hy - 12:.1f} "
         f"C{hx + rx - 2:.1f} {hy + 16:.1f} {hx + rx * 0.62:.1f} {hy + ry * 0.72:.1f} "
         f"{hx + rx * 0.26:.1f} {hy + ry - 2:.1f} "
         f"Q{hx:.1f} {hy + ry + 4:.1f} {hx - rx * 0.26:.1f} {hy + ry - 2:.1f} "
         f"C{hx - rx * 0.62:.1f} {hy + ry * 0.72:.1f} {hx - rx + 2:.1f} {hy + 16:.1f} "
         f"{hx - rx + 2:.1f} {hy - 12:.1f} Z")
    out.append(path(d, skin))
    # cheek shading / warm rim
    out.append(path(
        f"M{hx - rx + 7:.1f} {hy - 6:.1f} "
        f"C{hx - rx + 8:.1f} {hy + 20:.1f} {hx - rx * 0.5:.1f} {hy + ry * 0.7:.1f} "
        f"{hx - rx * 0.2:.1f} {hy + ry - 4:.1f}",
        "none", darken(skin), 7.0, 0.22))
    out.append(path(
        f"M{hx + rx - 7:.1f} {hy - 6:.1f} "
        f"C{hx + rx - 5:.1f} {hy + 20:.1f} {hx + rx * 0.5:.1f} {hy + ry * 0.7:.1f} "
        f"{hx + rx * 0.2:.1f} {hy + ry - 4:.1f}",
        "none", lighten(skin, 1.18), 5.0, 0.30))
    # beard sits under the mouth
    if c.get("beard"):
        hc = c.get("hair", "#3A2A1E")
        out.append(path(
            f"M{hx - rx + 7:.1f} {hy + 8:.1f} "
            f"C{hx - rx * 0.75:.1f} {hy + ry * 0.85:.1f} "
            f"{hx - rx * 0.3:.1f} {hy + ry + 4:.1f} {hx:.1f} {hy + ry + 6:.1f} "
            f"C{hx + rx * 0.3:.1f} {hy + ry + 4:.1f} {hx + rx * 0.75:.1f} {hy + ry * 0.85:.1f} "
            f"{hx + rx - 7:.1f} {hy + 8:.1f} "
            f"L{hx + rx - 18:.1f} {hy + 20:.1f} "
            f"Q{hx:.1f} {hy + ry + 22:.1f} {hx - rx + 18:.1f} {hy + 20:.1f} Z",
            hc, None, 0, 0.92))
        out.append(path(
            f"M{hx - 13:.1f} {hy + 26:.1f} Q{hx:.1f} {hy + 22:.1f} "
            f"{hx + 13:.1f} {hy + 26:.1f}", "none", darken(hc), 4.5, 0.85))
    # eyes
    ey = hy + 2
    ex = 17
    eye_col = c.get("eye", "#3A2A1E")
    for side in (-1, 1):
        out.append(eye(hx + side * ex, ey, eye_col, eyes_open))
    # brows
    for side in (-1, 1):
        bx = hx + side * ex
        out.append(path(
            f"M{bx - 10:.1f} {ey - 15:.1f} Q{bx:.1f} {ey - 21:.1f} "
            f"{bx + 10:.1f} {ey - 15:.1f}", "none",
            c.get("hair", "#3A2A1E"), 4.0, 0.85))
    # nose
    out.append(path(
        f"M{hx - 2:.1f} {ey + 12:.1f} Q{hx + 5:.1f} {ey + 20:.1f} "
        f"{hx - 2:.1f} {ey + 25:.1f}", "none", darken(skin), 3.2, 0.75))
    out.append(ellipse(hx + 2, ey + 25, 4, 2, lighten(skin, 1.1),
                       stroke=None, opacity=0.5))
    # mouth
    mouth = c.get("mouth", "smile")
    if mouth == "smile":
        out.append(path(
            f"M{hx - 12:.1f} {ey + 34:.1f} Q{hx:.1f} {ey + 43:.1f} "
            f"{hx + 12:.1f} {ey + 34:.1f}", "none", "#5A2E2A", 3.6, 0.90))
        out.append(path(
            f"M{hx - 8:.1f} {ey + 37:.1f} Q{hx:.1f} {ey + 41:.1f} "
            f"{hx + 8:.1f} {ey + 37:.1f}", "none", "#B4534A", 2.2, 0.55))
    elif mouth == "soft":
        out.append(path(
            f"M{hx - 9:.1f} {ey + 35:.1f} Q{hx:.1f} {ey + 39:.1f} "
            f"{hx + 9:.1f} {ey + 35:.1f}", "none", "#5A2E2A", 3.2, 0.85))
    else:
        out.append(line(hx - 10, ey + 36, hx + 10, ey + 36, "#5A2E2A", 3.2, 0.85))
    # blush
    for side in (-1, 1):
        out.append(ellipse(hx + side * 27, ey + 18, 9, 5, "#E86A6A",
                           stroke=None, opacity=0.14))
    return "".join(out)


# ------------------------------------------------------------------ hair
def _cap(hx: float, hy: float, rx: float, ry: float) -> str:
    return (f"M{hx - rx - 2:.1f} {hy - 2:.1f} "
            f"C{hx - rx - 4:.1f} {hy - 44:.1f} {hx - rx * 0.55:.1f} {hy - ry - 6:.1f} "
            f"{hx:.1f} {hy - ry - 6:.1f} "
            f"C{hx + rx * 0.55:.1f} {hy - ry - 6:.1f} {hx + rx + 4:.1f} {hy - 44:.1f} "
            f"{hx + rx + 2:.1f} {hy - 2:.1f} "
            f"C{hx + rx * 0.72:.1f} {hy - 24:.1f} {hx + rx * 0.30:.1f} {hy - 34:.1f} "
            f"{hx - 2:.1f} {hy - 30:.1f} "
            f"C{hx - 26:.1f} {hy - 26:.1f} {hx - rx * 0.62:.1f} {hy - 20:.1f} "
            f"{hx - rx - 2:.1f} {hy - 2:.1f} Z")


def hair_back(c: dict, s: dict) -> str:
    hx, hy = s["hx"], s["head_cy"]
    rx, ry = s["head_rx"], s["head_ry"]
    col = c.get("hair", "#3A2A1E")
    style = c.get("hair_style", "short")
    out = []
    if style == "long":
        out.append(path(
            f"M{hx - rx - 4:.1f} {hy - 18:.1f} "
            f"C{hx - rx - 20:.1f} {hy + 50:.1f} {hx - rx - 22:.1f} {hy + 120:.1f} "
            f"{hx - rx - 10:.1f} {hy + 186:.1f} "
            f"Q{hx:.1f} {hy + 210:.1f} {hx + rx + 10:.1f} {hy + 186:.1f} "
            f"C{hx + rx + 22:.1f} {hy + 120:.1f} {hx + rx + 20:.1f} {hy + 50:.1f} "
            f"{hx + rx + 4:.1f} {hy - 18:.1f} "
            f"Q{hx:.1f} {hy - 40:.1f} {hx - rx - 4:.1f} {hy - 18:.1f} Z", col))
        for i in range(4):
            x = hx - rx + 8 + i * 20
            out.append(path(
                f"M{x:.1f} {hy + 24:.1f} Q{x - 6:.1f} {hy + 100:.1f} "
                f"{x + 4:.1f} {hy + 176:.1f}", "none", darken(col), 3.0, 0.45))
    elif style == "ponytail":
        out.append(path(
            f"M{hx + rx - 8:.1f} {hy - 18:.1f} "
            f"C{hx + rx + 46:.1f} {hy + 20:.1f} {hx + rx + 44:.1f} {hy + 100:.1f} "
            f"{hx + rx + 12:.1f} {hy + 156:.1f} "
            f"C{hx + rx + 2:.1f} {hy + 104:.1f} {hx + rx + 10:.1f} {hy + 30:.1f} "
            f"{hx + rx - 20:.1f} {hy - 2:.1f} Z", col))
        for i in range(3):
            out.append(path(
                f"M{hx + rx + 8 + i * 4:.1f} {hy + 20 + i * 18:.1f} "
                f"Q{hx + rx + 30:.1f} {hy + 80:.1f} {hx + rx + 16:.1f} {hy + 130:.1f}",
                "none", darken(col), 3.0, 0.45))
    elif style == "bun":
        out.append(circle(hx, hy - ry + 4, 26, col))
        out.append(circle(hx - 7, hy - ry - 3, 12, lighten(col, 1.12),
                          stroke=None, opacity=0.5))
        out.append(path(
            f"M{hx - 22:.1f} {hy - ry + 2:.1f} Q{hx:.1f} {hy - ry - 18:.1f} "
            f"{hx + 22:.1f} {hy - ry + 2:.1f}", "none", darken(col), 2.5, 0.5))
    elif style == "hood":
        hood = c.get("hood", c.get("cloak", "#2E8BD0"))
        out.append(path(
            f"M{hx - rx - 30:.1f} {hy + 40:.1f} "
            f"C{hx - rx - 52:.1f} {hy - 60:.1f} {hx - rx * 0.6:.1f} {hy - ry - 36:.1f} "
            f"{hx:.1f} {hy - ry - 36:.1f} "
            f"C{hx + rx * 0.6:.1f} {hy - ry - 36:.1f} {hx + rx + 52:.1f} {hy - 60:.1f} "
            f"{hx + rx + 30:.1f} {hy + 40:.1f} "
            f"C{hx + rx + 12:.1f} {hy + 10:.1f} {hx + rx * 0.4:.1f} {hy - ry + 10:.1f} "
            f"{hx:.1f} {hy - ry + 10:.1f} "
            f"C{hx - rx * 0.4:.1f} {hy - ry + 10:.1f} {hx - rx - 12:.1f} {hy + 10:.1f} "
            f"{hx - rx - 30:.1f} {hy + 40:.1f} Z", hood))
    return "".join(out)


def hair_front(c: dict, s: dict) -> str:
    hx, hy = s["hx"], s["head_cy"]
    rx, ry = s["head_rx"], s["head_ry"]
    col = c.get("hair", "#3A2A1E")
    style = c.get("hair_style", "short")
    out = []
    if style in ("short", "braid", "long", "ponytail", "bun"):
        out.append(path(_cap(hx, hy, rx, ry), col))
        # sideburns
        out.append(poly([(hx - rx + 4, hy - 10), (hx - rx + 9, hy + 10),
                         (hx - rx + 17, hy - 6)], col, sw=4))
        out.append(poly([(hx + rx - 4, hy - 10), (hx + rx - 9, hy + 10),
                         (hx + rx - 17, hy - 6)], col, sw=4))
        # strands
        for i in range(3):
            out.append(path(
                f"M{hx - rx * 0.55 + i * 14:.1f} {hy - ry + 4:.1f} "
                f"Q{hx - rx * 0.2 + i * 12:.1f} {hy - 34:.1f} "
                f"{hx + rx * 0.35:.1f} {hy - 26 + i * 2:.1f}",
                "none", lighten(col, 1.18), 2.4, 0.42))
        if style == "braid":
            bx, by = hx - rx - 4, hy + 4
            for i in range(5):
                dx = -2 - i * 1.5
                dy = 18 + i * 19
                out.append(circle(bx + dx, by + dy, 9 - i * 0.8, col))
                out.append(path(
                    f"M{bx + dx - 6:.1f} {by + dy:.1f} "
                    f"Q{bx + dx:.1f} {by + dy - 5:.1f} "
                    f"{bx + dx + 6:.1f} {by + dy:.1f}",
                    "none", darken(col), 2.0, 0.55))
            out.append(ellipse(bx - 8, by + 100, 6, 5, "#C9A24B", sw=2.5))
            out.append(path(f"M{bx - 7:.1f} {by + 104:.1f} L{bx - 12:.1f} {by + 124:.1f}",
                            "none", darken(col), 3.5, 0.8))
        if style == "long":
            # slim face-framing locks in front of the shoulders
            for side in (-1, 1):
                out.append(path(
                    f"M{hx + side * (rx - 4):.1f} {hy - 16:.1f} "
                    f"C{hx + side * (rx + 6):.1f} {hy + 24:.1f} "
                    f"{hx + side * (rx + 6):.1f} {hy + 64:.1f} "
                    f"{hx + side * (rx - 2):.1f} {hy + 112:.1f} "
                    f"L{hx + side * (rx - 10):.1f} {hy + 102:.1f} "
                    f"C{hx + side * (rx - 4):.1f} {hy + 62:.1f} "
                    f"{hx + side * (rx - 4):.1f} {hy + 24:.1f} "
                    f"{hx + side * (rx - 12):.1f} {hy - 12:.1f} Z", col))
                out.append(path(
                    f"M{hx + side * (rx + 1):.1f} {hy + 10:.1f} "
                    f"Q{hx + side * (rx + 5):.1f} {hy + 58:.1f} "
                    f"{hx + side * (rx - 4):.1f} {hy + 98:.1f}",
                    "none", lighten(col, 1.16), 1.8, 0.4))
        if style == "ponytail":
            out.append(circle(hx + rx - 6, hy - 18, 10, darken(col), sw=3))
            out.append(circle(hx + rx - 6, hy - 18, 4, "#C9A24B", sw=1.5))
    elif style == "spiky":
        out.append(path(
            f"M{hx - rx - 2:.1f} {hy - 4:.1f} "
            f"L{hx - rx + 4:.1f} {hy - 38:.1f} L{hx - rx * 0.55:.1f} {hy - 30:.1f} "
            f"L{hx - rx * 0.38:.1f} {hy - 64:.1f} L{hx - rx * 0.08:.1f} {hy - 38:.1f} "
            f"L{hx + rx * 0.18:.1f} {hy - 70:.1f} L{hx + rx * 0.40:.1f} {hy - 36:.1f} "
            f"L{hx + rx * 0.62:.1f} {hy - 60:.1f} L{hx + rx * 0.80:.1f} {hy - 26:.1f} "
            f"L{hx + rx + 2:.1f} {hy - 4:.1f} "
            f"C{hx + rx * 0.70:.1f} {hy - 24:.1f} {hx + rx * 0.20:.1f} {hy - 32:.1f} "
            f"{hx - 4:.1f} {hy - 28:.1f} "
            f"C{hx - 28:.1f} {hy - 24:.1f} {hx - rx * 0.60:.1f} {hy - 22:.1f} "
            f"{hx - rx - 2:.1f} {hy - 4:.1f} Z", col))
        out.append(poly([(hx - rx + 4, hy - 8), (hx - rx + 12, hy + 20),
                         (hx - rx + 20, hy - 4)], col, sw=4))
        out.append(poly([(hx + rx - 4, hy - 8), (hx + rx - 12, hy + 20),
                         (hx + rx - 20, hy - 4)], col, sw=4))
        for i in range(3):
            out.append(path(
                f"M{hx - 24 + i * 22:.1f} {hy - 42:.1f} "
                f"Q{hx - 18 + i * 22:.1f} {hy - 26:.1f} "
                f"{hx - 10 + i * 22:.1f} {hy - 20:.1f}",
                "none", lighten(col, 1.2), 2.4, 0.45))
    elif style == "pixie":
        out.append(path(
            f"M{hx - rx - 2:.1f} {hy - 4:.1f} "
            f"C{hx - rx - 6:.1f} {hy - 44:.1f} {hx - rx * 0.5:.1f} {hy - ry - 8:.1f} "
            f"{hx + rx * 0.2:.1f} {hy - ry - 6:.1f} "
            f"C{hx + rx * 0.8:.1f} {hy - ry - 4:.1f} {hx + rx + 6:.1f} {hy - 40:.1f} "
            f"{hx + rx + 2:.1f} {hy - 6:.1f} "
            f"C{hx + rx * 0.5:.1f} {hy - 20:.1f} {hx + rx * 0.1:.1f} {hy - 26:.1f} "
            f"{hx - rx * 0.2:.1f} {hy - 20:.1f} "
            f"C{hx - rx * 0.5:.1f} {hy - 16:.1f} {hx - rx * 0.7:.1f} {hy - 10:.1f} "
            f"{hx - rx - 2:.1f} {hy - 4:.1f} Z", col))
        out.append(path(
            f"M{hx + rx * 0.2:.1f} {hy - ry - 2:.1f} "
            f"Q{hx + rx * 0.8:.1f} {hy - 30:.1f} {hx + rx - 2:.1f} {hy - 8:.1f}",
            "none", lighten(col, 1.2), 3.0, 0.5))
    elif style == "hood":
        hood = c.get("hood", c.get("cloak", "#2E8BD0"))
        out.append(path(
            f"M{hx - rx - 16:.1f} {hy - 8:.1f} "
            f"C{hx - rx - 20:.1f} {hy - 50:.1f} {hx - rx * 0.6:.1f} {hy - ry - 18:.1f} "
            f"{hx:.1f} {hy - ry - 18:.1f} "
            f"C{hx + rx * 0.6:.1f} {hy - ry - 18:.1f} {hx + rx + 20:.1f} {hy - 50:.1f} "
            f"{hx + rx + 16:.1f} {hy - 8:.1f} "
            f"C{hx + rx + 6:.1f} {hy - 30:.1f} {hx + rx * 0.4:.1f} {hy - ry + 2:.1f} "
            f"{hx:.1f} {hy - ry + 2:.1f} "
            f"C{hx - rx * 0.4:.1f} {hy - ry + 2:.1f} {hx - rx - 6:.1f} {hy - 30:.1f} "
            f"{hx - rx - 16:.1f} {hy - 8:.1f} Z", hood))
        out.append(path(
            f"M{hx - rx - 12:.1f} {hy - 10:.1f} "
            f"C{hx - rx - 14:.1f} {hy - 44:.1f} {hx - rx * 0.5:.1f} {hy - ry - 10:.1f} "
            f"{hx:.1f} {hy - ry - 10:.1f} "
            f"C{hx + rx * 0.5:.1f} {hy - ry - 10:.1f} {hx + rx + 14:.1f} {hy - 44:.1f} "
            f"{hx + rx + 12:.1f} {hy - 10:.1f}", "none", darken(hood, 0.7), 4.0, 0.7))
    return "".join(out)


# ------------------------------------------------------------------ headwear
def headwear(c: dict, s: dict) -> str:
    typ = c.get("headwear", "none")
    hx, hy = s["hx"], s["head_cy"]
    rx, ry = s["head_rx"], s["head_ry"]
    out = []
    if typ == "explorer":
        col = c.get("hat", "#7A5A34")
        band = c.get("hat_band", "#3E6F4B")
        by = hy - ry + 8
        # brim
        out.append(path(
            f"M{hx - rx - 58:.1f} {by + 6:.1f} "
            f"Q{hx - rx - 26:.1f} {by - 14:.1f} {hx - rx + 4:.1f} {by - 6:.1f} "
            f"L{hx + rx - 4:.1f} {by - 6:.1f} "
            f"Q{hx + rx + 26:.1f} {by - 14:.1f} {hx + rx + 58:.1f} {by + 6:.1f} "
            f"Q{hx + rx + 20:.1f} {by + 24:.1f} {hx + rx - 8:.1f} {by + 16:.1f} "
            f"Q{hx:.1f} {by + 30:.1f} {hx - rx + 8:.1f} {by + 16:.1f} "
            f"Q{hx - rx - 20:.1f} {by + 24:.1f} {hx - rx - 58:.1f} {by + 6:.1f} Z",
            col))
        out.append(path(
            f"M{hx - rx - 46:.1f} {by + 8:.1f} "
            f"Q{hx:.1f} {by + 20:.1f} {hx + rx + 46:.1f} {by + 8:.1f}",
            "none", darken(col), 4.0, 0.55))
        # crown
        out.append(path(
            f"M{hx - rx + 4:.1f} {by - 2:.1f} "
            f"Q{hx - rx - 2:.1f} {by - 52:.1f} {hx - rx + 20:.1f} {by - 62:.1f} "
            f"Q{hx - 18:.1f} {by - 78:.1f} {hx + rx - 20:.1f} {by - 62:.1f} "
            f"Q{hx + rx + 2:.1f} {by - 52:.1f} {hx + rx - 4:.1f} {by - 2:.1f} "
            f"Q{hx:.1f} {by + 8:.1f} {hx - rx + 4:.1f} {by - 2:.1f} Z",
            col))
        out.append(path(
            f"M{hx - rx + 10:.1f} {by - 40:.1f} "
            f"Q{hx:.1f} {by - 58:.1f} {hx + rx - 10:.1f} {by - 40:.1f}",
            "none", lighten(col, 1.18), 4.0, 0.5))
        # band + buckle
        out.append(path(
            f"M{hx - rx + 4:.1f} {by - 18:.1f} "
            f"Q{hx:.1f} {by - 8:.1f} {hx + rx - 4:.1f} {by - 18:.1f} "
            f"L{hx + rx - 4:.1f} {by - 3:.1f} "
            f"Q{hx:.1f} {by + 7:.1f} {hx - rx + 4:.1f} {by - 3:.1f} Z",
            band, None, 0, 0.96))
        out.append(rect(hx - 11, by - 20, 22, 17, 3, "#C9A24B", sw=3))
        out.append(rect(hx - 6, by - 15, 12, 7, 1, "#5A3A1E", sw=1.5))
    elif typ == "bandana":
        col = c.get("bandana", "#D84F6A")
        out.append(path(
            f"M{hx - rx - 4:.1f} {hy - 18:.1f} "
            f"C{hx - rx - 6:.1f} {hy - 52:.1f} {hx - rx * 0.55:.1f} {hy - ry - 6:.1f} "
            f"{hx:.1f} {hy - ry - 6:.1f} "
            f"C{hx + rx * 0.55:.1f} {hy - ry - 6:.1f} {hx + rx + 6:.1f} {hy - 52:.1f} "
            f"{hx + rx + 4:.1f} {hy - 18:.1f} "
            f"C{hx + rx * 0.5:.1f} {hy - 10:.1f} {hx - rx * 0.5:.1f} {hy - 10:.1f} "
            f"{hx - rx - 4:.1f} {hy - 18:.1f} Z", col))
        out.append(path(
            f"M{hx - rx - 2:.1f} {hy - 22:.1f} Q{hx:.1f} {hy - 12:.1f} "
            f"{hx + rx + 2:.1f} {hy - 22:.1f}", "none", darken(col), 3.0, 0.6))
        # knot + tails at the right temple
        kx, ky = hx + rx - 2, hy - 26
        out.append(circle(kx, ky, 9, darken(col), sw=3))
        out.append(path(f"M{kx:.1f} {ky:.1f} Q{kx + 22:.1f} {ky + 12:.1f} "
                        f"{kx + 26:.1f} {ky + 40:.1f} L{kx + 12:.1f} {ky + 34:.1f} "
                        f"Q{kx + 12:.1f} {ky + 16:.1f} {kx - 2:.1f} {ky + 6:.1f} Z",
                        col))
        out.append(path(f"M{kx:.1f} {ky:.1f} Q{kx + 10:.1f} {ky + 26:.1f} "
                        f"{kx + 6:.1f} {ky + 54:.1f} L{kx - 6:.1f} {ky + 44:.1f} "
                        f"Q{kx - 4:.1f} {ky + 22:.1f} {kx - 8:.1f} {ky + 4:.1f} Z",
                        darken(col, 0.9)))
        for i in range(3):
            out.append(circle(kx - 4 + i * 4, ky + 2 + i * 2, 1.6, "#FFF3D6",
                              stroke=None, opacity=0.7))
    elif typ == "cap":
        col = c.get("cap", "#4E6B4A")
        by = hy - ry + 12
        out.append(path(
            f"M{hx - rx - 2:.1f} {by + 2:.1f} "
            f"Q{hx - rx - 4:.1f} {by - 40:.1f} {hx - rx + 18:.1f} {by - 44:.1f} "
            f"Q{hx:.1f} {by - 54:.1f} {hx + rx - 18:.1f} {by - 44:.1f} "
            f"Q{hx + rx + 4:.1f} {by - 40:.1f} {hx + rx + 2:.1f} {by + 2:.1f} "
            f"Q{hx:.1f} {by + 12:.1f} {hx - rx - 2:.1f} {by + 2:.1f} Z", col))
        # short peak
        out.append(path(
            f"M{hx - rx + 4:.1f} {by - 2:.1f} Q{hx + 16:.1f} {by - 10:.1f} "
            f"{hx + rx + 30:.1f} {by + 12:.1f} Q{hx + 20:.1f} {by + 22:.1f} "
            f"{hx - rx + 4:.1f} {by + 4:.1f} Z", darken(col, 0.82)))
        out.append(path(f"M{hx - rx + 8:.1f} {by - 24:.1f} "
                        f"Q{hx:.1f} {by - 36:.1f} {hx + rx - 8:.1f} {by - 24:.1f}",
                        "none", lighten(col, 1.16), 4.0, 0.5))
        out.append(circle(hx, by - 46, 6, darken(col), sw=3))
    elif typ == "beret":
        col = c.get("beret", "#8B3A44")
        by = hy - ry + 20
        out.append(path(
            f"M{hx - rx - 16:.1f} {by - 8:.1f} "
            f"Q{hx - rx - 10:.1f} {by - 40:.1f} {hx + 4:.1f} {by - 42:.1f} "
            f"Q{hx + rx + 16:.1f} {by - 40:.1f} {hx + rx + 14:.1f} {by - 12:.1f} "
            f"Q{hx + rx + 6:.1f} {by + 4:.1f} {hx + 4:.1f} {by + 2:.1f} "
            f"Q{hx - rx - 8:.1f} {by + 4:.1f} {hx - rx - 16:.1f} {by - 8:.1f} Z",
            col))
        out.append(path(f"M{hx - rx - 4:.1f} {by - 2:.1f} "
                        f"Q{hx:.1f} {by + 8:.1f} {hx + rx + 4:.1f} {by - 6:.1f}",
                        "none", darken(col), 4.0, 0.6))
        out.append(circle(hx + 8, by - 42, 6, darken(col), sw=3))
        out.append(path(f"M{hx - rx + 2:.1f} {by - 24:.1f} "
                        f"Q{hx:.1f} {by - 34:.1f} {hx + rx - 6:.1f} {by - 24:.1f}",
                        "none", lighten(col, 1.2), 3.0, 0.5))
    elif typ == "flower_crown":
        out.append(path(
            f"M{hx - rx - 2:.1f} {hy - 26:.1f} "
            f"Q{hx - rx * 0.5:.1f} {hy - ry - 10:.1f} {hx + 2:.1f} {hy - ry - 10:.1f} "
            f"Q{hx + rx * 0.6:.1f} {hy - ry - 8:.1f} {hx + rx + 2:.1f} {hy - 26:.1f}",
            "none", "#4C7A34", 4.0, 0.85))
        cols = c.get("crown_flowers", ["#F2A0BC", "#FFD45E", "#FFF6E4", "#C7A6E8"])
        for i in range(7):
            t = i / 6
            a = math.pi + math.pi * t
            fx = hx + math.cos(a) * (rx + 2)
            fy = hy - 12 + math.sin(a) * (ry - 10)
            pc = cols[i % len(cols)]
            for k in range(5):
                aa = math.tau * k / 5 + i
                out.append(ellipse(fx + math.cos(aa) * 6.5, fy + math.sin(aa) * 5.5,
                                   5.5, 4.2, pc, sw=1.6))
            out.append(circle(fx, fy, 3.0, "#FFD45E", sw=1.4))
    elif typ == "headband":
        col = c.get("headband", "#C9A24B")
        out.append(path(
            f"M{hx - rx - 2:.1f} {hy - 26:.1f} "
            f"Q{hx - rx * 0.5:.1f} {hy - ry - 2:.1f} {hx + 2:.1f} {hy - ry - 2:.1f} "
            f"Q{hx + rx * 0.6:.1f} {hy - ry:.1f} {hx + rx + 2:.1f} {hy - 26:.1f} "
            f"L{hx + rx + 2:.1f} {hy - 14:.1f} "
            f"Q{hx + rx * 0.6:.1f} {hy - ry + 10:.1f} {hx + 2:.1f} {hy - ry + 10:.1f} "
            f"Q{hx - rx * 0.5:.1f} {hy - ry + 10:.1f} {hx - rx - 2:.1f} {hy - 14:.1f} Z",
            col))
        out.append(path(f"M{hx + rx - 4:.1f} {hy - 22:.1f} "
                        f"Q{hx + rx + 30:.1f} {hy - 6:.1f} {hx + rx + 24:.1f} {hy + 30:.1f} "
                        f"L{hx + rx + 12:.1f} {hy + 22:.1f} "
                        f"Q{hx + rx + 16:.1f} {hy - 2:.1f} {hx + rx - 8:.1f} {hy - 14:.1f} Z",
                        darken(col, 0.9)))
    elif typ == "goggles":
        col = c.get("goggle_band", "#4A3220")
        lens = c.get("goggle_lens", "#9FE0E8")
        out.append(path(
            f"M{hx - rx - 2:.1f} {hy - 30:.1f} "
            f"Q{hx:.1f} {hy - 38:.1f} {hx + rx + 2:.1f} {hy - 30:.1f} "
            f"L{hx + rx + 2:.1f} {hy - 18:.1f} "
            f"Q{hx:.1f} {hy - 26:.1f} {hx - rx - 2:.1f} {hy - 18:.1f} Z", col))
        for side in (-1, 1):
            cx = hx + side * 19
            out.append(circle(cx, hy - 32, 13, col, sw=3))
            out.append(circle(cx, hy - 32, 9, lens, sw=2))
            out.append(path(f"M{cx - 5:.1f} {hy - 38:.1f} "
                            f"Q{cx:.1f} {hy - 34:.1f} {cx + 6:.1f} {hy - 39:.1f}",
                            "none", "#FFFFFF", 2.0, 0.75))
        out.append(line(hx - 6, hy - 32, hx + 6, hy - 32, col, 3))
    return "".join(out)


# ------------------------------------------------------------------ back gear
def back_gear(c: dict, s: dict) -> str:
    out = []
    hx = s["hx"]
    sy, wy = s["shoulder_y"], s["waist_y"]
    hip, knee = s["hip_y"], s["knee_y"]
    if c.get("cloak"):
        col = c["cloak"]
        out.append(path(
            f"M{hx - s['sh'] - 6:.1f} {sy + 4:.1f} "
            f"C{hx - s['sh'] - 40:.1f} {sy + 150:.1f} "
            f"{hx - s['hi'] - 54:.1f} {knee - 30:.1f} {hx - s['hi'] - 40:.1f} {knee + 96:.1f} "
            f"Q{hx:.1f} {knee + 128:.1f} {hx + s['hi'] + 40:.1f} {knee + 96:.1f} "
            f"C{hx + s['hi'] + 54:.1f} {knee - 30:.1f} "
            f"{hx + s['sh'] + 40:.1f} {sy + 150:.1f} {hx + s['sh'] + 6:.1f} {sy + 4:.1f} Z",
            col))
        out.append(path(
            f"M{hx - 34:.1f} {sy + 30:.1f} Q{hx - 60:.1f} {knee:.1f} "
            f"{hx - 70:.1f} {knee + 80:.1f}", "none", darken(col), 4.0, 0.45))
        out.append(path(
            f"M{hx + 34:.1f} {sy + 30:.1f} Q{hx + 60:.1f} {knee:.1f} "
            f"{hx + 70:.1f} {knee + 80:.1f}", "none", darken(col), 4.0, 0.45))
    if c.get("pack"):
        col = c.get("pack_col", "#6B4E2E")
        px, py = hx + 4, sy + 46
        pw, ph = 104, 190
        out.append(rect(px - pw / 2, py, pw, ph, 22, col, sw=6))
        out.append(rect(px - pw / 2 + 8, py + 8, pw - 16, ph * 0.42, 16,
                        darken(col), sw=3))
        out.append(rect(px - 40, py + ph - 48, 80, 36, 8, darken(col, 0.9), sw=4))
        out.append(line(px - 36, py + ph - 30, px + 36, py + ph - 30,
                        "#C9A24B", 2.4, 0.6))
        # bedroll
        out.append(rect(px - pw / 2 - 12, py - 24, pw + 24, 32, 14,
                        c.get("bedroll", "#B8483E"), sw=5))
        for i in range(2):
            out.append(ellipse(px - 26 + i * 52, py - 8, 6, 14,
                               darken(c.get("bedroll", "#B8483E"), 0.7),
                               stroke=None, opacity=0.55))
        out.append(circle(px - pw / 2 - 16, py - 8, 7, darken(col), sw=3))
        out.append(circle(px + pw / 2 + 16, py - 8, 7, darken(col), sw=3))
    if c.get("quiver"):
        col = c.get("quiver", "#7A4A28")
        ax, ay = hx + s["sh"] - 18, sy + 20
        bx, by = hx + s["sh"] + 8, sy - 104
        out.append(limb([(ax, ay), (bx, by)], [24, 20], col, sw=5))
        out.append(ellipse(bx, by, 21, 9, darken(col), sw=4))
        for i in range(4):
            ox = bx - 12 + i * 8
            out.append(path(f"M{ox:.1f} {by - 2:.1f} L{ox - 4:.1f} {by - 34:.1f}",
                            "none", "#E8D9B0", 3.0))
            out.append(path(f"M{ox - 4:.1f} {by - 34:.1f} L{ox - 12:.1f} {by - 28:.1f} "
                            f"L{ox - 4:.1f} {by - 22:.1f} L{ox + 2:.1f} {by - 28:.1f} Z",
                            c.get("fletch", "#E8D9B0"), sw=1.6))
    if c.get("staff"):
        col = c.get("staff", "#6B4526")
        ax, ay = hx - s["sh"] - 6, sy + 12
        bx, by = hx - s["sh"] - 54, knee + 150
        out.append(line(ax, ay, bx, by, OUTLINE, 15))
        out.append(line(ax, ay, bx, by, col, 10))
        out.append(line(ax - 2, ay + 4, bx - 2, by + 2, lighten(col, 1.2), 3, 0.5))
        out.append(circle(ax, ay - 6, 13, c.get("staff_gem", "#8DF7FF"), sw=3))
        out.append(circle(ax - 3, ay - 9, 5, "#FFFFFF", stroke=None, opacity=0.7))
        for i in range(3):
            a = -2.4 + i * 0.7
            out.append(ellipse(ax + math.cos(a) * 20, ay - 6 + math.sin(a) * 14,
                               9, 4, "#C9A24B", sw=2))
    if c.get("rope"):
        col = c.get("rope_col", "#D9B36A")
        rx0, ry0 = hx - s["wa"] + 2, wy + 58
        for i in range(3):
            out.append(ellipse(rx0, ry0 + i * 6, 20 - i * 2, 10, "none",
                               col, 5, 0.95))
        out.append(path(f"M{rx0 + 14:.1f} {ry0 + 4:.1f} Q{rx0 + 34:.1f} {ry0 + 22:.1f} "
                        f"{rx0 + 24:.1f} {ry0 + 44:.1f}", "none", col, 5, 0.95))
    return "".join(out)


# ------------------------------------------------------------------ front gear
def front_gear(c: dict, s: dict) -> str:
    out = []
    hx = s["hx"]
    sy, wy = s["shoulder_y"], s["waist_y"]
    # pack straps
    if c.get("pack"):
        col = c.get("strap", "#4A3220")
        for side in (-1, 1):
            x = hx + side * (s["sh"] - 22)
            out.append(path(
                f"M{x:.1f} {sy - 8:.1f} Q{x + side * 6:.1f} {sy + 100:.1f} "
                f"{x - side * 8:.1f} {wy - 24:.1f}", "none", OUTLINE, 12, 0.95))
            out.append(path(
                f"M{x:.1f} {sy - 8:.1f} Q{x + side * 6:.1f} {sy + 100:.1f} "
                f"{x - side * 8:.1f} {wy - 24:.1f}", "none", col, 8, 1.0))
            out.append(rect(x - side * 14 - 7, sy + 92, 14, 12, 3, "#C9A24B", sw=2.2))
    # pendant
    if c.get("pendant"):
        out.append(path(f"M{hx - 26:.1f} {sy - 4:.1f} Q{hx:.1f} {sy + 62:.1f} "
                        f"{hx + 26:.1f} {sy - 4:.1f}", "none", "#C9A24B", 2.6, 0.9))
        out.append(path(f"M{hx:.1f} {sy + 60:.1f} L{hx - 9:.1f} {sy + 74:.1f} "
                        f"L{hx:.1f} {sy + 92:.1f} L{hx + 9:.1f} {sy + 74:.1f} Z",
                        c["pendant"], sw=3))
        out.append(circle(hx, sy + 74, 3.2, "#FFF3C4", stroke=None, opacity=0.85))
    # spectacles
    if c.get("spectacles"):
        ey = s["head_cy"] + 2
        for side in (-1, 1):
            cx = hx + side * 17
            out.append(circle(cx, ey, 13, "none", "#6B4A2A", 3.0, 0.9))
            out.append(circle(cx, ey, 10, "#CFF0FF", None, 0, 0.10))
        out.append(path(f"M{hx - 4:.1f} {ey - 2:.1f} Q{hx:.1f} {ey - 7:.1f} "
                        f"{hx + 4:.1f} {ey - 2:.1f}", "none", "#6B4A2A", 3.0, 0.9))
        out.append(path(f"M{hx - 30:.1f} {ey - 2:.1f} L{hx - s['head_rx'] + 2:.1f} {ey - 8:.1f}",
                        "none", "#6B4A2A", 2.4, 0.8))
        out.append(path(f"M{hx + 30:.1f} {ey - 2:.1f} L{hx + s['head_rx'] - 2:.1f} {ey - 8:.1f}",
                        "none", "#6B4A2A", 2.4, 0.8))
    # herb pouch + sprigs
    if c.get("herbs"):
        px, py = hx - s["wa"] - 2, wy + 16
        out.append(rect(px - 16, py, 34, 40, 8, c.get("herb_pouch", "#7A8F55"), sw=4))
        out.append(path(f"M{px - 10:.1f} {py + 6:.1f} Q{px + 2:.1f} {py - 2:.1f} "
                        f"{px + 14:.1f} {py + 6:.1f}", "none", "#C9A24B", 3.0, 0.7))
        for i in range(3):
            a = -2.2 + i * 0.35
            out.append(path(f"M{px + 4:.1f} {py:.1f} Q{px + 4 + math.cos(a) * 20:.1f} "
                            f"{py + math.sin(a) * 20:.1f} "
                            f"{px + 4 + math.cos(a) * 34:.1f} {py + math.sin(a) * 34:.1f}",
                            "none", "#4C7A34", 2.4, 0.9))
            out.append(ellipse(px + 4 + math.cos(a) * 26, py + math.sin(a) * 26,
                               7, 4, "#6FA24A", sw=1.6))
    # belt tools / rope handled by belt() and back_gear()
    # held items
    for side, pose in ((-1, c.get("pose_l", "down")), (1, c.get("pose_r", "down"))):
        if pose == "down" or pose == "hip":
            continue
        _, _, _, wrist, hand_pos = arm_points(c, s, side, pose)
        hpx, hpy = hand_pos
        if c.get("held") == "map" and side == 1:
            out.append(path(
                f"M{hpx - 56:.1f} {hpy + 2:.1f} L{hpx + 2:.1f} {hpy - 8:.1f} "
                f"L{hpx + 10:.1f} {hpy + 50:.1f} L{hpx - 48:.1f} {hpy + 60:.1f} Z",
                "#F0E2BE", sw=3))
            out.append(path(f"M{hpx - 50:.1f} {hpy + 12:.1f} L{hpx - 2:.1f} {hpy + 3:.1f} "
                            f"M{hpx - 48:.1f} {hpy + 24:.1f} L{hpx:.1f} {hpy + 15:.1f} "
                            f"M{hpx - 46:.1f} {hpy + 36:.1f} L{hpx + 2:.1f} {hpy + 27:.1f} "
                            f"M{hpx - 44:.1f} {hpy + 48:.1f} L{hpx + 4:.1f} {hpy + 39:.1f}",
                            "none", "#B08A52", 2.2, 0.6))
            out.append(path(f"M{hpx + 2:.1f} {hpy - 6:.1f} Q{hpx + 18:.1f} {hpy + 14:.1f} "
                            f"{hpx + 8:.1f} {hpy + 44:.1f}", "none", "#C9433A", 2.4, 0.8))
            out.append(circle(hpx + 12, hpy + 8, 4, "#C9433A", sw=1.6))
            # route marks
            out.append(path(f"M{hpx - 38:.1f} {hpy + 28:.1f} L{hpx - 30:.1f} {hpy + 36:.1f} "
                            f"M{hpx - 30:.1f} {hpy + 28:.1f} L{hpx - 38:.1f} {hpy + 36:.1f}",
                            "none", "#C9433A", 3.0, 0.9))
            out.append(path(f"M{hpx - 20:.1f} {hpy + 42:.1f} Q{hpx - 10:.1f} {hpy + 36:.1f} "
                            f"{hpx - 2:.1f} {hpy + 42:.1f}", "none", "#5A7A4A", 2.0, 0.6))
        elif c.get("held") == "book" and side == 1:
            out.append(path(
                f"M{hpx - 36:.1f} {hpy + 10:.1f} Q{hpx - 18:.1f} {hpy - 2:.1f} "
                f"{hpx:.1f} {hpy + 12:.1f} L{hpx:.1f} {hpy + 54:.1f} "
                f"Q{hpx - 18:.1f} {hpy + 40:.1f} {hpx - 36:.1f} {hpy + 50:.1f} Z",
                "#8B5CC7", sw=3))
            out.append(path(
                f"M{hpx:.1f} {hpy + 12:.1f} Q{hpx + 18:.1f} {hpy - 2:.1f} "
                f"{hpx + 36:.1f} {hpy + 10:.1f} L{hpx + 36:.1f} {hpy + 50:.1f} "
                f"Q{hpx + 18:.1f} {hpy + 40:.1f} {hpx:.1f} {hpy + 54:.1f} Z",
                "#A98FD0", sw=3))
            out.append(path(f"M{hpx:.1f} {hpy + 12:.1f} L{hpx:.1f} {hpy + 54:.1f}",
                            "none", OUTLINE, 3))
            for i in range(3):
                out.append(line(hpx - 30, hpy + 22 + i * 8, hpx - 8,
                                hpy + 16 + i * 8, "#E8D9B0", 2, 0.7))
                out.append(line(hpx + 8, hpy + 16 + i * 8, hpx + 30,
                                hpy + 22 + i * 8, "#E8D9B0", 2, 0.7))
        elif c.get("held") == "wrench" and side == 1:
            out.append(path(
                f"M{hpx - 6:.1f} {hpy + 16:.1f} L{hpx + 14:.1f} {hpy - 44:.1f} "
                f"L{hpx + 26:.1f} {hpy - 40:.1f} L{hpx + 8:.1f} {hpy + 22:.1f} Z",
                "#8A9BA8", sw=3))
            out.append(circle(hpx + 18, hpy - 44, 12, "#8A9BA8", sw=3))
            out.append(path(f"M{hpx + 18:.1f} {hpy - 56:.1f} L{hpx + 18:.1f} {hpy - 40:.1f} "
                            f"M{hpx + 8:.1f} {hpy - 44:.1f} L{hpx + 28:.1f} {hpy - 44:.1f}",
                            "none", "#4A5560", 4, 0.9))
        elif c.get("held") == "whistle" and side == 1:
            out.append(rect(hpx + 10, hpy - 4, 22, 12, 4, "#C9A24B", sw=2.5))
            out.append(circle(hpx + 34, hpy + 2, 6, "#C9A24B", sw=2.5))
            out.append(circle(hpx + 34, hpy + 2, 2.4, "#4A3220", stroke=None))
            out.append(path(f"M{hpx + 12:.1f} {hpy + 8:.1f} Q{hpx + 22:.1f} {hpy + 22:.1f} "
                            f"{hpx + 32:.1f} {hpy + 10:.1f}", "none", "#C9A24B", 2.0, 0.8))
        elif c.get("held") == "spyglass" and side == 1:
            out.append(path(
                f"M{hpx - 12:.1f} {hpy + 12:.1f} L{hpx + 46:.1f} {hpy - 26:.1f} "
                f"L{hpx + 54:.1f} {hpy - 14:.1f} L{hpx - 4:.1f} {hpy + 24:.1f} Z",
                "#B8863E", sw=3))
            out.append(path(f"M{hpx + 36:.1f} {hpy - 20:.1f} L{hpx + 58:.1f} {hpy - 4:.1f} "
                            f"L{hpx + 52:.1f} {hpy + 6:.1f} L{hpx + 30:.1f} {hpy - 10:.1f} Z",
                            "#C9A24B", sw=2.5))
            out.append(circle(hpx + 56, hpy - 30, 7, "#8DF7FF", sw=2.5))
            out.append(circle(hpx + 56, hpy - 30, 2.6, "#FFFFFF", stroke=None, opacity=0.8))
            out.append(line(hpx + 8, hpy + 6, hpx + 18, hpy - 2, "#5A3A1E", 2.0, 0.6))
    return "".join(out)


# ------------------------------------------------------------------ roster
CHARS: list[dict] = [
    {
        "id": "adrian", "height": 1.00,
        "gender": "m", "build": "athletic",
        "skin": "#E8B98E", "hair": "#4A3222", "hair_style": "short",
        "eye": "#3E6F4B", "mouth": "smile",
        "outfit": "vest", "shirt": "#E6D6AE", "sleeve": "#E6D6AE",
        "sleeve_length": "rolled",
        "vest": "#2E7D4F", "pants": "#4A5A6E", "boots": "#5A3820",
        "belt": "#4A3220", "bracers": True, "pendant": "#FFD98A",
        "headwear": "explorer", "hat": "#7A5A34", "hat_band": "#2E7D4F",
        "pack": True, "pack_col": "#6B4E2E", "bedroll": "#C9A24B",
        "pose_l": "hip", "pose_r": "map", "held": "map",
    },
    {
        "id": "ruby", "height": 0.97,
        "gender": "f", "build": "athletic",
        "head_rx": 41, "head_ry": 52,
        "skin": "#C98A63", "hair": "#8A3A2A", "hair_style": "ponytail",
        "eye": "#2E6E8E", "mouth": "smile",
        "outfit": "tunic", "tunic": "#C94F6A", "shirt": "#F0D9C0",
        "sleeve": "#C94F6A", "sleeve_length": "rolled",
        "pants": "#3F5568", "boots": "#4A2E1C", "belt": "#4A3220",
        "satchel": True, "rope": True, "scarf": "#F0D9C0",
        "headwear": "bandana", "bandana": "#D84F6A",
        "pose_l": "hip", "pose_r": "down",
    },
    {
        "id": "kai", "height": 1.03,
        "gender": "m", "build": "slim",
        "head_rx": 42, "head_ry": 53,
        "skin": "#8A5A3C", "hair": "#241A14", "hair_style": "short",
        "eye": "#3A2A1E", "mouth": "soft",
        "outfit": "coat", "coat": "#2E6E9E", "shirt": "#CDBB8E",
        "sleeve": "#2E6E9E", "sleeve_length": "long",
        "pants": "#3A4A5E", "boots": "#4A3420", "belt": "#3A2A1E",
        "scarf": "#E8C15A", "bracers": True,
        "headwear": "goggles", "goggle_band": "#4A3220",
        "goggle_lens": "#9FE0E8",
        "pose_l": "down", "pose_r": "spyglass", "held": "spyglass",
    },
    {
        "id": "aivan", "height": 0.99,
        "gender": "m", "build": "stocky",
        "head_rx": 46, "head_ry": 55,
        "skin": "#D9A06B", "hair": "#3A2A1E", "hair_style": "short",
        "beard": True, "eye": "#4A3220", "mouth": "smile",
        "outfit": "vest", "shirt": "#C7B58A", "sleeve": "#C7B58A",
        "sleeve_length": "rolled",
        "vest": "#3F7A4D", "pants": "#55604E", "boots": "#4E3320",
        "belt": "#4A3220", "bracers": True, "pouches": True,
        "headwear": "cap", "cap": "#4E6B4A",
        "pose_l": "down", "pose_r": "hold_chest", "held": "wrench",
    },
    {
        "id": "dimple", "height": 0.94,
        "gender": "f", "build": "slim",
        "head_rx": 40, "head_ry": 51,
        "skin": "#B97A52", "hair": "#2A1C14", "hair_style": "bun",
        "eye": "#5A3A7A", "mouth": "soft",
        "outfit": "robe", "robe": "#6E4FA0", "robe_front": "#A98FD0",
        "trim": "#E0B85A", "shirt": "#F0E6CF",
        "sleeve": "#6E4FA0", "sleeve_length": "long",
        "pants": "#4A3A5E", "boots": "#4A3220", "belt": "#4A3220",
        "satchel": True, "spectacles": True,
        "headwear": "beret", "beret": "#4A2E5E",
        "pose_l": "down", "pose_r": "hold_chest", "held": "book",
    },
    {
        "id": "flor", "height": 0.96,
        "gender": "f", "build": "athletic",
        "head_rx": 41, "head_ry": 52,
        "skin": "#E0AE86", "hair": "#7A5433", "hair_style": "braid",
        "eye": "#3E7A5A", "mouth": "smile",
        "outfit": "tunic", "tunic": "#3E8F86", "shirt": "#F0E2C8",
        "apron": "#E8D9BC", "sleeve": "#3E8F86", "sleeve_length": "rolled",
        "pants": "#4C5A52", "boots": "#5A3E26", "belt": "#5A3E26",
        "satchel": True, "herbs": True, "herb_pouch": "#7A8F55",
        "headwear": "flower_crown",
        "crown_flowers": ["#F2A0BC", "#FFD45E", "#FFF6E4", "#C7A6E8"],
        "pose_l": "down", "pose_r": "hold_chest",
    },
    {
        "id": "kate", "height": 0.98,
        "gender": "f", "build": "athletic",
        "head_rx": 41, "head_ry": 52,
        "skin": "#F0C6A0", "hair": "#C9772E", "hair_style": "long",
        "eye": "#5A7A2E", "mouth": "smile",
        "outfit": "coat", "coat": "#E08A2E", "shirt": "#E0CDA0",
        "sleeve": "#E08A2E", "sleeve_length": "long",
        "pants": "#3E4E5E", "boots": "#4E3320", "belt": "#4A3220",
        "scarf": "#F2C24E", "satchel": True,
        "headwear": "headband", "headband": "#C9433A",
        "pose_l": "hip", "pose_r": "raised", "held": "whistle",
    },
    {
        "id": "marie", "height": 0.99,
        "gender": "f", "build": "slim",
        "head_rx": 40, "head_ry": 51,
        "skin": "#E8B48A", "hair": "#3A2418", "hair_style": "long",
        "eye": "#4A2E1C", "mouth": "soft",
        "outfit": "coat", "coat": "#B8433E", "shirt": "#DCCB9E",
        "sleeve": "#B8433E", "sleeve_length": "long",
        "pants": "#4A3A34", "boots": "#3E2A1C", "belt": "#4A3220",
        "scarf": "#F0D9A0", "satchel": True,
        "headwear": "beret", "beret": "#6E2E32",
        "pose_l": "down", "pose_r": "map", "held": "map",
    },
]


# ------------------------------------------------------------------ assembly
def draw_character(c: dict, eyes_open: bool = True) -> str:
    s = skeleton(c)
    parts = [
        svg_open(),
        back_gear(c, s),
        hair_back(c, s),
        legs(c, s),
        neck(c, s),
        torso(c, s),
        outfit(c, s),
        collar(c, s),
        belt(c, s),
        head(c, s, eyes_open),
        arm(c, s, -1, c.get("pose_l", "down")),
        arm(c, s, 1, c.get("pose_r", "down")),
        hair_front(c, s),
        headwear(c, s),
        front_gear(c, s),
        svg_close(),
    ]
    return "".join(parts)


def build(out_dir: str = "assets/art/characters/adventurers") -> None:
    os.makedirs(out_dir, exist_ok=True)
    for c in CHARS:
        cid = c["id"]
        with open(os.path.join(out_dir, f"{cid}.svg"), "w", encoding="utf-8") as f:
            f.write(draw_character(c, True))
        with open(os.path.join(out_dir, f"{cid}_blink.svg"), "w", encoding="utf-8") as f:
            f.write(draw_character(c, False))
        print(f"wrote {cid}.svg + {cid}_blink.svg")


def main() -> None:
    build()


if __name__ == "__main__":
    main()
