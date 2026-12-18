"""
FIGULEXORA — illustrated character painter (parametric).

The project pays for premium character art with no licensing unknowns by
generating it deterministically with PIL, in the same painted storybook style
as the approved world map and reference boy (straw hat, safari shirt, blue
backpack, compass).

This first pass builds the hero explorer as layered parts so the character is
a real 2D skeletal rig (bone-parented sprites) in Godot:

  backpack, torso, head(+hat+face), upper/lower arm L/R, hand L/R,
  upper/lower leg L/R, foot L/R, eyelid (blink), mouth-open (talk),
  compass, blank spotlight backdrop

Run: python tools/hero_art_gen.py
Outputs: assets/art/characters/rig/hero/*.png
"""
from __future__ import annotations

import math
import random

from PIL import Image, ImageDraw, ImageFilter

OUT = "assets/art/characters/rig/hero"
OUT_SURV = "assets/art/characters/rig/survivor"
S = 2  # supersample factor

# ---------------------------------------------------------------- palette
INK = (46, 27, 12)
INK_SOFT = (70, 44, 20)
SKIN_BASE = (232, 171, 122)
SKIN_LIGHT = (248, 208, 168)
SKIN_DARK = (202, 141, 96)
SKIN_SHADE = (170, 108, 68)
HAIR = (56, 36, 20)
HAIR_HI = (84, 56, 32)
SHIRT = (208, 185, 140)
SHIRT_HI = (234, 212, 168)
SHIRT_SHADE = (168, 146, 104)
SHORTS = (96, 126, 72)
SHORTS_HI = (128, 158, 96)
BOOT = (104, 66, 36)
BOOT_HI = (150, 100, 56)
PACK = (46, 95, 163)
PACK_DARK = (32, 64, 112)
PACK_HI = (88, 143, 212)
GOLD = (255, 201, 74)
STRAW = (206, 152, 82)
STRAW_HI = (236, 190, 112)
STRAW_DARK = (150, 108, 52)
LEAF = (86, 160, 70)
LEAF_DARK = (58, 122, 52)
COMPASS_GLASS = (168, 236, 240)


def new_canvas(w, h):
    return Image.new("RGBA", (w * S, h * S), (0, 0, 0, 0))


def d_of(im):
    return ImageDraw.Draw(im)


def sc(v):
    return int(round(v * S))


def soft(im, blur=1.2 * S):
    return im.filter(ImageFilter.GaussianBlur(blur))


def outline(draw, pts, fill=INK, width=10, joint="curve"):
    """Thick ink outline behind a body part, then the shape itself is drawn over."""
    draw.line(pts, fill=fill, width=int(width * S), joint=joint)


def radial_gradient(w, h, inner, outer):
    """Soft round gradient texture (for skin/cloth highlights)."""
    max_r = int(math.hypot(w, h) * 0.62)
    grad = Image.new("L", (max_r * 2, max_r * 2))
    gd = ImageDraw.Draw(grad)
    for i in range(max_r, 0, -1):
        t = i / max_r
        v = int(255 * (t ** 1.6)) if False else int(255 * (1 - t))
        gd.ellipse([max_r - i, max_r - i, max_r + i, max_r + i], fill=v)
    # white here gets multiply-composited as "light center"
    tint = Image.new("RGBA", grad.size, outer)
    tint.putalpha(grad)
    return tint


def vgrad(size, top, bottom):
    w, h = size
    img = Image.new("RGBA", size)
    d = ImageDraw.Draw(img)
    for y in range(h):
        t = y / max(1, h - 1)
        c = tuple(int(top[k] + (bottom[k] - top[k]) * t) for k in range(3))
        d.line([(0, y), (w, y)], fill=c + (255,))
    return img


soft_rnd = random.Random(7091)


