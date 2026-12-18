"""
FIGULEXORA - reference-style World Map HUD artwork.

Generates the illustrated pieces the client reference needs and that a flat
StyleBox cannot express:
  logo_plaque.png        arched wooden FIGULEXORA plaque + subtitle ribbon
  explorer_host.png      painted chibi explorer standing at the left edge
  sign_small_steps.png   "Small Steps... Big Dreams!" wooden sign
  gear_blue.png          blue circular settings icon in a wooden ring
  journey_panel.png      cream parchment panel with a wooden rim
  pin_*.png              mission badges (exclamation, leaf, wave, wrench,
                         trophy, house)

Run: python tools/world_map_reference_ui.py
"""
from __future__ import annotations

import math
import random
from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUT = "assets/art/world_map/ui"
FONT = "assets/fonts/Baloo2-Variable.ttf"
S = 3

INK = (74, 42, 18)
WOOD = (150, 92, 47)
WOOD_LIGHT = (208, 150, 86)
WOOD_DARK = (85, 46, 20)
CREAM = (255, 244, 214)
PARCH = (248, 229, 190)


def sc(v):
    return int(round(v * S))


def font(size, weight=800):
    f = ImageFont.truetype(FONT, sc(size))
    try:
        f.set_variation_by_axes([weight])
    except Exception:
        pass
    return f


def new(w, h):
    return Image.new("RGBA", (sc(w), sc(h)), (0, 0, 0, 0))


