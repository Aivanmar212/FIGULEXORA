"""
FIGULEXORA — 2D illustrated UI art generator (global design system).

Generates deterministic, project-owned painted art:
  assets/art/ui2d/bg_adventure.png     1920x1080 painted sunrise cove backdrop
  assets/art/ui2d/panel_parchment.png  900x600 9-slice parchment panel
  assets/art/ui2d/panel_wood.png       900x600 9-slice carved wood panel
  assets/art/ui2d/btn_*.png            640x300 colored game button plates (+ pressed)
  assets/art/ui2d/disc_*.png           256x256 painted wood-disc icon buttons

Run: python tools/ui2d_art_gen.py
No external assets; everything is generated deterministically.
"""
from __future__ import annotations

import math
import random

from PIL import Image, ImageDraw, ImageFilter, ImageChops

OUT = "assets/art/ui2d"
W, H = 1920, 1080
S = 4  # supersampling for the canvas art; panels/buttons/discs are saved at 1x

# ---------------------------------------------------------------- palette
SAND = (247, 225, 168)
SAND_DEEP = (226, 200, 128)
INK = (66, 42, 18)
WOOD = (110, 74, 35)
WOOD_DARK = (52, 33, 15)
WOOD_LIGHT = (164, 118, 62)
CREAM = (255, 248, 224)


def grain(d: ImageDraw.ImageDraw, x0, y0, x1, y1, alpha=26, n=700, seed=5):
    r = random.Random(seed)
    for _ in range(n):
        x = r.uniform(x0, x1); y = r.uniform(y0, y1)
        ln = r.uniform(1.5, 6); a = r.uniform(-0.6, 0.6)
        d.line([(x, y), (x + math.cos(a) * ln, y + math.sin(a) * ln)],
               fill=(74, 52, 24, r.randint(8, alpha)), width=1)


def radial(img, center, radius, inner, outer):
    """Soft radial glow rectangle-composited onto img (RGB)."""
    glow = Image.new("L", (radius * 2, radius * 2))
    gd = ImageDraw.Draw(glow)
    for i in range(radius, 0, -1):
        v = int(255 * (i / radius) ** 1.7)
        gd.ellipse([radius - i, radius - i, radius + i, radius + i], fill=255 - v)
    glow = glow.filter(ImageFilter.GaussianBlur(radius / 6))
    tinted = Image.new("RGBA", glow.size, outer)
    tinted.putalpha(glow)
    img.alpha_composite(tinted, (int(center[0]) - radius, int(center[1]) - radius))


