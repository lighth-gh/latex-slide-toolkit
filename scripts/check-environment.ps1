<#
.SYNOPSIS
  Checks that everything needed to build latex-slide-toolkit decks is installed.

.DESCRIPTION
  Detects Git, a TeX distribution (TeX Live or MiKTeX), XeLaTeX, LuaLaTeX,
  latexmk, biber, the LaTeX packages and fonts the toolkit uses, plus the
  optional Python/PyMuPDF renderer and the VS Code LaTeX Workshop extension.
  Read-only: it never installs or changes anything.

.EXAMPLE
  .\scripts\check-environment.ps1
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Continue'
$script:missingRequired = 0
$script:missingOptional = 0

function Write-Status {
    param([string]$Name, [bool]$Ok, [string]$Detail = '', [switch]$Optional, [string]$Hint = '')
    if ($Ok) {
        Write-Host ('  [ OK ] ' + $Name.PadRight(34)) -ForegroundColor Green -NoNewline
        Write-Host $Detail
    } elseif ($Optional) {
        $script:missingOptional++
        Write-Host ('  [ -- ] ' + $Name.PadRight(34)) -ForegroundColor Yellow -NoNewline
        Write-Host ('optional, not found. ' + $Hint)
    } else {
        $script:missingRequired++
        Write-Host ('  [MISS] ' + $Name.PadRight(34)) -ForegroundColor Red -NoNewline
        Write-Host $Hint
    }
}

function Find-Tool([string]$Name) {
    $cmd = Get-Command $Name -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cmd) { return $cmd.Source }
    return $null
}

function Get-FirstLine([string]$Exe, [string[]]$ToolArgs) {
    try { return ((& $Exe @ToolArgs 2>$null) | Select-Object -First 1) } catch { return '' }
}

Write-Host ''
Write-Host 'latex-slide-toolkit :: environment check' -ForegroundColor Cyan
Write-Host ('Repository: ' + (Resolve-Path (Join-Path $PSScriptRoot '..')))
Write-Host ''

# --- TeX distribution ----------------------------------------------------------
Write-Host 'TeX distribution' -ForegroundColor Cyan
$xelatex = Find-Tool 'xelatex'
if (-not $xelatex) {
    # Look in the usual per-user / system locations when PATH is not refreshed yet
    $candidates = @()
    foreach ($root in @('C:\texlive', 'D:\texlive', "$env:LOCALAPPDATA\Programs\MiKTeX\miktex\bin\x64", "$env:ProgramFiles\MiKTeX\miktex\bin\x64")) {
        if (Test-Path $root) {
            $candidates += Get-ChildItem -Path $root -Filter 'xelatex.exe' -Recurse -ErrorAction SilentlyContinue -Depth 4 | Select-Object -First 1
        }
    }
    if ($candidates.Count -gt 0) {
        Write-Host ('  TeX binaries found at ' + $candidates[0].DirectoryName + ' but they are not on PATH.') -ForegroundColor Yellow
        Write-Host '  Open a new terminal (the installer updated PATH) or add that folder to PATH.' -ForegroundColor Yellow
    }
}
$isTeXLive = $false; $isMiKTeX = $false
if ($xelatex) {
    $ver = Get-FirstLine $xelatex @('--version')
    if ($ver -match 'MiKTeX') { $isMiKTeX = $true } elseif ($ver -match 'TeX Live') { $isTeXLive = $true }
}
$dist = 'unknown'
if ($isTeXLive) { $dist = 'TeX Live' } elseif ($isMiKTeX) { $dist = 'MiKTeX' }
$installHint = 'Install TeX Live (https://tug.org/texlive/windows.html) or MiKTeX (https://miktex.org/download). See docs/getting-started.md'
Write-Status 'XeLaTeX'  ([bool]$xelatex) ("$dist  " + $(if ($xelatex) { Get-FirstLine $xelatex @('--version') } else { '' })) -Hint $installHint
$lualatex = Find-Tool 'lualatex'
Write-Status 'LuaLaTeX' ([bool]$lualatex) $(if ($lualatex) { Get-FirstLine $lualatex @('--version') } else { '' }) -Hint $installHint
$latexmk = Find-Tool 'latexmk'
$latexmkHint = 'tlmgr install latexmk  (MiKTeX: install the latexmk package AND a Perl, e.g. Strawberry Perl)'
$lmVer = ''
if ($latexmk) { $lmVer = (& $latexmk --version 2>$null | Where-Object { $_ -match 'Latexmk' } | Select-Object -First 1) }
Write-Status 'latexmk'  ([bool]$latexmk) $lmVer -Hint $latexmkHint
$biber = Find-Tool 'biber'
Write-Status 'biber (bibliography)' ([bool]$biber) $(if ($biber) { $biber } else { '' }) -Hint 'tlmgr install biber'
$kpse = Find-Tool 'kpsewhich'
if ($isMiKTeX -and -not (Find-Tool 'perl')) {
    Write-Host '  MiKTeX: latexmk needs Perl. Install Strawberry Perl: winget install StrawberryPerl.StrawberryPerl' -ForegroundColor Yellow
}