def save(im, name):
    im.resize((im.width // S, im.height // S), Image.Resampling.LANCZOS).save(f"{OUT}/{name}")


def ellipse(d, cx, cy, rx, ry, fill=None, outline=None, width=1):
    d.ellipse([sc(cx - rx), sc(cy - ry), sc(cx + rx), sc(cy + ry)], fill=fill,
              outline=outline, width=sc(width) if width else 1)


def poly(d, pts, fill=None, outline=None, width=1):
    d.polygon([(sc(x), sc(y)) for x, y in pts], fill=fill, outline=outline,
              width=sc(width) if width else 1)


def rect(d, x0, y0, x1, y1, fill=None, outline=None, width=1, radius=0):
    box = [sc(x0), sc(y0), sc(x1), sc(y1)]
    if radius:
        d.rounded_rectangle(box, radius=sc(radius), fill=fill, outline=outline,
                            width=sc(width) if width else 1)
    else:
        d.rectangle(box, fill=fill, outline=outline, width=sc(width) if width else 1)


def line(d, pts, fill, width=2):
    d.line([(sc(x), sc(y)) for x, y in pts], fill=fill, width=max(1, sc(width)), joint="curve")


def wood_fill(d, box, base=WOOD, light=WOOD_LIGHT, dark=WOOD_DARK, seed=1, step=9):
    x0, y0, x1, y1 = box
    rect(d, x0, y0, x1, y1, fill=base)
    rnd = random.Random(seed)
    y = y0 + step
    while y < y1:
        pts = []
        yy = y
        for x in range(int(x0), int(x1), 18):
            yy += rnd.uniform(-1.2, 1.2)
            pts.append((x, yy))
        line(d, pts, (dark[0], dark[1], dark[2], rnd.randint(30, 70)), width=1.2)
        y += step
    for i in range(max(1, int((x1 - x0) / 90))):
        cx = rnd.uniform(x0 + 20, x1 - 20)
        cy = rnd.uniform(y0 + 12, y1 - 12)
        for r in range(4, 0, -1):
            ellipse(d, cx, cy, r * 2.4, r * 1.2, outline=(dark[0], dark[1], dark[2], 60 + r * 10),
                    width=1)


def outlined_text(d, xy, text, f, fill, outline=INK, width=4, anchor="mm", spacing=0):
    x, y = xy
    if spacing:
        total = sum(d.textlength(ch, font=f) + spacing for ch in text) - spacing
        cx = x - total / 2
        for ch in text:
            d.text((sc(cx), sc(y)), ch, font=f, fill=outline, anchor="lm",
                   stroke_width=sc(width), stroke_fill=outline)
            d.text((sc(cx), sc(y)), ch, font=f, fill=fill, anchor="lm")
            cx += d.textlength(ch, font=f) + spacing
        return
    d.text((sc(x), sc(y)), text, font=f, fill=outline, anchor=anchor,
           stroke_width=sc(width), stroke_fill=outline)
    d.text((sc(x), sc(y)), text, font=f, fill=fill, anchor=anchor)


def leaf(d, x, y, ln, ang, col=(78, 152, 66), dark=(44, 104, 48)):
    pts = []
    for i in range(13):
        t = i / 12
        w = math.sin(math.pi * t) * ln * 0.22
        px = x + math.cos(ang) * ln * t
        py = y + math.sin(ang) * ln * t
        nx, ny = -math.sin(ang), math.cos(ang)
        pts.append((px + nx * w, py + ny * w))
    for i in range(12, -1, -1):
        t = i / 12
        w = math.sin(math.pi * t) * ln * 0.22
        px = x + math.cos(ang) * ln * t
        py = y + math.sin(ang) * ln * t
        nx, ny = -math.sin(ang), math.cos(ang)
        pts.append((px - nx * w, py - ny * w))
    poly(d, pts, fill=col, outline=dark, width=1.4)


# ------------------------------------------------------------------ logo
def make_logo():
    w, h = 1080, 330
    im = new(w, h)
    d = ImageDraw.Draw(im)

    # arched board: rounded top, slightly narrower bottom
    board = [(60, 250), (46, 150), (86, 82), (176, 36), (320, 20), (540, 16),
             (760, 20), (904, 36), (994, 82), (1034, 150), (1020, 250), (940, 288),
             (700, 300), (380, 300), (140, 288)]
    poly(d, board, fill=(92, 50, 22), outline=WOOD_DARK, width=7)
    inner = [(74, 244), (62, 154), (100, 94), (184, 50), (322, 36), (540, 32),
             (758, 36), (896, 50), (980, 94), (1018, 154), (1006, 244), (932, 278),
             (700, 290), (380, 290), (148, 278)]
    poly(d, inner, fill=WOOD, outline=(58, 30, 12), width=3)
    wood_mask = Image.new("L", (sc(w), sc(h)), 0)
    wm = ImageDraw.Draw(wood_mask)
    wm.polygon([(sc(x), sc(y)) for x, y in inner], fill=255)
    grain = new(w, h)
    gd = ImageDraw.Draw(grain)
    wood_fill(gd, (70, 30, 1000, 300), base=WOOD, light=WOOD_LIGHT, dark=WOOD_DARK, seed=7, step=5)
    grain.putalpha(Image.composite(grain.getchannel("A"), Image.new("L", grain.size, 0), wood_mask))
    im = Image.alpha_composite(im, grain)
    d = ImageDraw.Draw(im)
    # rim highlight
    line(d, [(100, 96), (200, 56), (400, 40), (700, 40), (890, 56), (978, 96)],
         fill=(255, 228, 174, 120), width=3)
    line(d, [(150, 276), (700, 286), (930, 274)], fill=(46, 24, 10, 110), width=4)

    # top leaves
    for i, (lx, ly, ang) in enumerate([(86, 116, -2.5), (108, 96, -2.1), (140, 82, -1.8),
                                      (974, 116, -0.62), (952, 96, -1.0), (920, 82, -1.35)]):
        leaf(d, lx, ly, 66, ang, (86, 160, 70) if i % 2 else (62, 134, 62))

    # FIGULEXORA wordmark — the compass stands in for the O (FIGULEX-◯-RA)
    f_big = font(112, 800)
    gold = (255, 201, 74)
    pre, post = "FIGULEX", "RA"
    w_pre = d.textlength(pre, font=f_big) / S
    w_post = d.textlength(post, font=f_big) / S
    compass_d = 100
    gap = 14
    total = w_pre + compass_d + 2 * gap + w_post
    start = 540 - total / 2
    x = start
    def draw_word(cx: float, word: str) -> float:
        """Outlined two-pass glyphs; returns new cx."""
        for ch in word:
            d.text((sc(cx), sc(148)), ch, font=f_big, fill=(58, 30, 10), anchor="lm",
                   stroke_width=sc(7), stroke_fill=(58, 30, 10))
            d.text((sc(cx), sc(148)), ch, font=f_big, fill=gold, anchor="lm")
            cx += d.textlength(ch, font=f_big) / S
        return cx
    x = draw_word(x, pre)
    # compass stands in for the O
    compass_x = x + gap + compass_d / 2
    cy = 146
    x += 2 * gap + compass_d
    draw_word(x, post)

    # subtitle ribbon
    ribbon = [(150, 224), (930, 224), (960, 258), (930, 292), (150, 292), (120, 258)]
    poly(d, ribbon, fill=(255, 240, 204), outline=(72, 40, 16), width=4)
    poly(d, [(150, 232), (930, 232), (948, 258), (930, 284), (150, 284), (132, 258)],
         fill=(250, 232, 190), outline=(196, 158, 98), width=2)
    outlined_text(d, (540, 258), "THE GREAT LANGUAGE ADVENTURE", font(44, 700),
                  (120, 66, 22), (255, 245, 216), 3)

    # compass in place of the O
    ellipse(d, compass_x, cy, 50, 50, fill=(46, 88, 140), outline=(58, 30, 10), width=7)
    ellipse(d, compass_x, cy, 41, 41, fill=(226, 196, 132), outline=(120, 76, 34), width=3)
    for i in range(8):
        a = math.tau * i / 8
        rr = 32 if i % 2 == 0 else 20
        poly(d, [(compass_x + math.cos(a) * rr, cy + math.sin(a) * rr),
                 (compass_x + math.cos(a + 0.35) * 8, cy + math.sin(a + 0.35) * 8),
                 (compass_x + math.cos(a - 0.35) * 8, cy + math.sin(a - 0.35) * 8)],
             fill=(196, 62, 44) if i % 2 == 0 else (96, 62, 32))
    ellipse(d, compass_x, cy, 9, 9, fill=(255, 238, 186), outline=(90, 54, 24), width=2)
    d.arc([sc(compass_x - 52), sc(cy - 52), sc(compass_x + 52), sc(cy + 52)], 200, 330,
          fill=(255, 236, 176, 140), width=sc(3))

    # soft drop shadow from the silhouette
    alpha = im.getchannel("A").point(lambda v: int(v * 0.45))
    shadow = Image.new("RGBA", im.size, (30, 16, 6, 0))
    shadow.putalpha(alpha.filter(ImageFilter.GaussianBlur(sc(9))))
    canvas = Image.new("RGBA", (im.width, im.height + sc(10)), (0, 0, 0, 0))
    canvas.alpha_composite(shadow, (0, sc(10)))
    canvas.alpha_composite(im, (0, 0))
    save(canvas, "logo_plaque.png")


# ------------------------------------------------------------------ explorer
def make_explorer():
    W2, H2 = 540, 880
    im = new(W2, H2)
    d = ImageDraw.Draw(im)
    OUTL = (63, 36, 18)
    SKIN = (250, 205, 166)
    SKIN_SH = (226, 166, 126)
    HAIR = (108, 62, 28)
    HAIR_L = (148, 92, 44)
    HAT = (240, 196, 120)
    HAT_SH = (206, 152, 82)
    HAT_DARK = (150, 96, 40)
    SHIRT = (238, 226, 188)
    SHIRT_SH = (204, 184, 140)
    PACK = (44, 99, 168)
    PACK_SH = (30, 70, 128)
    SHORTS = (96, 126, 72)
    BOOT = (104, 66, 36)

    def o(fn, *a, **k):
        return fn(d, *a, **k)

    # ground shadow
    ellipse(d, 268, 848, 150, 26, fill=(40, 76, 48, 80))

    # backpack (behind body)
    poly(d, [(318, 350), (404, 372), (418, 560), (330, 576), (300, 470)],
         fill=PACK, outline=OUTL, width=5)
    poly(d, [(330, 372), (404, 390), (414, 520), (338, 528)],
         fill=PACK_SH)
    rect(d, 322, 430, 412, 470, fill=(86, 140, 200), outline=OUTL, width=3, radius=8)
    rect(d, 334, 534, 404, 560, fill=(70, 118, 178), outline=OUTL, width=3, radius=8)
    # straps
    line(d, [(318, 360), (300, 430), (306, 500)], fill=(72, 44, 22), width=8)

    # legs
    poly(d, [(196, 610), (250, 610), (256, 790), (206, 790)],
         fill=SHORTS, outline=OUTL, width=5)
    poly(d, [(276, 610), (330, 610), (336, 790), (286, 790)],
         fill=SHORTS, outline=OUTL, width=5)
    # shins
    rect(d, 206, 768, 256, 826, fill=SKIN, outline=OUTL, width=5, radius=14)
    rect(d, 288, 768, 338, 826, fill=SKIN, outline=OUTL, width=5, radius=14)
    # boots
    poly(d, [(186, 818), (258, 818), (262, 862), (176, 862), (168, 846)],
         fill=BOOT, outline=OUTL, width=5)
    poly(d, [(280, 818), (350, 818), (368, 846), (356, 862), (284, 862)],
         fill=BOOT, outline=OUTL, width=5)
    line(d, [(188, 842), (254, 842)], fill=(62, 38, 18), width=4)
    line(d, [(288, 842), (352, 842)], fill=(62, 38, 18), width=4)

    # torso: safari shirt
    poly(d, [(188, 356), (268, 330), (352, 356), (372, 500), (352, 626),
             (196, 626), (172, 500)],
         fill=SHIRT, outline=OUTL, width=6)
    poly(d, [(188, 356), (268, 330), (352, 356), (356, 402), (196, 402)],
         fill=SHIRT_SH)
    # sleeves / arms: left arm waves, right arm rests
    poly(d, [(184, 372), (140, 396), (104, 428), (120, 466), (164, 442), (196, 414)],
         fill=SHIRT, outline=OUTL, width=5)
    circle = [(96, 386), (128, 386), (150, 416), (112, 442), (84, 420)]
    poly(d, circle, fill=SKIN, outline=OUTL, width=5)
    ellipse(d, 74, 372, 26, 30, fill=SKIN, outline=OUTL, width=5)
    for i in range(3):
        ellipse(d, 66 + i * 12, 348, 7, 12, fill=SKIN, outline=OUTL, width=3)
    poly(d, [(340, 380), (392, 410), (420, 470), (388, 490), (352, 442), (330, 420)],
         fill=SHIRT, outline=OUTL, width=5)
    ellipse(d, 402, 492, 28, 26, fill=SKIN, outline=OUTL, width=5)
    # compass in hand
    ellipse(d, 404, 520, 32, 32, fill=(226, 196, 130), outline=OUTL, width=5)
    ellipse(d, 404, 520, 24, 24, fill=(250, 238, 206), outline=(150, 106, 52), width=3)
    line(d, [(404, 520), (392, 504)], fill=(184, 52, 40), width=4)
    line(d, [(404, 520), (416, 512)], fill=(60, 76, 120), width=3)
    ellipse(d, 404, 520, 4, 4, fill=OUTL)
    line(d, [(404, 552), (404, 566)], fill=(160, 118, 60), width=4)
    # shirt details
    line(d, [(268, 352), (268, 620)], fill=(198, 176, 132), width=3)
    rect(d, 214, 470, 250, 520, fill=SHIRT, outline=(196, 174, 130), width=2, radius=4)
    for yy in (378, 418, 458):
        ellipse(d, 270, yy, 4, 4, fill=OUTL)
    # scarf
    poly(d, [(214, 342), (268, 366), (322, 342), (316, 372), (268, 392), (220, 372)],
         fill=(196, 74, 58), outline=OUTL, width=4)

    # neck + head
    rect(d, 242, 300, 300, 356, fill=SKIN_SH, outline=OUTL, width=4, radius=12)
    ellipse(d, 272, 214, 116, 104, fill=SKIN, outline=OUTL, width=6)
    # ears
    ellipse(d, 158, 226, 17, 22, fill=SKIN, outline=OUTL, width=4)
    ellipse(d, 386, 226, 17, 22, fill=SKIN, outline=OUTL, width=4)
    # hair
    poly(d, [(164, 206), (176, 152), (222, 118), (300, 112), (356, 140), (382, 190),
             (372, 214), (350, 178), (300, 168), (250, 176), (206, 208)],
         fill=HAIR, outline=OUTL, width=5)
    poly(d, [(232, 130), (282, 116), (330, 128), (300, 136), (256, 146)],
         fill=HAIR_L)
    # eyes
    for ex in (232, 314):
        ellipse(d, ex, 236, 23, 26, fill=(255, 255, 255), outline=OUTL, width=3)
        ellipse(d, ex + 2, 238, 14, 18, fill=(94, 58, 30))
        ellipse(d, ex + 2, 238, 10, 13, fill=(46, 28, 14))
        ellipse(d, ex - 4, 230, 5, 6, fill=(255, 255, 255))
    # brows
    line(d, [(214, 202), (246, 196)], fill=HAIR, width=6)
    line(d, [(300, 196), (332, 202)], fill=HAIR, width=6)
    # nose + smile + cheeks
    ellipse(d, 272, 262, 5, 4, fill=SKIN_SH)
    poly(d, [(246, 282), (272, 302), (300, 282), (286, 296), (272, 300), (256, 292)],
         fill=(120, 52, 44), outline=(96, 42, 34), width=2)
    ellipse(d, 272, 288, 14, 6, fill=(226, 122, 110, 150))
    ellipse(d, 206, 268, 18, 12, fill=(240, 150, 140, 90))
    ellipse(d, 340, 268, 18, 12, fill=(240, 150, 140, 90))
    # safari hat
    ellipse(d, 272, 130, 168, 34, fill=HAT, outline=OUTL, width=6)
    poly(d, [(170, 128), (186, 62), (240, 32), (306, 32), (360, 62), (378, 128),
             (330, 140), (272, 144), (214, 140)],
         fill=HAT, outline=OUTL, width=6)
    poly(d, [(188, 116), (202, 66), (250, 40), (306, 40), (356, 68), (366, 116),
             (330, 126), (272, 130), (214, 126)],
         fill=HAT_SH)
    poly(d, [(180, 108), (366, 108), (374, 132), (176, 132)],
         fill=HAT_DARK, outline=OUTL, width=4)
    line(d, [(196, 88), (240, 58), (300, 52), (344, 72)], fill=(255, 232, 172, 130), width=5)
    # hat leaves
    leaf(d, 176, 122, 54, -2.6, (92, 162, 72), (48, 108, 50))
    leaf(d, 366, 122, 50, -0.5, (92, 162, 72), (48, 108, 50))
    save(im, "explorer_host.png")


# ------------------------------------------------------------------ sign
def make_sign():
    w, h = 340, 300
    im = new(w, h)
    d = ImageDraw.Draw(im)
    # post
    rect(d, 158, 190, 188, 296, fill=(168, 112, 62), outline=(84, 48, 22), width=4)
    line(d, [(166, 200), (166, 290)], fill=(206, 152, 92), width=4)
    # board
    board = [(28, 26), (312, 40), (322, 176), (38, 190)]
    poly(d, [(34, 36), (318, 50), (328, 186), (44, 200)], fill=(44, 24, 10, 80))
    poly(d, board, fill=(236, 182, 108), outline=(96, 54, 24), width=6)
    poly(d, [(40, 38), (304, 51), (312, 168), (48, 180)],
         fill=(247, 202, 134), outline=(176, 120, 62), width=2)
    for i in range(7):
        line(d, [(46, 60 + i * 18), (306, 72 + i * 17)], fill=(198, 144, 82, 60), width=2)
    # nails
    for nx, ny in [(54, 54), (296, 66), (60, 168), (296, 178)]:
        ellipse(d, nx, ny, 5, 5, fill=(120, 76, 34), outline=(70, 40, 16), width=1)
    f = font(46, 800)
    for i, txt in enumerate(["Small", "Steps...", "Big", "Dreams!"]):
        outlined_text(d, (178, 66 + i * 34), txt, f, (94, 56, 26), (255, 236, 196), 3)
    # tiny compass paw print
    for i in range(3):
        ellipse(d, 276, 156 + i * 9, 4, 4, fill=(150, 92, 44))
    ellipse(d, 276, 146, 8, 7, fill=(150, 92, 44))
    # grass tufts
    for i in range(9):
        x = 30 + i * 34
        line(d, [(x, 286), (x + 6, 262)], fill=(76, 148, 66), width=3)
        line(d, [(x, 286), (x - 6, 268)], fill=(96, 168, 76), width=3)
    save(im, "sign_small_steps.png")


# ------------------------------------------------------------------ gear
def make_gear():
    size = 190
    im = new(size, size)
    d = ImageDraw.Draw(im)
    cx = cy = size / 2
    ellipse(d, cx, cy + 4, 92, 92, fill=(28, 18, 8, 80))
    ellipse(d, cx, cy, 88, 88, fill=(112, 64, 30), outline=(62, 34, 14), width=5)
    ellipse(d, cx, cy, 78, 78, fill=(206, 154, 86), outline=(120, 72, 34), width=3)
    for i in range(10):
        a = math.tau * i / 10
        line(d, [(cx + math.cos(a) * 70, cy + math.sin(a) * 70),
                 (cx + math.cos(a) * 82, cy + math.sin(a) * 82)],
             fill=(92, 52, 24, 120), width=2)
    ellipse(d, cx, cy, 64, 64, fill=(46, 134, 206), outline=(28, 82, 140), width=3)
    ellipse(d, cx - 14, cy - 18, 34, 30, fill=(96, 182, 234, 120))
    # gear glyph
    for i in range(8):
        a = math.tau * i / 8
        poly(d, [(cx + math.cos(a - 0.18) * 52, cy + math.sin(a - 0.18) * 52),
                 (cx + math.cos(a) * 44, cy + math.sin(a) * 44),
                 (cx + math.cos(a + 0.18) * 52, cy + math.sin(a + 0.18) * 52)],
             fill=(255, 248, 222))
    ellipse(d, cx, cy, 34, 34, fill=(255, 248, 222))
    ellipse(d, cx, cy, 15, 15, fill=(46, 134, 206))
    # gold ring + leaves
    ellipse(d, cx, cy, 90, 90, outline=(236, 192, 108), width=3)
    leaf(d, 30, 46, 46, -2.7, (104, 172, 78), (48, 108, 50))
    leaf(d, 160, 44, 46, -0.5, (104, 172, 78), (48, 108, 50))
    save(im, "gear_blue.png")


# ------------------------------------------------------------------ journey panel
def make_wood_bar():
    w, h = 1280, 220
    im = new(w, h)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([sc(3), sc(8), sc(w - 3), sc(h - 2)], radius=sc(24),
                        fill=(36, 20, 8, 70))
    rect(d, 2, 2, w - 2, h - 2, fill=(120, 70, 32), outline=(58, 30, 12), width=5, radius=24)
    wood_fill(d, (10, 10, w - 10, h - 10), base=(150, 94, 48), light=(196, 134, 74),
              dark=(82, 44, 18), seed=31, step=15)
    # plank seams + iron nails, like the reference bottom board
    for i in range(1, 5):
        x = 10 + (w - 20) * i / 5
        line(d, [(x, 12), (x, h - 12)], fill=(72, 38, 16, 150), width=3)
        line(d, [(x + 3, 14), (x + 3, h - 14)], fill=(214, 154, 92, 70), width=2)
        for ny in (20, h - 20):
            ellipse(d, x, ny, 4, 4, fill=(96, 104, 116), outline=(52, 56, 64), width=1)
    rect(d, 12, 12, w - 12, h - 12, fill=None, outline=(70, 38, 18), width=2, radius=22)
    line(d, [(28, 20), (w - 28, 20)], fill=(255, 228, 174, 80), width=3)
    save(im, "wood_bar.png")


def make_journey_panel():
    w, h = 960, 240
    im = new(w, h)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([sc(6), sc(12), sc(w - 4), sc(h - 2)], radius=sc(30),
                        fill=(40, 22, 8, 70))
    rect(d, 2, 2, w - 2, h - 2, fill=(112, 64, 30), outline=(58, 30, 12), width=5, radius=30)
    wood_fill(d, (8, 8, w - 8, h - 8), base=(146, 92, 48), light=(198, 138, 76),
              dark=(84, 46, 20), seed=11, step=7)
    rect(d, 10, 10, w - 10, h - 10, fill=None, outline=(62, 33, 14), width=3, radius=28)
    rect(d, 18, 18, w - 18, h - 18, fill=PARCH, outline=(172, 128, 70), width=4, radius=24)
    rect(d, 26, 26, w - 26, h - 26, fill=(253, 238, 205), outline=(214, 178, 118), width=2, radius=20)
    # parchment fibres
    rnd = random.Random(23)
    for i in range(170):
        x = rnd.uniform(38, w - 38)
        y = rnd.uniform(34, h - 34)
        line(d, [(x, y), (x + rnd.uniform(3, 8), y + rnd.uniform(-1, 1))],
             fill=(196, 158, 104, rnd.randint(10, 24)), width=1)
    # corner studs
    for nx, ny in [(24, 24), (w - 24, 24), (24, h - 24), (w - 24, h - 24)]:
        ellipse(d, nx, ny, 5, 5, fill=(222, 178, 96), outline=(96, 58, 24), width=2)
    save(im, "journey_panel.png")


# ------------------------------------------------------------------ pins
def pin_canvas():
    size = 200
    im = new(size, size)
    d = ImageDraw.Draw(im)
    cx = cy = size / 2
    ellipse(d, cx + 3, cy + 8, 88, 84, fill=(28, 18, 8, 80))
    ellipse(d, cx, cy, 88, 88, fill=(116, 68, 32), outline=(58, 30, 12), width=5)
    ellipse(d, cx, cy, 80, 80, fill=(208, 156, 88), outline=(122, 74, 34), width=3)
    for i in range(12):
        a = math.tau * i / 12
        line(d, [(cx + math.cos(a) * 72, cy + math.sin(a) * 72),
                 (cx + math.cos(a) * 82, cy + math.sin(a) * 82)],
             fill=(92, 52, 24, 90), width=2)
    return im, d, cx, cy


def pin_face(d, cx, cy, col):
    ellipse(d, cx, cy, 68, 68, fill=col, outline=(255, 248, 226), width=6)
    ellipse(d, cx, cy, 60, 60, fill=None, outline=(255, 255, 255, 60), width=2)
    ellipse(d, cx - 18, cy - 24, 30, 22, fill=(255, 255, 255, 40))


def make_pins():
    # crash - red exclamation
    im, d, cx, cy = pin_canvas()
    pin_face(d, cx, cy, (208, 58, 48))
    rect(d, cx - 8, cy - 40, cx + 8, cy + 16, fill=(255, 248, 228), radius=4)
    ellipse(d, cx, cy + 34, 9, 9, fill=(255, 248, 228))
    save(im, "pin_crash.png")

    # simile - green leaf
    im, d, cx, cy = pin_canvas()
    pin_face(d, cx, cy, (66, 152, 72))
    leaf(d, cx - 26, cy + 30, 60, -1.1, (238, 250, 220), (32, 84, 40))
    line(d, [(cx - 20, cy + 24), (cx + 24, cy - 22)], fill=(46, 112, 50), width=3)
    save(im, "pin_simile.png")

    # metaphor - blue wave
    im, d, cx, cy = pin_canvas()
    pin_face(d, cx, cy, (44, 128, 198))
    for i, yy in enumerate((-16, 4, 24)):
        pts = []
        for k in range(9):
            x = cx - 38 + k * 9.5
            y = cy + yy + math.sin(k * 1.2 + i) * 6
            pts.append((x, y))
        line(d, pts, (255, 250, 232), width=9)
    ellipse(d, cx - 12, cy - 28, 15, 11, fill=(196, 242, 255))
    save(im, "pin_metaphor.png")

    # personification - wrench
    im, d, cx, cy = pin_canvas()
    pin_face(d, cx, cy, (214, 128, 52))
    line(d, [(cx - 24, cy + 26), (cx + 16, cy - 18)], fill=(255, 250, 232), width=13)
    ellipse(d, cx + 20, cy - 22, 17, 17, fill=(255, 250, 232))
    ellipse(d, cx + 20, cy - 22, 8, 8, fill=(214, 128, 52))
    save(im, "pin_personification.png")

    # mastery - trophy
    im, d, cx, cy = pin_canvas()
    pin_face(d, cx, cy, (246, 190, 58))
    poly(d, [(cx - 28, cy - 32), (cx + 28, cy - 32), (cx + 20, cy + 10),
             (cx, cy + 24), (cx - 20, cy + 10)], fill=(255, 248, 224),
         outline=(154, 96, 20), width=3)
    ellipse(d, cx, cy - 30, 28, 12, fill=(255, 248, 224), outline=(154, 96, 20), width=3)
    for s in (-1, 1):
        d.arc([sc(cx + s * 34 - 14), sc(cy - 32), sc(cx + s * 34 + 14), sc(cy - 4)],
              90 if s < 0 else 270, 270 if s < 0 else 90, fill=(154, 96, 20), width=sc(4))
    rect(d, cx - 5, cy + 22, cx + 5, cy + 38, fill=(255, 248, 224), outline=(154, 96, 20), width=3)
    rect(d, cx - 18, cy + 38, cx + 18, cy + 48, fill=(255, 248, 224), outline=(154, 96, 20), width=3)
    save(im, "pin_mastery.png")

    # home - house
    im, d, cx, cy = pin_canvas()
    pin_face(d, cx, cy, (232, 168, 74))
    poly(d, [(cx, cy - 38), (cx + 40, cy - 4), (cx - 40, cy - 4)], fill=(220, 96, 66),
         outline=(255, 248, 226), width=4)
    rect(d, cx - 30, cy - 6, cx + 30, cy + 36, fill=(255, 248, 226), outline=(152, 92, 36), width=3)
    rect(d, cx - 8, cy + 8, cx + 8, cy + 36, fill=(150, 96, 46))
    ellipse(d, cx + 1, cy + 22, 2, 2, fill=(255, 240, 180))
    save(im, "pin_home.png")


def make_plate():
    # Wooden mission plaque, cream lettering friendly: same silhouette as the
    # old parchment plate but stained brown like the reference labels.
    w, h = 320, 112
    im = new(w, h)
    d = ImageDraw.Draw(im)
    rect(d, 5, 7, w - 3, h - 1, fill=(40, 22, 8, 80), radius=15)
    rect(d, 0, 0, w - 1, h - 1, fill=(126, 76, 38), radius=15)
    wood_fill(d, (2, 2, w - 2, h - 2), base=(126, 76, 38), light=(176, 120, 68),
              dark=(72, 38, 16), seed=17, step=11)
    rect(d, 0, 0, w - 1, h - 1, outline=WOOD_DARK, width=4, radius=15)
    rect(d, 7, 7, w - 8, h - 8, outline=(255, 236, 194, 210), width=2, radius=10)
    rect(d, 12, 12, w - 13, h - 13, outline=(92, 52, 24, 90), width=2, radius=8)
    # painted inner shading so cream caps read against the grain
    glow = Image.new("RGBA", im.size, (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.rounded_rectangle([sc(14), sc(14), sc(w - 15), sc(h - 15)], radius=sc(7),
                         fill=(255, 238, 198, 34))
    im = Image.alpha_composite(im, glow)
    save(im, "label_plate_wood.png")


def make_arrow():
    w = h = 64
    im = new(w, h)
    d = ImageDraw.Draw(im)
    poly(d, [(12, 20), (34, 20), (34, 10), (56, 32), (34, 54), (34, 44), (12, 44)],
         fill=(232, 186, 96), outline=(112, 72, 28), width=3)
    poly(d, [(16, 24), (38, 24), (38, 16), (50, 32), (38, 48), (38, 40), (16, 40)],
         fill=(255, 224, 148))
    save(im, "arrow_next.png")


if __name__ == "__main__":
    make_logo()
    make_wood_bar()
    make_explorer()
    make_sign()
    make_gear()
    make_journey_panel()
    make_plate()
    make_arrow()
    make_pins()
    print("wrote reference HUD art to", OUT)
