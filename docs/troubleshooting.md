# Troubleshooting

Run `.\scripts\check-environment.ps1` first; most problems are a missing
package or a PATH that has not been refreshed.

| Symptom | Cause | Fix |
|---|---|---|
| `latexmk` / `xelatex` is not recognised | TeX not installed, or the terminal was opened before installation | Open a new terminal. Check `D:\texlive\2026\bin\windows` (or your install folder) is on the user PATH. |
| `latexmk: perl not found` (MiKTeX) | MiKTeX ships latexmk without Perl | `winget install StrawberryPerl.StrawberryPerl` |
| `compile with XeLaTeX or LuaLaTeX` error | pdfLaTeX was used | Use `build.ps1`, `latexmk -r .latexmkrc` (XeLaTeX by default) or `-lualatex`. In Overleaf set Compiler = XeLaTeX. |
| `File 'beamerthememoloch.sty' not found` | Moloch missing or TeX Live too old | `tlmgr update --self && tlmgr install moloch` |
| `Fira Sans not found; falling back to Latin Modern` | `fira` package missing | `tlmgr install fira` |
| `I do not know the key '/tikz/visible on'` | `aobs-tikz` missing | `tlmgr install aobs-tikz` |
| Citations print as **bold keys**, "undefined citations" in log | biber did not run | Build with latexmk (it runs biber), or run `biber build/main` manually. Delete `build/` if the cache is stale. |
| Annotations (`\eqnote`, `\slidesource`, title motif) are misplaced | `remember picture` needs a second pass | latexmk reruns automatically; when compiling by hand, compile twice. |
| Vietnamese letters show as boxes / "Missing character" | font without Vietnamese glyphs | Keep Fira Sans (default). If you change fonts, pick one with Vietnamese coverage (Noto Sans, Be Vietnam Pro, Roboto). Ensure the file is saved as UTF-8. |
| `Dimension too large` in a chart | axis range or data in very different units | Set `ymin/ymax`, use `xmode=log`, or rescale data (e.g. millions). |
| Diagram runs off the slide | figure wider than ~13.6 cm or taller than ~6.2 cm | Remove a column of nodes or shorten labels; as a last resort `\diagram[0.9]{name}`. |
| Overlay steps appear on a static slide | `step=` used with plain `\diagram` | Expected: `\diagram` ignores steps. Use `\diagram*` for progressive reveal. |
| `Overfull \hbox` warnings | text wider than its box | Usually harmless if < 2 pt; otherwise shorten text. `build.ps1` reports the count. |
| PowerShell: "running scripts is disabled" | execution policy | `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` once, or `powershell -ExecutionPolicy Bypass -File .\scripts\build.ps1` |
| TeX Live installer hangs on one package | stalled mirror download | Re-run the installer (it resumes), or pick a mirror: `install-tl-windows.bat -repository https://mirrors.mit.edu/CTAN/systems/texlive/tlnet` |
| Overleaf timeout | very large deck on the free plan | Comment out sections while drafting, or compile locally. |

## Reading the build summary

`build.ps1` prints a one-line log summary per deck:

```
log: errors 0, overfull 3, underfull 0, undefined refs/cites 0, missing chars 0, font warnings 0
```

Errors, undefined references and missing characters must be zero before
delivery. Inspect the rendered PNGs (`-Render`) for problems the log cannot see:
clipping, overlapping labels, arrows crossing text.