# ---------------------------------------------------------------- backdrop
def bg_adventure():
    im = Image.new("RGBA", (W, H))
    d = ImageDraw.Draw(im)
    horizon = H * 0.545
    # --- sky: deep teal summit -> cyan -> warm peach -> gold horizon
    stops = [(0.00, (14, 42, 66)), (0.30, (23, 82, 108)), (0.520, (79, 131, 141)),
             (0.575, (214, 180, 118)), (0.60, (255, 225, 150))]
    for y in range(H):
        t = y / (H - 1)
        c = stops[0][1]
        for i in range(len(stops) - 1):
            a, c0 = stops[i]
            b, c1 = stops[i + 1]
            if a <= t <= b:
                u = (t - a) / (b - a)
                c = tuple(int(c0[k] + (c1[k] - c0[k]) * u) for k in range(3))
                break
        d.line([(0, y), (W, y)], fill=c + (255,))
    # --- sun: big glow + hard disc low on the horizon
    sun_x, sun_y = W * 0.68, horizon - 8
    radial(im, (sun_x, sun_y), 430, (255, 250, 208, 255), (255, 205, 120, 255))
    radial(im, (sun_x, sun_y), 930, (255, 236, 165, 255), (255, 160, 80, 255))
    d = ImageDraw.Draw(im)
    d.ellipse([sun_x - 92, sun_y - 92, sun_x + 92, sun_y + 92],
              fill=(255, 250, 216, 255), outline=(255, 255, 255, 200), width=5)
    # --- warm streak clouds across the frame (unifies the sunset gradient,
    #     softens the glow's elliptical edge)
    clouds = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    cd = ImageDraw.Draw(clouds)
    cloud_rnd = random.Random(4242)
    for i in range(11):
        cy = cloud_rnd.uniform(95, 400)
        ccx = (i * 211 + cloud_rnd.uniform(-90, 90)) % W
        cw = cloud_rnd.uniform(150, 310)
        ch = cloud_rnd.uniform(10, 17)
        warm = (255, cloud_rnd.randint(196, 232), cloud_rnd.randint(120, 165),
                cloud_rnd.randint(90, 150))
        cd.ellipse([ccx - cw, cy - ch, ccx + cw, cy + ch], fill=warm)
        cd.ellipse([ccx - cw * 0.62, cy - ch * 1.8, ccx + cw * 0.55, cy + ch * 0.4],
                   fill=(255, 250, 226, cloud_rnd.randint(70, 110)))
    clouds = clouds.filter(ImageFilter.GaussianBlur(7))
    im.alpha_composite(clouds)

    # --- soft warm atmosphere across the mid-frame (unifies left and right halves)
    atm = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    atd = ImageDraw.Draw(atm)
    atd.ellipse([-W * 0.25, H * 0.24, W * 1.25, H * 0.78], fill=(247, 205, 140, 78))
    atd.ellipse([W * 0.18, H * 0.30, W * 0.92, H * 0.60], fill=(252, 231, 178, 70))
    atm = atm.filter(ImageFilter.GaussianBlur(110))
    im.alpha_composite(atm)
    d = ImageDraw.Draw(im)

    # --- god rays
    rays = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rays)
    for i in range(7):
        x0 = W * (0.46 + 0.088 * i)
        rd.polygon([(x0, 0), (x0 + 78, 0), (x0 + 330, horizon), (x0 + 120, horizon)],
                   fill=(255, 244, 190, 14))
    rays = rays.filter(ImageFilter.GaussianBlur(22))
    im.alpha_composite(rays)
    d = ImageDraw.Draw(im)
    # --- distant ridges: smooth rolling hills, not jagged peaks
    def rolling(base_y, amp, seed, col, alpha=255):
        r = random.Random(seed)
        # control points every ~170px, then smooth by interpolation
        ctrl = []
        x = -100
        while x < W + 200:
            ctrl.append((x, base_y - r.uniform(0.25, 1.0) * amp))
            x += r.uniform(130, 220)
        pts = list(ctrl)
        # interpolate between control points with a cosine easing for smoothness
        smooth = []
        for i in range(len(pts) - 1):
            p0, p1 = pts[i], pts[i + 1]
            for j in range(8):
                t = j / 8.0
                u = 0.5 - 0.5 * math.cos(math.pi * t)
                smooth.append((p0[0] * (1 - u) + p1[0] * u, p0[1] * (1 - u) + p1[1] * u))
        smooth.append(pts[-1])
        poly = [(-100, base_y + 80), (-100, smooth[0][1])] + smooth + [(W + 100, smooth[-1][1]), (W + 100, base_y + 80)]
        d.polygon(poly, fill=col + (alpha,))
    rolling(H * 0.47, 80, 11, (48, 90, 105), 210)   # far haze hills
    rolling(H * 0.505, 65, 12, (35, 82, 80), 235)   # near hills
    # --- lagoon: bright shallows -> open teal water; visible sun path
    lagoon_h = H * 0.205
    for y in range(int(horizon), int(horizon + lagoon_h)):
        t = min(1.0, max(0.0, (y - horizon) / lagoon_h))
        c = tuple(int((252, 231, 170)[k] + ((46, 168, 205)[k] - (252, 231, 170)[k]) * t ** 1.18) for k in range(3))
        d.line([(0, y), (W, y)], fill=c + (255,))
    # sun path reflection: shimmering warm column under the sun
    for y in range(int(horizon) + 4, int(horizon + lagoon_h + 60)):
        depth = (y - horizon) / lagoon_h
        w_path = 26 + depth * 240
        shimmer = 0.62 + 0.38 * math.sin(y * 0.055) + 0.16 * math.sin(y * 0.31)
        a = int(190 * (1 - min(1.0, depth)) * max(0.25, shimmer))
        d.line([(sun_x - w_path, y), (sun_x + w_path, y)], fill=(255, 242, 178, max(0, a)))
    # --- palm silhouette helper
    def palm(x, y, h, lean):
        d.line([(x, y), (x + lean, y - h)], fill=(21, 44, 27), width=15)
        for k in range(7):
            ang = -math.pi / 2 + (k - 3) * 0.36
            L = h * 0.52
            tip = (x + lean + math.cos(ang) * L, y - h + math.sin(ang) * L * 0.85)
            d.polygon([(x + lean, y - h), tip,
                       (x + lean + math.cos(ang + 0.2) * L * 0.6, y - h + math.sin(ang + 0.2) * L * 0.5)],
                      fill=(19, 47, 29))
    # --- jungle headlands on both sides + a distant mid-channel gap, drawn as
    # soft masses so the lagoon reads as a real cove
    def headland(cx, base_y, w_span, h_top, seed, dark):
        rnd = random.Random(seed)
        for i in range(26):
            t = i / 25
            x = cx + (t - 0.5) * w_span
            # dome-shaped profile with noise
            dome = math.sin(math.pi * t)
            rx = rnd.uniform(60, 170)
            ry = rnd.uniform(35, 110) * (0.55 + 0.45 * dome)
            oy = base_y - dome * h_top * (0.55 + 0.45 * rnd.random())
            d.ellipse([x - rx, oy - ry, x + rx, oy + ry * 0.4], fill=dark + (255,))
    headland(W * 0.155, horizon + 30, W * 0.46, 150, 21, (47, 114, 70))   # left headland
    headland(W * 0.175, horizon + 52, W * 0.50, 115, 22, (16, 56, 36))    # left understory
    headland(W * 0.865, horizon + 30, W * 0.40, 140, 23, (47, 114, 70))   # right headland
    headland(W * 0.845, horizon + 54, W * 0.44, 105, 24, (16, 56, 36))    # right understory
    # small island in the channel with palms
    isl_y = horizon + lagoon_h * 0.52
    d.ellipse([W * 0.475, isl_y - 22, W * 0.60, isl_y + 18], fill=(34, 88, 55))
    d.ellipse([W * 0.475, isl_y - 22, W * 0.60, isl_y + 18], outline=(120, 200, 150, 90), width=3)
    palm(int(W * 0.512), int(isl_y - 6), 64, -10); palm(int(W * 0.565), int(isl_y - 2), 50, 12)
    # --- foreground shore: dark sand/grass band anchoring the bottom third
    shore_top = int(H * 0.75)
    for y in range(shore_top, H + 1):
        t = (y - shore_top) / max(1, H - shore_top)
        c = tuple(int((72, 68, 36)[k] + ((12, 17, 9)[k] - (72, 68, 36)[k]) * t) for k in range(3))
        d.line([(0, y), (W, y)], fill=c + (255,))
    # sand lip at the waterline
    d.line([(0, shore_top + 2), (W, shore_top + 2)], fill=(224, 202, 132, 150), width=4)
    d.line([(0, shore_top + 9), (W, shore_top + 9)], fill=(140, 122, 72, 120), width=3)
    shore_rnd = random.Random(999)
    for _ in range(160):
        x = shore_rnd.uniform(0, W); y = shore_rnd.uniform(shore_top + 6, H - 40)
        ln = shore_rnd.uniform(4, 20); ang = shore_rnd.uniform(-0.4, 0.4)
        d.line([(x, y), (x + math.cos(ang) * ln, y + math.sin(ang) * ln)],
               fill=(52, 48, 24, shore_rnd.randint(60, 160)), width=2)

    # --- foreground shore across the bottom edge
    for x in range(0, W + 20, 26):
        h_fg = 46 + 26 * math.sin(x * 0.011 + 1.3) + random.Random(x).uniform(-10, 10)
        d.polygon([(x, H), (x, H - h_fg), (x + 26, H - h_fg * 0.8), (x + 52, H)],
                  fill=(13, 42, 28))
    # --- mist bands at the waterline
    mist = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    md = ImageDraw.Draw(mist)
    for y in (horizon - 20, horizon + lagoon_h + 4):
        md.line([(0, y), (W, y)], fill=(255, 232, 170, 52), width=16 if y < horizon else 22)
    mist = mist.filter(ImageFilter.GaussianBlur(16))
    im.alpha_composite(mist)
    d = ImageDraw.Draw(im)
    # --- palms at the waterline
    palm(225, int(horizon + 42), 168, -40); palm(420, int(horizon + 56), 118, 26)
    palm(1510, int(horizon + 44), 142, 34); palm(1708, int(horizon + 58), 104, -20)
    palm(990, int(horizon + 52), 88, 12); palm(1210, int(horizon + 48), 76, -8)
    # --- sailboat silhouette on the lagoon
    boat_y = horizon + lagoon_h * 0.42
    d.polygon([(1048, boat_y), (1104, boat_y), (1089, boat_y + 15), (1063, boat_y + 15)],
              fill=(34, 30, 23))
    d.line([(1076, boat_y), (1076, boat_y - 46)], fill=(34, 30, 23), width=3)
    d.polygon([(1079, boat_y - 40), (1104, boat_y), (1079, boat_y)], fill=(243, 226, 168))
    # --- birds
    for bx, by, bs in [(680, H * 0.19, 1.0), (742, H * 0.155, 0.7), (1175, H * 0.23, 0.85), (1252, H * 0.175, 0.6)]:
        d.arc([bx - 19 * bs, by - 9 * bs, bx + 6 * bs, by + 10 * bs], 205, 355, fill=(14, 34, 44), width=4)
        d.arc([bx + 5 * bs, by - 9 * bs, bx + 30 * bs, by + 10 * bs], 185, 335, fill=(14, 34, 44), width=4)
    # --- soft sun flecks in the sky
    sf = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sf)
    for _ in range(90):
        x = random.uniform(0, W); y = random.uniform(0, horizon)
        r = random.uniform(1.2, 3.0)
        sd.ellipse([x - r, y - r, x + r, y + r], fill=(255, 248, 205, random.randint(24, 60)))
    sf = sf.filter(ImageFilter.GaussianBlur(1.6))
    im.alpha_composite(sf)
    d = ImageDraw.Draw(im)
    # --- gentle top-and-bottom fade only; keep the mid-frame untouched
    vg = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    vd = ImageDraw.Draw(vg)
    for y in range(0, int(H * 0.09)):
        vd.line([(0, y), (W, y)], fill=(6, 14, 18, int(120 * (1 - y / (H * 0.09)))))
    for y in range(int(H * 0.9), H):
        vd.line([(0, y), (W, y)], fill=(6, 14, 18, int(120 * ((y - H * 0.9) / (H * 0.1)))))
    im.alpha_composite(vg)
    im.convert("RGB").save(f"{OUT}/bg_adventure.png", optimize=True)
    print("bg_adventure.png")