# --- LaTeX packages and fonts --------------------------------------------------
Write-Host ''
Write-Host 'LaTeX packages and fonts' -ForegroundColor Cyan
$files = [ordered]@{
    'moloch (Beamer theme)'          = @('beamerthememoloch.sty', 'moloch')
    'beamer'                         = @('beamer.cls', 'beamer')
    'pgf / TikZ'                     = @('tikz.sty', 'pgf')
    'pgfplots'                       = @('pgfplots.sty', 'pgfplots')
    'TikZ overlay-beamer-styles'     = @('tikzlibraryoverlay-beamer-styles.code.tex', 'aobs-tikz')
    'booktabs'                       = @('booktabs.sty', 'booktabs')
    'amsmath'                        = @('amsmath.sty', 'amsmath')
    'amssymb'                        = @('amssymb.sty', 'amsfonts')
    'algorithmicx (algpseudocode)'   = @('algpseudocode.sty', 'algorithmicx')
    'algorithms (algorithm float)'   = @('algorithm.sty', 'algorithms')
    'fontawesome5'                   = @('fontawesome5.sty', 'fontawesome5')
    'fontspec'                       = @('fontspec.sty', 'fontspec')
    'babel + Vietnamese locale'      = @('babel-vi.ini', 'babel')
    'biblatex'                       = @('biblatex.sty', 'biblatex')
    'tcolorbox'                      = @('tcolorbox.sty', 'tcolorbox')
    'siunitx'                        = @('siunitx.sty', 'siunitx')
    'csquotes'                       = @('csquotes.sty', 'csquotes')
    'Fira Sans font'                 = @('FiraSans-Regular.otf', 'fira')
    'Fira Mono font'                 = @('FiraMono-Regular.otf', 'fira')
    'Fira Math font'                 = @('FiraMath-Regular.otf', 'firamath')
    'unicode-math'                   = @('unicode-math.sty', 'unicode-math')
    'Font Awesome 5 font'            = @('FontAwesome5Free-Solid-900.otf', 'fontawesome5')
}
if ($kpse) {
    foreach ($k in $files.Keys) {
        $f = $files[$k][0]; $pkg = $files[$k][1]
        $path = (& $kpse $f 2>$null | Select-Object -First 1)
        $hint = "tlmgr install $pkg   (MiKTeX: mpm --install=$pkg, or let MiKTeX auto-install on first build)"
        Write-Status $k ([bool]$path) $(if ($path) { $f } else { '' }) -Hint $hint
    }
} else {
    Write-Host '  kpsewhich not found; package check skipped.' -ForegroundColor Yellow
    $script:missingRequired++
}

# --- Other tools ----------------------------------------------------------------
Write-Host ''
Write-Host 'Other tools' -ForegroundColor Cyan
$git = Find-Tool 'git'
Write-Status 'Git' ([bool]$git) $(if ($git) { Get-FirstLine $git @('--version') } else { '' }) -Hint 'winget install Git.Git'

$py = Find-Tool 'python'
if (-not $py) { $py = Find-Tool 'py' }
$pyOk = $false; $fitzOk = $false
if ($py -and $py -notmatch 'WindowsApps') {
    $pyOk = $true
    & $py -c 'import pymupdf' 2>$null
    $fitzOk = ($LASTEXITCODE -eq 0)
}
Write-Status 'Python (slide rendering)' $pyOk $(if ($pyOk) { Get-FirstLine $py @('--version') } else { '' }) -Optional -Hint 'winget install Python.Python.3.12'
Write-Status 'PyMuPDF (PDF -> PNG)' $fitzOk $(if ($fitzOk) { 'import pymupdf OK' } else { '' }) -Optional -Hint 'python -m pip install --user pymupdf'

$code = Find-Tool 'code'
$lw = $false
if ($code) { $lw = [bool]((& $code --list-extensions 2>$null) -match 'james-yu.latex-workshop') }
Write-Status 'VS Code' ([bool]$code) $(if ($code) { $code } else { '' }) -Optional -Hint 'https://code.visualstudio.com/'
Write-Status 'VS Code LaTeX Workshop' $lw $(if ($lw) { 'james-yu.latex-workshop' } else { '' }) -Optional -Hint 'code --install-extension james-yu.latex-workshop'

# --- Summary ----------------------------------------------------------------------
Write-Host ''
if ($script:missingRequired -eq 0) {
    Write-Host 'All required tools are available. Next: .\scripts\build.ps1' -ForegroundColor Green
    if ($script:missingOptional -gt 0) { Write-Host "($($script:missingOptional) optional item(s) missing; see hints above.)" -ForegroundColor Yellow }
    exit 0
} else {
    Write-Host "$($script:missingRequired) required item(s) missing. See hints above and docs/getting-started.md" -ForegroundColor Red
    exit 1
}
