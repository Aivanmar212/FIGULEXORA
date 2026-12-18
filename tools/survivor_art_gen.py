"""
FIGULEXORA — survivor painter (parametric, painted storybook style).

Deterministic PIL party-character art:
  portrait busts for selection/naming cards + full-body preview poses.
100% project-generated; no external assets, no licences required.

Outputs under assets/art/characters/rig/survivor/<id>{,_portrait}.png
"""
from __future__ import annotations

import json
import math

from PIL import Image, ImageDraw, ImageFilter

# PIL refuses float coordinates; coerce every ImageDraw call to ints at the
# boundary so the painters can use natural fractional math.
_orig_ellipse = ImageDraw.ImageDraw.ellipse
_orig_rrect = ImageDraw.ImageDraw.rounded_rectangle
_orig_arc = ImageDraw.ImageDraw.arc
_orig_poly = ImageDraw.ImageDraw.polygon
_orig_pieslice = ImageDraw.ImageDraw.pieslice
_orig_line = ImageDraw.ImageDraw.line
_orig_rectangle = ImageDraw.ImageDraw.rectangle

def _ibox(box):
    return [int(round(v)) for v in box]


def _ikw(kw):
    if "width" in kw:
        kw = dict(kw)
        kw["width"] = int(round(kw["width"]))
    return kw

def _ellipse(self, xy, *a, **kw):
    return _orig_ellipse(self, _ibox(xy), *a, **_ikw(kw))

def _rrect(self, xy, *a, **kw):
    kw2 = dict(kw)
    kw2["radius"] = int(round(kw2.get("radius", 1)))
    return _orig_rrect(self, _ibox(xy), *a, **_ikw(kw2))

def _arc(self, xy, *a, **kw):
    return _orig_arc(self, _ibox(xy), *a, **_ikw(kw))

def _polygon(self, xy, *a, **kw):
    return _orig_poly(self, [(int(round(x)), int(round(y))) for x, y in xy], *a, **_ikw(kw))

def _pieslice(self, xy, *a, **kw):
    return _orig_pieslice(self, _ibox(xy), *a, **_ikw(kw))

def _line(self, xy, *a, **kw):
    if isinstance(xy[0], (list, tuple)):
        xy = [(int(round(x)), int(round(y))) for x, y in xy]
    else:
        xy = [int(round(v)) for v in xy]
    return _orig_line(self, xy, *a, **_ikw(kw))

def _rectangle(self, xy, *a, **kw):
    return _orig_rectangle(self, _ibox(xy), *a, **_ikw(kw))

ImageDraw.ImageDraw.ellipse = _ellipse
ImageDraw.ImageDraw.rounded_rectangle = _rrect
ImageDraw.ImageDraw.arc = _arc
ImageDraw.ImageDraw.polygon = _polygon
ImageDraw.ImageDraw.pieslice = _pieslice
ImageDraw.ImageDraw.line = _line
ImageDraw.ImageDraw.rectangle = _rectangle

OUT = "assets/art/characters/rig/survivor"

INK = (46, 27, 12)
INK_SOFT = (70, 44, 20)

SKINS = {
    "light": (246, 206, 168, 224, 170, 124, 176, 112, 76),
    "warm":  (238, 188, 136, 216, 148, 102, 168, 96, 60),
    "tan":   (228, 176, 122, 204, 134, 90, 158, 86, 52),
}

SURVIVORS = [
    dict(id="aivan",  hair_style="short",  hair=(54, 34, 19), skin="warm",
         shirt=(63, 163, 91),  shorts=(44, 92, 56),  accent=(63, 163, 91),
         accessory=None,      role="GEAR MASTER"),
    dict(id="adrian", hair_style="hat",    hair=(56, 36, 18), skin="tan",
         shirt=(183, 150, 92), shorts=(96, 126, 72), accent=(176, 123, 63),
         accessory=None,      role="TRAILBLAZER"),
    dict(id="ruby",   hair_style="long",   hair=(40, 24, 14), skin="light",
         shirt=(216, 79, 106), shorts=(110, 46, 62), accent=(216, 79, 106),
         accessory="red_streak", role="RIVER RANGER"),
    dict(id="kai",    hair_style="spiky",  hair=(48, 44, 60), skin="warm",
         shirt=(46, 139, 208), shorts=(30, 74, 112), accent=(46, 139, 208),
         accessory="glasses",   role="SKY WATCHER"),
    dict(id="dimple", hair_style="pigtails", hair=(94, 52, 24), skin="light",
         shirt=(139, 92, 199), shorts=(74, 42, 120), accent=(139, 92, 199),
         accessory="freckles",  role="WORD WIZARD"),
    dict(id="flor",   hair_style="waves",  hair=(90, 46, 20),  skin="tan",
         shirt=(46, 155, 140), shorts=(28, 84, 76),  accent=(46, 155, 140),
         accessory="flower",    role="TRAIL HEALER"),
    dict(id="kate",   hair_style="ponytail", hair=(58, 36, 18), skin="light",
         shirt=(242, 140, 40), shorts=(128, 72, 22), accent=(242, 140, 40),
         accessory="clip",      role="SIGNAL WHISTLER"),
    dict(id="marie",  hair_style="bob",    hair=(58, 36, 18),  skin="tan",
         shirt=(226, 72, 60),   shorts=(110, 40, 34), accent=(226, 72, 60),
         accessory=None,        role="MAP SCHOLAR"),
]