# ---------------------------------------------------------------- panels
def _rounded(box, radius, **kw):
    im = Image.new("RGBA", (box[2] - box[0], box[3] - box[1]))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([0, 0, im.width - 1, im.height - 1], radius=radius, **kw)
    return im


def panel_parchment():
    w, h = 900, 600
    im = Image.new("RGBA", (w, h))
    d = ImageDraw.Draw(im)
    # base with mottled center
    for y in range(h):
        t = y / h
        c = tuple(int(SAND[i] + (SAND_DEEP[i] - SAND[i]) * abs(t - 0.5) * 2.2) for i in range(3))
        d.line([(0, y), (w, y)], fill=c + (255,))
    grain(d, 0, 0, w, h, alpha=42, n=900, seed=31)
    # scorched edges
    d.rounded_rectangle([0, 0, w - 1, h - 1], radius=38, outline=(92, 58, 20), width=9, fill=None)
    d.rounded_rectangle([14, 14, w - 15, h - 15], radius=28, outline=(74, 46, 16, 150), width=3)
    # corner nails
    for cx, cy in ((46, 46), (w - 46, 46), (46, h - 46), (w - 46, h - 46)):
        d.ellipse([cx - 9, cy - 9, cx + 9, cy + 9], fill=(120, 92, 40), outline=(66, 42, 18), width=2)
        d.ellipse([cx - 3, cy - 3, cx + 3, cy + 3], fill=(210, 186, 120))
    im.save(f"{OUT}/panel_parchment.png", optimize=True)
    print("panel_parchment.png")


