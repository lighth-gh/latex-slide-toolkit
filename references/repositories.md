# Upstream repositories and documentation

Verified on 2026-12-08 through the GitHub API and the projects' READMEs.
**Nothing from these repositories is vendored**: LaTeX packages are installed
from CTAN through TeX Live or MiKTeX, and diagram ideas were re-implemented
with this toolkit's own styles. No third-party script was executed.

## Core dependencies (installed via TeX Live / MiKTeX)

| Project | Repository | Licence | CTAN / TeX Live package | Role here |
|---|---|---|---|---|
| Moloch | <https://github.com/jolars/moloch> (active; last push 2026-12-07) | CC BY-SA 4.0 (theme). Presentations made with it are not affected. | `moloch` | The Beamer theme. Loaded in `core/theme.tex` with `progressbar=frametitle`, `numbering=fraction`, `sectionpage=none` (replaced by `components/section-page.tex`). |
| PGF/TikZ | <https://github.com/pgf-tikz/pgf> (active; last push 2026-11-09) | LPPL 1.3c / GPL 2 (dual; see `doc/generic/pgf/license/LICENSE`) | `pgf` | All diagrams. |
| PGFPlots | <https://github.com/pgf-tikz/pgfplots> (last push 2026-08-26) | GPL 3 (README); distributed on CTAN under GPL/LPPL | `pgfplots` | All charts (`compat=1.18`). |
| aobs-tikz | CTAN | LPPL | `aobs-tikz` | TikZ library `overlay-beamer-styles` (`visible on=`, `alt=`), used by `step=` / `focus=`. |

Relevant upstream examples:

- Moloch: `examples/demo.tex`, `examples/colortheme-template.tex`,
  `examples/titlepage-*.tex`, `examples/sectionpage-styles.tex`,
  `examples/progressbar.tex`; option keys in `src/beamer*thememoloch.dtx`.
- PGF/TikZ manual: <https://tikz.dev/> (libraries `positioning`, `fit`,
  `backgrounds`, `shapes.*`, `arrows.meta`, `calc`).
- PGFPlots manual: <https://tikz.dev/pgfplots/> (`groupplots`, `fillbetween`,
  `polar`, `matrix plot*`, `nodes near coords`).

## Scientific visualisation references (inspiration only)

| Project | Repository | Licence | What we looked at | How it is used |
|---|---|---|---|---|
| nntikz | <https://github.com/fraserlove/nntikz> (last push 2026-03-31) | MIT | `tikz/transformer.tex`, `tikz/multihead_attention.tex`, `tikz/dot_product_attention.tex`, `tikz/neural_network.tex`, `tikz/rnn_encoder_decoder_sutskever.tex` | Layout ideas for Transformer, attention and MLP figures. Re-implemented; no code copied. |
| PlotNeuralNet | <https://github.com/HarisIqbal88/PlotNeuralNet> (last push 2023-08-21) | MIT | `layers/` (3-D box styles), `examples/` | Idea of 3-D feature-map cuboids; re-implemented as `\tkcuboid`. Its Python/`tikzmake.sh` generators were **not** run. |
| awesome-tikz | <https://github.com/xiaohanyu/awesome-tikz> (last push 2026-07-14) | No licence file (curated link list) | README sections on libraries and galleries | Pointer list only. |

## Documentation and galleries

| Site | Purpose |
|---|---|
| <https://moloch.ink/> | Moloch documentation (options, colour themes, migration from Metropolis) |
| <https://tikz.dev/> | HTML edition of the PGF/TikZ manual |
| <https://tikz.dev/pgfplots/> | HTML edition of the PGFPlots manual |
| <https://tikz.net/> | Community TikZ gallery (physics/ML figures; check each figure's licence before reuse) |
| <https://texample.net/> | Classic TikZ example gallery |
| <https://pgfplots.net/> | PGFPlots example gallery |

## Papers whose figures were redrawn

Every redrawn figure cites its source on the slide (`\slidecite`), and the
entries are in `references/bibliography.bib`:

| Diagram | Source |
|---|---|
| `transformer`, `self-attention` | Vaswani et al. 2017, Fig. 1 and Sec. 3.2 |
| `rag` | Lewis et al. 2020 |
| `lora` | Hu et al. 2022, Fig. 1 |
| `contrastive-learning` | Chen et al. 2020 (SimCLR), Fig. 2 |
| `multi-agent` | Du et al. 2024 (multi-agent debate) |
| `agent-memory` | Sumers et al. 2024 (CoALA) |
| `ai-agent` | Weng 2023 (blog), Yao et al. 2023 (ReAct) |
| `encoder-decoder` | Sutskever et al. 2014 |
| `embedding-space` | Mikolov, Yih & Zweig 2013 (analogy example) |
| `cnn` | VGG-like layout (Simonyan & Zisserman 2015) |

## Agent instruction-file conventions (checked 2026-12-08)

- **Codex**: reads `AGENTS.md` (canonical file here).
- **Claude Code**: reads `CLAUDE.md`; supports `@path` imports, so `CLAUDE.md`
  imports `@AGENTS.md` (<https://code.claude.com/docs/en/memory>).
- **Gemini CLI**: reads `GEMINI.md` by default and supports `@file.md` imports
  (<https://geminicli.com/docs/cli/gemini-md/>); `GEMINI.md` imports `@./AGENTS.md`.
- **Google Antigravity**: reads `AGENTS.md`, `GEMINI.md` or `.agents/rules/*.md`
  in the workspace (<https://antigravity.google/docs/rules>).
