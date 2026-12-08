# AGENTS.md: instructions for AI coding agents

This is the **canonical** instruction file for every agent working in this
repository (OpenAI Codex, Claude Code via `CLAUDE.md`, Gemini CLI and Google
Antigravity via `GEMINI.md`). Keep agent-specific notes in those entry files and
everything shared here.

## What this repository is

`latex-slide-toolkit` is a reusable Beamer toolkit for AI research talks:
Moloch theme + semantic colour schemes + TikZ diagram library + PGFPlots chart
library + slide components + templates. Decks live in `examples/`,
`templates/` and `presentations/` (user decks, created by a script).

## Hard rules

1. **Theme stack is fixed.** Use Beamer with the **Moloch** theme, **TikZ** for
   diagrams and **PGFPlots** for charts. Never switch to Metropolis, Madrid or
   any other theme, and never replace TikZ/PGFPlots figures with raster images
   that could be drawn.
2. **Never silently change the selected colour scheme** (`\toolkittheme`) or
   language (`\toolkitlang`) of a deck. Ask first.
3. **Never invent research findings, numbers or citations.** Results must come
   from the user, a cited paper (name the table/figure), or a run you performed.
   Synthetic data must stay labelled: keep `\chartnote` ("Illustrative data") or
   a `\tablenote` saying so. Do not remove those labels unless real data replaced
   the numbers.
4. **Preserve technical accuracy.** Equations, shapes, complexities and
   architecture details must match the cited source.
5. **Cite** original papers on the slide (`\slidecite{key}` or `\slidesource{...}`)
   and add BibTeX entries to `references/bibliography.bib` or the deck's
   `references.bib`. Credit external figures and respect their licences.
6. **Reuse before creating.** Check `components/`, `diagrams/`, `charts/` and the
   styles in `core/tikz-styles.tex` / `core/pgfplots-styles.tex` first. A new
   diagram should be a new file in `diagrams/` using existing styles.
7. **Preserve the design system.** Only semantic colours (`tkPrimary`, `tkAccent`,
   `tkEncoder`, `tkBaseline`, `tkProposed`, …). No hex codes or named xcolor
   colours (`red`, `blue!50`) in decks, diagrams or charts. Fills mix with
   `tkBg` (`#1!15!tkBg`) so dark themes work.
8. **Prefer visual explanations.** One idea per slide, at most ~5 bullets,
   no paragraph walls. Labels never smaller than `\scriptsize`.

## Mandatory delivery checklist

Before saying a deck is done:

1. Build it: `.\scripts\build.ps1 <deck-folder>` (or
   `latexmk -r .latexmkrc -cd <deck>/main.tex`). Zero errors.
2. Read the log summary printed by `build.ps1`: no undefined citations or
   references, no missing characters, no font warnings. Overfull boxes must be
   explained or fixed.
3. Render and **look at every slide**:
   `.\scripts\build.ps1 <deck-folder> -Render` writes `build/png-main/*.png` and
   contact sheets `sheet-NN.png`.
4. Fix clipping, overflow past the frame or footer, overlapping labels,
   crossing or detached arrows, unreadable text, broken Vietnamese diacritics.
5. Rebuild and re-inspect. Report honestly what was and was not verified.

## Repository map

| Path | Purpose |
|---|---|
| `core/preamble.tex` | single entry point; loads everything in order |
| `core/typography.tex` | Fira Sans/Mono via fontspec, babel (English/Vietnamese), type scale |
| `core/theme.tex` | loads Moloch and maps semantic colours to Beamer slots |
| `core/tikz-styles.tex` | TikZ vocabulary: `encoder`, `attention`, `frozen`, `flow`, `group`, `reveal=`, `\tkcuboid`, `\tkmatrix`, `\tkvector` |
| `core/pgfplots-styles.tex` | `tk axis`, `tk bars`, `baseline`, `proposed`, chart parameters |
| `core/commands.tex` | `\diagram`, `\chart`, `\slidecite`, `\hl`, `\term`, `\badge`, `\todo`, biblatex |
| `themes/*.tex` | four colour schemes (same colour names in each) |
| `components/*.tex` | title page, section pages, callouts, comparison, takeaway, equation, algorithm, result table |
| `diagrams/*.tex` | 16 standalone `tikzpicture`s; include with `\diagram{name}` |
| `charts/*.tex`, `charts/data/*.csv` | 8 chart templates + illustrative CSVs |
| `templates/*/main.tex` | paper-review, project-report, technical-lecture, thesis-defense |
| `examples/*/main.tex` | showcase, paper-review-demo, vietnamese-demo, gallery (one slide per diagram/chart) |
| `scripts/` | `check-environment.ps1`, `build.ps1` (+`-Render`, `-Theme`, `-Engine`), `new-presentation.ps1`, `render-slides.py`, `export-gallery.py` |
| `docs/` | getting started, design guide, galleries, troubleshooting |

## Deck header (every deck)

```latex
\documentclass[aspectratio=169, 11pt]{beamer}
\providecommand\toolkitroot{../../}      % relative path to this repository
\providecommand\toolkittheme{uit-blue}   % uit-blue | moloch-classic | ai-purple | dark-research
\providecommand\toolkitlang{english}     % english | vietnamese
\input{\toolkitroot core/preamble.tex}
```

Create decks with `.\scripts\new-presentation.ps1 -Name <name> -Template <template>`;
it fixes `\toolkitroot` automatically.

## Conventions for new diagrams and charts

- File header comment: purpose, source paper (if any), size in cm, overlay steps.
- Fit inside **~13.6 × 6.2 cm** at scale 1 (16:9 frame with title). Prefer
  redesigning over `\diagram[0.8]{...}`; scaling shrinks text.
- Tag reveal order with `reveal=<n>` on nodes/scopes; `\diagram*{name}` turns it
  into overlays, `\diagram{name}` shows everything.
- Charts end with `\showchartnote`; data in `charts/data/*.csv` start with a
  `# ILLUSTRATIVE DATA` comment line; parameters are `\newcommand`s in
  `core/pgfplots-styles.tex` that decks override with `\renewcommand`.
- After adding a diagram/chart, add a `\galleryitem` to `examples/gallery/main.tex`,
  an entry in `docs/diagram-gallery.md` or `docs/chart-gallery.md`, build and
  inspect it, then refresh images with `python scripts/export-gallery.py`.

## Build facts

- Engines: XeLaTeX (default) or LuaLaTeX. pdfLaTeX is not supported (fontspec).
- Bibliography: biblatex + biber (latexmk runs biber automatically).
- `remember picture` overlays (`\slidesource`, `\eqnote`, title motif) need two
  passes; latexmk handles it.
- Output: `<deck>/build/main.pdf`; with `-Theme x`: `build/main-x.pdf`.

## Git

- Never commit `build/`, PDFs of user decks, secrets or personal data.
- Do not create or push to remotes without explicit permission.
