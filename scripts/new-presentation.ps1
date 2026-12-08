<#
.SYNOPSIS
  Creates a new deck from one of the templates.

.DESCRIPTION
  Copies templates/<Template>/ to <Destination>/<Name>/, sets the colour scheme,
  language and the relative path back to the toolkit. With -Standalone the
  toolkit files are copied into the deck (folder `toolkit/`) so the folder can
  be zipped and uploaded to Overleaf or moved anywhere.

.EXAMPLE
  .\scripts\new-presentation.ps1 -Name my-paper-review
.EXAMPLE
  .\scripts\new-presentation.ps1 -Name thesis -Template thesis-defense -Theme moloch-classic -Language vietnamese
.EXAMPLE
  .\scripts\new-presentation.ps1 -Name lora-talk -Template technical-lecture -Standalone
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidatePattern('^[A-Za-z0-9][A-Za-z0-9._-]*$')]
    [string]$Name,
    [ValidateSet('paper-review', 'project-report', 'technical-lecture', 'thesis-defense')]
    [string]$Template = 'paper-review',
    [ValidateSet('uit-blue', 'moloch-classic', 'ai-purple', 'dark-research')]
    [string]$Theme = 'uit-blue',
    [ValidateSet('english', 'vietnamese')]
    [string]$Language = 'english',
    [string]$Destination = 'presentations',
    [switch]$Standalone,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$src = Join-Path $root "templates\$Template"
if (-not (Test-Path (Join-Path $src 'main.tex'))) { throw "Template not found: $src" }

if ([System.IO.Path]::IsPathRooted($Destination)) { $destRoot = $Destination } else { $destRoot = Join-Path $root $Destination }
$target = Join-Path $destRoot $Name
if (Test-Path $target) {
    if (-not $Force) { throw "Target already exists: $target  (use -Force to overwrite template files)" }
} else {
    New-Item -ItemType Directory -Path $target -Force | Out-Null
}
$target = (Resolve-Path $target).Path

Copy-Item -Path (Join-Path $src '*') -Destination $target -Recurse -Force

# ---- relative path from the deck to the toolkit root -------------------------------
function Get-RelativeTeXPath([string]$From, [string]$To) {
    $fromUri = New-Object System.Uri(($From.TrimEnd('\') + '\'))
    $toUri = New-Object System.Uri(($To.TrimEnd('\') + '\'))
    if ($fromUri.Scheme -ne $toUri.Scheme -or [System.IO.Path]::GetPathRoot($From) -ne [System.IO.Path]::GetPathRoot($To)) {
        return $null
    }
    $rel = [System.Uri]::UnescapeDataString($fromUri.MakeRelativeUri($toUri).ToString())
    return $rel.Replace('\', '/')
}

if ($Standalone) {
    $kit = Join-Path $target 'toolkit'
    New-Item -ItemType Directory -Path $kit -Force | Out-Null
    foreach ($d in @('core', 'components', 'diagrams', 'charts', 'themes', 'references', 'assets')) {
        Copy-Item -Path (Join-Path $root $d) -Destination $kit -Recurse -Force
    }
    Copy-Item -Path (Join-Path $root 'LICENSE') -Destination $kit -Force
    Copy-Item -Path (Join-Path $root '.latexmkrc') -Destination $target -Force
    $texRoot = 'toolkit/'
} else {
    $texRoot = Get-RelativeTeXPath $target $root
    if (-not $texRoot) {
        Write-Host 'Deck is on a different drive than the toolkit; using -Standalone is recommended.' -ForegroundColor Yellow
        $texRoot = ($root.Replace('\', '/') + '/')
    }
}

# ---- patch the header ---------------------------------------------------------------
$main = Join-Path $target 'main.tex'
$text = [System.IO.File]::ReadAllText($main, [System.Text.Encoding]::UTF8)
$text = [regex]::Replace($text, '\\providecommand\\toolkitroot\{[^}]*\}', { param($m) '\providecommand\toolkitroot{' + $texRoot + '}' })
$text = [regex]::Replace($text, '\\providecommand\\toolkittheme\{[^}]*\}', { param($m) '\providecommand\toolkittheme{' + $Theme + '}' })
$text = [regex]::Replace($text, '\\providecommand\\toolkitlang\{[^}]*\}', { param($m) '\providecommand\toolkitlang{' + $Language + '}' })
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($main, $text, $utf8NoBom)

$relTarget = $target
if ($target.StartsWith($root)) { $relTarget = $target.Substring($root.Length).TrimStart('\') }
Write-Host ''
Write-Host "Created $relTarget  (template: $Template, theme: $Theme, language: $Language)" -ForegroundColor Green
Write-Host "  toolkit root from deck: $texRoot"
Write-Host ''
Write-Host 'Next:' -ForegroundColor Cyan
Write-Host "  1. Edit $relTarget\main.tex"
Write-Host "  2. .\scripts\build.ps1 $relTarget"
Write-Host "  3. Open $relTarget\build\main.pdf and inspect every slide"
