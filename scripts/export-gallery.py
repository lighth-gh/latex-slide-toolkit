"""Export gallery images for README/docs from the compiled showcase and gallery PDFs.

Picks slides by frame title (the last overlay step, i.e. the fully revealed
slide) so the mapping survives added or reordered slides.

    python scripts/export-gallery.py            # after building the showcase
    (build first:  .\\scripts\\build.ps1 examples\\showcase examples\\gallery
                   .\\scripts\\build.ps1 examples\\showcase -Theme moloch-classic  etc.)

Requires PyMuPDF.
"""
import pathlib
import sys

try:
    import pymupdf as fitz
except ImportError:  # pragma: no cover
    try:
        import fitz
    except ImportError:
        sys.exit("PyMuPDF is not installed: python -m pip install --user pymupdf")

ROOT = pathlib.Path(__file__).resolve().parent.parent
BUILD = ROOT / "examples" / "showcase" / "build"
GALLERY = ROOT / "examples" / "gallery" / "build" / "main.pdf"
OUT = ROOT / "docs" / "images"

# Diagrams and charts come from examples/gallery (frame title "diagrams/<name>"),
# full-slide examples from examples/showcase (matched by frame-title prefix).
DIAGRAMS = ["transformer", "self-attention", "encoder-decoder", "neural-network", "cnn",
            "rag", "ai-agent", "agent-memory", "multi-agent", "lora", "contrastive-learning",
            "embedding-space", "training-pipeline", "decision-tree", "flowchart", "pipeline"]
CHARTS = ["grouped-bar", "horizontal-bar", "ablation", "learning-curve", "confusion-matrix",
          "roc-curve", "scatter", "radar"]
SHOWCASE = {
    "slide-title": None,  # page 1
    "slide-equation": "Equations with annotated terms",
    "slide-callouts": "Callouts for definitions",
    "slide-pseudocode": "Pseudocode next to",
    "slide-table": "Academic results table",
    "slide-error-analysis": "Error analysis",
    "slide-comparison": "Side-by-side comparison",
    "slide-vietnamese": "Tiếng Việt",
}
THEMES = ["uit-blue", "moloch-classic", "ai-purple", "dark-research"]
THEME_SLIDE = "Retrieval-augmented generation"


def last_page_with_title(doc, title):
    hit = None
    for i, page in enumerate(doc):
        lines = [l.strip() for l in page.get_text().splitlines() if l.strip()]
        if lines and lines[0].startswith(title):
            hit = i
    return hit


def save(doc, index, path, dpi):
    pix = doc[index].get_pixmap(matrix=fitz.Matrix(dpi / 72, dpi / 72), alpha=False)
    pix.save(path)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    main_pdf = BUILD / "main.pdf"
    if not main_pdf.exists():
        sys.exit(f"Build the showcase first: {main_pdf} not found")
    doc = fitz.open(main_pdf)
    for name, title in SHOWCASE.items():
        idx = 0 if title is None else last_page_with_title(doc, title)
        if idx is None:
            print(f"  ! no slide titled '{title}' in the showcase")
            continue
        save(doc, idx, OUT / f"{name}.png", 110)
        print(f"  {name}.png  <- showcase page {idx + 1}")
    if not GALLERY.exists():
        sys.exit(f"Build the gallery deck first: {GALLERY} not found")
    gal = fitz.open(GALLERY)
    for kind, names in (("diagrams", DIAGRAMS), ("charts", CHARTS)):
        for name in names:
            idx = last_page_with_title(gal, f"{kind}/{name}")
            if idx is None:
                print(f"  ! {kind}/{name} not in gallery deck")
                continue
            img = f"{'diagram' if kind == 'diagrams' else 'chart'}-{name}.png"
            save(gal, idx, OUT / img, 110)
            print(f"  {img}  <- gallery page {idx + 1}")
    for theme in THEMES:
        pdf = BUILD / ("main.pdf" if theme == "uit-blue" else f"main-{theme}.pdf")
        if not pdf.exists():
            print(f"  ! {pdf.name} missing (build.ps1 examples\\showcase -Theme {theme})")
            continue
        d = fitz.open(pdf)
        idx = last_page_with_title(d, THEME_SLIDE)
        save(d, idx, OUT / f"theme-{theme}.png", 80)
        print(f"  theme-{theme}.png")


if __name__ == "__main__":
    main()
