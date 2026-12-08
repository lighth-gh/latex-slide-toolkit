# latex-slide-toolkit

A modular Beamer toolkit for **AI research presentations**: paper reviews,
lectures, project reports and thesis defenses in machine learning, NLP,
computer vision, LLMs, RAG and AI agents. English and Vietnamese.

- **Moloch** theme + four interchangeable **semantic colour schemes**
- **16 TikZ diagrams** (Transformer, self-attention, CNN, RAG, agents, LoRA, …)
- **8 PGFPlots charts** (grouped/horizontal bars, ablation, learning curves,
  confusion matrix, ROC, scatter, radar) with baseline-vs-proposed highlighting
- Slide **components** (title, sections, callouts, equations, pseudocode,
  result tables, comparisons, takeaways, Q&A)
- **Templates** + PowerShell scripts to create, build and render decks
- Instructions for AI coding agents (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`)

<!-- GALLERY:START -->

| | |
|---|---|
| ![Title slide](docs/images/slide-title.png) | ![Transformer](docs/images/diagram-transformer.png) |
| ![Self-attention](docs/images/diagram-self-attention.png) | ![RAG](docs/images/diagram-rag.png) |
| ![Agent memory](docs/images/diagram-agent-memory.png) | ![LoRA](docs/images/diagram-lora.png) |
| ![Model comparison](docs/images/chart-grouped-bar.png) | ![Learning curves](docs/images/chart-learning-curve.png) |
| ![Results table](docs/images/slide-table.png) | ![Vietnamese](docs/images/slide-vietnamese.png) |

The four colour schemes (same slide, `-Theme` switch):

| UIT Academic Blue | Moloch Classic | Modern AI Purple | Dark Research |
|---|---|---|---|
| ![](docs/images/theme-uit-blue.png) | ![](docs/images/theme-moloch-classic.png) | ![](docs/images/theme-ai-purple.png) | ![](docs/images/theme-dark-research.png) |

Rendered from `examples/showcase` and `examples/gallery`; chart values are
illustrative. Full galleries: [diagrams](docs/diagram-gallery.md) ·
[charts](docs/chart-gallery.md).

<!-- GALLERY:END -->

## Requirements

| Tool | Version | Notes |
|---|---|---|
| TeX Live (recommended) or MiKTeX | 2025+ | must provide XeLaTeX or LuaLaTeX, latexmk, biber |
| LaTeX packages | | `moloch`, `pgf`, `pgfplots`, `aobs-tikz`, `booktabs`, `amsmath`, `amsfonts`, `algorithmicx`, `algorithms`, `fontawesome5`, `fontspec`, `babel`, `biblatex`, `tcolorbox`, `siunitx`, `csquotes`, `fira` |
| Git | any | |
| Python 3 + PyMuPDF | optional | slide rendering for visual review |

Full installation steps (including TeX Live without admin rights) are in
[docs/getting-started.md](docs/getting-started.md).

## Quick start (Windows PowerShell)

```powershell
.\scripts\check-environment.ps1                                   # 1. verify tools
.\scripts\new-presentation.ps1 -Name my-talk -Template paper-review   # 2. new deck
.\scripts\build.ps1 presentations\my-talk -Render                 # 3. build + PNGs
```

The PDF is `presentations\my-talk\build\main.pdf`; slide PNGs and contact sheets
are in `presentations\my-talk\build\png-main\`.

Build the bundled examples:

```powershell
.\scripts\build.ps1                       # every deck in examples\ and presentations\
.\scripts\build.ps1 examples\showcase -Theme dark-research
```

On macOS/Linux (or without the scripts): `cd examples/showcase && latexmk -r ../../.latexmkrc main.tex`.

## Deck anatomy

```latex
\documentclass[aspectratio=169, 11pt]{beamer}
\providecommand\toolkitroot{../../}      % path to this repository
\providecommand\toolkittheme{uit-blue}   % colour scheme
\providecommand\toolkitlang{english}     % english | vietnamese
\input{\toolkitroot core/preamble.tex}

\title{...} \author{...} \institute{...} \date{\today}
\begin{document}
\maketitle
\outlineframe
\section{Method}
\begin{frame}{Retrieval-augmented generation}
  \diagram*{rag}                 % progressive reveal
  \slidecite{lewis2020rag}
\end{frame}
\end{document}
```

## Theme switching

| `\toolkittheme` | Look |
|---|---|
| `uit-blue` | UIT Academic Blue: navy titles, orange accent (default) |
| `moloch-classic` | Moloch Classic: dark teal + orange |
| `ai-purple` | Modern AI Purple: violet, cyan accent, bar-less titles |
| `dark-research` | Dark Research: low-glare dark canvas, amber accent |

Change the line in `main.tex`, or try a scheme without editing:
`.\scripts\build.ps1 <deck> -Theme ai-purple` (writes `build\main-ai-purple.pdf`).
All diagrams and charts use semantic colour names, so they follow the scheme.
See [docs/design-guide.md](docs/design-guide.md).

## Creating a new presentation

```powershell
.\scripts\new-presentation.ps1 -Name <name> [-Template paper-review|project-report|technical-lecture|thesis-defense]
                                [-Theme uit-blue|moloch-classic|ai-purple|dark-research]
                                [-Language english|vietnamese] [-Destination <folder>] [-Standalone]
```

Templates contain `\todo{...}` chips and `\placeholderfigure{...}` boxes where
your content goes; they never contain made-up results.

## Reusing TikZ diagrams

```latex
\diagram{transformer}          % whole diagram
\diagram*{self-attention}      % reveal elements tagged reveal=1,2,3,... one per slide
\diagram[0.9]{agent-memory}    % scale (prefer redesign below 0.8)
```

To adapt one, copy `diagrams/<name>.tex` next to your `main.tex`, edit the
labels, and `\input{my-diagram.tex}`. Build new figures from the styles in
`core/tikz-styles.tex`: `input`, `output`, `encoder`, `decoder`, `attention`,
`embedding`, `memory`, `trainable`, `frozen`, `database`, `token`, `neuron`,
`layer`, `group`, `panel`, `flow`, `residual`, `feedback`, `gradient`,
`\tkcuboid`, `\tkmatrix`, `\tkvector`. Full list: [docs/diagram-gallery.md](docs/diagram-gallery.md).

## Reusing PGFPlots charts

```latex
\renewcommand\gbfile{data/results.csv}               % your CSV
\renewcommand\gbnameP{Ours}
\renewcommand\chartnote{Source: our runs, 3 seeds}   % replaces "Illustrative data"
\chart{grouped-bar}
```

Or write your own axis with the shared styles:
`\begin{axis}[tk axis, tk bars] \addplot[baseline] ...; \addplot[proposed] ...;`.
Bundled CSVs in `charts/data/` are **illustrative** and labelled as such.
See [docs/chart-gallery.md](docs/chart-gallery.md).

## Images and references

- Put images in `assets/images/` (shared) or `figures/` next to the deck;
  `\includegraphics{name}` finds both.
- Shared BibTeX: `references/bibliography.bib`. Deck-specific: `references.bib`
  next to `main.tex` (templates load it). Cite on slides with
  `\slidecite{key}`; list with `\printbibliography`.
- Redrawn figures from papers must cite the paper on the slide.

## Vietnamese

Set `\providecommand\toolkitlang{vietnamese}`. Fira Sans covers all Vietnamese
diacritics; babel loads the Vietnamese locale (hyphenation, captions); the
outline, section labels, Q&A and thank-you slides switch to Vietnamese.
Mix languages with `\textvi{...}` / `\texten{...}`. Save files as UTF-8.
Example: [examples/vietnamese-demo](examples/vietnamese-demo/main.tex).

## Using with AI coding agents

| Agent | Reads | Notes |
|---|---|---|
| OpenAI Codex | `AGENTS.md` | canonical rules |
| Claude Code | `CLAUDE.md` → imports `@AGENTS.md` | |
| Gemini CLI / Google Antigravity | `GEMINI.md` → imports `@./AGENTS.md`; Antigravity also reads `AGENTS.md` | |

The rules require agents to keep Moloch/TikZ/PGFPlots, reuse components,
preserve the colour system and selected theme, never invent results, cite
sources, and **compile and visually inspect every slide** before delivery.

A good prompt: *"Create a paper-review deck for <paper> with
`new-presentation.ps1`, use the library diagrams where they fit, take all
numbers from Tables 1–3 of the paper, build with `-Render` and check every
slide."*

## Overleaf

Create the deck with `-Standalone` (copies the toolkit into `toolkit/`), zip the
folder, upload to Overleaf, set **Compiler: XeLaTeX** and a TeX Live version of
2025 or newer. Limitations: compile-time limits on the free plan for long
decks; `build.ps1`/rendering are local-only.

## Repository layout

```
core/         preamble, typography, theme mapping, TikZ & PGFPlots styles, commands
themes/       uit-blue, moloch-classic, ai-purple, dark-research
components/   title/section pages, callouts, comparison, takeaway, equation, algorithm, tables
diagrams/     16 TikZ diagrams          charts/   8 chart templates + data/*.csv
templates/    paper-review, project-report, technical-lecture, thesis-defense
examples/     showcase, paper-review-demo, vietnamese-demo, gallery
scripts/      check-environment.ps1, build.ps1, new-presentation.ps1, render-slides.py, export-gallery.py
references/   repositories.md (upstream sources & licences), bibliography.bib
docs/         getting-started, design-guide, diagram-gallery, chart-gallery, troubleshooting
```

## Troubleshooting

See [docs/troubleshooting.md](docs/troubleshooting.md). Most issues: TeX not
on PATH (open a new terminal), a missing package (`tlmgr install <pkg>`), or
compiling with pdfLaTeX instead of XeLaTeX/LuaLaTeX.

## Licence

MIT for this toolkit's own code (see [LICENSE](LICENSE)). Moloch (CC BY-SA 4.0),
PGF/TikZ, PGFPlots and fonts are installed from CTAN under their own licences;
details in [references/repositories.md](references/repositories.md).
