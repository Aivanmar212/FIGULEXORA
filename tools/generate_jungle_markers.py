#!/usr/bin/env python
"""Generate jungle wooden-coin marker PNGs (256px, transparent) with PIL.
States mirror river markers: next (amber), cleared (green), locked (muted),
open (light wood). Number/star/lock are code-drawn, so no baked text."""
from PIL import Image, ImageDraw
import math

S = 256
OUT = "assets/art/world_map/ui"

def make(name, face, rim, inner, grain):
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img, "RGBA")
    # soft drop shadow
    d.ellipse([18, 30, S-14, S-6], fill=(30, 18, 6, 70))
    # outer rim (dark wood)
    d.ellipse([10, 10, S-10, S-10], fill=rim + (255,))
    # rivets at cardinal points
    for (x, y) in [(S//2, 26), (S//2, S-26), (26, S//2), (S-26, S//2)]:
        d.ellipse([x-9, y-9, x+9, y+9], fill=(232, 200, 140, 255), outline=(59, 36, 18, 255), width=3)
    # inner ring
    m = 26
    d.ellipse([m, m, S-m, S-m], fill=inner + (255,))
    # face
    m2 = 36
    d.ellipse([m2, m2, S-m2, S-m2], fill=face + (255,))
    # wood grain arcs clipped roughly to face bbox
    for r in (58, 78, 98):
        d.arc([S//2-r, S//2-r, S//2+r, S//2+r], start=200, end=340, fill=grain + (110,), width=5)
        d.arc([S//2-r, S//2-r, S//2+r, S//2+r], start=20, end=130, fill=grain + (80,), width=4)
    # highlight
    d.ellipse([70, 52, 150, 96], fill=(255, 255, 255, 70))
    path = f"{OUT}/jungle_marker_{name}.png"
    img.save(path)
    print("wrote", path)

make("next",    (240, 178, 62),  (122, 79, 30), (255, 224, 150), (150, 96, 30))
make("cleared", (74, 163, 77),   (46, 92, 48),  (196, 240, 198), (30, 90, 40))
make("locked",  (168, 152, 126), (104, 90, 70), (198, 186, 162), (110, 96, 74))
make("open",    (214, 178, 118), (122, 86, 44), (242, 218, 170), (140, 102, 52))

# Glow: radial gold, reuse-friendly transparent PNG
g = Image.new("RGBA", (S, S), (0, 0, 0, 0))
gd = ImageDraw.Draw(g, "RGBA")
for r in range(126, 58, -4):
    a = int(120 * (1.0 - (r - 58) / 68.0))
    gd.ellipse([S//2-r, S//2-r, S//2+r, S//2+r], fill=(255, 196, 64, max(0, min(120, a))))
g.save(f"{OUT}/jungle_marker_glow.png")
print("wrote", f"{OUT}/jungle_marker_glow.png")

# alpha check for existing assets we plan to reuse
for p in ["assets/art/world_map/ui/icon_compass.png", "assets/art/world_map/ui/arrow_next.png"]:
    im = Image.open(p).convert("RGBA")
    print(p, im.size, "corner alpha=", im.getpixel((2, 2))[3], "center=", im.getpixel((im.size[0]//2, im.size[1]//2)))
