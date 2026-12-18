"""
FIGULEXORA - World Map illustrated background generator.
Creates a high-resolution tropical adventure-map illustration in the spirit of
the client reference: multiple lush islands, a prominent winding river, layered
jungle vegetation, wooden landmarks and warm storybook lighting.

Outputs (1920x1080):
  assets/art/world_map/world_map_illustrated.png
Run: python tools/world_map_art_gen.py
"""
from __future__ import annotations

import math
import random
from PIL import Image, ImageDraw, ImageFilter, ImageChops, ImageEnhance

W, H = 1920, 1080
S = 2
CW, CH = W * S, H * S
OUT = "assets/art/world_map/world_map_illustrated.png"

# ---------------------------------------------------------------- palette
SEA_TOP = (126, 226, 245)
SEA_MID = (31, 166, 216)
SEA_DEEP = (8, 101, 170)
SHALLOW = (120, 236, 238)
SHALLOW_LIGHT = (186, 250, 246)
SAND = (247, 219, 150)
SAND_DARK = (204, 169, 99)
GRASS = (104, 186, 78)
GRASS_LIGHT = (137, 212, 101)
GRASS_DARK = (51, 129, 66)
JUNGLE = (40, 105, 56)
JUNGLE_DARK = (25, 74, 45)
JUNGLE_LIGHT = (112, 198, 86)
TRUNK = (109, 70, 38)
TRUNK_DARK = (73, 45, 24)
WOOD = (139, 84, 42)
WOOD_LIGHT = (193, 129, 68)
WOOD_DARK = (76, 42, 19)
CREAM = (255, 244, 214)
PARCH = (248, 232, 190)
INK = (61, 36, 18)
STONE = (143, 148, 146)
STONE_LIGHT = (188, 192, 186)
STONE_DARK = (91, 98, 101)

def C(rgb, a=255):
    return (rgb[0], rgb[1], rgb[2], a)

def blend(c1, c2, t):
    return tuple(int(c1[i] * (1 - t) + c2[i] * t) for i in range(3))

def sc(v: float) -> int:
    return int(round(v * S))

def pt(x, y):
    return (x * S, y * S)

def poly(d: ImageDraw.ImageDraw, pts, fill=None, outline=None, width=1):
    d.polygon([pt(x, y) for x, y in pts], fill=fill, outline=outline, width=sc(width) if width else 1)

def line(d, pts, fill, width=2, joint="curve"):
    d.line([pt(x, y) for x, y in pts], fill=fill, width=sc(width), joint=joint)

def ellipse(d, cx, cy, rx, ry, fill=None, outline=None, width=1):
    d.ellipse([sc(cx - rx), sc(cy - ry), sc(cx + rx), sc(cy + ry)], fill=fill,
              outline=outline, width=sc(width) if width else 1)

def rectangle(d, x0, y0, x1, y1, fill=None, outline=None, width=1, radius=0):
    box = [sc(x0), sc(y0), sc(x1), sc(y1)]
    if radius > 0:
        d.rounded_rectangle(box, radius=sc(radius), fill=fill, outline=outline,
                            width=sc(width) if width else 1)
    else:
        d.rectangle(box, fill=fill, outline=outline, width=sc(width) if width else 1)

def arc(d, cx, cy, rx, ry, start, end, fill, width=2):
    d.arc([sc(cx - rx), sc(cy - ry), sc(cx + rx), sc(cy + ry)], start, end,
          fill=fill, width=sc(width))

# ---------------------------------------------------------------- geometry
def blob(cx, cy, rx, ry, seed, irregularity=0.16, n=96, harmonics=5):
    rnd = random.Random(seed)
    hs = [(rnd.uniform(2.0, 5.5), rnd.uniform(0.0, math.tau), rnd.uniform(0.45, 1.0))
          for _ in range(harmonics)]
    norm = sum(h[2] for h in hs)
    pts = []
    for i in range(n):
        t = math.tau * i / n
        r = 1.0 + irregularity * sum(a * math.sin(f * t + p) for f, p, a in hs) / norm
        pts.append((cx + math.cos(t) * rx * r, cy + math.sin(t) * ry * r))
    return pts

def grow(pts, d):
    cx = sum(p[0] for p in pts) / len(pts)
    cy = sum(p[1] for p in pts) / len(pts)
    out = []
    for x, y in pts:
        dx, dy = x - cx, y - cy
        l = max(0.001, math.hypot(dx, dy))
        out.append((x + dx / l * d, y + dy / l * d))
    return out

def centroid(pts):
    return (sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts))

