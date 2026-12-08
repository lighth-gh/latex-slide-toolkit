<#
.SYNOPSIS
  Builds one or more decks with latexmk and summarises log problems.

.DESCRIPTION
  A deck is a folder containing main.tex, or a path to a .tex file.
  Output goes to <deck>/build/<jobname>.pdf. With no -Path, every example
  deck and every deck under presentations/ is built.

.PARAMETER Path      Deck folder(s) or .tex file(s).
.PARAMETER Engine    xelatex (default) or lualatex.
.PARAMETER Theme     Override the deck's colour scheme for this build only;
                     the PDF is named main-<theme>.pdf.
.PARAMETER Render    Also render every page to PNG (needs Python + PyMuPDF).
.PARAMETER Clean     Remove build artefacts instead of building.

.EXAMPLE
  .\scripts\build.ps1
.EXAMPLE
  .\scripts\build.ps1 presentations\my-talk
.EXAMPLE
  .\scripts\build.ps1 examples\showcase -Theme dark-research -Render
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
    [string[]]$Path,
    [ValidateSet('xelatex', 'lualatex')]
    [string]$Engine = 'xelatex',
    [ValidateSet('', 'uit-blue', 'moloch-classic', 'ai-purple', 'dark-research')]
    [string]$Theme = '',
    [switch]$Render,
    [switch]$Clean
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$rc = Join-Path $root '.latexmkrc'

if (-not (Get-Command latexmk -ErrorAction SilentlyContinue)) {
    Write-Host 'latexmk not found on PATH. Run .\scripts\check-environment.ps1 for help.' -ForegroundColor Red
    exit 2
}

# ---- collect targets --------------------------------------------------------------
$targets = @()
if (-not $Path -or $Path.Count -eq 0) {
    $Path = @()
    foreach ($dir in @('examples', 'presentations')) {
        $d = Join-Path $root $dir
        if (Test-Path $d) {
            Get-ChildItem -Path $d -Directory | ForEach-Object {
                if (Test-Path (Join-Path $_.FullName 'main.tex')) { $Path += $_.FullName }
            }
        }
    }
}
foreach ($p in $Path) {
    $full = $p
    if (-not [System.IO.Path]::IsPathRooted($full)) {
        if (Test-Path $p) { $full = (Resolve-Path $p).Path } else { $full = Join-Path $root $p }
    }
    if (Test-Path $full -PathType Container) { $full = Join-Path $full 'main.tex' }
    if (-not (Test-Path $full)) { Write-Host "Not found: $p" -ForegroundColor Red; exit 2 }
    $targets += (Resolve-Path $full).Path
}

# ---- log analysis ----------------------------------------------------------------
function Get-LogReport([string]$LogFile) {
    $r = [ordered]@{ Errors = 0; Overfull = 0; Underfull = 0; Undefined = 0; MissingChars = 0; Font = 0; Rerun = 0 }
    if (-not (Test-Path $LogFile)) { return $r }
    $lines = Get-Content -LiteralPath $LogFile -Encoding UTF8
    foreach ($l in $lines) {
        if ($l -match '^!|^.*:\d+: ') { $r.Errors++ }
        elseif ($l -match '^Overfull \\[hv]box') { $r.Overfull++ }
        elseif ($l -match '^Underfull \\[hv]box') { $r.Underfull++ }
        elseif ($l -match 'undefined (references|citations)|Citation .* undefined|Reference .* undefined') { $r.Undefined++ }
        elseif ($l -match 'Missing character') { $r.MissingChars++ }
        elseif ($l -match 'Font shape .* undefined|Font .* not found') { $r.Font++ }
        elseif ($l -match 'Rerun to get') { $r.Rerun++ }
    }
    return $r
}

$failed = 0
foreach ($tex in $targets) {
    $dir = Split-Path $tex -Parent
    $name = [System.IO.Path]::GetFileNameWithoutExtension($tex)
    $job = $name
    if ($Theme) { $job = "$name-$Theme" }
    $rel = $tex
    if ($tex.StartsWith($root, [System.StringComparison]::OrdinalIgnoreCase)) { $rel = $tex.Substring($root.Length).TrimStart('\', '/') }

    if ($Clean) {
        Write-Host "Cleaning $rel" -ForegroundColor Cyan
        Push-Location $dir
        try { & latexmk -r $rc -C -jobname="$job" "$name.tex" | Out-Null } finally { Pop-Location }
        continue
    }

    Write-Host ''
    Write-Host "Building $rel  (engine: $Engine$(if ($Theme) { ", theme: $Theme" }))" -ForegroundColor Cyan
    $lmArgs = @('-r', $rc, "-$Engine", "-jobname=$job", '-silent')
    if ($Theme) { $lmArgs += ('-pretex=\def\toolkittheme{' + $Theme + '}') }
    $lmArgs += "$name.tex"

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Push-Location $dir
    New-Item -ItemType Directory -Force -Path (Join-Path $dir 'build') | Out-Null
    $lmOut = Join-Path $dir "build\$job.latexmk.txt"
    # Windows PowerShell turns native stderr into error records; keep them non-fatal
    $oldEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        & latexmk @lmArgs > $lmOut 2>&1
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $oldEap; Pop-Location }
    Get-Content -LiteralPath $lmOut -ErrorAction SilentlyContinue |
        Where-Object { $_ -match '^(Latexmk: (Errors|Missing)|!|.*\.tex:\d+: )' } |
        Select-Object -First 10 | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }
    $sw.Stop()

    $pdf = Join-Path $dir "build\$job.pdf"
    $log = Join-Path $dir "build\$job.log"
    $rep = Get-LogReport $log
    $pages = ''
    if (Test-Path $log) {
        $m = Select-String -LiteralPath $log -Pattern 'Output written on .*\((\d+) pages?' | Select-Object -Last 1
        if ($m) { $pages = "$($m.Matches[0].Groups[1].Value) pages" }
    }
    if ($code -ne 0 -or -not (Test-Path $pdf)) {
        $failed++
        Write-Host "  FAILED (latexmk exit $code). See $log" -ForegroundColor Red
    } else {
        $relPdf = $pdf
        if ($pdf.StartsWith($root, [System.StringComparison]::OrdinalIgnoreCase)) { $relPdf = $pdf.Substring($root.Length).TrimStart('\') }
        Write-Host ("  OK  {0}  ({1}, {2:N0}s)" -f $relPdf, $pages, $sw.Elapsed.TotalSeconds) -ForegroundColor Green
    }
    $summary = "  log: errors $($rep.Errors), overfull $($rep.Overfull), underfull $($rep.Underfull), undefined refs/cites $($rep.Undefined), missing chars $($rep.MissingChars), font warnings $($rep.Font)"
    $color = 'Gray'
    if ($rep.Errors -gt 0 -or $rep.MissingChars -gt 0 -or $rep.Undefined -gt 0) { $color = 'Yellow' }
    Write-Host $summary -ForegroundColor $color

    if ($Render -and (Test-Path $pdf)) {
        $py = Get-Command python -ErrorAction SilentlyContinue
        if (-not $py) { Write-Host '  Render skipped: python not found.' -ForegroundColor Yellow }
        else {
            & $py.Source -I (Join-Path $PSScriptRoot 'render-slides.py') $pdf --out (Join-Path $dir "build\png-$job") --sheet
        }
    }
}

if ($failed -gt 0) { exit 1 }
exit 0