def skin(p):
    s = SKINS[p["skin"]]
    # (base, hi, shade)
    return (s[0], s[1], s[3])


def fill_grad(draw, box, top, bottom, radius=0):
    """Vertical gradient fill inside a shape."""
    x0, y0, x1, y1 = box
    if radius > 0:
        # mask with rounded rect
        mask = Image.new("L", (x1 - x0, y1 - y0), 0)
        md = ImageDraw.Draw(mask)
        md.rounded_rectangle([0, 0, x1 - x0 - 1, y1 - y0 - 1], radius=radius, fill=255)
        grad = Image.new("RGBA", mask.size)
        gd = ImageDraw.Draw(grad)
        for y in range(mask.height):
            t = y / max(1, mask.height - 1)
            c = tuple(int(top[k] + (bottom[k] - top[k]) * t) for k in range(3))
            gd.line([(0, y), (mask.width, y)], fill=c + (255,))
        grad.putalpha(mask)
        im = Image.new("RGBA", (x1 - x0, y1 - y0), (0, 0, 0, 0))
        im = Image.alpha_composite(im, grad)
        return im
    im = Image.new("RGBA", (x1 - x0, y1 - y0))
    gd = ImageDraw.Draw(im)
    for y in range(im.height):
        t = y / max(1, im.height - 1)
        c = tuple(int(top[k] + (bottom[k] - top[k]) * t) for k in range(3))
        gd.line([(0, y), (im.width, y)], fill=c + (255,))
    return im


def paint_head(im, d, p, cx, cy, r):
    base, hi, sh = skin(p)
    # skull
    d.ellipse([cx - r, cy - r - 6, cx + r, cy + r], fill=INK)
    d.ellipse([cx - r + 5, cy - r - 2, cx + r - 5, cy + r - 5], fill=base)
    # warm top light + cool bounce from island below
    light = Image.new("RGBA", im.size, (0, 0, 0, 0))
    ld = ImageDraw.Draw(light)
    ld.pieslice([cx - r, cy - r - 6, cx + r, cy + r * 0.35], 210, 330,
                fill=(255, 246, 200, 65))
    ld.pieslice([cx - r, cy + r * 0.18, cx + r, cy + r * 1.1], 20, 160,
                fill=(96, 172, 184, 52))
    light = light.filter(ImageFilter.GaussianBlur(9))
    im = Image.alpha_composite(im, light)
    d = ImageDraw.Draw(im)
    # cheeks
    for ex in (-r * 0.52, r * 0.52):
        d.ellipse([cx + ex - r * 0.22, cy + r * 0.18, cx + ex + r * 0.22, cy + r * 0.42],
                  fill=(230, 116, 96, 80))
    # ears
    for ex in (-1, 1):
        d.ellipse([cx + ex * (r - 10) - 10, cy - 6, cx + ex * (r - 10) + 8, cy + 34],
                  fill=base, outline=INK, width=4)
    # eyes
    for ex in (-r * 0.38, r * 0.38):
        d.ellipse([cx + ex - 14, cy - 14, cx + ex + 14, cy + 12],
                  fill=(255, 252, 242), outline=INK_SOFT, width=2.5)
        d.ellipse([cx + ex - 7, cy - 7, cx + ex + 7, cy + 8], fill=(64, 38, 20))
        d.ellipse([cx + ex + 2, cy - 4, cx + ex + 5, cy + 1], fill=(255, 255, 255))
    # brows
    for ex in (-r * 0.38, r * 0.38):
        d.arc([cx + ex - 15, cy - 26, cx + ex + 15, cy - 8], 200, 340,
              fill=INK, width=5)
    # nose + smile
    d.ellipse([cx - 3, cy + r * 0.16, cx + 3, cy + r * 0.32], fill=sh)
    d.arc([cx - 16, cy + r * 0.32, cx + 16, cy + r * 0.62], 18, 162,
          fill=INK_SOFT, width=4)
    if p["accessory"] == "glasses":
        for ex in (-r * 0.38, r * 0.38):
            d.ellipse([cx + ex - 19, cy - 18, cx + ex + 19, cy + 14],
                      outline=(70, 54, 30), width=6)
        d.line([(cx - r * 0.38 + 19, cy - 2), (cx + r * 0.38 - 19, cy - 2)],
               fill=(70, 54, 30), width=4)
    if p["accessory"] == "freckles":
        for ex, ey in [(-22, 16), (-14, 26), (-6, 13), (14, 17), (22, 27), (6, 22)]:
            d.ellipse([cx + ex - 2, cy + ey - 2, cx + ex + 2, cy + ey + 2],
                      fill=(150, 96, 58, 210))
    return im


