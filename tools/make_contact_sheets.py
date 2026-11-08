import os, re
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

BASE = Path(r"D:\FIGURIXORA\FIGULEXORA_PLANNING\VISUAL_UPGRADE")
OUT = BASE / "contact_sheets"
OUT.mkdir(parents=True, exist_ok=True)

def font(sz=18):
    for name in ["arial.ttf","segoeui.ttf","DejaVuSans.ttf"]:
        try:
            return ImageFont.truetype(name, sz)
        except Exception:
            pass
    return ImageFont.load_default()

def make_sheet(images, cols, cell_w, cell_h, title, out_path):
    rows = (len(images)+cols-1)//cols
    pad = 18
    title_h = 54
    w = pad + cols*(cell_w+pad)
    h = title_h + pad + rows*(cell_h+pad)
    sheet = Image.new("RGB", (w,h), (245,241,232))
    d = ImageDraw.Draw(sheet)
    d.text((pad, 12), title, fill=(42,36,24), font=font(28))
    for i,(path, label) in enumerate(images):
        r,c = divmod(i, cols)
        x = pad + c*(cell_w+pad)
        y = title_h + pad + r*(cell_h+pad)
        d.rectangle([x,y,x+cell_w,y+cell_h], fill=(255,255,255), outline=(180,168,130), width=2)
        try:
            im = Image.open(path).convert("RGB")
            im.thumbnail((cell_w-12, cell_h-52), Image.Resampling.LANCZOS)
            ix = x + (cell_w-im.width)//2
            iy = y + 6
            sheet.paste(im, (ix,iy))
        except Exception as e:
            d.text((x+8,y+20), f"ERR: {e}", fill=(180,0,0), font=font(14))
        # label
        lines = []
        txt = label
        while len(txt) > 34:
            lines.append(txt[:34]); txt = txt[34:]
        lines.append(txt)
        ly = y + cell_h - 40
        for ln in lines[:2]:
            d.text((x+6, ly), ln, fill=(42,36,24), font=font(14))
            ly += 16
    sheet.save(out_path, optimize=True)
    print("wrote", out_path, sheet.size)

# PDF pages
pages = []
for p in sorted((BASE/"pdf_pages").glob("*.png")):
    pages.append((p, f"{p.name} | PDF render 2x"))
make_sheet(pages, 4, 520, 360, "FIGULEXORA - Client PDF Page Renders (for human review)", OUT/"pdf_pages_contact_sheet.png")

# extracted images
imgs = []
for p in sorted((BASE/"pdf_images").glob("*")):
    m = re.match(r"(p\d+)_xref(\d+)_img(\d+)", p.stem)
    src = f"source {m.group(1)} xref {m.group(2)}" if m else "source ?"
    imgs.append((p, f"{p.name} | {src}"))
make_sheet(imgs, 6, 360, 300, "FIGULEXORA - Extracted PDF Embedded Images (59 refs, for human review)", OUT/"extracted_images_contact_sheet.png")
