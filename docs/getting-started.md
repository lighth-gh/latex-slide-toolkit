# Getting started

## 1. Install the toolchain (Windows)

| Need | Recommended | Notes |
|---|---|---|
| TeX distribution | **TeX Live 2026** | includes XeLaTeX, LuaLaTeX, latexmk **with Perl**, biber, Moloch, Fira fonts |
| Git | `winget install Git.Git` | |
| Python + PyMuPDF (optional) | `python -m pip install --user pymupdf` | renders slides to PNG for review |
| VS Code + LaTeX Workshop (optional) | `code --install-extension james-yu.latex-workshop` | the repo ships `.vscode/settings.json` |

### TeX Live without administrator rights

1. Download `install-tl.zip` from <https://mirror.ctan.org/systems/texlive/tlnet/install-tl.zip>
   and unzip it.
2. Run `install-tl-windows.bat` (GUI), choose an install folder such as
   `D:\texlive\2026`, "Install for current user only", and either the full scheme
   (~8 GB) or a custom scheme with these collections:
   `basic, latex, latexrecommended, latexextra, pictures, xetex, luatex,
   fontsrecommended, mathscience, binextra, langenglish, langother`.
3. Open a **new** terminal so the updated PATH is picked up, then add the few
   packages outside those collections:

   ```powershell
   tlmgr install moloch fira fontawesome5 aobs-tikz
   ```

### MiKTeX alternative

```powershell
winget install MiKTeX.MiKTeX
winget install StrawberryPerl.StrawberryPerl   # latexmk needs Perl on MiKTeX
```

Enable "install missing packages on the fly" in the MiKTeX console; the first
build downloads Moloch, PGFPlots, fonts, etc.

## 2. Check the environment

```powershell
.\scripts\check-environment.ps1
```

It lists every tool, package and font with `OK`/`MISS` and an install hint.
It never changes your system.

> If PowerShell refuses to run scripts, allow local scripts for your user once:
> `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`
> (or run a single script with `powershell -ExecutionPolicy Bypass -File .\scripts\build.ps1`).

## 3. Build the examples

```powershell
.\scripts\build.ps1                        # all decks in examples/ and presentations/
.\scripts\build.ps1 examples\showcase      # one deck
.\scripts\build.ps1 examples\showcase -Theme dark-research -Render
```

PDFs land in `<deck>\build\main.pdf` (`main-<theme>.pdf` with `-Theme`).
`-Render` also writes `build\png-<job>\slide-NN.png` and contact sheets.
Add `-Engine lualatex` to compile with LuaLaTeX.

Refresh the documentation images after changing diagrams or charts:

```powershell
.\scripts\build.ps1 examples\showcase examples\gallery
foreach ($t in 'moloch-classic','ai-purple','dark-research') { .\scripts\build.ps1 examples\showcase -Theme $t }
python scripts\export-gallery.py
```

Without the scripts:

```powershell
cd examples\showcase
latexmk -r ..\..\.latexmkrc main.tex           # XeLaTeX
latexmk -r ..\..\.latexmkrc -lualatex main.tex # LuaLaTeX
```

## 4. Create your own deck

```powershell
.\scripts\new-presentation.ps1 -Name my-review -Template paper-review
.\scripts\build.ps1 presentations\my-review -Render
```

| Option | Values |
|---|---|
| `-Template` | `paper-review` (default), `project-report`, `technical-lecture`, `thesis-defense` |
| `-Theme` | `uit-blue` (default), `moloch-classic`, `ai-purple`, `dark-research` |
| `-Language` | `english` (default), `vietnamese` |
| `-Destination` | folder for decks (default `presentations`) |
| `-Standalone` | copy the toolkit into the deck (`toolkit/`) for Overleaf or sharing |

Then replace every `\todo{...}` chip in `main.tex`. Numbers must come from your
experiments or a cited source.

## 5. Use the toolkit from another project

Option A, keep one shared copy: clone this repository once and create decks
with `-Destination` pointing elsewhere. The script writes the relative path in
`\providecommand\toolkitroot{...}` (same drive) or an absolute path (other drive).

Option B, self-contained deck: `-Standalone` copies `core/`, `components/`,
`diagrams/`, `charts/`, `themes/`, `references/` and `assets/` into the deck, so
it builds anywhere, including Overleaf.

## 6. Overleaf

1. Create the deck with `-Standalone`, zip the deck folder, upload it as a new
   Overleaf project.
2. Menu → Settings: **Compiler = XeLaTeX** (or LuaLaTeX), TeX Live 2025 or newer
   (Moloch needs a recent TeX Live).
3. Overleaf runs latexmk and biber automatically.

Limitations: Overleaf's free plan has a compile timeout; the full showcase deck
is close to it. Fonts and packages used here are all in TeX Live, so no
uploads are needed.
