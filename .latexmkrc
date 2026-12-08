# latexmk configuration for latex-slide-toolkit
# Default engine: XeLaTeX (pdf_mode 5). Use `latexmk -lualatex` for LuaLaTeX.
# scripts/build.ps1 passes this file explicitly with -r, so it also applies
# when building decks in sub-folders.

$pdf_mode = 5;
$xelatex  = 'xelatex -synctex=1 -interaction=nonstopmode -file-line-error %O %P';
$lualatex = 'lualatex -synctex=1 -interaction=nonstopmode -file-line-error %O %P';

$out_dir = 'build';
$bibtex_use = 2;          # run biber when a .bcf exists; delete .bbl on clean
$max_repeat = 6;          # remember-picture overlays need >= 2 passes

push @generated_exts, 'nav', 'snm', 'vrb', 'run.xml', 'synctex.gz', 'xdv';
$clean_ext = 'nav snm vrb run.xml bbl bcf xdv';
