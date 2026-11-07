import pymupdf
doc=pymupdf.open(r"D:\FIGURIXORA\Blue Yellow Y2K Project Presentation.pdf")
for i,p in enumerate(doc,1):
    imgs=len(p.get_images(full=True))
    lines=[l.strip() for l in p.get_text("text").splitlines() if l.strip()]
    print(f"=== PAGE {i} imgs={imgs} text_lines={len(lines)} ===")
    for l in lines[:20]: print(" ",l[:160])
doc.close()