def panel_wood():
    w, h = 900, 600
    im = Image.new("RGBA", (w, h))
    d = ImageDraw.Draw(im)
    # plank base: vertical slats
    slat_w = 112
    rnd = random.Random(88)
    x = 0
    while x < w:
        tone = rnd.uniform(0.88, 1.12)
        base = tuple(min(255, max(0, int(WOOD[i] * tone))) for i in range(3))
        d.rectangle([x, 0, x + slat_w - 2, h], fill=base + (255,))
        d.rectangle([x + slat_w - 2, 0, x + slat_w, h], fill=(48, 30, 14, 255))
        x += slat_w
    # grain: long, gentle vertical waves (fewer, subtler — reads as wood, not scribble)
    rnd2 = random.Random(631)
    for i in range(46):
        gx = rnd2.uniform(8, w - 8)
        amp = rnd2.uniform(6, 16)
        period = rnd2.uniform(0.010, 0.018)
        phase = rnd2.uniform(0, math.tau)
        alpha = rnd2.randint(90, 150)
        pts = [(gx + math.sin(yy * period + phase) * amp, yy) for yy in range(0, h + 2, 12)]
        d.line(pts, fill=(26, 16, 7, alpha), width=3)
    # fine straight grain highlights beside the grooves
    for i in range(24):
        gx = rnd2.uniform(8, w - 8)
        amp = rnd2.uniform(2, 5)
        period = rnd2.uniform(0.008, 0.014)
        phase = rnd2.uniform(0, math.tau)
        pts = [(gx + math.sin(yy * period + phase) * amp, yy) for yy in range(0, h + 2, 12)]
        d.line(pts, fill=(190, 140, 78, 60), width=1)
    # knots
    for kx, ky, kr in ((210, 200, 13), (560, 430, 16), (350, 90, 9)):
        d.ellipse([kx - kr, ky - kr * 0.75, kx + kr, ky + kr * 0.75], fill=(44, 26, 11))
        d.ellipse([kx - kr * 0.62, ky - kr * 0.44, kx + kr * 0.62, ky + kr * 0.44], fill=(72, 45, 20))
        d.ellipse([kx - kr * 0.28, ky - kr * 0.2, kx + kr * 0.28, ky + kr * 0.2], fill=(22, 13, 6))
    # bevel: top highlight, bottom shadow
    d.rounded_rectangle([6, 6, w - 7, int(h * 0.30)], radius=26, outline=WOOD_LIGHT + (255,), width=4)
    d.rounded_rectangle([6, int(h * 0.70), w - 7, h - 7], radius=26, outline=(30, 19, 8, 255), width=5)
    # carved outer frame
    d.rounded_rectangle([0, 0, w - 1, h - 1], radius=34, outline=WOOD_DARK, width=10)
    d.rounded_rectangle([16, 16, w - 17, h - 17], radius=24, outline=(140, 96, 46, 220), width=2)
    # nails on the four corners
    for cx, cy in ((38, 38), (w - 38, 38), (38, h - 38), (w - 38, h - 38)):
        d.ellipse([cx - 8, cy - 8, cx + 8, cy + 8], fill=(150, 120, 66), outline=(40, 24, 10), width=2)
    im.save(f"{OUT}/panel_wood.png", optimize=True)
    print("panel_wood.png")