# ---------------------------------------------------------------- parts
def make_backpack():
    w, h = 150, 168
    im = new_canvas(w, h)
    d = d_of(im)
    # main sack: rounded body, slightly narrower top
    d.ellipse([sc(8), sc(24), sc(142), sc(160)], fill=INK)
    d.ellipse([sc(16), sc(30), sc(134), sc(156)], fill=PACK)
    # side cheeks
    d.ellipse([sc(2), sc(52), sc(36), sc(150)], fill=PACK_DARK)
    d.ellipse([sc(114), sc(52), sc(148), sc(150)], fill=PACK_DARK)
    d.ellipse([sc(8), sc(58), sc(28), sc(146)], fill=PACK)
    d.ellipse([sc(122), sc(58), sc(142), sc(146)], fill=PACK)
    # flap: curved lid with outline + metal clasp
    d.pieslice([sc(18), sc(24), sc(132), sc(118)], 200, 340, fill=PACK_DARK)
    d.pieslice([sc(26), sc(32), sc(124), sc(112)], 200, 340, fill=PACK)
    d.arc([sc(30), sc(40), sc(120), sc(112)], 200, 340, fill=PACK_HI, width=sc(2.5))
    # pocket detail
    d.rounded_rectangle([sc(48), sc(78), sc(102), sc(118)], radius=sc(8),
                        fill=PACK_DARK)
    d.rounded_rectangle([sc(54), sc(84), sc(96), sc(112)], radius=sc(5),
                        fill=PACK)
    # flap seams
    for yy in (98,):
        d.line([(sc(30), sc(yy)), (sc(120), sc(yy))], fill=PACK_DARK, width=sc(1.6))
    # yellow buckles
    for bx in (34, 106):
        d.rounded_rectangle([sc(bx - 6), sc(120), sc(bx + 6), sc(134)], radius=sc(3),
                            fill=GOLD, outline=INK_SOFT, width=sc(2))
        d.ellipse([sc(bx - 2.4), sc(126), sc(bx + 2.4), sc(131)], fill=INK_SOFT)
    # highlight + shade washes inside the sack
    hi = Image.new("RGBA", im.size, (0, 0, 0, 0))
    hd = ImageDraw.Draw(hi)
    hd.ellipse([sc(30), sc(34), sc(112), sc(120)], fill=(120, 175, 230, 70))
    hd.pieslice([sc(16), sc(24), sc(142), sc(120)], 215, 320, fill=(90, 150, 222, 60))
    hi = soft(hi, 6 * S)
    im = Image.alpha_composite(im, hi)
    return im


def make_torso():
    w, h = 148, 170
    im = new_canvas(w, h)
    d = d_of(im)
    # torso silhouette: shoulders wider than waist
    torso = [(sc(28), sc(8)), (sc(52), sc(0)), (sc(96), sc(0)), (sc(120), sc(8)),
             (sc(140), sc(30)), (sc(146), sc(72)), (sc(134), sc(118)),
             (sc(124), sc(164)), (sc(24), sc(164)), (sc(14), sc(118)),
             (sc(2), sc(72)), (sc(8), sc(30))]
    outline(d, torso + [torso[0]], INK, width=10)
    d.polygon([(sc(30), sc(10)), (sc(52), sc(2)), (sc(96), sc(2)), (sc(118), sc(10)),
               (sc(138), sc(32)), (sc(144), sc(74)), (sc(132), sc(118)),
               (sc(124), sc(164)), (sc(24), sc(164)), (sc(16), sc(118)),
               (sc(4), sc(74)), (sc(10), sc(32))],
              fill=SHIRT)
    # side shading + center highlight
    d.polygon([(sc(10), sc(32)), (sc(4), sc(74)), (sc(16), sc(118)), (sc(24), sc(164)), (sc(10), sc(164))],
              fill=SHIRT_SHADE)
    d.polygon([(sc(138), sc(32)), (sc(144), sc(74)), (sc(132), sc(118)), (sc(124), sc(164)), (sc(138), sc(164))],
              fill=SHIRT_SHADE)
    d.polygon([(sc(52), sc(4)), (sc(74), sc(4)), (sc(74), sc(164)), (sc(52), sc(164))],
              fill=SHIRT_HI + (70,))
    # collar: two flaps meeting at center
    d.polygon([(sc(46), sc(2)), (sc(74), sc(34)), (sc(66), sc(8))], fill=SHIRT, outline=INK, width=sc(3))
    d.polygon([(sc(102), sc(2)), (sc(74), sc(34)), (sc(82), sc(8))], fill=SHIRT, outline=INK, width=sc(3))
    d.line([(sc(46), sc(2)), (sc(74), sc(36))], fill=INK, width=sc(2.4))
    d.line([(sc(102), sc(2)), (sc(74), sc(36))], fill=INK, width=sc(2.4))
    # pocket with stitch
    d.rounded_rectangle([sc(88), sc(98), sc(126), sc(130)], radius=sc(4),
                        fill=SHIRT_SHADE, outline=INK_SOFT, width=sc(2.2))
    d.line([(sc(88), sc(108)), (sc(126), sc(108))], fill=INK_SOFT, width=sc(2))
    # buttons
    for by in (46, 66, 86, 122):
        d.ellipse([sc(72), sc(by - 1.6), sc(76.5), sc(by + 3)], fill=INK_SOFT)
        d.ellipse([sc(72.5), sc(by), sc(73.5), sc(by + 1)], fill=(255, 240, 200))
    # cloth fold shading under breasts & along sides
    for x, y0, y1, a in [(30, 44, 118, 90), (118, 44, 118, 90), (74, 96, 160, 50)]:
        d.line([(sc(x), sc(y0)), (sc(x), sc(y1))], fill=SHIRT_SHADE + (a,), width=sc(7))
    # belt at the waist
    d.polygon([(sc(20), sc(150)), (sc(128), sc(150)), (sc(124), sc(168)), (sc(24), sc(168))],
              fill=INK_SOFT)
    d.polygon([(sc(24), sc(153)), (sc(124), sc(153)), (sc(121), sc(165)), (sc(27), sc(165))],
              fill=(70, 44, 20))
    # belt buckle
    d.rounded_rectangle([sc(62), sc(147), sc(86), sc(169)], radius=sc(3),
                        fill=GOLD, outline=INK, width=sc(2.6))
    d.rounded_rectangle([sc(68), sc(153), sc(80), sc(163)], radius=sc(2),
                        fill=(140, 96, 20))
    return im


