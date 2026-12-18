"""Generate Metaphor river map background + boat hull art (PIL, supersampled).
Outputs:
  assets/art/backgrounds/bg_map_metaphor_river.png  (1920x1080, opaque)
  assets/art/world_map/ui/boat_hull.png             (transparent)
Stylized flat illustration matching the approved Metaphor map target:
sky/mountains/jungle, temple + waterfall top-right, wide blue river,
decorative islets, dock foreground. Node islands/menu are Godot components.
"""
import math, random
from PIL import Image, ImageDraw, ImageFilter

W, H = 1920, 1080
S = 2  # supersample
random.seed(42)

def sc(v):
    return v * S

def rect(d, box, **kw):
    d.rectangle([sc(box[0]), sc(box[1]), sc(box[2]), sc(box[3])], **kw)

def ellipse(d, box, **kw):
    d.ellipse([sc(box[0]), sc(box[1]), sc(box[2]), sc(box[3])], **kw)

def poly(d, pts, **kw):
    d.polygon([(sc(x), sc(y)) for x, y in pts], **kw)

def line(d, pts, w=3, **kw):
    d.line([(sc(x), sc(y)) for x, y in pts], width=max(1, int(sc(w))), **kw)

def lerp_c(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))

# ---------------------------------------------------------------- background
img = Image.new("RGB", (W * S, H * S), (255, 255, 255))
d = ImageDraw.Draw(img, "RGBA")

# sky gradient
top_c, hor_c = (110, 205, 245), (205, 240, 252)
for y in range(0, 430):
    c = lerp_c(top_c, hor_c, y / 430.0)
    d.rectangle([0, sc(y), sc(W), sc(y + 1)], fill=c)

# sun glow top-right
for r, a in [(260, 26), (190, 40), (120, 60)]:
    ellipse(d, (1560 - r, 60 - r, 1560 + r, 60 + r), fill=(255, 246, 190, a))

# clouds
def cloud(cx, cy, s):
    for dx, dy, rx, ry in [(0, 0, 95, 34), (-70, 8, 62, 26), (72, 8, 66, 27), (-28, -14, 58, 28), (30, -12, 54, 24)]:
        ellipse(d, (cx + (dx - rx) * s, cy + (dy - ry) * s, cx + (dx + rx) * s, cy + (dy + ry) * s), fill=(255, 255, 255, 235))

cloud(360, 92, 1.0); cloud(1020, 70, 0.8); cloud(1620, 150, 0.9); cloud(700, 150, 0.65); cloud(60, 190, 0.7)

# distant mountains
poly(d, [(0, 400), (220, 275), (430, 360), (640, 265), (880, 370), (1120, 285), (1360, 365), (1600, 290), (1920, 380), (1920, 460), (0, 460)], fill=(122, 168, 205))
poly(d, [(0, 430), (300, 335), (560, 415), (820, 330), (1100, 420), (1380, 340), (1660, 415), (1920, 355), (1920, 480), (0, 480)], fill=(94, 150, 118))

# far jungle canopy band
for x in range(-40, W + 40, 46):
    y = 350 + random.randint(-14, 22)
    r = random.randint(38, 66)
    g = random.choice([(46, 125, 62), (58, 142, 70), (38, 112, 54), (70, 155, 76)])
    ellipse(d, (x - r, y - r, x + r, y + int(r * 0.8)), fill=g + (255,))