# ---------------------------------------------------------------- buttons
BTN_COLORS = {
    "green": (78, 158, 79, 124, 203, 99, 47, 107, 53),
    "blue": (47, 127, 184, 94, 178, 224, 28, 69, 134),
    "orange": (224, 106, 31, 250, 171, 74, 152, 64, 14),
    "gold": (224, 164, 0, 255, 215, 106, 143, 102, 0),
    "red": (192, 57, 43, 230, 106, 90, 139, 35, 24),
    "brown": (138, 90, 46, 185, 138, 84, 89, 54, 26),
    "gray": (122, 135, 148, 169, 180, 191, 78, 88, 99),
}


def _button_plate(name, base, light, dark, pressed=False):
    w, h = 640, 300
    r = random.Random(hash(name) & 0xffff)
    # darken whole plate for the pressed state
    def shade(c, mul):
        return tuple(int(v * mul) for v in c)
    if pressed:
        base, light, dark = shade(base, 0.78), shade(light, 0.78), shade(dark, 0.9)
    im = Image.new("RGBA", (w, h))
    d = ImageDraw.Draw(im)
    # drop silhouette
    d.rounded_rectangle([10, 18, w - 10, h - 2], radius=52, fill=(8, 14, 8, 110))
    # body: vertical gradient light -> base (opaque writes keep the plate fully opaque)
    for y in range(30, h - 14):
        t = (y - 30) / (h - 44)
        c = tuple(int(light[i] + (base[i] - light[i]) * (t ** 1.15)) for i in range(3))
        d.line([(10, y), (w - 10, y)], fill=c + (255,))
    # top gloss band (own layer, composited so overlaps stay opaque)
    gloss = Image.new("RGBA", (w - 40, int(h * 0.34)))
    gd = ImageDraw.Draw(gloss)
    for yy in range(gloss.height):
        a = int(110 * (1 - yy / gloss.height))
        gd.line([(0, yy), (gloss.width, yy)], fill=(255, 255, 255, a))
    im.alpha_composite(gloss, (20, 34))
    # bottom shade carve (own layer: ImageDraw does not blend)
    carve = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    kd = ImageDraw.Draw(carve)
    for yy in range(int(h * 0.62), h - 14):
        a = int(90 * ((yy - h * 0.62) / (h * 0.38 - 14)))
        kd.line([(10, yy), (w - 10, yy)], fill=(0, 0, 0, a))
    im.alpha_composite(carve)
    d = ImageDraw.Draw(im)
    d = ImageDraw.Draw(im)
    # keylines
    d.rounded_rectangle([10, 30, w - 10, h - 14], radius=48, outline=(40, 20, 8), width=7)
    d.rounded_rectangle([26, 46, w - 26, h - 30], radius=36, outline=dark + (255,), width=3)
    # speckle
    grain(d, 24, 44, w - 24, h - 32, alpha=26, n=260, seed=r.randint(0, 9999))
    # clip everything (gloss, gradient, shadow) to the plate silhouette so no
    # highlight peeks outside the rounded corners
    sil = Image.new("L", (w, h))
    sd2 = ImageDraw.Draw(sil)
    sd2.rounded_rectangle([10, 18, w - 10, h - 2], radius=52, fill=255)
    im.putalpha(ImageChops.multiply(im.getchannel("A"), sil))
    # keep the inner keyline contrast crisp
    inner = Image.new("L", (w, h))
    sd3 = ImageDraw.Draw(inner)
    sd3.rounded_rectangle([10, 30, w - 10, h - 14], radius=48, fill=255)
    im.putalpha(ImageChops.lighter(inner, im.getchannel("A")))
    im.save(f"{OUT}/btn_{name}{'_pressed' if pressed else ''}.png", optimize=True)


