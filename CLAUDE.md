# CLAUDE.md

All shared project instructions live in AGENTS.md (imported below). Edit that
file, not this one, unless the note is specific to Claude Code.

@AGENTS.md

## Claude Code specifics

- On Windows run the PowerShell scripts from the repository root, e.g.
  `.\scripts\build.ps1 examples\showcase -Render`; read the PNGs in
  `build/png-main/` with the Read tool to inspect slides visually.
- If `latexmk` is not on PATH in a fresh shell, run `.\scripts\check-environment.ps1`;
  it reports where TeX was found.