# near jungle sides (left/right framing trees)
def tree_cluster(cx, cy, n, spread, rmin, rmax):
    for _ in range(n):
        x = cx + random.randint(-spread, spread)
        y = cy + random.randint(-spread // 2, spread // 2)
        r = random.randint(rmin, rmax)
        g = random.choice([(34, 102, 48), (44, 122, 58), (58, 140, 66), (28, 92, 44)])
        ellipse(d, (x - r, y - r, x + r, y + int(r * 0.85)), fill=g + (255,))

tree_cluster(90, 330, 26, 110, 45, 95)
tree_cluster(1840, 340, 26, 110, 45, 95)
tree_cluster(150, 470, 16, 90, 40, 80)
tree_cluster(1800, 480, 16, 90, 40, 80)

# temple (top-right, stone blocks + arched glowing doorway)
def stone_block(x, y, w, h, tone):
    c = tone
    rect(d, (x, y, x + w, y + h), fill=c)
    rect(d, (x, y, x + w, y + 8), fill=tuple(min(255, v + 22) for v in c))
    rect(d, (x, y + h - 8, x + w, y + h), fill=tuple(max(0, v - 26) for v in c))
    d.rectangle([sc(x), sc(y), sc(x + w), sc(y + h)], outline=(86, 96, 104), width=max(1, sc(3)))

TX, TY = 1408, 118
stone_block(TX, TY + 150, 330, 150, (158, 168, 176))
stone_block(TX + 24, TY + 92, 282, 66, (170, 180, 188))
stone_block(TX + 64, TY + 40, 202, 60, (182, 192, 200))
stone_block(TX + 108, TY, 114, 48, (194, 204, 212))
# tower notch + small window
rect(d, (TX + 150, TY + 62, TX + 180, TY + 96), fill=(70, 84, 94))
# doorway arch (dark) + steps
rect(d, (TX + 128, TY + 168, TX + 202, TY + 300), fill=(52, 58, 66))
ellipse(d, (TX + 128, TY + 138, TX + 202, TY + 212), fill=(52, 58, 66))
for i in range(3):
    rect(d, (TX + 116 - i * 14, TY + 298 + i * 16, TX + 214 + i * 14, TY + 312 + i * 16), fill=(150 - i * 12, 160 - i * 12, 168 - i * 12))
# glowing book in doorway
gx, gy = TX + 165, TY + 222
for r, a in [(74, 60), (52, 110), (34, 170)]:
    ellipse(d, (gx - r, gy - r // 2, gx + r, gy + r // 2), fill=(255, 196, 64, a))
poly(d, [(gx - 34, gy - 22), (gx - 4, gy - 30), (gx - 4, gy + 16), (gx - 34, gy + 24)], fill=(255, 240, 190))
poly(d, [(gx + 34, gy - 22), (gx + 4, gy - 30), (gx + 4, gy + 16), (gx + 34, gy + 24)], fill=(255, 230, 170))
line(d, [(gx - 26, gy - 12), (gx - 10, gy - 16)], 3, fill=(150, 110, 60))
line(d, [(gx + 26, gy - 12), (gx + 10, gy - 16)], 3, fill=(150, 110, 60))

# waterfall left of temple (cliff face behind the falls)
poly(d, [(1266, 70), (1420, 70), (1440, 300), (1412, 438), (1262, 438), (1246, 260)], fill=(128, 140, 142))
poly(d, [(1266, 70), (1420, 70), (1426, 150), (1260, 150)], fill=(146, 158, 160))
poly(d, [(1296, 96), (1388, 96), (1402, 430), (1284, 430)], fill=(150, 170, 178))
for i in range(9):
    x = 1304 + i * 10
    c = random.choice([(190, 235, 250), (160, 220, 248), (215, 246, 252)])
    line(d, [(x, 104), (x - 8, 428)], 7, fill=c + (235,))
# foam at base
for i in range(16):
    x = 1290 + random.randint(0, 110); y = 424 + random.randint(-6, 14)
    ellipse(d, (x - 18, y - 8, x + 18, y + 8), fill=(255, 255, 255, 210))

# river / lake (big body, wavy top edge)
river_top = []
for x in range(0, W + 1, 120):
    river_top.append((x, 372 + int(16 * math.sin(x / 260.0)) + random.randint(-6, 6)))
river_pts = river_top + [(W, H), (0, H)]
poly(d, river_pts, fill=(38, 158, 214))
# depth gradient bands (translucent)
for i, (yy, col, a) in enumerate([(430, (90, 200, 240), 46), (560, (30, 140, 205), 40), (720, (18, 116, 190), 46), (900, (12, 96, 172), 50)]):
    d.rectangle([0, sc(yy), sc(W), sc(yy + 170)], fill=col + (a,))
# sparkle streaks
for _ in range(90):
    x = random.randint(30, W - 90); y = random.randint(420, H - 60); ln = random.randint(18, 58)
    c = random.choice([(255, 255, 255, 120), (190, 235, 252, 130), (255, 255, 255, 80)])
    line(d, [(x, y), (x + ln, y)], 4, fill=c)
# foam ripple rings at node positions (under Godot islands)
NODES = [(0.437, 0.405), (0.605, 0.400), (0.790, 0.400), (0.498, 0.532), (0.682, 0.532),
         (0.888, 0.532), (0.413, 0.675), (0.587, 0.675), (0.755, 0.675), (0.895, 0.675)]
for fx, fy in NODES:
    cx, cy = fx * W, fy * H + 46
    for rr, ww, aa in [(104, 5, 150), (126, 4, 95), (70, 4, 120)]:
        d.ellipse([sc(cx - rr), sc(cy - int(rr * 0.30)), sc(cx + rr), sc(cy + int(rr * 0.30))],
                   outline=(255, 255, 255, aa), width=max(1, int(sc(ww))))
# decorative small islets between routes
for (fx, fy, r) in [(0.30, 0.52, 34), (0.56, 0.60, 26), (0.86, 0.62, 30), (0.24, 0.70, 24), (0.66, 0.78, 30)]:
    cx, cy = fx * W, fy * H
    ellipse(d, (cx - r, cy - int(r * 0.45), cx + r, cy + int(r * 0.45)), fill=(110, 124, 120))
    ellipse(d, (cx - int(r * 0.8), cy - int(r * 0.62), cx + int(r * 0.8), cy - int(r * 0.1)), fill=(86, 164, 84))

# foreground foliage corners + flowers
tree_cluster(60, 1040, 22, 170, 55, 110)
tree_cluster(1880, 1030, 22, 170, 55, 110)
tree_cluster(90, 430, 12, 80, 40, 75)
tree_cluster(1860, 430, 12, 80, 40, 75)

def flower(cx, cy, s=1.0):
    for dx, dy in [(0, -14), (13, -5), (8, 11), (-8, 11), (-13, -5)]:
        ellipse(d, (cx + (dx - 9) * s, cy + (dy - 9) * s, cx + (dx + 9) * s, cy + (dy + 9) * s), fill=(244, 92, 140, 255))
    ellipse(d, (cx - 6 * s, cy - 6 * s, cx + 6 * s, cy + 6 * s), fill=(255, 214, 90, 255))

for (fx, fy) in [(0.055, 0.78), (0.035, 0.88), (0.93, 0.82), (0.965, 0.90), (0.50, 0.955), (0.47, 0.93)]:
    flower(fx * W, fy * H, 1.15)

# dock posts bottom-left (above bottom buttons)
for px in (300, 430):
    rect(d, (px, 792, px + 52, 920), fill=(146, 102, 56))
    rect(d, (px, 792, px + 52, 812), fill=(120, 80, 42))
    ellipse(d, (px, 778, px + 52, 806), fill=(170, 126, 70))
    rect(d, (px + 6, 800, px + 14, 910), fill=(112, 76, 40))
line(d, [(352, 812), (392, 846), (430, 812)], 7, fill=(96, 66, 36))

img = img.resize((W, H), Image.LANCZOS).filter(ImageFilter.GaussianBlur(0.4))
img.save("assets/art/backgrounds/bg_map_metaphor_river.png")
print("wrote bg_map_metaphor_river.png")

# ---------------------------------------------------------------- boat hull
bw, bh = 760, 360
boat = Image.new("RGBA", (bw * S, bh * S), (0, 0, 0, 0))
bd = ImageDraw.Draw(boat)
hull = [(26, 96), (150, 70), (420, 58), (640, 66), (716, 96), (700, 150), (600, 252), (430, 312), (210, 318), (84, 258), (30, 170)]
bd.polygon([(x * S, y * S) for x, y in hull], fill=(138, 90, 43, 255))
# plank bands
for y0, col in [(96, (168, 114, 58)), (140, (150, 98, 50)), (186, (162, 108, 54)), (232, (146, 94, 48))]:
    bd.rectangle([0, y0 * S, bw * S, (y0 + 34) * S], fill=col + (255,))
# re-cut hull shape by masking outside back to transparent using overflow draw on mask
mask = Image.new("L", (bw * S, bh * S), 0)
md = ImageDraw.Draw(mask)
md.polygon([(x * S, y * S) for x, y in hull], fill=255)
boat.putalpha(mask)
bd = ImageDraw.Draw(boat)
# rim
bd.polygon([(x * S, y * S) for x, y in [(26, 96), (150, 70), (420, 58), (640, 66), (716, 96), (700, 118), (420, 92), (150, 100), (40, 122)]], fill=(186, 130, 66, 255))
# plank seams
for yy in (132, 178, 224, 268):
    bd.line([(40 * S, yy * S), (690 * S, (yy - 18) * S)], fill=(96, 62, 30, 200), width=max(1, int(3 * S)))
# bow highlight + stern post
bd.line([(640 * S, 70 * S), (716 * S, 96 * S)], fill=(210, 156, 84, 255), width=max(1, int(6 * S)))
bd.rectangle([52 * S, 44 * S, 84 * S, 108 * S], fill=(120, 78, 40, 255))
bd.ellipse([48 * S, 36 * S, 88 * S, 60 * S], fill=(150, 100, 54, 255))
# re-apply hull mask so seams/details never spill outside the hull
boat.putalpha(Image.composite(boat.getchannel("A"), Image.new("L", boat.size, 0), mask))
boat = boat.resize((bw, bh), Image.LANCZOS)
boat.save("assets/art/world_map/ui/boat_hull.png")
print("wrote boat_hull.png")
