"""Render a PDF deck to per-slide PNGs (and optionally a contact sheet).

Used by scripts/build.ps1 -Render for visual QA and README screenshots.
Requires PyMuPDF:  python -m pip install --user pymupdf

    python scripts/render-slides.py build/main.pdf --out build/png --dpi 110 --sheet
    python scripts/render-slides.py build/main.pdf --pages 1,5,9 --out docs/images --prefix showcase
"""
import argparse
import pathlib
import sys

try:
    import pymupdf as fitz  # PyMuPDF >= 1.24
except ImportError:  # pragma: no cover
    try:
        import fitz  # older PyMuPDF
    except ImportError:
        sys.exit("PyMuPDF is not installed: python -m pip install --user pymupdf")


def parse_pages(spec, n):
    if not spec:
        return list(range(n))
    out = []
    for part in spec.split(","):
        if "-" in part:
            a, b = part.split("-")
            out.extend(range(int(a) - 1, int(b)))
        else:
            out.append(int(part) - 1)
    return [p for p in out if 0 <= p < n]


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("pdf")
    ap.add_argument("--out", default=None, help="output folder (default: <pdf dir>/png)")
    ap.add_argument("--dpi", type=int, default=110)
    ap.add_argument("--pages", default="", help="1-based list, e.g. 1,3,5-8")
    ap.add_argument("--prefix", default="slide")
    ap.add_argument("--sheet", action="store_true", help="also write contact sheets (4x3 slides each)")
    args = ap.parse_args()

    pdf = pathlib.Path(args.pdf)
    out = pathlib.Path(args.out) if args.out else pdf.parent / "png"
    out.mkdir(parents=True, exist_ok=True)
    doc = fitz.open(pdf)
    pages = parse_pages(args.pages, doc.page_count)
    zoom = args.dpi / 72.0
    files = []
    for i in pages:
        pix = doc[i].get_pixmap(matrix=fitz.Matrix(zoom, zoom), alpha=False)
        f = out / f"{args.prefix}-{i + 1:02d}.png"
        pix.save(f)
        files.append(f)
    print(f"  rendered {len(files)} page(s) to {out}")

    if args.sheet and files:
        cols, rows = 4, 3
        tw = 480
        first = fitz.Pixmap(str(files[0]))
        th = int(tw * first.height / first.width)
        per = cols * rows
        for s in range(0, len(files), per):
            chunk = files[s:s + per]
            sheet = fitz.open()
            page = sheet.new_page(width=cols * (tw + 8) + 8, height=rows * (th + 22) + 8)
            for k, f in enumerate(chunk):
                c, r = k % cols, k // cols
                x0, y0 = 8 + c * (tw + 8), 8 + r * (th + 22)
                page.insert_image(fitz.Rect(x0, y0, x0 + tw, y0 + th), filename=str(f))
                page.insert_text((x0, y0 + th + 14), f.stem, fontsize=10)
            sp = page.get_pixmap(alpha=False)
            sf = out / f"sheet-{s // per + 1:02d}.png"
            sp.save(sf)
            print(f"  contact sheet {sf}")


if __name__ == "__main__":
    main()