def buttons():
    for name, cols in BTN_COLORS.items():
        base, light, dark = cols[:3], cols[3:6], cols[6:]
        _button_plate(name, base, light, dark, pressed=False)
        _button_plate(name, base, light, dark, pressed=True)
    print("buttons", len(BTN_COLORS) * 2)


# ---------------------------------------------------------------- icon discs
def wood_ring(d, cx, cy, R):
    """Outer carved ring: alternating grain arcs with dark outline."""
    rnd = random.Random(5)
    d.ellipse([cx - R, cy - R, cx + R, cy + R], fill=WOOD, outline=(34, 20, 8), width=10)
    d.ellipse([cx - R + 18, cy - R + 18, cx + R - 18, cy + R - 18], outline=(34, 20, 8), width=6)
    for _ in range(11):
        ang = rnd.uniform(0, math.tau)
        r0, r1 = R - 13, R - 2
        d.line([(cx + math.cos(ang) * r0, cy + math.sin(ang) * r0),
                (cx + math.cos(ang) * r1, cy + math.sin(ang) * r1)],
               fill=(34, 20, 8, 150), width=3)


def face(d, cx, cy, R, base, light):
    """Inner disc face with soft inner glow."""
    for i in range(R, 0, -2):
        t = i / R
        c = tuple(int(base[j] + (light[j] - base[j]) * (1 - t)) for j in range(3))
        d.ellipse([cx - i, cy - i, cx + i, cy + i], fill=c + (255,))


def _ink(d, draw_fn, col=CREAM, outline=(38, 24, 10), width=16):
    pass  # glyph helpers draw directly with explicit colors


FACE_COLORS = {
    "bag": ((206, 129, 42), (255, 190, 96)),
    "badge": ((212, 158, 24), (255, 224, 118)),
    "book": ((43, 118, 181), (96, 176, 226)),
    "users": ((124, 74, 172), (176, 120, 224)),
    "back": ((122, 82, 38), (178, 128, 66)),
    "close": ((183, 62, 48), (232, 116, 96)),
    "sound": ((43, 118, 181), (96, 176, 226)),
    "music": ((124, 74, 172), (176, 120, 224)),
    "play": ((62, 153, 82), (120, 214, 128)),
    "info": ((43, 118, 181), (96, 176, 226)),
    "trophy": ((212, 158, 24), (255, 224, 118)),
    "lock": ((122, 135, 148), (181, 192, 203)),
    "check": ((62, 153, 82), (120, 214, 128)),
}


def draw_bag(d, cx, cy, R):
    ink, hi = INK, (255, 244, 200)
    d.rounded_rectangle([cx - 44, cy - 4, cx + 44, cy + 52], radius=16, fill=ink)
    d.rounded_rectangle([cx - 36, cy + 2, cx + 36, cy + 46], radius=13, fill=hi)
    d.arc([cx - 26, cy - 40, cx + 26, cy + 20], 200, 340, fill=ink, width=18)
    d.arc([cx - 20, cy - 36, cx + 20, cy + 14], 200, 340, fill=hi, width=8)
    d.ellipse([cx - 6, cy + 8, cx + 6, cy + 20], fill=ink)


