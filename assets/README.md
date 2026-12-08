# assets/

Shared images for all decks.

- `images/`: figures (PNG, PDF, SVG converted to PDF). `\includegraphics{name}` finds them
  because `core/preamble.tex` adds this folder to `\graphicspath`.
- `logos/`: institution or project logos for `\titlegraphic{...}`. Only add logos
  you are allowed to use.

Credit every external figure on the slide where it appears (`\slidesource{...}`).
