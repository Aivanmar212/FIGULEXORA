import os, pymupdf
pdf_path = r"D:\FIGURIXORA\Blue Yellow Y2K Project Presentation.pdf"
out_pages = r"D:\FIGURIXORA\FIGULEXORA_PLANNING\VISUAL_UPGRADE\pdf_pages"
out_img = r"D:\FIGURIXORA\FIGULEXORA_PLANNING\VISUAL_UPGRADE\pdf_images"
os.makedirs(out_pages, exist_ok=True)
os.makedirs(out_img, exist_ok=True)
doc = pymupdf.open(pdf_path)
print("pages", len(doc))
for i, page in enumerate(doc, start=1):
    pix = page.get_pixmap(matrix=pymupdf.Matrix(2.0, 2.0), alpha=False)
    p = os.path.join(out_pages, f"page_{i:02d}.png")
    pix.save(p)
    print("rendered", p, pix.width, pix.height)
# extract images
seen = {}
count = 0
for i, page in enumerate(doc, start=1):
    for img in page.get_images(full=True):
        xref = img[0]
        key = (xref,)
        if key in seen:
            continue
        seen[key] = True
        try:
            base = doc.extract_image(xref)
            ext = base.get("ext", "png")
            data = base["image"]
            name = f"p{i:02d}_xref{xref}_img{count+1:03d}.{ext}"
            path = os.path.join(out_img, name)
            with open(path, "wb") as f:
                f.write(data)
            count += 1
            print("image", name, len(data), base.get("width"), base.get("height"))
        except Exception as e:
            print("skip", xref, e)
print("done", count)
doc.close()