def _face(d, cx, cy, s=1.0):
    """Eyes (warm, round), brows, nose, smile — painted faces, not plastic."""
    # brows
    d.arc([sc(cx - 30), sc(cy - 26), sc(cx - 6), sc(cy - 12)], 210, 340, fill=HAIR, width=sc(3.6 * s))
    d.arc([sc(cx + 6), sc(cy - 26), sc(cx + 30), sc(cy - 12)], 200, 330, fill=HAIR, width=sc(3.6 * s))
    # eyes: almond white + brown iris + glint
    for ex in (cx - 19.5, cx + 19.5):
        d.ellipse([sc(ex - 8.2), sc(cy - 8.6), sc(ex + 8.2), sc(cy + 7)], fill=(255, 252, 240), outline=INK_SOFT, width=sc(1.7 * s))
        d.ellipse([sc(ex - 4.3), sc(cy - 4.6), sc(ex + 4.3), sc(cy + 4.4)], fill=(70, 40, 22))
        d.ellipse([sc(ex + 1.1), sc(cy - 3.2), sc(ex + 3.2), sc(cy + 0.6)], fill=(255, 255, 255))
    # nose
    d.ellipse([sc(cx - 2, ), sc(cy + 8), sc(cx + 2), sc(cy + 15)], fill=SKIN_SHADE)
    d.ellipse([sc(cx - 1), sc(cy + 8.5), sc(cx + 1), sc(cy + 10.5)], fill=SKIN_SHADE)
    # smile
    d.arc([sc(cx - 11), sc(cy + 13), sc(cx + 11), sc(cy + 30)], 15, 165, fill=INK_SOFT, width=sc(2.6 * s))
    d.ellipse([sc(cx - 11), sc(cy + 12), sc(cx - 5), sc(cy + 20)], fill=(214, 128, 92, 90))
    d.ellipse([sc(cx + 5), sc(cy + 12), sc(cx + 11), sc(cy + 20)], fill=(214, 128, 92, 90))


