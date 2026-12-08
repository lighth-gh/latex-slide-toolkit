# Chart gallery

Include with `\chart{name}`. Each chart ends with `\showchartnote`, which prints
`\chartnote` (default: *Illustrative data, not experimental results*). When you
plug in real numbers, replace it with the source:
`\renewcommand\chartnote{Source: Table 3, mean of 5 seeds}`; use
`\renewcommand\chartnote{}` to hide it (e.g. one shared note for two charts).

| Name | Use for | Data | Parameters (`\renewcommand` before `\chart`) |
|---|---|---|---|
| `grouped-bar` | several methods × metrics (Acc, P, R, F1, AUC) | `charts/data/model-comparison.csv` | `\gbfile`, `\gbnameA`, `\gbnameB`, `\gbnameP` |
| `horizontal-bar` | leaderboard, one highlighted entry | `charts/data/leaderboard.csv` | `\hbfile`, `\hbxlabel` |
| `ablation` | removing components vs. full model, deltas | inline coordinates | `\abfull` + edit coordinates |
| `learning-curve` | train/validation loss and accuracy, best epoch, gap | `charts/data/training-log.csv` | `\lcfile`, `\lcbest` |
| `confusion-matrix` | row-normalised confusion matrix | `charts/data/confusion-matrix.csv` (long format) | `\cmfile`, `\cmclasses`, `\cmn` |
| `roc-curve` | ROC curves with AUC in legend | analytic illustration | replace `\addplot` lines with your `(fpr,tpr)` CSV |
| `scatter` | accuracy vs. parameters, previous frontier | inline coordinates | edit coordinates |
| `radar` | capability profile across 6 axes | inline coordinates | `\radaraxes` + edit coordinates |

<!-- IMAGES:START -->
| `grouped-bar` | `horizontal-bar` |
|---|---|
| ![grouped-bar](images/chart-grouped-bar.png) | ![horizontal-bar](images/chart-horizontal-bar.png) |

| `ablation` | `learning-curve` |
|---|---|
| ![ablation](images/chart-ablation.png) | ![learning-curve](images/chart-learning-curve.png) |

| `confusion-matrix` | `roc-curve` |
|---|---|
| ![confusion-matrix](images/chart-confusion-matrix.png) | ![roc-curve](images/chart-roc-curve.png) |

| `scatter` | `radar` |
|---|---|
| ![scatter](images/chart-scatter.png) | ![radar](images/chart-radar.png) |

*All values in these images are illustrative, as the slides themselves state.*

<!-- IMAGES:END -->

## Shared styles (`core/pgfplots-styles.tex`)

| Style | Effect |
|---|---|
| `tk axis` | typography, light horizontal grid, muted axes, frameless legend |
| `tk axis no grid` | same without grid |
| `tk bars[=width]`, `tk hbars[=width]` | vertical / horizontal bars |
| `bar values[=precision]` | value labels on bars |
| `baseline`, `baseline alt`, `proposed` | neutral greys vs. highlighted accent |
| `series A` … `series E` | categorical palette for unranked series |
| `line train`, `line val`, `line baseline`, `line proposed`, `line chance` | line plots |
| `legend above`, `legend right`, `legend inside` | legend placement |
| `tk csv` (table option) | comma separated, `#` comment lines |
| colormaps `tk sequential`, `tk diverging` | heatmaps |

## CSV conventions

```
# ILLUSTRATIVE DATA - synthetic values for layout demos, NOT experimental results.
metric,baselineA,baselineB,proposed
Accuracy,78.4,81.2,84.9
```

Remove the first line (and the illustrative note) only when the numbers are real.
