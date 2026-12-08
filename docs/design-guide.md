# Design guide

The goal: slides that look like a well-produced conference talk and stay
readable from the back of a lecture hall.

## Principles

1. **One idea per slide.** The frame title states it; everything else supports it.
2. **Show, then label.** A diagram or chart carries the argument; text labels it.
   If a slide needs more than two sentences, it needs a figure.
3. **Strong hierarchy, little decoration.** Size and weight create order; no
   gradients, shadows or extra borders.
4. **Semantic colour.** Colour means something (encoder, frozen, proposed …)
   and means the same thing on every slide.
5. **Whitespace is structure.** Leave margins empty; do not shrink text to fit.
6. **Honest data.** Illustrative numbers are always labelled as such.

## Typography

| Element | Setting |
|---|---|
| Body | Fira Sans 11 pt (lining figures), SemiBold for bold |
| Code | Fira Mono 92 % |
| Frame title | `\large`, bold |
| Minimum size in figures | `\scriptsize` (about 8 pt on a 16 cm wide page) |
| Emphasis | `\hl{}` accent (one per slide), `\term{}` definitions, `\muted{}` asides |

Fira Sans and Fira Mono contain all Vietnamese diacritics. They ship with TeX
Live (`fira` package) and Overleaf, so no system fonts are required.

## Colour system

Every scheme in `themes/` defines the same names:

| Group | Names |
|---|---|
| Structure | `tkPrimary`, `tkSecondary`, `tkAccent`, `tkBg`, `tkFg`, `tkMuted`, `tkSurface`, `tkBorder`, `tkFrameTitleBg/Fg`, `tkStandoutBg/Fg` |
| Diagram roles | `tkInput`, `tkOutput`, `tkEncoder`, `tkDecoder`, `tkAttention`, `tkEmbedding`, `tkData` (memory/database), `tkTrainable`, `tkFrozen` |
| Status | `tkSuccess`, `tkWarning`, `tkError` |
| Results | `tkBaseline`, `tkBaselineAlt`, `tkProposed` |
| Categorical series | `tkCatA` … `tkCatE` |

Rules:

- Fills are mixed with the background: `fill=tkEncoder!15!tkBg`. This keeps the
  same diagram correct in `dark-research`.
- Baselines are grey (`baseline`, `baseline alt`), the proposed method uses
  `proposed`. Never give a baseline a stronger colour than your method.
- Success/error colours only for genuinely good/bad outcomes.

### The four schemes

| Scheme | File | Character |
|---|---|---|
| UIT Academic Blue | `uit-blue` | navy frame titles, orange accent, white canvas (default) |
| Moloch Classic | `moloch-classic` | the original dark-teal + orange Moloch look |
| Modern AI Purple | `ai-purple` | violet structure, cyan accent, frame titles without a bar |
| Dark Research | `dark-research` | low-glare dark canvas, amber accent |

Adding a scheme: copy `themes/uit-blue.tex`, keep every colour name, change the
values, and build the showcase with `-Theme <name>` (also add the name to the
`ValidateSet` lists in `scripts/*.ps1`).

## Layout

- Canvas 16 × 9 cm (`aspectratio=169`). Usable figure area under a frame title:
  about **13.6 × 6.2 cm**.
- Two columns: `\twocol[0.55]{left}{right}`. Keep the gutter.
- Sources go bottom-left with `\slidecite{key}` / `\slidesource{text}`; the page
  counter is bottom-right.
- Section dividers are automatic (`\section{...}`); outline with `\outlineframe`.

## Components

| Need | Use |
|---|---|
| Definition / intuition / caveat | `definitionbox`, `notebox`, `warningbox`, `insightbox`, `problembox`, `questionbox` |
| Key equation (with annotations) | `\keyequation`, `\eqnode` + `\eqnote`, `\eqhl` |
| Pseudocode | `algobox` + `algorithmic` |
| Results table | `resulttable`, `\best`, `\second`, `\proposedrow`, `\gain`, `\loss`, `\tablenote` |
| Comparison | `\compare{A}{..}{B}{..}`, `\proscons{..}{..}`, `checklist` with `\yes/\no/\maybe` |
| Findings | `\keypoint{n}{title}{text}`, `\takeaway{..}`, `\bigstat{..}{..}` |
| Closing | `limitations`, `futurework`, `\qaframe`, `\thanksframe` |
| Placeholders | `\todo{..}`, `\placeholderfigure{..}` (templates only) |

## Overlays

- `\diagram*{name}` reveals elements tagged `reveal=n` one slide at a time.
- `focus=<n>` inside a diagram highlights an element on slide *n* of a
  progressive diagram; `highlight on=<n>` and `show on=<n>` work in any TikZ
  picture.
- Use overlays to pace an explanation, not as animation. Two to four steps is
  usually enough.