def make_head():
    w, h = 128, 136
    im = new_canvas(w, h)
    d = d_of(im)
    # skull
    d.ellipse([sc(10), sc(28), sc(118), sc(126)], fill=INK)
    d.ellipse([sc(18), sc(34), sc(110), sc(122)], fill=SKIN_BASE)
    # ambient bounce (cool from island) + warm top light
    bounce = Image.new("RGBA", im.size, (0, 0, 0, 0))
    bd = ImageDraw.Draw(bounce)
    bd.pieslice([sc(10), sc(60), sc(118), sc(136)], 20, 140, fill=(90, 160, 170, 60))
    bd.pieslice([sc(18), sc(28), sc(110), sc(96)], 250, 380, fill=(255, 246, 200, 85))
    bounce = soft(bounce, 6 * S)
    im = Image.alpha_composite(im, bounce)
    d = d_of(im)
    # cheeks
    for ex in (32, 78):
        d.ellipse([sc(ex), sc(64), sc(ex + 15), sc(76)], fill=(226, 128, 104, 68))
    # ears
    for ex in (12, 96):
        d.ellipse([sc(ex), sc(62), sc(ex + 13), sc(86)], fill=SKIN_BASE, outline=INK, width=sc(3))
        d.ellipse([sc(ex + 3), sc(68), sc(ex + 10), sc(81)], fill=SKIN_SHADE)
    # face
    _face(d, 64, 61, s=1.0)
    # hair under the hat (dark fringe)
    d.polygon([(sc(20), sc(38)), (sc(34), sc(52)), (sc(46), sc(34)),
               (sc(62), sc(50)), (sc(76), sc(34)), (sc(90), sc(50)), (sc(108), sc(38)),
               (sc(108), sc(28)), (sc(20), sc(28))],
              fill=HAIR)
    for x, y1 in ((30, 48), (46, 48), (62, 46), (78, 48), (94, 46)):
        d.line([(sc(x), sc(32)), (sc(x + 2), sc(y1))], fill=HAIR_HI, width=sc(1.6))
    # straw hat: wide but shallower brim + dome + worn band
    d.ellipse([sc(-16), sc(8), sc(144), sc(46)], fill=INK)
    d.ellipse([sc(-10), sc(11), sc(138), sc(43)], fill=STRAW)
    # brim shading (bottom darker)
    d.ellipse([sc(-10), sc(27), sc(138), sc(45)], fill=STRAW_DARK)
    d.ellipse([sc(-10), sc(21), sc(138), sc(41)], fill=STRAW)
    # weave lines on the brim
    for i, xx in enumerate(range(-4, 144, 11)):
        d.line([(sc(xx), sc(15)), (sc(xx), sc(36))], fill=STRAW_DARK, width=sc(1.4))
    # dome
    d.pieslice([sc(16), sc(-32), sc(112), sc(34)], 180, 360, fill=INK)
    d.pieslice([sc(20), sc(-28), sc(108), sc(38)], 180, 360, fill=STRAW)
    d.pieslice([sc(20), sc(6), sc(108), sc(36)], 180, 360, fill=STRAW_HI + (110,))
    # stitch line on the dome
    d.arc([sc(25), sc(-20), sc(103), sc(30)], 200, 340, fill=STRAW_DARK, width=sc(2))
    # band + knot
    d.pieslice([sc(16), sc(-4), sc(112), sc(26)], 182, 358, fill=(94, 58, 30))
    d.pieslice([sc(16), sc(0), sc(112), sc(28)], 182, 358, fill=(140, 84, 40))
    # small leaf sprout (matches the reference)
    d.line([(sc(56), sc(-6)), (sc(40), sc(-22))], fill=LEAF_DARK, width=sc(2.6))
    d.polygon([(sc(38), sc(-22)), (sc(24), sc(-34)), (sc(28), sc(-14))], fill=LEAF, outline=LEAF_DARK, width=sc(2))
    d.polygon([(sc(40), sc(-20)), (sc(52), sc(-32)), (sc(52), sc(-12))], fill=LEAF, outline=LEAF_DARK, width=sc(2))
    return im


def make_eyelid():
    w, h = 80, 26
    im = new_canvas(w, h)
    d = d_of(im)
    d.ellipse([sc(0), sc(0), sc(w - 1), sc(h - 1)], fill=SKIN_BASE)
    d.arc([sc(4), sc(-30), sc(w - 4), sc(h + 10)], 195, 345, fill=INK, width=sc(3))
    return im