def paint_hair(im, d, p, cx, top, r):
    col = p["hair"]
    hi = tuple(min(255, c + 34) for c in col)
    lo = tuple(max(0, c - 20) for c in col)
    style = p["hair_style"]
    if style == "hat":
        # adrian's straw hat (big brim + dome)
        d.ellipse([cx - r - 14, top - 14, cx + r + 14, top + r * 0.16],
                  fill=INK)
        d.ellipse([cx - r - 8, top - 11, cx + r + 8, top + r * 0.1],
                  fill=(206, 152, 82))
        d.ellipse([cx - r - 8, top + r * 0.02, cx + r + 8, top + r * 0.1],
                  fill=(150, 108, 52))
        d.pieslice([cx - r * 0.58, top - r * 0.86, cx + r * 0.58, top + r * 0.2],
                   180, 360, fill=INK)
        d.pieslice([cx - r * 0.5, top - r * 0.8, cx + r * 0.5, top + r * 0.12],
                   180, 360, fill=(206, 152, 82))
        d.pieslice([cx - r * 0.42, top - r * 0.3, cx + r * 0.42, top + r * 0.16],
                   180, 360, fill=(236, 190, 112))
        for off in range(-5, 6):
            d.line([(cx + off * r * 0.18, top - r * 0.8),
                    (cx + off * r * 0.18, top + r * 0.0)],
                   fill=(150, 108, 52), width=3)
        d.arc([cx - r * 0.42, top - r * 0.30, cx + r * 0.42, top + r * 0.10],
              200, 340, fill=(150, 108, 52), width=4)
        d.polygon([(cx - r * 0.36, top - r * 0.62), (cx - r * 0.18, top - r * 0.94),
                   (cx - r * 0.1, top - r * 0.5)], fill=(86, 160, 70), outline=(58, 122, 52))
        return
    # generic hair cap above face
    d.pieslice([cx - r, top - r * 0.55, cx + r, top + r * 0.42],
               150, 390, fill=INK)
    d.pieslice([cx - r + 6, top - r * 0.5, cx + r - 6, top + r * 0.38],
               150, 390, fill=col)
    # fringe strands
    for off, ln in ((-0.55, 0.30), (-0.3, 0.18), (-0.1, 0.34), (0.12, 0.2),
                    (0.32, 0.32), (0.55, 0.22)):
        d.polygon([(cx + off * r - 6, top + r * 0.02),
                   (cx + off * r, top + r * ln),
                   (cx + off * r + 9, top + r * 0.02)],
                  fill=hi)
    # styles
    if style == "spiky":
        spikes = [(-0.62, -0.52), (-0.42, -0.22), (-0.24, -0.6), (-0.08, -0.25),
                  (0.06, -0.62), (0.22, -0.27), (0.38, -0.58), (0.55, -0.25)]
        for sx, sy in spikes:
            d.polygon([(cx + sx * r - 10, top + r * 0.06),
                       (cx + sx * r, top + sy * r),
                       (cx + sx * r + 11, top + r * 0.06)],
                      fill=col, outline=INK)
    elif style == "long":
        for sx in (-1, 1):
            d.polygon([(cx + sx * r * 0.7, top + r * 0.2),
                       (cx + sx * r * 0.46, top + r * 2.1),
                       (cx + sx * r * 0.18, top + r * 0.34)],
                      fill=col, outline=INK, width=4)
    elif style == "pigtails":
        for sx in (-1, 1):
            d.ellipse([cx + sx * r * 0.55 - 14, top + r * 0.35,
                       cx + sx * r * 0.55 + 22, top + r * 1.15],
                      fill=col, outline=INK, width=5)
            d.ellipse([cx + sx * r * 0.55 - 6, top + r * 0.45,
                       cx + sx * r * 0.55 + 10, top + r * 0.7],
                      fill=hi)
    elif style == "waves":
        for off in (-0.5, -0.25, 0.0, 0.25, 0.5):
            d.arc([cx + off * r - 17, top + r * 0.32, cx + off * r + 17, top + r * 0.52],
                  180, 358, fill=hi, width=4)
        for sx in (-1, 1):
            d.polygon([(cx + sx * r * 0.7, top + r * 0.24),
                       (cx + sx * r * 0.6, top + r * 1.7),
                       (cx + sx * r * 0.3, top + r * 0.5)],
                      fill=col, outline=INK, width=4)
    elif style == "ponytail":
        d.ellipse([cx + r * 0.1, top + r * 0.2, cx + r * 0.66, top + r * 1.2],
                  fill=col, outline=INK, width=5)
        d.ellipse([cx + r * 0.28, top + r * 0.34, cx + r * 0.5, top + r * 0.56],
                  fill=hi)
    elif style == "bob":
        for sx in (-1, 1):
            d.ellipse([cx + sx * r * 0.52 - 12, top + r * 0.22,
                       cx + sx * r * 0.52 + 14, top + r * 1.0],
                      fill=col, outline=INK, width=4)
    if p["id"] == "ruby" and p["accessory"] == "red_streak":
        d.polygon([(cx + r * 0.26, top + r * 0.0), (cx + r * 0.44, top + r * 0.7),
                   (cx + r * 0.28, top + r * 1.15), (cx + r * 0.18, top + r * 0.45)],
                  fill=(216, 79, 106), outline=INK)
    if p["id"] == "kate" and p["accessory"] == "clip":
        d.rounded_rectangle([cx + r * 0.35, top + r * 0.22, cx + r * 0.72, top + r * 0.34],
                            radius=5, fill=(232, 197, 94), outline=INK, width=3)
    if p["id"] == "flor" and p["accessory"] == "flower":
        fx, fy = cx + r * 0.52, top + r * 0.1
        for k in range(5):
            a = math.tau * k / 5
            d.ellipse([fx + math.cos(a) * 9 - 5, fy + math.sin(a) * 9 - 5,
                       fx + math.cos(a) * 9 + 5, fy + math.sin(a) * 9 + 5],
                      fill=(255, 230, 120), outline=INK, width=2)
        d.ellipse([fx - 4, fy - 4, fx + 4, fy + 4], fill=(226, 96, 60))