def catmull_rom(points, samples_per_seg=28):
    pts = [points[0]] + list(points) + [points[-1]]
    out = []
    for i in range(len(pts) - 3):
        p0, p1, p2, p3 = pts[i], pts[i + 1], pts[i + 2], pts[i + 3]
        for j in range(samples_per_seg):
            t = j / samples_per_seg
            t2, t3 = t * t, t * t * t
            x = 0.5 * ((2 * p1[0]) + (-p0[0] + p2[0]) * t +
                       (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * t2 +
                       (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * t3)
            y = 0.5 * ((2 * p1[1]) + (-p0[1] + p2[1]) * t +
                       (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * t2 +
                       (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * t3)
            out.append((x, y))
    return out

def normals(pts):
    out = []
    n = len(pts)
    for i in range(n):
        a = pts[max(0, i - 2)]
        b = pts[min(n - 1, i + 2)]
        dx, dy = b[0] - a[0], b[1] - a[1]
        l = max(0.001, math.hypot(dx, dy))
        out.append((-dy / l, dx / l))
    return out

def offset_path(pts, d):
    ns = normals(pts)
    return [(x + nx * d, y + ny * d) for (x, y), (nx, ny) in zip(pts, ns)]

# ---------------------------------------------------------------- canvas
base = Image.new("RGB", (CW, CH), SEA_MID)
d = ImageDraw.Draw(base)

def gradient_rect(img, box, top, bottom, horizontal=False):
    x0, y0, x1, y1 = box
    w, h = max(1, x1 - x0), max(1, y1 - y0)
    grad = Image.new("RGB", (w, h))
    gd = ImageDraw.Draw(grad)
    if horizontal:
        for x in range(w):
            gd.line([(x, 0), (x, h)], fill=blend(top, bottom, x / max(1, w - 1)))
    else:
        for y in range(h):
            gd.line([(0, y), (w, y)], fill=blend(top, bottom, y / max(1, h - 1)))
    img.paste(grad, (x0, y0))

# Sky + sea depth
gradient_rect(base, (0, 0, CW, sc(330)), (117, 207, 240), (218, 244, 252))
gradient_rect(base, (0, sc(300), CW, CH), SEA_TOP, SEA_DEEP)
d = ImageDraw.Draw(base)

# ---------------------------------------------------------------- distant sky
sky = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
sd = ImageDraw.Draw(sky)
# soft sun haze
for i in range(18, 0, -1):
    ellipse(sd, 1550, 120, 210 + i * 18, 150 + i * 12, fill=(255, 249, 214, 4))
# clouds
rnd = random.Random(31)
for i in range(14):
    cx = rnd.uniform(80, 1840)
    cy = rnd.uniform(40, 240)
    scale = rnd.uniform(0.55, 1.25)
    for k in range(7):
        ox = rnd.uniform(-80, 80) * scale
        oy = rnd.uniform(-16, 16) * scale
        rx = rnd.uniform(40, 90) * scale
        ry = rnd.uniform(16, 32) * scale
        ellipse(sd, cx + ox, cy + oy, rx, ry, fill=(255, 255, 255, rnd.randint(80, 135)))
sky = sky.filter(ImageFilter.GaussianBlur(sc(5)))
base = Image.alpha_composite(base.convert("RGBA"), sky)
d = ImageDraw.Draw(base)

# distant mountain ranges (3 layers)
def mountain_layer(draw, pts, fill, shade, snow=False, snowline=0.45):
    poly(draw, pts, fill=fill)
    # shaded right faces
    for i in range(0, len(pts) - 1):
        x0, y0 = pts[i]
        x1, y1 = pts[i + 1]
        if y1 > y0:
            poly(draw, [(x0, y0), (x1, y1), (x1, max(y0, y1) + 20), (x0, y0 + 20)],
                 fill=shade)
    if snow:
        for i in range(0, len(pts) - 1):
            x0, y0 = pts[i]
            if y0 < min(p[1] for p in pts) + (max(p[1] for p in pts) - min(p[1] for p in pts)) * snowline:
                poly(draw, [(x0, y0), ((x0 + pts[i + 1][0]) / 2, (y0 + pts[i + 1][1]) / 2 + 16),
                            (x0 + 18, y0 + 30), (x0 - 8, y0 + 26)], fill=(245, 250, 252))

mountains = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
md = ImageDraw.Draw(mountains)
# far range
far = [(-40, 330), (80, 245), (180, 300), (290, 205), (410, 292), (520, 228),
       (650, 305), (760, 235), (890, 300), (1010, 250), (1130, 315), (1240, 240),
       (1370, 300), (1490, 220), (1620, 300), (1740, 238), (1880, 305), (1960, 260),
       (1960, 380), (-40, 380)]
poly(md, far, fill=(121, 171, 184, 255))
for i in range(0, len(far) - 1):
    x0, y0 = far[i]
    x1, y1 = far[i + 1]
    if y1 > y0:
        poly(md, [(x0, y0), (x1, y1), (x1, 380), (x0, 380)], fill=(92, 143, 159, 255))
# haze
mountains = mountains.filter(ImageFilter.GaussianBlur(sc(1.4)))
base = Image.alpha_composite(base, mountains)
d = ImageDraw.Draw(base)

mountains2 = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
md = ImageDraw.Draw(mountains2)
mid = [(-40, 340), (100, 285), (220, 330), (340, 260), (460, 332), (600, 275),
       (740, 336), (880, 278), (1020, 334), (1160, 286), (1300, 342), (1440, 282),
       (1580, 336), (1720, 280), (1860, 335), (1960, 300), (1960, 400), (-40, 400)]
poly(md, mid, fill=(78, 137, 132, 255))
for i in range(0, len(mid) - 1):
    x0, y0 = mid[i]
    x1, y1 = mid[i + 1]
    if y1 > y0:
        poly(md, [(x0, y0), (x1, y1), (x1, 400), (x0, 400)], fill=(57, 111, 111, 255))
mountains2 = mountains2.filter(ImageFilter.GaussianBlur(sc(1.0)))
base = Image.alpha_composite(base, mountains2)
d = ImageDraw.Draw(base)

# distant jungle treeline
treeline = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
td = ImageDraw.Draw(treeline)
rnd = random.Random(77)
x = -30
while x < W + 40:
    r = rnd.uniform(22, 46)
    y = 326 + rnd.uniform(-16, 12)
    ellipse(td, x, y, r, r * rnd.uniform(0.65, 0.9), fill=(46, 106, 86, 255))
    x += r * rnd.uniform(0.7, 1.2)
treeline = treeline.filter(ImageFilter.GaussianBlur(sc(1.2)))
base = Image.alpha_composite(base, treeline)
d = ImageDraw.Draw(base)

# hazy jungle highlands framing the horizon
highlands = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
hd = ImageDraw.Draw(highlands)
for cx, cy, rx, ry, col in [
    (170, 360, 330, 110, (64, 132, 86, 255)),
    (240, 340, 230, 100, (74, 146, 91, 255)),
    (1480, 345, 360, 120, (60, 126, 83, 255)),
    (1580, 330, 260, 100, (72, 141, 89, 255)),
    (760, 350, 220, 90, (57, 121, 82, 255)),
]:
    b = blob(cx, cy, rx, ry, int(cx + cy), 0.12)
    poly(hd, b, fill=col)
    top = [(x - 2, y - 5) for x, y in grow(blob(cx - 8, cy - 9, rx * 0.9, ry * 0.8, int(cx + cy) + 1, 0.12), 0)]
    poly(hd, top, fill=(col[0] + 16, col[1] + 18, col[2] + 12, 255))
    rnd2 = random.Random(int(cx))
    for i in range(28):
        tx = cx + rnd2.uniform(-rx * 0.9, rx * 0.9)
        ty = cy + rnd2.uniform(-ry * 0.55, ry * 0.5)
        ellipse(hd, tx, ty, rnd2.uniform(8, 22), rnd2.uniform(6, 14),
                fill=(46, 105, 70, 80))
highlands = highlands.filter(ImageFilter.GaussianBlur(sc(2)))
base = Image.alpha_composite(base, highlands)
d = ImageDraw.Draw(base)

# ocean bands / waves
ocean = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
od = ImageDraw.Draw(ocean)
rnd = random.Random(101)
for i in range(90):
    y = rnd.uniform(330, 1070)
    x = rnd.uniform(-100, 1920)
    ln = rnd.uniform(50, 240)
    a = int(18 + 26 * (y / 1080))
    line(od, [(x, y), (x + ln * 0.35, y - rnd.uniform(2, 5)), (x + ln, y)],
         fill=(225, 250, 255, a), width=rnd.uniform(1.2, 3.0))
# sparkles
for i in range(260):
    x = rnd.uniform(0, 1920)
    y = rnd.uniform(320, 1080)
    a = rnd.randint(40, 110)
    r = rnd.uniform(0.6, 1.8)
    ellipse(od, x, y, r, r, fill=(235, 252, 255, a))
base = Image.alpha_composite(base, ocean)
d = ImageDraw.Draw(base)

# ---------------------------------------------------------------- island definitions
# Reference geography: one sprawling island. The western/northern landmass
# carries the crash site, the jungle camp and the waterfall highland; a wide bay
# sits centre-right with the river home; the eastern landmass carries the
# mastery monument, the repair site and the home cottage.
main_blobs = [
    blob(490, 480, 440, 185, 11, 0.13),
    blob(370, 650, 350, 235, 12, 0.15),
    blob(360, 880, 430, 235, 13, 0.14),
    blob(700, 800, 320, 245, 14, 0.15),
    # north-centre highland that holds the waterfall and jungle camp
    blob(880, 455, 330, 150, 15, 0.13),
    blob(1050, 500, 190, 120, 16, 0.15),
    # central jungle land between the two channels
    blob(1075, 800, 190, 200, 17, 0.16),
]
right_blobs = [
    blob(1630, 460, 340, 195, 21, 0.13),
    blob(1560, 660, 280, 220, 22, 0.14),
    blob(1780, 645, 200, 195, 23, 0.15),
]
home_blobs = [
    blob(1750, 875, 300, 180, 31, 0.14),
    blob(1470, 900, 180, 140, 32, 0.15),
]
islet_blobs = [
    blob(1135, 730, 52, 40, 42, 0.2),
    blob(1330, 900, 58, 44, 43, 0.2),
    blob(1290, 505, 44, 32, 44, 0.2),
    blob(1120, 1010, 62, 40, 46, 0.2),
    blob(120, 850, 54, 34, 45, 0.2),
    # rocky islets breaking up the lagoon surface
    blob(1046, 602, 36, 26, 47, 0.24),
    blob(1352, 686, 30, 22, 48, 0.26),
    blob(1176, 692, 24, 18, 49, 0.28),
]
groups = [main_blobs, right_blobs, home_blobs, islet_blobs]

# Build land mask at logical resolution for placement checks.
mask_img = Image.new("L", (W, H), 0)
md = ImageDraw.Draw(mask_img)
for group in groups:
    for b in group:
        md.polygon(b, fill=255)

# River path (authored composition): a spring lake in the highlands, then a
# winding channel that separates the main island from the eastern islands.
# The spring-fed river falls from the highland at the top centre, bends west
# around the crash-site ridge, then runs south between the central jungle and
# the bay. Two more channels flank the eastern settlement so the water reads as
# a connected river system instead of one decorative stripe.
river_ctrl = [(948, 322), (978, 378), (988, 432), (966, 486), (926, 532),
              (886, 578), (862, 632), (866, 694), (896, 750), (934, 806),
              (958, 874), (972, 946), (978, 1020), (982, 1085)]
river = catmull_rom(river_ctrl, 26)
# the river widens into a lagoon below the river home, then rejoins the sea
bay_ctrl = [(984, 520), (1060, 468), (1160, 456), (1258, 468), (1346, 500),
            (1406, 552), (1444, 630), (1416, 700), (1346, 760), (1246, 782),
            (1146, 750), (1064, 690), (1014, 620), (986, 560)]
bay = catmull_rom(bay_ctrl, 20)
bay = bay + [bay[0]]
east_ctrl = [(1356, 664), (1402, 716), (1420, 784), (1412, 850), (1440, 916),
             (1486, 980), (1518, 1044), (1530, 1085)]
east_channel = catmull_rom(east_ctrl, 22)
# a land tongue under the river home keeps the house on the north shore
main_blobs.append(blob(1218, 452, 156, 62, 19, 0.16))
md.polygon(blob(1218, 452, 156, 62, 19, 0.16), fill=255)

# Avoid vegetation in river
river_mask = Image.new("L", (W, H), 0)
rd = ImageDraw.Draw(river_mask)
rd.line(river, fill=255, width=168, joint="curve")
rd.line(east_channel, fill=255, width=118, joint="curve")
rd.polygon([(int(x), int(y)) for x, y in bay], fill=255)

# Landmark clearings / positions
LANDMARKS = {
    "crash": (505, 470),
    "simile": (790, 505),
    "metaphor": (1205, 470),
    "personification": (1520, 608),
    "mastery": (1532, 432),
    "home": (1730, 795),
}
clearings = {
    "crash": (505, 470, 142, 98),
    "simile": (790, 505, 132, 92),
    "metaphor": (1205, 470, 130, 88),
    "personification": (1520, 608, 150, 98),
    "mastery": (1532, 432, 126, 88),
    "home": (1730, 795, 138, 94),
}
clear_mask = Image.new("L", (W, H), 0)
cd = ImageDraw.Draw(clear_mask)
for cx, cy, rx, ry in clearings.values():
    cd.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=255)

# Tree canopies overhang much further than the visible glade. Block them from a
# wider ring so labels and landmark silhouettes stay readable.
tree_clear_mask = Image.new("L", (W, H), 0)
tcd = ImageDraw.Draw(tree_clear_mask)
for cx, cy, rx, ry in clearings.values():
    tcd.ellipse([cx - rx - 45, cy - ry - 32, cx + rx + 45, cy + ry + 32], fill=255)

# ---------------------------------------------------------------- island layers
def draw_group_layers(draw, group, grow_shadow=26, grow_shallow=20, grow_sand=8, inset_grass=16):
    # deep water shadow
    for b in group:
        poly(draw, [(x + 4, y + 15) for x, y in grow(b, grow_shadow)], fill=(8, 67, 111, 90))
    # shallow shelf
    for b in group:
        poly(draw, grow(b, grow_shallow + 12), fill=C((100, 214, 226), 210))
    for b in group:
        poly(draw, grow(b, grow_shallow + 4), fill=C((144, 233, 235), 235))
    # wet sand / beach
    for b in group:
        poly(draw, grow(b, grow_sand + 3), fill=C(SAND_DARK, 255))
    for b in group:
        poly(draw, grow(b, grow_sand - 2), fill=C(SAND, 255))
    # grass edge + fill
    for b in group:
        poly(draw, grow(b, -inset_grass + 8), fill=C((63, 135, 62), 255))
    for b in group:
        poly(draw, grow(b, -inset_grass), fill=C(GRASS, 255))

islands_layer = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
idraw = ImageDraw.Draw(islands_layer)
all_blobs = [b for g in groups for b in g]
# Draw every island in shared passes so overlapping landmasses never paint a
# shallow-water ring or beach across a neighbour's jungle.
for b in all_blobs:
    poly(idraw, [(x + 4, y + 15) for x, y in grow(b, 26)], fill=(8, 67, 111, 90))
for b in all_blobs:
    poly(idraw, grow(b, 32), fill=C((100, 214, 226), 210))
for b in all_blobs:
    poly(idraw, grow(b, 24), fill=C((144, 233, 235), 235))
for b in all_blobs:
    poly(idraw, grow(b, 11), fill=C(SAND_DARK, 255))
for b in all_blobs:
    poly(idraw, grow(b, 6), fill=C(SAND, 255))
for b in all_blobs:
    poly(idraw, grow(b, -8), fill=C((63, 135, 62), 255))
for b in all_blobs:
    poly(idraw, grow(b, -16), fill=C(GRASS, 255))
islands_layer = islands_layer.filter(ImageFilter.GaussianBlur(sc(0.4)))
base = Image.alpha_composite(base.convert("RGBA"), islands_layer)
d = ImageDraw.Draw(base)

# soft shoreline foam around the outer coast only (mask-based, so inland
# overlaps stay clean)
shore_full = mask_img.resize((CW, CH), Image.Resampling.NEAREST)
foam_edge = ImageChops.subtract(shore_full.filter(ImageFilter.MaxFilter(13)), shore_full)
foam_edge = foam_edge.filter(ImageFilter.GaussianBlur(sc(1.4)))
foam_rgba = Image.new("RGBA", (CW, CH), (250, 255, 255, 0))
foam_rgba.putalpha(foam_edge.point(lambda v: int(v * 0.60)))
base = Image.alpha_composite(base, foam_rgba)
d = ImageDraw.Draw(base)

# beach texture: wet-sand line, pebbles, driftwood, tiny shells
rnd = random.Random(7331)
for i in range(1500):
    x = rnd.uniform(20, W - 20)
    y = rnd.uniform(280, 1030)
    if mask_img.getpixel((int(x), int(y))) > 128:
        near = any(mask_img.getpixel((int(x + dx), int(y + dy))) < 128
                   for dx, dy in [(-11, 0), (11, 0), (0, -11), (0, 11)])
        if near:
            if rnd.random() < 0.6:
                ellipse(d, x, y, rnd.uniform(0.8, 2.4), rnd.uniform(0.6, 1.6),
                        fill=C(rnd.choice([(190, 160, 105), (222, 193, 135), (148, 151, 133)]), 150))
            else:
                line(d, [(x, y), (x + rnd.uniform(-6, 6), y + rnd.uniform(-2, 2))],
                     fill=(169, 138, 87, 130), width=1)
    else:
        near = any(mask_img.getpixel((int(x + dx), int(y + dy))) > 128
                   for dx, dy in [(-13, 0), (13, 0), (0, -13), (0, 13)])
        if near and rnd.random() < 0.5:
            ellipse(d, x, y, rnd.uniform(2, 7), rnd.uniform(0.8, 1.6), fill=(242, 255, 255, 90))

# shallow-water caustic arcs hugging the coast
for i in range(130):
    x = rnd.uniform(20, W - 20)
    y = rnd.uniform(300, 1030)
    if mask_img.getpixel((int(x), int(y))) > 128:
        continue
    near = any(mask_img.getpixel((int(x + dx), int(y + dy))) > 128
               for dx, dy in [(-22, 0), (22, 0), (0, -22), (0, 22)])
    if not near:
        continue
    rr = rnd.uniform(8, 26)
    arc(d, x, y, rr, rr * 0.45, rnd.randint(200, 340), rnd.randint(200, 340),
        fill=(230, 255, 255, rnd.randint(45, 95)), width=rnd.uniform(1, 2.2))

# ---------------------------------------------------------------- terrain texture
terrain = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
td = ImageDraw.Draw(terrain)
rnd = random.Random(444)
# soft patches of lighter/darker grass
for i in range(420):
    cx = rnd.uniform(0, W)
    cy = rnd.uniform(250, 1000)
    if mask_img.getpixel((int(cx), int(cy))) < 128:
        continue
    r = rnd.uniform(12, 70)
    tone = rnd.choice([(116, 190, 92, 55), (61, 137, 70, 55), (147, 208, 105, 35), (44, 112, 58, 50)])
    ellipse(td, cx, cy, r, r * rnd.uniform(0.5, 0.9), fill=tone)
# subtle noise
noise = Image.effect_noise((CW, CH), 30).convert("L")
noise_rgba = Image.merge("RGBA", (noise, noise, noise, Image.new("L", (CW, CH), 18)))
noise_rgba.putalpha(14)
terrain = Image.alpha_composite(terrain, noise_rgba)
terrain.putalpha(ImageChops.multiply(terrain.getchannel("A"), mask_img.resize((CW, CH), Image.Resampling.NEAREST)))
base = Image.alpha_composite(base, terrain)
d = ImageDraw.Draw(base)

# ---------------------------------------------------------------- elevation / cliffs
def draw_plateau(draw, cx, cy, rx, ry, seed, base_col, light_col, cliff_col, offset=22):
    b = blob(cx, cy, rx, ry, seed, 0.12)
    poly(draw, [(x + 6, y + offset) for x, y in grow(b, 4)], fill=C(cliff_col, 255))
    poly(draw, b, fill=C(base_col, 255))
    top = [(x - 3, y - 6) for x, y in grow(blob(cx - 4, cy - 8, rx * 0.88, ry * 0.80, seed + 1, 0.13), 0)]
    poly(draw, top, fill=C(light_col, 255))
    # cliff striations
    rnd = random.Random(seed)
    for i in range(14):
        t = rnd.uniform(-0.8, 0.8)
        x0 = cx + t * rx * 0.8
        y0 = cy + ry * rnd.uniform(0.45, 0.8)
        line(draw, [(x0, y0), (x0 + rnd.uniform(-14, 14), y0 + rnd.uniform(8, 22))],
             fill=C(blend(cliff_col, (30, 50, 30), 0.25), 120), width=rnd.uniform(1, 3))
    return b

draw_plateau(d, 430, 470, 235, 145, 501, (86, 163, 79), (117, 194, 96), (63, 108, 58))
draw_plateau(d, 700, 600, 175, 110, 502, (80, 158, 77), (112, 190, 93), (56, 101, 55))
draw_plateau(d, 1610, 335, 245, 130, 503, (91, 163, 80), (122, 196, 96), (71, 113, 62))
draw_plateau(d, 1360, 520, 185, 95, 504, (86, 160, 78), (116, 191, 93), (64, 105, 57))

# ---------------------------------------------------------------- river
def ribbon(path, half_width_fn):
    ns = normals(path)
    left, right = [], []
    n = max(1, len(path) - 1)
    for i, (x, y) in enumerate(path):
        t = i / n
        hw = half_width_fn(t)
        nx, ny = ns[i]
        left.append((x + nx * hw, y + ny * hw))
        right.append((x - nx * hw, y - ny * hw))
    return left + right[::-1]

def draw_river(draw, path, width, taper0=0.58, taper1=1.0, seed=91):
    # Stamp the channel instead of filling one long ribbon polygon. A ribbon can
    # self-intersect on tight bends, which punched glassy holes in the water.
    rnd = random.Random(seed)
    n = max(1, len(path) - 1)
    def hw(t):
        return width * (taper0 + (taper1 - taper0) * t) * 0.5
    def stamp(radius_fn, fill, dx=0.0, dy=0.0):
        for i in range(0, len(path), 2):
            t = i / n
            x, y = path[i]
            r = radius_fn(t)
            rr = sc(r)
            cx, cy = sc(x + dx), sc(y + dy)
            draw.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=fill)
    # deep mossy bank shadow: keeps the channel seated in the jungle
    stamp(lambda t: hw(t) + 15, (35, 96, 50, 90), 2, 4)
    # thin wet-mud rim (kept narrow so it never reads as a tan rope)
    stamp(lambda t: hw(t) + 6, (171, 158, 102, 200))
    # shallow rim
    stamp(lambda t: hw(t) + 3, C((96, 224, 230), 255))
    # water body
    stamp(lambda t: hw(t), C((33, 170, 204), 255))
    stamp(lambda t: max(8, hw(t) - 11), C((54, 198, 217), 255))
    stamp(lambda t: max(4, hw(t) * 0.42), (86, 220, 230, 70))
    # bright central current, nudged toward the light
    for i in range(0, len(path), 2):
        t = i / n
        x, y = path[i]
        r = max(3, hw(t) * 0.20)
        rr = sc(r)
        cx, cy = sc(x - 6), sc(y)
        draw.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=(159, 243, 244, 60))
    ns = normals(path)
    # foam dashes and sparkle along the waterline
    for side in (-1, 1):
        for i in range(5, len(path) - 4, 4):
            t = i / n
            x, y = path[i]
            nx, ny = ns[i]
            off = hw(t) - rnd.uniform(1, 3)
            fx, fy = x + nx * side * off, y + ny * side * off
            if rnd.random() < 0.55:
                ellipse(draw, fx + rnd.uniform(-1, 1), fy + rnd.uniform(-1, 1),
                        rnd.uniform(1.2, 3.0), rnd.uniform(0.8, 1.6),
                        fill=(248, 255, 255, rnd.randint(90, 160)))
    for i in range(130):
        idx = rnd.randrange(0, len(path) - 2)
        x, y = path[idx]
        t = idx / n
        off = rnd.uniform(-hw(t) * 0.72, hw(t) * 0.72)
        nx, ny = ns[idx]
        x += nx * off
        y += ny * off
        ln = rnd.uniform(5, 22)
        line(draw, [(x, y), (x + ln, y + rnd.uniform(-2, 2))],
             fill=(218, 253, 255, rnd.randint(45, 105)), width=rnd.uniform(0.8, 1.9))
    # reeds / small stones at the waterline
    for side in (-1, 1):
        for i in range(9, len(path) - 6, 13):
            x, y = path[i]
            t = i / n
            nx, ny = ns[i]
            off = hw(t) + rnd.uniform(-1, 4)
            px = x + nx * side * off
            py = y + ny * side * off
            if rnd.random() < 0.65:
                for k in range(3):
                    line(draw, [(px, py), (px + rnd.uniform(-4, 4), py - rnd.uniform(5, 12))],
                         fill=(63, 133, 64, 190), width=1.0)
            else:
                ellipse(draw, px, py, rnd.uniform(2, 5), rnd.uniform(1.5, 3.5), fill=C(STONE_DARK, 220))

# highland spring: a jungle waterfall spilling out of the rocks, feeding the
# winding river below. Drawn as a rocky head, a falling sheet and a splash pool.
spring = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
sp = ImageDraw.Draw(spring)
# cliff face behind the fall
poly(sp, [(886, 356), (1010, 356), (1030, 440), (1002, 452), (874, 448), (856, 420)],
     fill=(96, 104, 96, 255))
poly(sp, [(900, 362), (996, 362), (1012, 434), (990, 444), (886, 440), (872, 414)],
     fill=(146, 152, 142, 255))
for i in range(9):
    yy = 372 + i * 8
    line(sp, [(880 + i * 2, yy), (910 + i * 3, yy + 3), (1000 - i * 2, yy - 2)],
         fill=(108, 116, 108, 90), width=2)
# pool at the foot of the fall
spring_pool = blob(946, 430, 52, 26, 707, 0.18)
poly(sp, spring_pool, fill=(96, 224, 230, 255))
poly(sp, blob(943, 427, 40, 18, 708, 0.2), fill=(42, 186, 212, 255))
ellipse(sp, 936, 424, 18, 7, fill=(120, 236, 238, 90))
# mossy rock head above the falls
head_rocks = [(-64, 6, 1.5, 611), (58, 10, 1.35, 612), (-34, -30, 1.0, 613),
              (36, -34, 1.15, 614), (2, -48, 1.2, 615), (84, -14, 0.8, 616),
              (-88, -18, 0.8, 617)]
for rx, ry, rs, seed in head_rocks:
    rp = []
    rr = random.Random(seed)
    for i in range(9):
        t = math.tau * i / 9
        k = rr.uniform(0.75, 1.1)
        rp.append((948 + rx + math.cos(t) * 15 * rs * k, 344 + ry + math.sin(t) * 10 * rs * k))
    poly(sp, [(x + 2, y + 4) for x, y in rp], fill=(44, 72, 56, 80))
    poly(sp, rp, fill=C(STONE_DARK))
    poly(sp, [(x - 1, y - 3) for x, y in rp], fill=C(STONE))
    ellipse(sp, 948 + rx - 2, 344 + ry - 6, 8 * rs, 4 * rs, fill=(103, 155, 78, 180))
# falling sheet
for i in range(5):
    w = 48 - i * 6
    poly(sp, [(948 - w, 360 + i * 10), (948 + w, 360 + i * 10),
              (948 + w - 4, 408 + i * 8), (948 - w + 4, 408 + i * 8)],
         fill=(206, 250, 255, 225))
for i in range(13):
    x = 906 + i * 7
    line(sp, [(x, 362), (x + (i - 6) * 0.9, 400), (x + (i - 6) * 1.3, 440)],
         fill=(255, 255, 255, 150), width=2.0)
# splash fans
for i in range(18):
    rr = random.Random(880 + i)
    ellipse(sp, 946 + rr.uniform(-56, 56), 432 + rr.uniform(-14, 10),
            rr.uniform(2, 6), rr.uniform(1.2, 3), fill=(255, 255, 255, rr.randint(120, 210)))
for i in range(10):
    rr = random.Random(760 + i)
    sx = 946 + rr.uniform(-74, 74)
    sy = 430 + rr.uniform(-14, 18)
    for k in range(3):
        ang = -math.pi / 2 + rr.uniform(-0.6, 0.6)
        ln = rr.uniform(5, 10)
        line(sp, [(sx, sy), (sx + math.cos(ang) * ln, sy + math.sin(ang) * ln)],
             fill=(89, 160, 71, 220), width=1)
base = Image.alpha_composite(base, spring)
d = ImageDraw.Draw(base)

river_layer = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
rld = ImageDraw.Draw(river_layer)
# wide lagoon with a deep rim, shallow shelf and soft current
bay_closed = bay
poly(rld, [(x + 5, y + 9) for x, y in bay_closed], fill=(14, 94, 148, 140))
poly(rld, bay_closed, fill=(94, 224, 232, 255))
inner_bay = [(x * 0.87 + 1204 * 0.13, y * 0.87 + 590 * 0.13) for x, y in bay_closed]
poly(rld, inner_bay, fill=(34, 176, 210, 255))
deep_bay = [(x * 0.62 + 1204 * 0.38, y * 0.62 + 590 * 0.38) for x, y in bay_closed]
poly(rld, deep_bay, fill=(24, 150, 196, 255))
for i in range(26):
    a = math.tau * i / 26
    cx = 1204 + math.cos(a) * 96
    cy = 590 + math.sin(a) * 58
    line(rld, [(cx - 12, cy), (cx + 2, cy - 2), (cx + 14, cy)],
         fill=(226, 252, 255, 62), width=2)
# channels around the eastern settlement
draw_river(rld, east_channel, 120, 0.92, 1.0, 92)
draw_river(rld, river, 200, 0.34, 1.0, 91)
base = Image.alpha_composite(base, river_layer)
d = ImageDraw.Draw(base)

# short cascade where the spring spills into the river channel
for _k in range(4):
    cx2 = 894 + _k * 3
    line(d, [(cx2, 350), (cx2 - 2, 358), (cx2 - 1, 366)], fill=(232, 253, 255, 150), width=2)
    ellipse(d, cx2 - 2, 366 + _k * 2, 2.2, 1.2, fill=(255, 255, 255, 120))
ellipse(d, 898, 371, 16, 5, fill=(255, 255, 255, 55))



# tributary joins main river: soft union at the junction
junc = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
jd = ImageDraw.Draw(junc)
ellipse(jd, 892, 552, 30, 23, fill=(96, 224, 230, 255))
ellipse(jd, 892, 552, 24, 18, fill=(33, 170, 204, 255))
ellipse(jd, 886, 549, 13, 8, fill=(86, 220, 230, 60))
base = Image.alpha_composite(base, junc)
d = ImageDraw.Draw(base)

# ---------------------------------------------------------------- trails
trail_ctrl = [(505, 470), (585, 486), (655, 476), (715, 480), (790, 505)]
trail2_ctrl = [(790, 505), (850, 500), (900, 494), (960, 492), (1030, 488),
               (1100, 478), (1160, 480), (1205, 500)]
trail3_ctrl = [(1532, 438), (1548, 482), (1536, 528), (1524, 566), (1520, 604)]
trail4_ctrl = [(1520, 608), (1580, 646), (1640, 690), (1690, 738), (1730, 800)]
trails = [catmull_rom(c, 26) for c in [trail_ctrl, trail2_ctrl, trail3_ctrl, trail4_ctrl]]
for tr in trails:
    line(d, [(x + 2, y + 3) for x, y in tr], fill=(77, 82, 42, 80), width=25)
    line(d, tr, fill=(158, 126, 74, 255), width=21)
    line(d, tr, fill=(196, 162, 104, 255), width=12)
# stepping stones / path flecks
rnd = random.Random(808)
for tr in trails:
    for i in range(0, len(tr), 7):
        x, y = tr[i]
        ellipse(d, x + rnd.uniform(-4, 4), y + rnd.uniform(-3, 3),
                rnd.uniform(1.2, 2.5), rnd.uniform(0.8, 1.6), fill=(166, 133, 79, 120))

# ---------------------------------------------------------------- clearing highlights
for key, (cx, cy, rx, ry) in clearings.items():
    b = blob(cx, cy, rx, ry, 900 + len(key), 0.2)
    poly(d, b, fill=(133, 194, 94, 100))
    poly(d, grow(b, -10), fill=(159, 211, 108, 90))

# ---------------------------------------------------------------- vegetation helpers
def shadow_ellipse(draw, x, y, rx, ry, a=70):
    ellipse(draw, x + rx * 0.16, y + ry * 0.65, rx, ry, fill=(24, 69, 44, int(a * 0.65)))
    ellipse(draw, x + rx * 0.05, y + ry * 0.45, rx * 0.72, ry * 0.7, fill=(24, 69, 44, int(a * 0.5)))

def tree_palette(rng, far=False):
    base = rng.choice([
        ((28, 84, 47), (48, 122, 58), (86, 166, 68), (127, 198, 88)),
        ((45, 94, 43), (72, 139, 54), (111, 180, 65), (156, 212, 98)),
        ((24, 80, 58), (43, 116, 72), (75, 155, 86), (115, 190, 105)),
        ((38, 98, 52), (62, 136, 62), (98, 175, 76), (143, 208, 95)),
    ])
    if far:
        base = tuple(tuple(min(255, int(c + 12)) for c in col) for col in base)
    return [C(col, 255) for col in base]

def draw_broadleaf(draw, x, y, s, rng, far=False, flowers=False):
    dark, mid, light, hi = tree_palette(rng, far)
    variant = rng.choices([0, 1, 2, 3, 4], weights=[38, 22, 16, 16, 8])[0]
    shadow_ellipse(draw, x, y, (24 + variant * 2) * s, 7.5 * s, 50 if far else 78)
    # trunk + a hint of branches
    trunk_h = (30 + rng.uniform(-4, 8)) * s
    line(draw, [(x, y), (x - 2 * s, y - trunk_h * 0.55), (x + 1 * s, y - trunk_h)],
         fill=C(TRUNK_DARK), width=5.6 * s)
    line(draw, [(x - 1 * s, y), (x - 3 * s, y - trunk_h * 0.55), (x, y - trunk_h)],
         fill=C(TRUNK), width=2.6 * s)
    if variant in (1, 2, 4):
        line(draw, [(x, y - trunk_h * 0.55), (x - 10 * s, y - trunk_h * 0.85)],
             fill=C(TRUNK_DARK), width=1.8 * s)
        line(draw, [(x, y - trunk_h * 0.62), (x + 10 * s, y - trunk_h * 0.9)],
             fill=C(TRUNK_DARK), width=1.8 * s)
    cy = y - trunk_h
    # silhouette pass: gives every tree a dark, readable edge against other greens
    if variant == 0:
        ellipse(draw, x, cy, 22 * s, 16 * s, fill=dark)
        ellipse(draw, x - 13 * s, cy + 2 * s, 15 * s, 12 * s, fill=dark)
        ellipse(draw, x + 14 * s, cy + 1 * s, 14 * s, 11 * s, fill=dark)
    elif variant == 1:
        for tier in range(4):
            tw = (21 - tier * 2.2) * s
            th = (7.5 + tier * 0.8) * s
            ellipse(draw, x, cy - 10 * s + tier * 8 * s, tw, th, fill=dark)
    elif variant == 2:
        ellipse(draw, x, cy, 28 * s, 12 * s, fill=dark)
        ellipse(draw, x - 18 * s, cy + 4 * s, 14 * s, 10 * s, fill=dark)
        ellipse(draw, x + 18 * s, cy + 3 * s, 14 * s, 10 * s, fill=dark)
    elif variant == 3:
        for i in range(5):
            ang = math.tau * i / 5
            ellipse(draw, x + math.cos(ang) * 13 * s, cy + math.sin(ang) * 8 * s,
                    12 * s, 10 * s, fill=dark)
    else:
        ellipse(draw, x, cy, 17 * s, 13 * s, fill=dark)

    # mid-tone lobes
    lobes = 9 if variant == 0 else (11 if variant == 1 else 8)
    for i in range(lobes):
        if variant == 1:
            tier = i % 4
            ang = math.tau * i / max(1, lobes)
            cx = x + math.cos(ang) * (16 - tier * 2) * s
            cyy = cy - 10 * s + tier * 8 * s + math.sin(ang) * 3.5 * s
            rr = (6.2 + rng.uniform(0, 3.2)) * s
        elif variant == 2:
            ang = math.tau * i / lobes
            cx = x + math.cos(ang) * 20 * s
            cyy = cy + math.sin(ang) * 6 * s + 1.5 * s
            rr = (6.0 + rng.uniform(0, 3.5)) * s
        elif variant == 3:
            ang = math.tau * i / lobes + rng.uniform(-0.2, 0.2)
            cx = x + math.cos(ang) * 15 * s
            cyy = cy + math.sin(ang) * 9 * s
            rr = (6.4 + rng.uniform(0, 3.4)) * s
        elif variant == 4:
            ang = math.tau * i / lobes
            cx = x + math.cos(ang) * 11 * s
            cyy = cy + math.sin(ang) * 8 * s + 2 * s
            rr = (5.2 + rng.uniform(0, 2.8)) * s
        else:
            ang = math.tau * i / lobes + rng.uniform(-0.22, 0.22)
            rr = (7.0 + rng.uniform(0, 4.0)) * s
            cx = x + math.cos(ang) * 14 * s * rng.uniform(0.55, 1.05)
            cyy = cy + math.sin(ang) * 9 * s * rng.uniform(0.45, 1.0)
        ellipse(draw, cx, cyy, rr, rr * 0.84, fill=mid)

    # light lobes on the sun side
    for i in range(6):
        ang = math.tau * i / 6 + rng.uniform(-0.3, 0.3)
        rr = (4.2 + rng.uniform(0, 4.2)) * s
        if variant == 1:
            cx = x - 3 * s + math.cos(ang) * 11 * s
            cyy = cy - 12 * s + rng.uniform(-1, 9) * s
        else:
            cx = x - 3.5 * s + math.cos(ang) * 11 * s
            cyy = cy - 3.5 * s + math.sin(ang) * 6.5 * s
        ellipse(draw, cx, cyy, rr, rr * 0.78, fill=light)
    # crisp leaf flecks around the lit rim
    for i in range(10):
        ang = rng.uniform(math.pi * 1.02, math.pi * 1.98)
        rr = rng.uniform(9, 18) * s
        cx = x + math.cos(ang) * rr
        cyy = cy + math.sin(ang) * rr * 0.7
        ellipse(draw, cx, cyy, rng.uniform(1.2, 2.5) * s, rng.uniform(0.8, 1.5) * s, fill=hi)
    for i in range(3):
        cx = x - 7 * s + rng.uniform(-8, 8) * s
        cyy = cy - 10 * s + rng.uniform(-6, 5) * s
        ellipse(draw, cx, cyy, rng.uniform(2.2, 4.2) * s, rng.uniform(1.4, 2.4) * s, fill=hi)
    if flowers:
        for i in range(5):
            cx = x + rng.uniform(-18, 18) * s
            cyy = cy + rng.uniform(-10, 12) * s
            c = rng.choice([(255, 124, 150), (255, 205, 80), (255, 154, 90), (240, 120, 200), (255, 244, 220)])
            for k in range(4):
                ellipse(draw, cx + rng.uniform(-2, 2) * s, cyy + rng.uniform(-2, 2) * s,
                        1.9 * s, 1.9 * s, fill=C(c))

def draw_palm(draw, x, y, s, rng, far=False):
    shadow_ellipse(draw, x, y, 20 * s, 6 * s, 55)
    # curved trunk
    topx = x + rng.uniform(-14, 14) * s
    topy = y - 52 * s
    midx = (x + topx) / 2 + rng.uniform(-5, 5) * s
    midy = (y + topy) / 2
    line(draw, [(x, y), (midx, midy), (topx, topy)], fill=C(TRUNK_DARK), width=5.4 * s)
    line(draw, [(x - 1, y - 2), (midx - 1, midy), (topx - 1, topy)],
         fill=C(TRUNK), width=2.6 * s)
    for i in range(4):
        t = i / 4
        px = x * (1 - t) + topx * t
        py = y * (1 - t) + topy * t
        line(draw, [(px - 4 * s, py), (px + 4 * s, py - 1.5 * s)],
             fill=(60, 38, 20, 120), width=1.2 * s)
    # fronds
    greens = [(43, 112, 54, 255), (60, 141, 64, 255), (89, 174, 77, 255)]
    for f in range(8):
        ang = math.tau * f / 8 + rng.uniform(-0.15, 0.15)
        length = rng.uniform(28, 42) * s
        ctrl = (topx + math.cos(ang - 0.25) * length * 0.55,
                topy + math.sin(ang - 0.25) * length * 0.35 - 2 * s)
        end = (topx + math.cos(ang) * length, topy + math.sin(ang) * length * 0.52 + 7 * s)
        pts = []
        for j in range(9):
            t = j / 8
            bx = (1 - t) ** 2 * topx + 2 * (1 - t) * t * ctrl[0] + t * t * end[0]
            by = (1 - t) ** 2 * topy + 2 * (1 - t) * t * ctrl[1] + t * t * end[1]
            # leaflet spread perpendicular
            dx, dy = end[0] - topx, end[1] - topy
            l = max(1, math.hypot(dx, dy))
            nx, ny = -dy / l, dx / l
            spread = math.sin(t * math.pi) * 4.5 * s
            pts.append((bx + nx * spread, by + ny * spread))
            pts.append((bx - nx * spread, by - ny * spread))
        # ribbon shape
        left = pts[0::2]
        right = pts[1::2][::-1]
        poly(draw, left + right, fill=greens[f % 3])
        # central vein
        line(draw, [(topx, topy), ctrl, end], fill=(34, 88, 47, 120), width=0.9 * s)
    # coconuts
    for i in range(3):
        ellipse(draw, topx + rng.uniform(-5, 5) * s, topy + rng.uniform(2, 7) * s,
                2.2 * s, 2.2 * s, fill=(92, 60, 30, 255))

def draw_banana(draw, x, y, s, rng):
    shadow_ellipse(draw, x, y, 14 * s, 5 * s, 50)
    line(draw, [(x, y), (x + rng.uniform(-2, 2) * s, y - 18 * s)], fill=C((74, 122, 55)), width=2.4 * s)
    for f in range(5):
        ang = -math.pi / 2 + (f - 2) * 0.55 + rng.uniform(-0.1, 0.1)
        tipx = x + math.cos(ang) * 23 * s
        tipy = y - 18 * s + math.sin(ang) * 18 * s
        ctrlx = x + math.cos(ang) * 11 * s + rng.uniform(-3, 3) * s
        ctrly = y - 18 * s + math.sin(ang) * 7 * s - 5 * s
        pts = [(x, y - 16 * s), (ctrlx, ctrly), (tipx, tipy), (ctrlx + 3 * s, ctrly + 4 * s)]
        poly(draw, pts, fill=(67, 154, 72, 255) if f % 2 else (84, 173, 79, 255))
        line(draw, [(x, y - 16 * s), (ctrlx, ctrly), (tipx, tipy)],
             fill=(40, 111, 54, 150), width=1.0 * s)

def draw_bush(draw, x, y, s, rng, flowers=True):
    shadow_ellipse(draw, x, y, 13 * s, 4.5 * s, 45)
    for i in range(5):
        ang = math.tau * i / 5 + rng.uniform(-0.2, 0.2)
        ellipse(draw, x + math.cos(ang) * 5 * s, y - 6 * s + math.sin(ang) * 3 * s,
                rng.uniform(5, 7.5) * s, rng.uniform(4.5, 6.5) * s, fill=(50, 122, 57, 255))
    for i in range(4):
        ellipse(draw, x - 2 * s + rng.uniform(-4, 5) * s, y - 9 * s + rng.uniform(-3, 2) * s,
                rng.uniform(3, 5) * s, rng.uniform(2.5, 4) * s, fill=(84, 164, 74, 255))
    for i in range(3):
        ellipse(draw, x - 3 * s + rng.uniform(-4, 4) * s, y - 11 * s + rng.uniform(-2, 2) * s,
                1.8 * s, 1.4 * s, fill=(136, 200, 95, 220))
    if flowers:
        for i in range(4):
            c = rng.choice([(255, 220, 92), (255, 130, 158), (255, 255, 245), (251, 146, 84)])
            ellipse(draw, x + rng.uniform(-8, 8) * s, y - 9 * s + rng.uniform(-4, 3) * s,
                    1.5 * s, 1.5 * s, fill=C(c))

def draw_fern(draw, x, y, s, rng):
    shadow_ellipse(draw, x, y, 10 * s, 3.5 * s, 40)
    for f in range(6):
        ang = -math.pi / 2 + (f - 2.5) * 0.36 + rng.uniform(-0.05, 0.05)
        ln = rng.uniform(11, 18) * s
        tip = (x + math.cos(ang) * ln, y + math.sin(ang) * ln * 0.7)
        pts = [(x, y), ((x + tip[0]) / 2 + rng.uniform(-2, 2) * s, (y + tip[1]) / 2 - 4 * s), tip]
        line(draw, pts, fill=(52, 125, 58, 255), width=1.2 * s)
        for j in range(3):
            t = 0.35 + j * 0.2
            px = (1 - t) ** 2 * x + 2 * (1 - t) * t * pts[1][0] + t * t * tip[0]
            py = (1 - t) ** 2 * y + 2 * (1 - t) * t * pts[1][1] + t * t * tip[1]
            line(draw, [(px, py), (px + math.cos(ang - 0.7) * 3.2 * s, py + math.sin(ang - 0.7) * 2.2 * s)],
                 fill=(78, 158, 70, 220), width=0.9 * s)
            line(draw, [(px, py), (px + math.cos(ang + 0.7) * 3.2 * s, py + math.sin(ang + 0.7) * 2.2 * s)],
                 fill=(78, 158, 70, 220), width=0.9 * s)

def draw_grass_tuft(draw, x, y, s, rng):
    for i in range(4):
        ang = -math.pi / 2 + rng.uniform(-0.55, 0.55)
        ln = rng.uniform(5, 10) * s
        line(draw, [(x, y), (x + math.cos(ang) * ln, y + math.sin(ang) * ln)],
             fill=C(rng.choice([(89, 160, 71), (109, 182, 82)])), width=rng.uniform(0.9, 1.6) * s)

def draw_rock(draw, x, y, s, rng, moss=True):
    pts = []
    n = 9
    for i in range(n):
        t = math.tau * i / n
        r = rng.uniform(0.7, 1.1)
        pts.append((x + math.cos(t) * 7 * s * r, y + math.sin(t) * 4.8 * s * r))
    poly(draw, [(px, py + 1.5 * s) for px, py in pts], fill=(45, 69, 54, 60))
    poly(draw, pts, fill=C(STONE_DARK))
    top = [(px - 1.2 * s, py - 1.6 * s) for px, py in pts]
    poly(draw, top, fill=C(STONE))
    for i in range(3):
        px = x + rng.uniform(-4, 4) * s
        py = y - rng.uniform(0, 2) * s
        ellipse(draw, px, py, rng.uniform(2, 4) * s, rng.uniform(1, 2) * s, fill=C(STONE_LIGHT, 70))
    if moss:
        ellipse(draw, x - 2 * s, y - 3 * s, 4 * s, 1.8 * s, fill=(83, 140, 72, 150))

# ---------------------------------------------------------------- placement
land_np = mask_img
blocked = Image.new("L", (W, H), 0)
blocked = ImageChops.lighter(blocked, river_mask)
blocked = ImageChops.lighter(blocked, clear_mask)
blocked = ImageChops.lighter(blocked, tree_clear_mask)
# widen river block so canopies stay back from the water
blocked = blocked.filter(ImageFilter.MaxFilter(15))

def blocked_at(x, y):
    xi, yi = int(x), int(y)
    if xi < 0 or yi < 0 or xi >= W or yi >= H:
        return True
    if land_np.getpixel((xi, yi)) < 128:
        return True
    if blocked.getpixel((xi, yi)) > 40:
        return True
    return False

# trail blocking to keep paths readable
trail_mask = Image.new("L", (W, H), 0)
tmd = ImageDraw.Draw(trail_mask)
for tr in trails:
    tmd.line(tr, fill=255, width=46, joint="curve")
blocked = ImageChops.lighter(blocked, trail_mask)

# shadow / background forest layer
forest_hi = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
fhd = ImageDraw.Draw(forest_hi)
rnd = random.Random(1201)

# Continuous canopy base: broad lobed masses close the gaps between the
# individual trees so the island reads as dense jungle, not lawn with props.
for i in range(300):
    cx = rnd.uniform(10, W - 10)
    cy = rnd.uniform(295, 1040)
    if blocked_at(cx, cy):
        continue
    pal = tree_palette(rnd)
    dark, mid, light, hi = pal
    rr = rnd.uniform(46, 92)
    ellipse(fhd, cx + 6, cy + 12, rr * 1.04, rr * 0.72, fill=(23, 74, 44, 110))
    ellipse(fhd, cx, cy, rr, rr * 0.64, fill=mid)
    for k in range(6):
        ang = rnd.uniform(0, math.tau)
        ox = math.cos(ang) * rr * rnd.uniform(0.25, 0.62)
        oy = math.sin(ang) * rr * rnd.uniform(0.12, 0.34)
        pr = rr * rnd.uniform(0.26, 0.44)
        ellipse(fhd, cx + ox - rr * 0.1, cy + oy - rr * 0.12, pr, pr * 0.68, fill=light)
    for k in range(4):
        ang = rnd.uniform(math.pi, math.tau)
        ox = math.cos(ang) * rr * rnd.uniform(0.2, 0.5)
        oy = math.sin(ang) * rr * rnd.uniform(0.1, 0.3)
        pr = rr * rnd.uniform(0.1, 0.2)
        ellipse(fhd, cx + ox - rr * 0.15, cy + oy - rr * 0.2, pr, pr * 0.6, fill=hi)

# Dense canopy carpet: overlapping lobed foliage masses give the interior a
# continuous jungle canopy instead of visible bare lawn between tree props.
for cluster in range(980):
    cx = rnd.uniform(20, W - 20)
    cy = rnd.uniform(295, 1030)
    if blocked_at(cx, cy):
        continue
    pal = tree_palette(rnd)
    dark, mid, light, hi = pal
    n = rnd.randint(3, 6)
    for k in range(n):
        x = cx + rnd.uniform(-48, 48)
        y = cy + rnd.uniform(-28, 24)
        if blocked_at(x, y):
            continue
        rr = rnd.uniform(22, 56)
        ellipse(fhd, x + 4, y + 5, rr * 1.02, rr * 0.68, fill=(25, 79, 46, 120))
        ellipse(fhd, x, y, rr, rr * 0.66, fill=mid)
        for j in range(4):
            ang = rnd.uniform(0, math.tau)
            od = rnd.uniform(0.2, 0.7) * rr
            mx = x - rr * 0.12 + math.cos(ang) * od
            my = y - rr * 0.12 + math.sin(ang) * od * 0.5
            ellipse(fhd, mx, my, rr * rnd.uniform(0.34, 0.56), rr * rnd.uniform(0.24, 0.38),
                    fill=light)
        for j in range(3):
            ang = rnd.uniform(0, math.tau)
            lx = x - rr * 0.28 + math.cos(ang) * rr * 0.35
            ly = y - rr * 0.28 + math.sin(ang) * rr * 0.22
            ellipse(fhd, lx, ly, rr * rnd.uniform(0.18, 0.3), rr * rnd.uniform(0.12, 0.2),
                    fill=hi)
        for j in range(4):
            hx = x - rr * 0.4 + rnd.uniform(-0.15, 0.3) * rr
            hy = y - rr * 0.35 + rnd.uniform(-0.15, 0.15) * rr
            ellipse(fhd, hx, hy, rr * 0.08, rr * 0.055, fill=(200, 236, 150, 190))

# Ground cover inside the clearings: grass tufts, clover and tiny flowers keep
# the open lawn areas textured instead of flat sheets of green. Drawn below the
# tree layer and outside the water mask.
def on_ground(x, y):
    xi, yi = int(x), int(y)
    if xi < 0 or yi < 0 or xi >= W or yi >= H:
        return False
    if land_np.getpixel((xi, yi)) < 128:
        return False
    return river_mask.getpixel((xi, yi)) <= 40

for i in range(4200):
    gx = rnd.uniform(15, W - 15)
    gy = rnd.uniform(300, 1040)
    if not on_ground(gx, gy):
        continue
    gh = rnd.uniform(3, 8)
    tint = rnd.choice([(74, 140, 62, 190), (96, 166, 72, 190), (58, 122, 58, 165)])
    for k in range(rnd.randint(2, 4)):
        bx = gx + rnd.uniform(-4, 4)
        line(fhd, [(bx, gy), (bx + rnd.uniform(-3, 3), gy - gh * rnd.uniform(0.6, 1.1))],
             fill=tint, width=1)
for i in range(260):
    fx = rnd.uniform(15, W - 15)
    fy = rnd.uniform(310, 1030)
    if not on_ground(fx, fy):
        continue
    fc = rnd.choice([(255, 236, 247, 220), (255, 214, 108, 230), (255, 168, 196, 220)])
    for k in range(4):
        ang = math.tau * k / 4
        ellipse(fhd, fx + math.cos(ang) * 2.2, fy + math.sin(ang) * 1.6, 2.0, 1.5, fill=fc)
    ellipse(fhd, fx, fy, 1.2, 1.0, fill=(252, 214, 92, 240))

placed = []
# dense background forest: hundreds of trees, sorted for depth
attempts = 0
while len(placed) < 640 and attempts < 20000:
    attempts += 1
    x = rnd.uniform(25, W - 25)
    y = rnd.uniform(295, 1000)
    if blocked_at(x, y):
        continue
    if any((x - px) ** 2 + (y - py) ** 2 < 19 ** 2 for px, py in placed):
        continue
    placed.append((x, y))
    s = rnd.uniform(0.62, 1.42)
    if rnd.random() < 0.06:
        s = rnd.uniform(1.55, 2.0)
    far = y < 520
    if rnd.random() < 0.14:
        draw_palm(fhd, x, y, s * 0.86, rnd, far)
    else:
        draw_broadleaf(fhd, x, y, s * 0.94, rnd, far, flowers=rnd.random() < 0.18)
# bushes fill
for i in range(520):
    x = rnd.uniform(25, W - 25)
    y = rnd.uniform(310, 1020)
    if blocked_at(x, y):
        continue
    s = rnd.uniform(0.55, 1.05)
    r = rnd.random()
    if r < 0.44:
        draw_bush(fhd, x, y, s, rnd, flowers=rnd.random() < 0.7)
    elif r < 0.68:
        draw_fern(fhd, x, y, s, rnd)
    elif r < 0.9:
        draw_banana(fhd, x, y, s * 0.9, rnd)
    else:
        draw_grass_tuft(fhd, x, y, s, rnd)
# coastal palms use the shoreline mask so the island edge reads as a tropical coast
water_mask = ImageChops.invert(land_np)
near_water = water_mask.filter(ImageFilter.MaxFilter(61))
shore_mask = ImageChops.multiply(land_np, near_water)
coast_placed = []
for i in range(2600):
    if len(coast_placed) >= 150:
        break
    x = rnd.uniform(20, W - 20)
    y = rnd.uniform(300, 1010)
    if shore_mask.getpixel((int(x), int(y))) < 128:
        continue
    if blocked_at(x, y):
        continue
    if any((x - px) ** 2 + (y - py) ** 2 < 30 ** 2 for px, py in coast_placed):
        continue
    coast_placed.append((x, y))
    draw_palm(fhd, x, y, rnd.uniform(0.85, 1.45), rnd)
    if rnd.random() < 0.4:
        draw_bush(fhd, x + rnd.uniform(-16, 16), y + rnd.uniform(-2, 8), rnd.uniform(0.6, 0.9), rnd)

# lush riverbanks: palms, ferns and flowering bushes overhang the water so the
# channel reads as a natural jungle river rather than a painted channel.
rnd = random.Random(4242)
rv_n = normals(river)
for i in range(6, len(river) - 8, 3):
    t = i / max(1, len(river) - 1)
    hw = 200 * (0.34 + 0.66 * t) * 0.5
    for side in (-1, 1):
        if rnd.random() < 0.30:
            continue
        off = hw + rnd.uniform(3, 15)
        bx = river[i][0] + rv_n[i][0] * side * off
        by = river[i][1] + rv_n[i][1] * side * off
        if bx < 24 or bx > W - 24 or by < 290 or by > 1030:
            continue
        if mask_img.getpixel((int(bx), int(by))) < 128:
            continue
        if any((bx - lx) ** 2 + (by - ly) ** 2 < 105 ** 2 for lx, ly in LANDMARKS.values()):
            continue
        r = rnd.random()
        if r < 0.16:
            draw_palm(fhd, bx, by, rnd.uniform(0.55, 0.92), rnd)
        elif r < 0.60:
            draw_bush(fhd, bx, by, rnd.uniform(0.5, 0.9), rnd, flowers=rnd.random() < 0.7)
        elif r < 0.80:
            draw_fern(fhd, bx, by, rnd.uniform(0.6, 1.0), rnd)
        else:
            draw_grass_tuft(fhd, bx, by, rnd.uniform(0.8, 1.3), rnd)
        if rnd.random() < 0.14:
            draw_rock(fhd, bx + rnd.uniform(-8, 8), by + rnd.uniform(-4, 6),
                      rnd.uniform(0.45, 0.9), rnd, moss=False)

base = Image.alpha_composite(base, forest_hi)
d = ImageDraw.Draw(base)

# dappled canopy light / shade: broad low-frequency patches break up the
# uniform green carpet. Clipped to the island interior so beaches stay clean.
dapple = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
dp = ImageDraw.Draw(dapple)
drnd = random.Random(5150)
for i in range(34):
    px = drnd.uniform(-40, W + 40)
    py = drnd.uniform(300, 980)
    rr = drnd.uniform(80, 250)
    warm = drnd.random() < 0.55
    col = (255, 228, 144, drnd.randint(10, 24)) if warm else (24, 66, 36, drnd.randint(10, 20))
    ellipse(dp, px, py, rr, rr * drnd.uniform(0.45, 0.8), fill=col)
dapple = dapple.filter(ImageFilter.GaussianBlur(sc(36)))
da = dapple.getchannel("A")
inner = mask_img.filter(ImageFilter.MinFilter(23))
da = ImageChops.multiply(da, inner.resize((CW, CH), Image.Resampling.NEAREST))
dapple.putalpha(da)
base = Image.alpha_composite(base, dapple)
d = ImageDraw.Draw(base)

# glade floor detail: grass tufts, wildflowers and pebbles keep the landmark
# clearings from reading as flat pale-green ovals.
glade_rnd = random.Random(6161)
for _key, (gx, gy, grx, gry) in clearings.items():
    for _i in range(26):
        ang = glade_rnd.uniform(0, math.tau)
        rad = math.sqrt(glade_rnd.uniform(0.18, 0.94))
        px = gx + math.cos(ang) * grx * rad
        py = gy + math.sin(ang) * gry * rad
        roll = glade_rnd.random()
        if roll < 0.52:
            draw_grass_tuft(d, px, py, glade_rnd.uniform(0.7, 1.25), glade_rnd)
        elif roll < 0.86:
            for _f in range(glade_rnd.randint(2, 4)):
                fx = px + glade_rnd.uniform(-7, 7)
                fy = py + glade_rnd.uniform(-5, 5)
                col = glade_rnd.choice([(255, 196, 218), (255, 232, 138), (247, 247, 240), (241, 154, 178)])
                ellipse(d, fx, fy, glade_rnd.uniform(1.3, 2.4), glade_rnd.uniform(1.1, 2.0), fill=col + (230,))
                ellipse(d, fx + 1, fy + 1, 0.9, 0.9, fill=(255, 250, 214, 200))
        else:
            draw_rock(d, px, py, glade_rnd.uniform(0.35, 0.6), glade_rnd, moss=False)

# ---------------------------------------------------------------- landmark structures
def draw_wood_post(draw, x, y, h, w=5):
    rectangle(draw, x - w / 2, y - h, x + w / 2, y, fill=C(WOOD_DARK), radius=1)
    rectangle(draw, x - w / 2 + 1, y - h, x + w / 2 - 1, y - 1, fill=C(WOOD_LIGHT), radius=1)
    for i in range(3):
        yy = y - h * (i + 1) / 4
        line(draw, [(x - w / 2, yy), (x + w / 2, yy)], fill=(90, 55, 26, 120), width=1)

def draw_signpost(draw, x, y, text_w=52, h=32, tilt=-4):
    # tilted plank on a post
    draw_wood_post(draw, x, y, h + 10, 4)
    bx0, by0 = x - text_w / 2, y - h - 18
    pts = [(bx0 + 6, by0 + tilt), (bx0 + text_w + 4, by0 - tilt), (bx0 + text_w, by0 + h - tilt),
           (bx0, by0 + h + tilt)]
    poly(draw, pts, fill=C(WOOD_LIGHT), outline=C(WOOD_DARK), width=2)
    line(draw, [(bx0 + 8, by0 + h * 0.35), (bx0 + text_w - 4, by0 + h * 0.32)],
         fill=(103, 63, 28, 120), width=1.4)

def draw_crash_site(draw, x, y):
    # A ditched explorer seaplane: cream fuselage, red cheat-line, bent wing and
    # tail, broken propeller, smoke and scattered expedition gear. It should read
    # as a story location, not an abstract grey shape.
    rnd = random.Random(12)
    ellipse(draw, x + 6, y + 22, 112, 30, fill=(96, 76, 44, 70))
    ellipse(draw, x + 2, y + 16, 94, 24, fill=(152, 117, 64, 150))
    ang = -0.15
    ca, sa = math.cos(ang), math.sin(ang)

    def T(pts, ox=0, oy=0):
        return [(x + ox + px * ca - py * sa, y + oy + px * sa + py * ca) for px, py in pts]

    # main fuselage shadow, body, shaded belly
    poly(draw, T([(-82, 6), (-68, -14), (-20, -28), (34, -28), (74, -12), (70, 10),
                  (12, 24), (-48, 22)], 5, 9), fill=(45, 39, 28, 70))
    body = T([(-84, 2), (-76, -16), (-38, -27), (22, -28), (60, -20), (80, -4),
              (72, 12), (10, 22), (-46, 19)])
    poly(draw, body, fill=(238, 232, 212), outline=(72, 56, 38), width=2.6)
    poly(draw, T([(-46, 19), (10, 22), (72, 12), (76, 2), (-8, 10), (-72, 8)]),
         fill=(200, 193, 172))
    # red cheat-line
    poly(draw, T([(-66, -4), (-10, -10), (42, -8), (38, 5), (-12, 6), (-60, 4)]),
         fill=(206, 77, 57), outline=(137, 46, 35), width=1.2)
    # cockpit windows
    for wx, wy in [(-60, -13), (-46, -16)]:
        poly(draw, T([(wx - 7, wy - 5), (wx + 5, wy - 7), (wx + 7, wy + 1), (wx - 5, wy + 3)]),
             fill=(127, 198, 214), outline=(63, 75, 74), width=1.2)
    # nose cone + bent propeller
    poly(draw, T([(-84, 2), (-97, -2), (-91, -11), (-76, -7)]),
         fill=(181, 172, 151), outline=(72, 56, 38), width=2)
    hub = T([(-96, -4)])[0]
    line(draw, [hub, (hub[0] - 14, hub[1] - 24)], fill=(67, 63, 56), width=3.4)
    line(draw, [hub, (hub[0] - 22, hub[1] + 7)], fill=(67, 63, 56), width=3.4)
    line(draw, [hub, (hub[0] + 6, hub[1] - 16)], fill=(67, 63, 56), width=2.6)
    ellipse(draw, hub[0], hub[1], 5.0, 5.0, fill=(124, 117, 101), outline=(60, 55, 47), width=1.4)
    # tail fin (red tip)
    poly(draw, T([(52, -20), (66, -64), (83, -58), (76, -14)]),
         fill=(237, 231, 211), outline=(72, 56, 38), width=2.4)
    poly(draw, T([(58, -28), (68, -58), (77, -55), (72, -24)]), fill=(207, 77, 57))
    # high wing, bent up out of the fuselage
    poly(draw, T([(-18, -6), (-31, -54), (5, -60), (19, -10)]),
         fill=(220, 214, 193), outline=(72, 56, 38), width=2.4)
    poly(draw, T([(-20, -10), (-28, -47), (-11, -50), (-2, -12)]), fill=(187, 181, 161))
    line(draw, T([(-24, -28), (8, -34)]), fill=(153, 147, 129), width=1.3)
    # detached wing lying on the ground
    poly(draw, T([(24, 22), (88, 34), (104, 17), (48, 9)]),
         fill=(228, 222, 202), outline=(72, 56, 38), width=2.4)
    line(draw, T([(34, 22), (92, 31)]), fill=(157, 151, 132), width=1.4)
    # torn metal panel
    poly(draw, T([(-104, 28), (-74, 34), (-82, 46), (-112, 40)]),
         fill=(198, 192, 172), outline=(95, 88, 70), width=1.6)
    # scattered expedition gear
    for cx, cy, s in [(-102, 14, 0.9), (96, 36, 1.0), (116, 30, 0.7)]:
        rectangle(draw, cx - 10 * s, cy - 9 * s, cx + 10 * s, cy + 9 * s,
                  fill=(166, 111, 58), outline=(85, 52, 24), width=2, radius=1)
        line(draw, [(cx - 8 * s, cy - 2 * s), (cx + 8 * s, cy - 2 * s)],
             fill=(112, 70, 32), width=1)
    rectangle(draw, x - 86, y + 34, x - 62, y + 48, fill=(92, 70, 48),
              outline=(55, 41, 27), width=1.6, radius=2)
    line(draw, [(x - 84, y + 38), (x - 64, y + 38)], fill=(201, 169, 110), width=1.4)
    # smoke plume
    for i in range(10):
        rr = 9 + i * 2.9
        ellipse(draw, x - 28 + i * 4, y - 32 - i * 11, rr, rr * 0.72,
                fill=(243, 243, 236, max(6, 100 - i * 10)))
    # warning flag + signpost
    draw_wood_post(draw, x + 128, y + 18, 42, 3)
    poly(draw, [(x + 128, y - 24), (x + 162, y - 16), (x + 128, y - 6)],
         fill=(213, 69, 48))
    draw_signpost(draw, x - 122, y + 32, 58, 24, -3)

def draw_jungle_camp(draw, x, y):
    # stilt hut
    for sx in (-36, 36):
        rectangle(draw, x + sx - 3, y - 4, x + sx + 3, y + 18, fill=C(WOOD_DARK))
    rectangle(draw, x - 46, y - 40, x + 46, y - 2, fill=(177, 126, 70), outline=(82, 50, 22), width=2.4, radius=2)
    # thatch roof
    roof = [(x - 62, y - 38), (x - 34, y - 76), (x, y - 88), (x + 34, y - 76), (x + 62, y - 38),
            (x + 42, y - 30), (x - 42, y - 30)]
    poly(draw, roof, fill=(201, 158, 76), outline=(95, 59, 25), width=2.4)
    for i in range(6):
        xx = x - 44 + i * 17
        line(draw, [(xx, y - 38), (xx + 4, y - 76 + abs(i - 2.5) * 7)],
             fill=(148, 106, 45, 150), width=1.4)
    # door and window
    rectangle(draw, x - 9, y - 30, x + 8, y - 2, fill=(92, 57, 26), outline=(57, 34, 15), width=1.5)
    ellipse(draw, x + 24, y - 23, 7, 6, fill=(111, 203, 218), outline=(76, 51, 25), width=1.4)
    # torches
    for sx in (-58, 58):
        draw_wood_post(draw, x + sx, y + 4, 25, 3)
        ellipse(draw, x + sx, y - 24, 5, 8, fill=(255, 158, 52, 220))
        ellipse(draw, x + sx, y - 26, 3, 5, fill=(255, 229, 112, 240))
    # totem / sign
    draw_signpost(draw, x + 74, y + 2, 56, 26, 3)
    # crates
    rectangle(draw, x - 70, y + 4, x - 54, y + 20, fill=(166, 111, 58), outline=(85, 52, 24), width=1.6)

def draw_river_home(draw, x, y):
    # dock
    for sx in (-40, 0, 40):
        draw_wood_post(draw, x + sx, y + 28, 20, 4)
    rectangle(draw, x - 56, y + 18, x + 56, y + 27, fill=C(WOOD_LIGHT), outline=C(WOOD_DARK), width=1.6)
    for i in range(5):
        line(draw, [(x - 54, y + 19 + i * 2), (x + 54, y + 19 + i * 2)], fill=(110, 67, 31, 80), width=0.7)
    # stilt house
    rectangle(draw, x - 48, y - 44, x + 48, y + 6, fill=(247, 213, 158), outline=(82, 50, 22), width=2.4, radius=2)
    roof = [(x - 62, y - 42), (x, y - 80), (x + 62, y - 42), (x + 50, y - 34), (x - 50, y - 34)]
    poly(draw, roof, fill=(67, 146, 172), outline=(38, 81, 99), width=2.4)
    for i in range(5):
        line(draw, [(x - 44 + i * 22, y - 38), (x - 10 + i * 10, y - 62)], fill=(40, 103, 125, 90), width=1.2)
    rectangle(draw, x - 12, y - 28, x + 10, y + 6, fill=(86, 55, 27), outline=(58, 36, 18), width=1.5)
    rectangle(draw, x + 22, y - 28, x + 38, y - 14, fill=(124, 216, 229), outline=(54, 39, 22), width=1.5)
    # canoe
    poly(draw, [(x + 64, y + 24), (x + 116, y + 20), (x + 108, y + 34), (x + 70, y + 33)],
         fill=(139, 84, 42), outline=(76, 42, 19), width=2)
    for i in range(3):
        ellipse(draw, x + 70 + i * 35, y + 45, 18, 4, fill=(230, 252, 255, 45))
    # hanging lantern
    line(draw, [(x - 46, y - 10), (x - 46, y + 6)], fill=C(WOOD_DARK), width=1)
    ellipse(draw, x - 46, y + 10, 5, 6, fill=(255, 207, 96, 230))

def draw_repair_site(draw, x, y):
    # dirt patch
    ellipse(draw, x + 6, y + 20, 95, 34, fill=(171, 134, 82, 180))
    ellipse(draw, x + 6, y + 18, 78, 24, fill=(195, 158, 99, 160))
    # truck body
    rectangle(draw, x - 46, y - 26, x + 18, y + 10, fill=(61, 119, 166), outline=(37, 65, 88), width=2.2, radius=3)
    rectangle(draw, x - 34, y - 44, x - 2, y - 24, fill=(91, 160, 202), outline=(37, 65, 88), width=2.2, radius=3)
    # windshield
    poly(draw, [(x - 30, y - 40), (x - 12, y - 40), (x - 8, y - 28), (x - 30, y - 28)],
         fill=(174, 228, 239), outline=(49, 75, 88), width=1.4)
    # hood open
    poly(draw, [(x + 12, y - 24), (x + 54, y - 40), (x + 56, y - 30), (x + 20, y - 14)],
         fill=(82, 146, 188), outline=(37, 65, 88), width=2)
    # wheels
    for wx in (x - 30, x + 30):
        ellipse(draw, wx, y + 12, 13, 13, fill=(44, 42, 38), outline=(22, 21, 19), width=2)
        ellipse(draw, wx, y + 12, 6, 6, fill=(153, 154, 148))
    # toolbox / cones
    rectangle(draw, x + 68, y + 4, x + 94, y + 22, fill=(196, 62, 48), outline=(95, 36, 25), width=2, radius=1)
    line(draw, [(x + 70, y + 13), (x + 92, y + 13)], fill=(237, 203, 120), width=2)
    for i in range(2):
        cx = x - 62 + i * 18
        poly(draw, [(cx - 6, y + 18), (cx, y - 4), (cx + 6, y + 18)], fill=(238, 141, 52),
             outline=(122, 66, 26), width=1.4)
    # tent
    poly(draw, [(x + 62, y - 40), (x + 92, y - 8), (x + 32, y - 8)], fill=(224, 191, 122),
         outline=(97, 71, 34), width=2)
    poly(draw, [(x + 62, y - 40), (x + 78, y - 8), (x + 46, y - 8)], fill=(197, 159, 96),
         outline=(97, 71, 34), width=1.2)

def draw_mastery(draw, x, y):
    # rocky summit + monument
    draw_rock(draw, x - 52, y + 34, 2.2, random.Random(4))
    draw_rock(draw, x + 46, y + 32, 1.9, random.Random(5))
    # stepped plinth
    rectangle(draw, x - 40, y - 8, x + 40, y + 28, fill=(168, 158, 132), outline=(83, 76, 58), width=2.2, radius=2)
    rectangle(draw, x - 30, y - 22, x + 30, y - 6, fill=(201, 191, 160), outline=(83, 76, 58), width=2.2, radius=2)
    # columns
    for sx in (-24, 24):
        rectangle(draw, x + sx - 6, y - 68, x + sx + 6, y - 20, fill=(226, 217, 187),
                  outline=(92, 82, 61), width=1.8)
        line(draw, [(x + sx - 3, y - 64), (x + sx - 3, y - 24)], fill=(255, 249, 224, 120), width=1.2)
    # golden dome / trophy
    ellipse(draw, x, y - 82, 23, 23, fill=(255, 206, 74), outline=(151, 98, 22), width=2.4)
    ellipse(draw, x - 6, y - 88, 8, 8, fill=(255, 242, 170, 200))
    poly(draw, [(x - 30, y - 68), (x, y - 98), (x + 30, y - 68), (x + 22, y - 64), (x, y - 84), (x - 22, y - 64)],
         fill=(255, 185, 54), outline=(151, 98, 22), width=2)
    # banners
    for sx, col in [(-44, (213, 71, 60)), (44, (55, 131, 191))]:
        draw_wood_post(draw, x + sx, y + 4, 55, 3)
        poly(draw, [(x + sx, y - 50), (x + sx + 18, y - 44), (x + sx + 18, y - 24), (x + sx, y - 30)],
             fill=C(col))
    # rays
    for i in range(8):
        ang = math.tau * i / 8
        line(draw, [(x + math.cos(ang) * 28, y - 82 + math.sin(ang) * 28),
                    (x + math.cos(ang) * 38, y - 82 + math.sin(ang) * 38)],
             fill=(255, 224, 128, 80), width=1.4)

def draw_home(draw, x, y):
    # garden
    ellipse(draw, x + 10, y + 28, 86, 30, fill=(126, 184, 85, 160))
    # cottage body
    rectangle(draw, x - 52, y - 38, x + 44, y + 20, fill=(250, 223, 172), outline=(90, 54, 24), width=2.4, radius=2)
    # roof
    roof = [(x - 68, y - 34), (x - 4, y - 76), (x + 60, y - 34), (x + 50, y - 26), (x - 4, y - 63), (x - 58, y - 26)]
    poly(draw, roof, fill=(196, 78, 56), outline=(92, 38, 27), width=2.6)
    for i in range(4):
        line(draw, [(x - 44 + i * 19, y - 33), (x - 4 + i * 13, y - 65)], fill=(230, 118, 85, 80), width=1.4)
    # chimney
    rectangle(draw, x + 22, y - 74, x + 38, y - 44, fill=(159, 105, 67), outline=(85, 50, 24), width=2)
    for i in range(3):
        ellipse(draw, x + 30 + i * 4, y - 82 - i * 9, 7 + i * 2, 5 + i * 1.4, fill=(240, 239, 230, 60 - i * 10))
    # door + windows
    rectangle(draw, x - 10, y - 18, x + 10, y + 20, fill=(105, 67, 34), outline=(65, 39, 18), width=1.8, radius=2)
    for wx in (-36, 26):
        rectangle(draw, x + wx - 10, y - 22, x + wx + 10, y - 2, fill=(139, 218, 229),
                  outline=(70, 45, 22), width=1.8, radius=1)
        line(draw, [(x + wx, y - 22), (x + wx, y - 2)], fill=(70, 45, 22), width=1.2)
        line(draw, [(x + wx - 10, y - 12), (x + wx + 10, y - 12)], fill=(70, 45, 22), width=1.2)
    # fence
    for i in range(6):
        fx = x - 74 + i * 30
        draw_wood_post(draw, fx, y + 34, 18, 3)
        line(draw, [(fx - 14, y + 26), (fx + 16, y + 26)], fill=(215, 193, 151), width=1.4)
        line(draw, [(fx - 14, y + 31), (fx + 16, y + 31)], fill=(215, 193, 151), width=1.4)
    draw_signpost(draw, x + 78, y + 18, 60, 25, 3)

# Paths are redrawn above the canopy so the route between destinations stays
# legible instead of disappearing under the undergrowth.
for tr in trails:
    line(d, [(x + 2, y + 3) for x, y in tr], fill=(77, 82, 42, 90), width=22)
    line(d, tr, fill=(178, 146, 88, 255), width=18)
    line(d, tr, fill=(222, 190, 132, 255), width=11)
    line(d, tr, fill=(244, 220, 166, 110), width=4)

# Landmark structures are stamped through a scale pass so they read at device
# resolution and feel like destinations rather than tiny props.
def stamp_structure(fn, x, y, scale=1.3, pad=250, cy_offset=-18):
    tmp = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
    td = ImageDraw.Draw(tmp)
    fn(td, x, y)
    cx, cy = x, y + cy_offset
    box = (int((cx - pad) * S), int((cy - pad) * S), int((cx + pad) * S), int((cy + pad) * S))
    crop = tmp.crop(box)
    nw, nh = int(crop.width * scale), int(crop.height * scale)
    crop = crop.resize((nw, nh), Image.Resampling.LANCZOS)
    dest = (int(cx * S) - nw // 2, int(cy * S) - nh // 2)
    base.alpha_composite(crop, dest)

# Landmarks sit slightly to one side of their marker pin so the illustrated
# buildings remain visible instead of disappearing under the mission badge.
stamp_structure(draw_crash_site, LANDMARKS["crash"][0] - 12, LANDMARKS["crash"][1] - 6, scale=1.16, pad=220, cy_offset=6)
stamp_structure(draw_jungle_camp, LANDMARKS["simile"][0] - 20, LANDMARKS["simile"][1] + 6, scale=1.14, pad=200)
stamp_structure(draw_river_home, LANDMARKS["metaphor"][0] - 30, LANDMARKS["metaphor"][1] + 30, scale=1.12, pad=200)
stamp_structure(draw_repair_site, LANDMARKS["personification"][0] + 20, LANDMARKS["personification"][1] + 8, scale=1.18, pad=220, cy_offset=-6)
stamp_structure(draw_mastery, LANDMARKS["mastery"][0] + 26, LANDMARKS["mastery"][1] + 6, scale=1.02, pad=200)
stamp_structure(draw_home, LANDMARKS["home"][0] + 24, LANDMARKS["home"][1] + 10, scale=1.06, pad=200)

# ---------------------------------------------------------------- foreground vegetation
fg = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
fgd = ImageDraw.Draw(fg)
rnd = random.Random(5150)
# coastal palms and big foreground trees around edges; keep markers clear
front_points = []
for i in range(260):
    x = rnd.uniform(20, W - 20)
    y = rnd.uniform(560, 1030)
    if blocked_at(x, y):
        continue
    # avoid landmark marker/label columns
    if any(abs(x - lx) < 105 and y > ly - 20 for lx, ly in LANDMARKS.values()):
        continue
    front_points.append((x, y))
front_points.sort(key=lambda p: p[1])
for x, y in front_points[:130]:
    s = rnd.uniform(0.8, 1.35)
    r = rnd.random()
    if r < 0.2:
        draw_palm(fgd, x, y, s, rnd)
    elif r < 0.72:
        draw_broadleaf(fgd, x, y, s, rnd, flowers=rnd.random() < 0.25)
    elif r < 0.86:
        draw_bush(fgd, x, y, s * 1.1, rnd)
    else:
        draw_banana(fgd, x, y, s * 1.1, rnd)
base = Image.alpha_composite(base, fg)
d = ImageDraw.Draw(base)

# coastal rocks / small details
rnd = random.Random(9090)
for i in range(80):
    x = rnd.uniform(40, W - 40)
    y = rnd.uniform(330, 990)
    if land_np.getpixel((int(x), int(y))) > 128:
        # rocks near shore only if close to water
        if any(land_np.getpixel((int(x + dx), int(y + dy))) < 128
               for dx, dy in [(-14, 0), (14, 0), (0, -14), (0, 14)]):
            draw_rock(d, x, y, rnd.uniform(0.6, 1.4), rnd)
    else:
        # shallow-water rocks
        if any(land_np.getpixel((int(x + dx), int(y + dy))) > 128
               for dx, dy in [(-16, 0), (16, 0), (0, -16), (0, 16)]):
            draw_rock(d, x, y, rnd.uniform(0.55, 1.0), rnd, moss=False)

# grass and flowers along trails / clearings
for i in range(180):
    x = rnd.uniform(30, W - 30)
    y = rnd.uniform(320, 980)
    if blocked_at(x, y):
        continue
    if rnd.random() < 0.5:
        draw_grass_tuft(d, x, y, rnd.uniform(0.7, 1.2), rnd)
    else:
        c = rnd.choice([(255, 214, 86), (255, 128, 154), (250, 250, 240), (255, 148, 80)])
        for k in range(4):
            ellipse(d, x + rnd.uniform(-3, 3), y - 3 + rnd.uniform(-2, 2), 2.0, 2.0, fill=C(c))
        line(d, [(x, y), (x, y - 6)], fill=(72, 135, 59, 200), width=1)

# ---------------------------------------------------------------- bridges
def draw_rope_bridge(draw, x, y, w=150, h=44):
    # planks
    for i in range(11):
        t = i / 10
        px = x - w / 2 + t * w
        py = y + math.sin(t * math.pi) * h * 0.45
        line(draw, [(px - 7, py - 3), (px + 7, py + 1)], fill=(177, 126, 70, 255), width=3.2)
        line(draw, [(px - 7, py - 3), (px + 7, py + 1)], fill=(116, 74, 34, 255), width=0.8)
    # ropes
    left = [(x - w / 2, y - 30)]
    mid = [(x, y + h * 0.65)]
    right = [(x + w / 2, y - 30)]
    pts = catmull_rom([left[0], (x - w * 0.25, y - 18 + h * 0.2), mid[0],
                       (x + w * 0.25, y - 18 + h * 0.2), right[0]], 18)
    line(draw, pts, fill=(91, 61, 30, 255), width=2.2)
    for side in (-1, 1):
        python = [(x - w / 2, y - 24 + side * 4)]
        end = [(x + w / 2, y - 24 + side * 4)]
        pp = catmull_rom([python[0], (x, y + h * 0.7 + side * 4), end[0]], 18)
        line(draw, pp, fill=(103, 70, 35, 240), width=1.6)
    # posts
    for px in (x - w / 2, x + w / 2):
        draw_wood_post(draw, px, y + 8, 42, 5)

def draw_plank_bridge(draw, x, y, w=120):
    for i in range(9):
        px = x - w / 2 + i * w / 8
        rectangle(draw, px - 7, y - 2, px + 7, y + 9, fill=C(WOOD_LIGHT), outline=C(WOOD_DARK), width=1.2, radius=1)
    line(draw, [(x - w / 2 - 4, y + 2), (x + w / 2 + 4, y + 2)], fill=(95, 58, 26, 220), width=2)
    line(draw, [(x - w / 2 - 4, y + 8), (x + w / 2 + 4, y + 8)], fill=(95, 58, 26, 220), width=2)

draw_rope_bridge(d, 962, 494, 176, 34)

# boulders and riffles break up the long channel and sell the river as a real
# highland stream rather than a painted flume.
rock_rnd = random.Random(919)
rn = normals(river)
for _i in range(11):
    idx = int(len(river) * rock_rnd.uniform(0.06, 0.66))
    x, y = river[idx]
    nx, ny = rn[idx]
    t = idx / max(1, len(river) - 1)
    hw_mid = 200 * (0.34 + 0.66 * t) * 0.5
    off = rock_rnd.uniform(-hw_mid * 0.55, hw_mid * 0.55)
    rx, ry = x + nx * off, y + ny * off
    ellipse(d, rx, ry + 1, rock_rnd.uniform(5, 9), rock_rnd.uniform(2.2, 3.6),
            fill=(196, 232, 246, 70))
    draw_rock(d, rx, ry, rock_rnd.uniform(0.5, 0.95), rock_rnd, moss=rock_rnd.random() < 0.5)
    for _k in range(2):
        ellipse(d, rx + rock_rnd.uniform(-16, 16), ry + rock_rnd.uniform(6, 12),
                rock_rnd.uniform(3, 6), rock_rnd.uniform(1.2, 2.0),
                fill=(220, 246, 252, 40))

# ---------------------------------------------------------------- water life
rnd = random.Random(2020)
# lily pads near river bends
for cx, cy, n in [(1250, 600, 8), (1200, 640, 6), (1160, 790, 7), (1230, 900, 6)]:
    for i in range(n):
        x = cx + rnd.uniform(-42, 42)
        y = cy + rnd.uniform(-24, 24)
        ellipse(d, x, y, rnd.uniform(5, 10), rnd.uniform(3, 6), fill=(67, 155, 82, 235))
        line(d, [(x, y), (x + rnd.uniform(4, 8), y + rnd.uniform(-2, 2))], fill=(40, 105, 56, 180), width=1)
        if rnd.random() < 0.35:
            ellipse(d, x + 2, y - 2, 2.4, 2.4, fill=(255, 196, 218, 240))

# ocean foam around islets
foam2 = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
f2 = ImageDraw.Draw(foam2)
for b in islet_blobs:
    ring = grow(b, 12)
    f2.line([pt(x, y) for x, y in ring + [ring[0]]], fill=(255, 255, 255, 150), width=sc(2), joint="curve")
foam2 = foam2.filter(ImageFilter.GaussianBlur(sc(1.0)))
base = Image.alpha_composite(base, foam2)
d = ImageDraw.Draw(base)

# small sailing boat near home island
def draw_boat(draw, x, y, s=1.0):
    poly(draw, [(x - 24 * s, y), (x + 26 * s, y), (x + 16 * s, y + 11 * s), (x - 14 * s, y + 11 * s)],
         fill=(136, 82, 41), outline=(73, 42, 20), width=1.8)
    line(draw, [(x, y), (x, y - 44 * s)], fill=(77, 48, 24), width=2)
    poly(draw, [(x + 2 * s, y - 40 * s), (x + 26 * s, y - 2 * s), (x + 2 * s, y - 2 * s)],
         fill=(249, 243, 215), outline=(120, 88, 50), width=1.4)
    poly(draw, [(x - 2 * s, y - 34 * s), (x - 22 * s, y - 2 * s), (x - 2 * s, y - 2 * s)],
         fill=(242, 110, 96), outline=(120, 88, 50), width=1.4)
    ellipse(draw, x, y + 15 * s, 28 * s, 5 * s, fill=(230, 252, 255, 80))
draw_boat(d, 1132, 576, 1.05)

# birds
for bx, by, bs in [(300, 170, 1.0), (340, 150, 0.7), (1280, 130, 0.9), (1320, 115, 0.6), (690, 100, 0.7)]:
    line(d, [(bx - 9 * bs, by), (bx, by - 5 * bs), (bx + 3 * bs, by - 1 * bs)], fill=(54, 84, 101, 140), width=1.6)
    line(d, [(bx + 3 * bs, by - 1 * bs), (bx + 6 * bs, by - 6 * bs), (bx + 12 * bs, by - 4 * bs)],
         fill=(54, 84, 101, 140), width=1.6)

# frame foliage omitted (the UI frame supplies the border)

# ---------------------------------------------------------------- atmosphere / color grade
# sun rays from upper-left
rays = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
rd = ImageDraw.Draw(rays)
for i in range(7):
    x0 = -100 + i * 190
    poly(rd, [(x0, 0), (x0 + 120, 0), (x0 + 520, 900), (x0 + 360, 900)],
         fill=(255, 245, 205, 10))
rays = rays.filter(ImageFilter.GaussianBlur(sc(18)))
base = Image.alpha_composite(base, rays)

# warm light top-left + cool shade lower-right
light = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
ld = ImageDraw.Draw(light)
for i in range(30, 0, -1):
    ellipse(ld, 260, 80, 120 + i * 40, 80 + i * 26, fill=(255, 226, 150, 2))
light = light.filter(ImageFilter.GaussianBlur(sc(30)))
base = Image.alpha_composite(base, light)

# vignette (kept gentle so the tropical colors stay vivid on device)
vign = Image.new("L", (CW, CH), 0)
vd = ImageDraw.Draw(vign)
for i in range(24):
    inset = i * 26
    vd.rounded_rectangle([inset, inset, CW - inset, CH - inset], radius=sc(40), outline=255 - i * 8, width=sc(50))
vign = vign.filter(ImageFilter.GaussianBlur(sc(60)))
shade = Image.new("RGBA", (CW, CH), (36, 20, 8, 255))
shade.putalpha(vign.point(lambda v: int(v * 0.26)))
base = Image.alpha_composite(base, shade)

# final downscale
out = base.convert("RGB").resize((W, H), Image.Resampling.LANCZOS)
out = ImageEnhance.Color(out).enhance(1.12)
out = ImageEnhance.Contrast(out).enhance(1.045)
out = ImageEnhance.Brightness(out).enhance(1.035)
out.save(OUT, optimize=True)
print("wrote", OUT, out.size)