def make_mouth_open():
    w, h = 44, 30
    im = new_canvas(w, h)
    d = d_of(im)
    d.pieslice([sc(2), sc(-8), sc(w - 2), sc(34)], 0, 180, fill=(122, 44, 32))
    d.pieslice([sc(8), sc(0), sc(w - 8), sc(28)], 0, 180, fill=(214, 128, 110))
    d.arc([sc(2), sc(-8), sc(w - 2), sc(34)], 0, 180, fill=INK_SOFT, width=sc(2))
    return im


def limb(part_w, part_h, make_fill):
    """Generic skinned limb: ink outline then painted gradient fill."""
    im = new_canvas(part_w, part_h)
    d = d_of(im)
    outline(d, make_fill(sc, d, INK, full=True), INK, width=10)
    fill_shape(d, make_fill, d)
    return im


def make_upper_arm():
    im = new_canvas(28, 74)
    d = d_of(im)
    outline(d, [(sc(4), sc(2)), (sc(24), sc(2)), (sc(26), sc(74)), (sc(2), sc(74))], INK, width=10)
    d.rounded_rectangle([sc(4), sc(2), sc(26), sc(74)], radius=sc(10), fill=SKIN_BASE)
    # sleeve cap over the shoulder end
    d.rounded_rectangle([sc(0), sc(0), sc(28), sc(30)], radius=sc(10), fill=SHIRT, outline=INK, width=sc(4))
    d.line([(sc(2), sc(26)), (sc(26), sc(26))], fill=INK, width=sc(2))
    d.line([(sc(9), sc(8)), (sc(9), sc(24))], fill=SHIRT_SHADE, width=sc(3))
    d.line([(sc(19), sc(8)), (sc(19), sc(24))], fill=SHIRT_SHADE, width=sc(3))
    # limb shading
    d.line([(sc(14), sc(34)), (sc(14), sc(70))], fill=SKIN_DARK + (110,), width=sc(6))
    d.ellipse([sc(6), sc(58), sc(22), sc(74)], fill=SKIN_SHADE + (70,))
    return im


def make_lower_arm():
    im = new_canvas(24, 62)
    d = d_of(im)
    outline(d, [(sc(3), sc(2)), (sc(21), sc(2)), (sc(22), sc(60)), (sc(2), sc(60))], INK, width=10)
    d.rounded_rectangle([sc(4), sc(2), sc(22), sc(60)], radius=sc(9), fill=SKIN_BASE)
    d.line([(sc(12), sc(8)), (sc(12), sc(54))], fill=SKIN_DARK + (110,), width=sc(5))
    d.ellipse([sc(5), sc(46), sc(19), sc(60)], fill=SKIN_SHADE + (80,))
    return im


def make_hand():
    im = new_canvas(26, 26)
    d = d_of(im)
    d.ellipse([sc(2), sc(2), sc(24), sc(24)], fill=INK)
    d.ellipse([sc(5), sc(4), sc(22), sc(22)], fill=SKIN_BASE)
    # knuckle plate + finger separation
    d.ellipse([sc(7), sc(5), sc(15), sc(14)], fill=SKIN_LIGHT)
    for x in (9, 14, 19):
        d.line([(sc(x), sc(10)), (sc(x), sc(16))], fill=INK_SOFT, width=sc(1.6))
    return im


def make_upper_leg():
    im = new_canvas(40, 76)
    d = d_of(im)
    outline(d, [(sc(3), sc(2)), (sc(37), sc(2)), (sc(36), sc(76)), (sc(5), sc(76))], INK, width=11)
    d.rounded_rectangle([sc(4), sc(2), sc(38), sc(76)], radius=sc(10), fill=SHORTS)
    d.line([(sc(21), sc(6)), (sc(21), sc(72))], fill=SHORTS_HI + (80,), width=sc(4))
    d.line([(sc(12), sc(20)), (sc(12), sc(58))], fill=(58, 84, 44, 90), width=sc(3))
    d.line([(sc(30), sc(20)), (sc(30), sc(58))], fill=(58, 84, 44, 90), width=sc(3))
    return im