def draw_badge(d, cx, cy, R):
    ink, hi = INK, (255, 244, 200)
    d.polygon([(cx - 18, cy + 24), (cx - 34, cy + 58), (cx, cy + 38), (cx + 34, cy + 58), (cx + 18, cy + 24)], fill=ink)
    d.polygon([(cx - 12, cy + 28), (cx - 24, cy + 52), (cx, cy + 36), (cx + 24, cy + 52), (cx + 12, cy + 28)], fill=hi)
    d.ellipse([cx - 34, cy - 38, cx + 34, cy + 30], fill=ink)
    d.ellipse([cx - 26, cy - 30, cx + 26, cy + 22], fill=hi)
    d.ellipse([cx - 15, cy - 19, cx + 15, cy + 11], fill=ink, outline=None)


def draw_book(d, cx, cy, R):
    ink, hi = INK, (255, 244, 200)
    d.rounded_rectangle([cx - 46, cy - 40, cx + 46, cy + 40], radius=10, fill=ink)
    d.rounded_rectangle([cx - 37, cy - 31, cx + 37, cy + 31], radius=6, fill=hi)
    d.line([(cx, cy - 31), (cx, cy + 31)], fill=ink, width=6)
    for yy in (-16, 0, 16):
        d.line([(cx - 25, cy + yy), (cx - 8, cy + yy)], fill=ink, width=4)
        d.line([(cx + 8, cy + yy), (cx + 25, cy + yy)], fill=ink, width=4)


def draw_users(d, cx, cy, R):
    ink, hi = INK, (255, 244, 200)
    d.ellipse([cx - 34, cy - 34, cx - 2, cy - 2], fill=ink)
    d.ellipse([cx - 27, cy - 27, cx - 9, cy - 9], fill=hi)
    d.ellipse([cx + 2, cy - 34, cx + 34, cy - 2], fill=ink)
    d.ellipse([cx + 9, cy - 27, cx + 27, cy - 9], fill=hi)
    d.pieslice([cx - 44, cy + 2, cx, cy + 58], 180, 360, fill=ink)
    d.pieslice([cx, cy + 2, cx + 44, cy + 58], 180, 360, fill=ink)
    d.pieslice([cx - 38, cy + 8, cx - 6, cy + 52], 180, 360, fill=hi)
    d.pieslice([cx + 6, cy + 8, cx + 38, cy + 52], 180, 360, fill=hi)


def draw_back(d, cx, cy, R):
    hi = (255, 244, 200); ink = INK
    pts = [(cx + 20, cy - 44), (cx - 20, cy), (cx + 20, cy + 44)]
    d.line([(cx + 26, cy - 50), (cx - 26, cy), (cx + 26, cy + 50)], fill=ink, width=24, joint="curve")
    d.line([(cx + 26, cy - 50), (cx - 26, cy), (cx + 26, cy + 50)], fill=hi, width=10, joint="curve")


def draw_close(d, cx, cy, R):
    hi = (255, 244, 200); ink = INK
    for a in (1, -1):
        d.line([(cx - 24 * a, cy - 24), (cx + 24 * a, cy + 24)], fill=ink, width=22)
    for a in (1, -1):
        d.line([(cx - 24 * a, cy - 24), (cx + 24 * a, cy + 24)], fill=hi, width=8)


def draw_sound(d, cx, cy, R):
    hi = (255, 244, 200); ink = INK
    d.polygon([(cx - 38, cy - 12), (cx - 14, cy - 12), (cx + 8, cy - 34), (cx + 8, cy + 34),
                (cx - 14, cy + 12), (cx - 38, cy + 12)], fill=ink)
    d.polygon([(cx - 30, cy - 6), (cx - 14, cy - 6), (cx + 2, cy - 24), (cx + 2, cy + 24),
                (cx - 14, cy + 6), (cx - 30, cy + 6)], fill=hi)
    d.arc([cx + 10, cy - 30, cx + 48, cy + 30], 310, 50, fill=ink, width=12)
    d.arc([cx + 16, cy - 18, cx + 40, cy + 18], 310, 50, fill=hi, width=7)