def make_portrait(p):
    size = 256
    # transparent bust portrait (the selection card provides the plate frame)
    im = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    accent = p["accent"]
    cy2 = size // 2

    # soft painted halo behind the bust (subtle, keeps the painted feel)
    halo = Image.new("L", (size, size), 0)
    hd = ImageDraw.Draw(halo)
    for i in range(size // 2, 0, -2):
        a = int(70 * (1 - i / (size // 2)))
        hd.ellipse([cy2 - i, cy2 - i, cy2 + i, cy2 + i], fill=a)
    halo = halo.filter(ImageFilter.GaussianBlur(14))
    tint = Image.new("RGBA", (size, size), accent)
    tint.putalpha(halo.point(lambda v: int(v * 0.35)))
    im = Image.alpha_composite(im, tint)
    d = ImageDraw.Draw(im)

    # ---- shoulders/torso banner (chest-up); full ellipse clipped by canvas
    shirt, shorts = p["shirt"], p["shorts"]
    d.ellipse([cy2 - 197, cy2 + 20, cy2 + 197, cy2 + 232], fill=INK)
    d.ellipse([cy2 - 188, cy2 + 28, cy2 + 188, cy2 + 240], fill=shirt)
    # strap across chest
    d.polygon([(cy2 - 138, cy2 + 92), (cy2 + 38, cy2 + 252), (cy2 + 6, cy2 + 252),
               (cy2 - 178, cy2 + 106)], fill=(32, 64, 112), outline=INK, width=5)
    # shirt side shading
    d.polygon([(cy2 - 178, cy2 + 90), (cy2 - 118, cy2 + 178), (cy2 - 104, cy2 + 248),
               (cy2 - 186, cy2 + 110)], fill=tuple(max(0, c - 30) for c in shirt) + (200,))
    d.polygon([(cy2 + 178, cy2 + 90), (cy2 + 118, cy2 + 178), (cy2 + 104, cy2 + 248),
               (cy2 + 186, cy2 + 110)], fill=tuple(max(0, c - 30) for c in shirt) + (200,))

    # ---- neck strands
    base, hi, sh = skin(p)
    d.rectangle([cy2 - 18, cy2 - 6, cy2 + 18, cy2 + 40], fill=sh, outline=INK, width=4)

    # ---- head
    head = paint_head(im, d, p, cy2, cy2 - 34, 76)
    im = head
    d = ImageDraw.Draw(im)
    paint_hair(im, d, p, cy2, cy2 - 52, 74)
    return im


def make_full_body(p):
    w, h = 210, 360
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    base, hi, sh = skin(p)
    shirt, shorts, accent = p["shirt"], p["shorts"], p["accent"]

    # ---- boots + legs
    for side in (-1, 1):
        lx = 105 + side * 26
        d.rounded_rectangle([lx - 24, 226, lx + 24, 308], radius=15,
                            fill=shorts, outline=INK, width=5)
        # leg shading
        d.line([(lx + side * 10, 236), (lx + side * 10, 300)],
               fill=tuple(max(0, c - 32) for c in shorts), width=5)
        # boot
        d.rounded_rectangle([lx - 27, 296, lx + 27, 340], radius=12,
                            fill=INK)
        d.rounded_rectangle([lx - 23, 302, lx + 23, 333], radius=10,
                            fill=(104, 66, 36))
        d.rounded_rectangle([lx - 23, 302, lx + 23, 318], radius=9,
                            fill=(150, 100, 56))

    # ---- arms hanging at sides
    for side in (-1, 1):
        ax = 105 + side * 74
        d.rounded_rectangle([ax - 17, 120, ax + 17, 244], radius=13,
                            fill=hi, outline=INK, width=5)
        # sleeve cap
        d.ellipse([ax - 21, 116, ax + 21, 152], fill=shirt, outline=INK, width=4)
        # hand
        d.ellipse([ax - 13, 236, ax + 13, 258], fill=hi, outline=INK, width=4)

    # ---- torso
    torso_pts = [(62, 116), (84, 106), (126, 104), (148, 106),
                 (172, 120), (182, 170), (172, 224), (44, 224),
                 (26, 170), (38, 120)]
    d.polygon(torso_pts, fill=shirt, outline=INK, width=6)
    # chest shading sides + center highlight
    d.polygon([(58, 118), (44, 170), (52, 224), (66, 224)], fill=tuple(max(0, c - 34) for c in shirt))
    d.polygon([(150, 118), (166, 170), (158, 224), (146, 224)], fill=tuple(max(0, c - 34) for c in shirt))
    d.polygon([(90, 106), (116, 106), (116, 224), (90, 224)], fill=shirt)
    # collar
    d.polygon([(84, 104), (105, 132), (95, 102)], fill=shirt, outline=INK, width=3)
    d.polygon([(126, 104), (105, 132), (115, 102)], fill=shirt, outline=INK, width=3)
    # belt + buckle
    d.rectangle([40, 208, 172, 224], fill=INK_SOFT)
    d.rounded_rectangle([88, 204, 122, 228], radius=4, fill=(255, 201, 74),
                        outline=INK, width=3)
    # accent emblem on chest
    d.ellipse([92, 148, 118, 172], fill=accent, outline=INK, width=3)

    # ---- head + hair
    head = paint_head(im, d, p, 105, 74, 40)
    im = head
    d = ImageDraw.Draw(im)
    paint_hair(im, d, p, 105, 56, 38)
    return im


def main():
    import os
    os.makedirs(OUT, exist_ok=True)
    manifest = []
    for p in SURVIVORS:
        sid = p["id"]
        portrait = make_portrait(p)
        portrait.save(f"{OUT}/{sid}_portrait.png", optimize=True)
        body = make_full_body(p)
        body.save(f"{OUT}/{sid}.png", optimize=True)
        manifest.append(dict(id=sid, role=p["role"], skin=p["skin"],
                             hair=list(p["hair"]), shirt=list(p["shirt"]),
                             accessory=p["accessory"],
                             portrait=f"res://{OUT}/{sid}_portrait.png",
                             full_body=f"res://{OUT}/{sid}.png"))
        print("wrote", sid)
    with open(f"{OUT}/survivors.json", "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=2)
    print("survivors done")


if __name__ == "__main__":
    main()