def make_lower_leg():
    im = new_canvas(30, 62)
    d = d_of(im)
    outline(d, [(sc(4), sc(2)), (sc(26), sc(2)), (sc(27), sc(60)), (sc(3), sc(60))], INK, width=10)
    d.rounded_rectangle([sc(5), sc(2), sc(26), sc(60)], radius=sc(9), fill=SKIN_BASE)
    d.line([(sc(15), sc(6)), (sc(15), sc(54))], fill=SKIN_DARK + (110,), width=sc(5))
    d.ellipse([sc(6), sc(44), sc(24), sc(60)], fill=SKIN_SHADE + (70,))
    return im


def make_foot():
    im = new_canvas(52, 26)
    d = d_of(im)
    d.rounded_rectangle([sc(2), sc(4), sc(50), sc(24)], radius=sc(11), fill=INK)
    d.rounded_rectangle([sc(5), sc(7), sc(47), sc(21)], radius=sc(9), fill=BOOT)
    d.rounded_rectangle([sc(5), sc(7), sc(47), sc(15)], radius=sc(8), fill=BOOT_HI)
    d.line([(sc(16), sc(7)), (sc(16), sc(21))], fill=INK, width=sc(3))
    d.line([(sc(30), sc(7)), (sc(30), sc(21))], fill=INK, width=sc(3))
    return im


def make_compass():
    im = new_canvas(40, 44)
    d = d_of(im)
    # leather strap
    d.polygon([(sc(16), sc(0)), (sc(24), sc(0)), (sc(26), sc(14)), (sc(14), sc(14))],
              fill=(94, 58, 28), outline=INK, width=sc(1.6))
    # brass case
    d.ellipse([sc(2), sc(12), sc(38), sc(43)], fill=INK)
    d.ellipse([sc(5), sc(15), sc(35), sc(40)], fill=GOLD, outline=(120, 80, 20), width=sc(1.6))
    # glass + star needle
    d.ellipse([sc(11), sc(21), sc(29), sc(35)], fill=COMPASS_GLASS)
    d.polygon([(sc(19), sc(23)), (sc(23), sc(31)), (sc(16), sc(29))], fill=(214, 72, 56))
    d.polygon([(sc(21), sc(25)), (sc(17), sc(31)), (sc(24), sc(29))], fill=(90, 62, 32))
    for ang in range(8):
        a = math.tau * ang / 8
        x, y = 20 + math.cos(a) * 8.4, 28 + math.sin(a) * 5.6
        d.ellipse([sc(x - 0.7), sc(y - 0.7), sc(x + 0.7), sc(y + 0.7)], fill=INK_SOFT)
    return im


def make_spotlight():
    """Soft circular rim-light spotlight to drop behind the rig."""
    w, h = 340, 340
    im = new_canvas(w, h)
    d = d_of(im)
    for i in range(160, 0, -1):
        a = int(70 * (1 - i / 160)) if i > 30 else 70
        y = i
        d.ellipse([sc(160 - y), sc(60 - y * 0.6), sc(160 + y), sc(60 + y * 0.6)],
                  fill=(255, 240, 190, a))
    return soft(im, 10 * S)


def save_part(im, name):
    im = im.resize((im.width // S, im.height // S), Image.Resampling.LANCZOS)
    im.save(f"{OUT}/{name}.png", optimize=True)
    print("wrote", f"{name}.png", im.size)


def main():
    import os
    os.makedirs(OUT, exist_ok=True)
    save_part(make_backpack(), "backpack")
    save_part(make_torso(), "torso")
    save_part(make_head(), "head")
    save_part(make_eyelid(), "eyelid")
    save_part(make_mouth_open(), "mouth_open")
    save_part(make_upper_arm(), "arm_upper")
    save_part(make_lower_arm(), "arm_lower")
    save_part(make_hand(), "hand")
    save_part(make_upper_leg(), "leg_upper")
    save_part(make_lower_leg(), "leg_lower")
    save_part(make_foot(), "foot")
    save_part(make_compass(), "compass")
    save_part(make_spotlight(), "spotlight")
    print("hero rig parts written to", OUT)


if __name__ == "__main__":
    main()
