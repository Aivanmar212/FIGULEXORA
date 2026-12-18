"""
FIGULEXORA — World Map UI asset generator.
Creates wooden plaques, parchment, painted label plates, marker pins and the
small cream icons used by the reconstructed World Map HUD.

Run: python tools/world_map_ui_gen.py
Outputs: assets/art/world_map/ui/*.png
"""
from __future__ import annotations

import math
import os
import random
from PIL import Image, ImageDraw, ImageFilter, ImageChops

OUT = "assets/art/world_map/ui"
S = 4
os.makedirs(OUT, exist_ok=True)


def lerp(a, b, t):
    return tuple(int(a[i] * (1 - t) + b[i] * t) for i in range(3))


def down(img, w, h):
    return img.resize((w, h), Image.Resampling.LANCZOS)


def wavy_line(d, pts, fill, width, wobble=0.0, rnd=None):
    out = []
    for i, (x, y) in enumerate(pts):
        if wobble and rnd:
            y += rnd.uniform(-wobble, wobble)
        out.append((x, y))
    d.line(out, fill=fill, width=width, joint="curve")


# ------------------------------------------------------------------ wood
def make_wood(w, h, base, light, dark, radius=26, grain=1.0, seed=1):
    im = Image.new("RGBA", (w * S, h * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # drop shadow
    d.rounded_rectangle([6 * S, 8 * S, (w - 2) * S, (h - 1) * S],
                        radius=radius * S, fill=(32, 17, 6, 80))
    d.rounded_rectangle([0, 0, w * S - 1, h * S - 1], radius=radius * S,
                        fill=base, outline=dark, width=3 * S)
    # bevel
    d.rounded_rectangle([4 * S, 4 * S, (w - 5) * S, (h - 5) * S],
                        radius=max(4, radius - 4) * S, outline=light, width=2 * S)
    d.rounded_rectangle([8 * S, 8 * S, (w - 9) * S, (h - 9) * S],
                        radius=max(4, radius - 8) * S, outline=dark, width=1 * S)
    rnd = random.Random(seed)
    # long grain
    step = max(7, int(9 * grain))
    y = 12
    while y < h - 12:
        pts = []
        yy = y
        for x in range(10, w - 10, 24):
            yy += rnd.uniform(-1.6, 1.6)
            pts.append((x * S, yy * S))
        a = rnd.randint(22, 55)
        col = light if rnd.random() < 0.55 else dark
        wavy_line(d, pts, (col[0], col[1], col[2], a), max(1, int(S * 0.7)))
        y += step
    # knots
    for i in range(max(1, w // 120)):
        kx = rnd.randint(30, w - 30)
        ky = rnd.randint(18, h - 18)
        for r in range(5, 0, -1):
            d.ellipse([(kx - r * 2) * S, (ky - r) * S, (kx + r * 2) * S, (ky + r) * S],
                      outline=(dark[0], dark[1], dark[2], 55 + r * 8), width=S)
    # top highlight / bottom shade
    d.rounded_rectangle([14 * S, 6 * S, (w - 14) * S, 10 * S],
                        radius=3 * S, fill=(255, 255, 255, 45))
    d.rounded_rectangle([14 * S, (h - 11) * S, (w - 14) * S, (h - 7) * S],
                        radius=3 * S, fill=(20, 10, 4, 55))
    # corner nails
    for nx, ny in [(18, 18), (w - 18, 18), (18, h - 18), (w - 18, h - 18)]:
        d.ellipse([(nx - 4) * S, (ny - 4) * S, (nx + 4) * S, (ny + 4) * S],
                  fill=(208, 172, 98, 235), outline=(82, 55, 28, 255), width=S)
        d.ellipse([(nx - 2) * S, (ny - 3) * S, (nx + 3) * S, (ny + 2) * S],
                  fill=(246, 224, 160, 180))
    return down(im, w, h)


WOOD = (146, 88, 44)
WOOD_LIGHT = (205, 146, 80)
WOOD_DARK = (73, 40, 18)
DARK_WOOD = (96, 55, 29)
DARK_LIGHT = (156, 98, 52)
DARK_DARK = (46, 24, 10)

make_wood(360, 160, WOOD, WOOD_LIGHT, WOOD_DARK, 30, 1.0, 11).save(f"{OUT}/wood_plank.png")
make_wood(360, 160, DARK_WOOD, DARK_LIGHT, DARK_DARK, 26, 1.2, 12).save(f"{OUT}/wood_dark.png")
make_wood(320, 130, WOOD, WOOD_LIGHT, WOOD_DARK, 24, 1.4, 13).save(f"{OUT}/wood_sign.png")

# ------------------------------------------------------------------ parchment
def make_parchment(w, h, seed=21):
    im = Image.new("RGBA", (w * S, h * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([8 * S, 10 * S, (w - 4) * S, (h - 2) * S],
                        radius=20 * S, fill=(67, 42, 19, 70))
    d.rounded_rectangle([0, 0, w * S - 1, h * S - 1], radius=20 * S,
                        fill=(250, 235, 196), outline=(174, 133, 75), width=2 * S)
    d.rounded_rectangle([5 * S, 5 * S, (w - 6) * S, (h - 6) * S],
                        radius=16 * S, outline=(255, 249, 225, 170), width=2 * S)
    d.rounded_rectangle([10 * S, 10 * S, (w - 11) * S, (h - 11) * S],
                        radius=12 * S, outline=(210, 174, 112, 90), width=1 * S)
    rnd = random.Random(seed)
    # fibres / subtle age spots
    for i in range(w * h // 380):
        x = rnd.uniform(12, w - 12)
        y = rnd.uniform(12, h - 12)
        ln = rnd.uniform(3, 14)
        a = rnd.randint(14, 40)
        d.line([(x * S, y * S), ((x + ln) * S, (y + rnd.uniform(-1, 1)) * S)],
               fill=(151, 112, 62, a), width=max(1, S // 2))
    for i in range(w * h // 12000):
        x = rnd.uniform(18, w - 18)
        y = rnd.uniform(18, h - 18)
        r = rnd.uniform(1.0, 2.4)
        d.ellipse([(x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S],
                  fill=(191, 150, 90, 18))
    # warm inner shading
    d.rounded_rectangle([7 * S, 7 * S, (w - 8) * S, (h - 8) * S],
                        radius=14 * S, outline=(120, 82, 40, 50), width=3 * S)
    return down(im, w, h)


make_parchment(520, 300, 21).save(f"{OUT}/parchment.png")

# ------------------------------------------------------------------ painted label plate
def make_label(w, h, seed=31):
    im = Image.new("RGBA", (w * S, h * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([5 * S, 7 * S, (w - 3) * S, (h - 1) * S],
                        radius=14 * S, fill=(44, 26, 10, 75))
    d.rounded_rectangle([0, 0, w * S - 1, h * S - 1], radius=14 * S,
                        fill=(255, 246, 219), outline=(101, 62, 29), width=3 * S)
    d.rounded_rectangle([5 * S, 5 * S, (w - 6) * S, (h - 6) * S],
                        radius=11 * S, outline=(231, 196, 133), width=2 * S)
    rnd = random.Random(seed)
    for i in range(9):
        y = rnd.uniform(14, h - 14)
        d.line([(12 * S, y * S), ((w - 12) * S, (y + rnd.uniform(-1, 1)) * S)],
               fill=(197, 158, 97, rnd.randint(18, 38)), width=max(1, S // 2))
    # nails
    for nx in (14, w - 14):
        d.ellipse([(nx - 3) * S, (h / 2 - 3) * S, (nx + 3) * S, (h / 2 + 3) * S],
                  fill=(197, 159, 89), outline=(91, 57, 27), width=S)
    return down(im, w, h)


make_label(320, 112).save(f"{OUT}/label_plate.png")

# ------------------------------------------------------------------ icons
def icon_canvas(size=128):
    im = Image.new("RGBA", (size * S, size * S), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


def save_icon(im, name, size=128):
    down(im, size, size).save(f"{OUT}/{name}.png")


def star_pts(cx, cy, r_out, r_in, n=5, rot=-math.pi / 2):
    pts = []
    for i in range(n * 2):
        r = r_out if i % 2 == 0 else r_in
        a = rot + math.pi * i / n
        pts.append((cx + math.cos(a) * r, cy + math.sin(a) * r))
    return pts


# gear
im, d = icon_canvas(128)
cx = cy = 64
# eight flat-topped teeth
for i in range(8):
    a = math.tau * i / 8
    half = 0.15
    r_in, r_out = 32, 45
    pts = []
    for r, aa in [(r_in, a - half), (r_out, a - half * 0.72),
                  (r_out, a + half * 0.72), (r_in, a + half)]:
        pts.append((cx + math.cos(aa) * r, cy + math.sin(aa) * r))
    d.polygon([(x * S, y * S) for x, y in pts], fill=(255, 244, 214, 255),
              outline=(70, 41, 18, 255), width=2 * S)
d.ellipse([(cx - 36) * S, (cy - 36) * S, (cx + 36) * S, (cy + 36) * S],
          fill=(255, 244, 214, 255), outline=(70, 41, 18, 255), width=3 * S)
d.arc([(cx - 30) * S, (cy - 32) * S, (cx + 28) * S, (cy + 28) * S],
      200, 330, fill=(255, 255, 255, 170), width=3 * S)
d.ellipse([(cx - 18) * S, (cy - 18) * S, (cx + 18) * S, (cy + 18) * S],
          outline=(211, 163, 82, 255), width=2 * S)
d.ellipse([(cx - 9) * S, (cy - 9) * S, (cx + 9) * S, (cy + 9) * S],
          fill=(146, 88, 44, 255), outline=(70, 41, 18, 255), width=2 * S)
save_icon(im, "icon_gear")

# home
im, d = icon_canvas(128)
d.polygon([(64 * S, 20 * S), (108 * S, 56 * S), (20 * S, 56 * S)],
          fill=(255, 244, 214, 255), outline=(70, 41, 18, 255), width=3 * S)
d.rectangle([30 * S, 54 * S, 98 * S, 104 * S], fill=(255, 244, 214, 255),
            outline=(70, 41 * 1, 18, 255), width=3 * S)
d.rectangle([56 * S, 74 * S, 76 * S, 104 * S], fill=(146, 88, 44, 255),
            outline=(70, 41, 18, 255), width=2 * S)
d.rectangle([38 * S, 66 * S, 51 * S, 79 * S], fill=(120, 200, 220, 255),
            outline=(70, 41, 18, 255), width=2 * S)
d.rectangle([81 * S, 66 * S, 94 * S, 79 * S], fill=(120, 200, 220, 255),
            outline=(70, 41, 18, 255), width=2 * S)
save_icon(im, "icon_home")

# compass rose
im, d = icon_canvas(128)
d.ellipse([10 * S, 10 * S, 118 * S, 118 * S], fill=(255, 244, 214, 255),
          outline=(70, 41, 18, 255), width=3 * S)
d.ellipse([18 * S, 18 * S, 110 * S, 110 * S], outline=(211, 163, 82, 255), width=2 * S)
d.polygon([(x * S, y * S) for x, y in star_pts(64, 64, 39, 12, 4)],
          fill=(212, 154, 62, 255), outline=(70, 41, 18, 255), width=2 * S)
d.ellipse([(58) * S, (58) * S, (70) * S, (70) * S], fill=(146, 88, 44, 255))
save_icon(im, "icon_compass")

# lock
im, d = icon_canvas(128)
d.rounded_rectangle([36 * S, 56 * S, 92 * S, 108 * S], radius=10 * S,
                    fill=(218, 172, 82, 255), outline=(70, 41, 18, 255), width=3 * S)
d.arc([42 * S, 22 * S, 86 * S, 82 * S], 180, 360, fill=(70, 41, 18, 255), width=8 * S)
d.arc([45 * S, 25 * S, 83 * S, 79 * S], 180, 360, fill=(218, 172, 82, 255), width=4 * S)
d.ellipse([(58) * S, (74) * S, (70) * S, (86) * S], fill=(70, 41, 18, 255))
d.rectangle([62 * S, 82 * S, 66 * S, 96 * S], fill=(70, 41, 18, 255))
save_icon(im, "icon_lock")

# check
im, d = icon_canvas(128)
d.ellipse([10 * S, 10 * S, 118 * S, 118 * S], fill=(86, 168, 74, 255),
          outline=(34, 79, 39, 255), width=3 * S)
d.line([(34 * S, 65 * S), (55 * S, 86 * S), (94 * S, 40 * S)],
       fill=(255, 248, 220, 255), width=10 * S, joint="curve")
save_icon(im, "icon_check")

# star (points chip)
im, d = icon_canvas(128)
d.polygon([(x * S, y * S) for x, y in star_pts(64, 64, 46, 19)],
          fill=(255, 197, 61, 255), outline=(122, 74, 20, 255), width=3 * S)
d.polygon([(x * S, y * S) for x, y in star_pts(60, 60, 24, 10)],
          fill=(255, 232, 150, 150))
save_icon(im, "icon_star")

# ------------------------------------------------------------------ marker icons
def draw_plane(d, cx, cy, s=1.0, col=(174, 61, 45)):
    pts = [(-38, 3), (-14, -5), (-2, -30), (9, -30), (5, -6), (36, 4), (36, 12),
           (5, 10), (-1, 27), (-10, 27), (-6, 9), (-38, 11)]
    pts = [(cx + x * s, cy + y * s) for x, y in pts]
    d.polygon([(x * S, y * S) for x, y in pts], fill=col + (255,),
              outline=(70, 41, 18, 255), width=2 * S)
    # windows
    for wx, wy in [(-16, 0), (-8, 0), (0, 0)]:
        d.ellipse([(cx + wx * s - 2 * s) * S, (cy + wy * s - 2 * s) * S,
                   (cx + wx * s + 2 * s) * S, (cy + wy * s + 2 * s) * S],
                  fill=(255, 244, 214, 255))
    # propeller
    d.line([(cx - 39 * s) * S, (cy + 2 * s) * S, (cx - 39 * s) * S, (cy - 16 * s) * S],
           fill=(70, 41, 18, 255), width=3 * S)


def draw_book(d, cx, cy, s=1.0):
    """Open storybook — the CHAPTER 1 / opening-story emblem (not a game pin)."""
    cover = (94, 62, 34)
    cover_edge = (70, 41, 18)
    page = (255, 248, 230)
    page_sh = (238, 226, 200)
    ink = (94, 62, 34)
    ribbon = (198, 76, 56)
    gold = (214, 171, 106)

    def P(x, y):
        return ((cx + x * s) * S, (cy + y * s) * S)

    # leather cover (single bulging rounded rect behind the pages)
    d.rounded_rectangle([P(-46, -20)[0], P(-46, -20)[1], P(46, 32)[0], P(46, 32)[1]],
                        radius=7 * s * S, fill=cover, outline=cover_edge, width=3 * S)
    # left and right page blocks
    d.rounded_rectangle([P(-39, -15)[0], P(-39, -15)[1], P(-2, 26)[0], P(-2, 26)[1]],
                        radius=4 * s * S, fill=page, outline=cover_edge, width=2 * S)
    d.rounded_rectangle([P(2, -15)[0], P(2, -15)[1], P(39, 26)[0], P(39, 26)[1]],
                        radius=4 * s * S, fill=page_sh, outline=cover_edge, width=2 * S)
    # spine
    d.line([P(0, -15), P(0, 26)], fill=cover_edge, width=3 * S)
    # page lines
    for ly in (-6, 4, 14):
        d.line([P(-33, ly), P(-9, ly)], fill=ink, width=2 * S)
        d.line([P(9, ly), P(33, ly)], fill=ink, width=2 * S)
    # gold bookmark ribbon hanging from the bottom of the spine
    d.polygon([P(-5, 22), P(5, 22), P(5, 40), P(0, 34), P(-5, 40)],
              fill=ribbon, outline=cover_edge, width=2 * S)
    # gold corner studs on the cover
    for sx in (-42, 38):
        for sy in (-13, 25):
            d.ellipse([P(sx, sy - 3)[0], P(sx, sy - 3)[1], P(sx + 5, sy + 2)[0], P(sx + 5, sy + 2)[1]],
                      fill=gold, outline=cover_edge, width=S)


def draw_leaf(d, cx, cy, s=1.0):
    green = (65, 146, 66)
    left, right = [], []
    for i in range(25):
        t = i / 24
        y = cy - 40 + 80 * t
        hw = (math.sin(math.pi * t) ** 0.8) * 27
        cxx = cx + 5 * math.sin(math.pi * t)
        left.append((cxx - hw, y))
        right.append((cxx + hw, y))
    pts = left + right[::-1]
    d.polygon([(x * S, y * S) for x, y in pts], fill=green + (255,),
              outline=(30, 75, 36, 255), width=2 * S)
    # central vein
    vein = [(cx + 5 * math.sin(math.pi * (i / 16)) - 3, cy - 37 + 74 * (i / 16)) for i in range(17)]
    d.line([(x * S, y * S) for x, y in vein], fill=(31, 83, 40, 255), width=3 * S)
    for i in range(4):
        t = 0.22 + i * 0.18
        bx = cx + 5 * math.sin(math.pi * t) - 3
        by = cy - 37 + 74 * t
        span = (math.sin(math.pi * t) ** 0.8) * 22
        d.line([(bx * S, by * S), ((bx + span) * S, ((by - 12) * S))],
               fill=(31, 83, 40, 255), width=2 * S)
        d.line([(bx * S, by * S), ((bx - span) * S, ((by - 12) * S))],
               fill=(31, 83, 40, 255), width=2 * S)
    d.ellipse([(cx - 15) * S, (cy - 26) * S, (cx + 2) * S, (cy - 7) * S],
              fill=(139, 204, 96, 100))


def draw_wave(d, cx, cy, s=1.0):
    blue = (38, 142, 191)
    for i, yy in enumerate((-18, 2, 22)):
        pts = []
        for k in range(9):
            x = cx - 38 + k * 9.5
            y = cy + yy + math.sin(k * 1.15 + i) * 6
            pts.append((x * s, y * s))
        d.line([(x * S, y * S) for x, y in pts], fill=blue + (255,),
               width=6 * S, joint="curve")
    # crest
    d.ellipse([(cx - 4 * s) * S, (cy - 32 * s) * S, (cx + 22 * s) * S, (cy - 12 * s) * S],
              fill=(120, 218, 232, 255), outline=(38, 142, 191, 255), width=2 * S)


def draw_wrench(d, cx, cy, s=1.0):
    col = (208, 112, 43)
    # handle
    d.line([(cx - 28 * s) * S, (cy + 30 * s) * S, (cx + 18 * s) * S, (cy - 22 * s) * S],
           fill=col + (255,), width=12 * S)
    d.line([(cx - 28 * s) * S, (cy + 30 * s) * S, (cx + 18 * s) * S, (cy - 22 * s) * S],
           fill=(70, 41, 18, 255), width=16 * S)
    d.line([(cx - 28 * s) * S, (cy + 30 * s) * S, (cx + 18 * s) * S, (cy - 22 * s) * S],
           fill=col + (255,), width=11 * S)
    # open head
    d.ellipse([(cx + 8 * s) * S, (cy - 38 * s) * S, (cx + 42 * s) * S, (cy - 4 * s) * S],
              fill=col + (255,), outline=(70, 41, 18, 255), width=3 * S)
    d.rectangle([(cx + 20 * s) * S, (cy - 44 * s) * S, (cx + 32 * s) * S, (cy - 18 * s) * S],
                fill=(255, 244, 214, 255))
    d.ellipse([(cx - 42 * s) * S, (cy + 18 * s) * S, (cx - 18 * s) * S, (cy + 42 * s) * S],
              fill=col + (255,), outline=(70, 41, 18, 255), width=3 * S)
    d.rectangle([(cx - 40 * s) * S, (cy + 20 * s) * S, (cx - 20 * s) * S, (cy + 34 * s) * S],
                fill=(255, 244, 214, 255))


def draw_star(d, cx, cy, s=1.0):
    d.polygon([(x * S, y * S) for x, y in star_pts(cx, cy, 42 * s, 18 * s)],
              fill=(255, 197, 61, 255), outline=(122, 74, 20, 255), width=3 * S)
    d.polygon([(x * S, y * S) for x, y in star_pts(cx - 2 * s, cy - 3 * s, 22 * s, 9 * s)],
              fill=(255, 232, 150, 120))


def draw_house(d, cx, cy, s=1.0):
    # All coordinates are logical (192px canvas) and must be scaled by S like
    # the other marker icons; forgetting the scale drew the house into the
    # top-left corner of the pin.
    def pt(x, y):
        return ((cx + x * s) * S, (cy + y * s) * S)

    d.polygon([pt(0, -38), pt(38, -8), pt(-38, -8)],
              fill=(198, 76, 56, 255), outline=(70, 41, 18, 255), width=3 * S)
    d.rectangle([pt(-30, -8)[0], pt(0, -8)[1], pt(30, 34)[0], pt(0, 34)[1]],
                fill=(255, 244, 214, 255), outline=(70, 41, 18, 255), width=3 * S)
    d.rectangle([pt(-8, 8)[0], pt(0, 8)[1], pt(8, 34)[0], pt(0, 34)[1]],
                fill=(126, 80, 40, 255), outline=(70, 41, 18, 255), width=2 * S)
    for wx in (-20, 12):
        d.rectangle([pt(wx, -2)[0], pt(0, -2)[1], pt(wx + 10, 10)[0], pt(0, 10)[1]],
                    fill=(120, 200, 220, 255), outline=(70, 41, 18, 255), width=2 * S)


def make_pin(name, icon_fn, accent):
    size = 192
    im = Image.new("RGBA", (size * S, size * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cx = cy = size / 2
    # shadow
    d.ellipse([(cx - 82) * S, (cy - 72) * S, (cx + 86) * S, (cy + 92) * S],
              fill=(31, 22, 10, 70))
    # wooden ring
    d.ellipse([(cx - 88) * S, (cy - 88) * S, (cx + 88) * S, (cy + 88) * S],
              fill=(104, 60, 31, 255), outline=(54, 29, 12, 255), width=4 * S)
    d.ellipse([(cx - 82) * S, (cy - 82) * S, (cx + 82) * S, (cy + 82) * S],
              fill=(229, 177, 88, 255), outline=(112, 64, 28, 255), width=3 * S)
    # cream face
    d.ellipse([(cx - 72) * S, (cy - 72) * S, (cx + 72) * S, (cy + 72) * S],
              fill=(255, 247, 222, 255), outline=(255, 255, 255, 210), width=3 * S)
    d.ellipse([(cx - 66) * S, (cy - 66) * S, (cx + 66) * S, (cy + 66) * S],
              outline=(214, 171, 106, 200), width=2 * S)
    # soft top highlight
    d.arc([(cx - 64) * S, (cy - 68) * S, (cx + 64) * S, (cy + 60) * S],
          200, 340, fill=(255, 255, 255, 160), width=3 * S)
    # wooden grain nicks on the ring
    rnd = random.Random(abs(hash(name)) & 0xFFFF)
    for i in range(9):
        a = rnd.uniform(0, math.tau)
        r0, r1 = 76, 84
        d.line([(cx + math.cos(a) * r0) * S, (cy + math.sin(a) * r0) * S,
                (cx + math.cos(a) * r1) * S, (cy + math.sin(a) * r1) * S],
               fill=(83, 45, 20, 120), width=S)
    # icon
    icon_fn(d, cx, cy, 1.0)
    down(im, size, size).save(f"{OUT}/pin_{name}.png")


make_pin("crash", draw_book, (94, 62, 34))
make_pin("simile", draw_leaf, (65, 146, 66))
make_pin("metaphor", draw_wave, (38, 142, 191))
make_pin("personification", draw_wrench, (208, 112, 43))
make_pin("mastery", draw_star, (255, 197, 61))
make_pin("home", draw_house, (198, 76, 56))

print("wrote UI assets to", OUT)
