"""
FIGULEXORA — eyelid (blink) overlay generator for the illustrated cast.

Closed-lid drawing per eye:
  1. opaque skin ellipse exactly covering the iris / eye-white,
  2. a dark downward-bulging lid arc along the TOP of the patch with
     3 corner lashes — the classic "sleeping eye" reads at small size.

Tunable constants per character. Run: python tools/illustrated_blink_gen.py
"""
from __future__ import annotations

from PIL import Image, ImageDraw
import math

S = 2  # supersample

# eye center (native px), patch radius x/y (native px), skin tone
EYES = {
    "aivan":  dict(lx=(171, 61), rx=(199, 61), rxy=(12.0, 8.0), skin=(238, 204, 172)),
    "adrian": dict(lx=(155, 58), rx=(196, 58), rxy=(11.5, 8.0), skin=(240, 212, 176)),
    "kai":    dict(lx=(171, 66), rx=(201, 66), rxy=(10.5, 7.4), skin=(246, 216, 184)),
    "ruby":   dict(lx=(162, 57), rx=(202, 57), rxy=(12.0, 8.2), skin=(240, 206, 186)),
    "dimple": dict(lx=(176, 62), rx=(210, 62), rxy=(12.5, 8.0), skin=(244, 214, 196)),
    "flor":   dict(lx=(166, 69), rx=(204, 69), rxy=(11.5, 7.6), skin=(245, 218, 202)),
    "kate":   dict(lx=(168, 63), rx=(198, 63), rxy=(11.0, 7.4), skin=(216, 184, 152)),
    "marie":  dict(lx=(171, 62), rx=(206, 62), rxy=(11.5, 8.0), skin=(244, 212, 184)),
}

INK = (46, 28, 14)
SHADE = (88, 54, 26)


def draw_lid(d, cx, cy, rx, ry, skin):
    # 1. opaque patch hiding the open eye
    d.ellipse([cx - rx, cy - ry * 0.72, cx + rx, cy + ry * 0.78],
              fill=skin + (255,))
    # 2. lid line: long arc bulging upward (an eye-closed > shape)
    d.arc([cx - rx * 1.02, cy - ry * 1.35, cx + rx * 1.02, cy + ry * 0.45],
          start=205, end=335, fill=INK + (255,), width=int(3.0 * S))
    # lashes: three short ticks at each outer corner
    for sgn in (-1, 1):
        for i, off in enumerate((0.78, 0.42, 0.08)):
            a = math.radians(210 + i * 32) if sgn < 0 else math.radians(330 - i * 32)
            x, y = cx + math.cos(a) * rx * 1.02, cy + math.sin(a) * rx * 0.45 + ry * 0.0
            x2 = cx + math.cos(a) * rx * (1.42 + i * 0.16)
            y2 = cy + math.sin(a) * ry * 1.7
            d.line([(x, y), (x2, y2)], fill=INK + (255,), width=int(1.8 * S))
    # 3. soft crease under the lid line
    d.arc([cx - rx * 0.72, cy - ry * 0.25, cx + rx * 0.72, cy + ry * 1.05],
          start=200, end=340, fill=SHADE + (255,), width=int(1.5 * S))


def main():
    for cid, e in EYES.items():
        src = Image.open(f"assets/art/characters/rig/illustrated/{cid}_full.png").convert("RGBA")
        im = Image.new("RGBA", (src.width * S, src.height * S), (0, 0, 0, 0))
        d = ImageDraw.Draw(im)
        lrx, lry = e["rxy"][0] * S, e["rxy"][1] * S
        for (cx, cy) in (e["lx"], e["rx"]):
            draw_lid(d, cx * S, cy * S, lrx, lry, e["skin"])
        im = im.resize((src.width, src.height), Image.Resampling.LANCZOS)
        im.save(f"assets/art/characters/rig/illustrated/{cid}_blink.png", optimize=True)
        print("wrote", cid)


if __name__ == "__main__":
    main()