def draw_music(d, cx, cy, R):
    ink, hi = INK, (255, 244, 200)
    d.ellipse([cx - 38, cy + 16, cx - 14, cy + 40], fill=ink)
    d.ellipse([cx - 32, cy + 22, cx - 20, cy + 34], fill=hi)
    d.ellipse([cx + 14, cy + 8, cx + 38, cy + 32], fill=ink)
    d.ellipse([cx + 20, cy + 14, cx + 32, cy + 26], fill=hi)
    d.line([(cx - 16, cy + 28), (cx - 16, cy - 34)], fill=ink, width=9)
    d.line([(cx + 36, cy + 20), (cx + 36, cy - 42)], fill=ink, width=9)
    d.line([(cx - 16, cy - 34), (cx + 36, cy - 42)], fill=ink, width=12)
    d.line([(cx - 16, cy - 30), (cx + 36, cy - 38)], fill=hi, width=6)


def draw_play(d, cx, cy, R):
    ink, hi = INK, (255, 244, 200)
    d.polygon([(cx - 16, cy - 32), (cx - 16, cy + 32), (cx + 36, cy)], fill=ink)
    d.polygon([(cx - 8, cy - 20), (cx - 8, cy + 20), (cx + 24, cy)], fill=hi)


def draw_info(d, cx, cy, R):
    ink, hi = INK, (255, 244, 200)
    d.ellipse([cx - 5, cy - 34, cx + 5, cy - 22], fill=ink)
    d.ellipse([cx - 3, cy - 31, cx + 3, cy - 25], fill=hi)
    d.rectangle([cx - 7, cy - 12, cx + 7, cy + 30], fill=ink)
    d.rectangle([cx - 4, cy - 10, cx + 4, cy + 27], fill=hi)
    d.rectangle([cx - 13, cy + 26, cx + 13, cy + 34], fill=ink)


def draw_trophy(d, cx, cy, R):
    ink, hi = INK, (255, 244, 200)
    d.pieslice([cx - 30, cy - 36, cx + 30, cy + 18], 0, 180, fill=ink)
    d.pieslice([cx - 24, cy - 30, cx + 24, cy + 12], 0, 180, fill=hi)
    d.arc([cx - 48, cy - 30, cx - 20, cy + 8], 90, 270, fill=ink, width=10)
    d.arc([cx + 20, cy - 30, cx + 48, cy + 8], 270, 90, fill=ink, width=10)
    d.rectangle([cx - 8, cy + 10, cx + 8, cy + 30], fill=ink)
    d.rectangle([cx - 26, cy + 26, cx + 26, cy + 38], fill=ink)
    d.rectangle([cx - 19, cy + 28, cx + 19, cy + 34], fill=hi)


def draw_lock(d, cx, cy, R):
    ink, hi = INK, (255, 244, 200)
    d.arc([cx - 18, cy - 34, cx + 18, cy + 4], 180, 360, fill=ink, width=14)
    d.rounded_rectangle([cx - 26, cy - 12, cx + 26, cy + 34], radius=9, fill=ink)
    d.rounded_rectangle([cx - 18, cy - 4, cx + 18, cy + 27], radius=6, fill=hi)
    d.ellipse([cx - 5, cy + 6, cx + 5, cy + 16], fill=ink)


def draw_check(d, cx, cy, R):
    hi, ink = (255, 244, 200), INK
    pts = [(cx - 30, cy + 2), (cx - 10, cy + 24), (cx + 34, cy - 26)]
    d.line(pts, fill=ink, width=26, joint="curve")
    d.line(pts, fill=hi, width=11, joint="curve")


GLYPHS = {
    "bag": draw_bag, "badge": draw_badge, "book": draw_book, "users": draw_users,
    "back": draw_back, "close": draw_close, "sound": draw_sound, "music": draw_music,
    "play": draw_play, "info": draw_info, "trophy": draw_trophy, "lock": draw_lock,
    "check": draw_check,
}


def disc(name, glyph):
    size = 256
    im = Image.new("RGBA", (size, size))
    d = ImageDraw.Draw(im)
    base, light = FACE_COLORS[name]
    wood_ring(d, 128, 128, 122)
    face(d, 128, 128, 84, base, light)
    # inner keyline
    d.ellipse([44, 44, 212, 212], outline=(34, 20, 8, 230), width=5)
    glyph(d, 128, 128, 84)
    im.save(f"{OUT}/disc_{name}.png", optimize=True)


def discs():
    for n, fn in GLYPHS.items():
        disc(n, fn)
    print("discs", len(GLYPHS))


if __name__ == "__main__":
    import os
    os.makedirs(OUT, exist_ok=True)
    bg_adventure()
    panel_parchment()
    panel_wood()
    buttons()
    discs()
    print("wrote", OUT)
