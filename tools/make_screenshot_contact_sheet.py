from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
BASE = Path(r"D:\FIGURIXORA\FIGULEXORA_PLANNING\VISUAL_UPGRADE")
src = BASE / "screenshots" / "final_visual_pass"
out = BASE / "contact_sheets" / "final_visual_pass_contact_sheet.png"
out.parent.mkdir(parents=True, exist_ok=True)
def font(sz=18):
    for name in ["arial.ttf","segoeui.ttf","DejaVuSans.ttf"]:
        try: return ImageFont.truetype(name, sz)
        except Exception: pass
    return ImageFont.load_default()
imgs = sorted(src.glob("*.png"))
cols=4; cell_w=500; cell_h=320; pad=16; title_h=50
rows=(len(imgs)+cols-1)//cols
w=pad+cols*(cell_w+pad); h=title_h+pad+rows*(cell_h+pad)
sheet=Image.new("RGB",(w,h),(245,241,232))
d=ImageDraw.Draw(sheet)
d.text((pad,10),"FIGULEXORA - Final Visual Pass Screenshots (non-headless GUI capture, 19 screens)", fill=(42,36,24), font=font(24))
for i,p in enumerate(imgs):
    r,c=divmod(i,cols); x=pad+c*(cell_w+pad); y=title_h+pad+r*(cell_h+pad)
    d.rectangle([x,y,x+cell_w,y+cell_h], fill=(255,255,255), outline=(180,168,130), width=2)
    try:
        im=Image.open(p).convert("RGB"); im.thumbnail((cell_w-10,cell_h-44), Image.Resampling.LANCZOS)
        sheet.paste(im,(x+(cell_w-im.width)//2, y+4))
    except Exception as e:
        d.text((x+8,y+20),str(e),fill=(180,0,0),font=font(12))
    d.text((x+6,y+cell_h-34),p.name,fill=(42,36,24),font=font(15))
sheet.save(out,optimize=True)
print("wrote",out,len(imgs))