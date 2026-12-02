#requires -Version 5.1
[CmdletBinding(DefaultParameterSetName = 'Check')]
param(
    [Parameter(ParameterSetName = 'Hash')]
    [switch]$SourceHash,
    [Parameter(Mandatory, ParameterSetName = 'Navigation')]
    [string]$LanguageBar,
    [Parameter(ParameterSetName = 'Check')]
    [switch]$Strict
)

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$translationDirectory = 'docs/readme'
$editions = [ordered]@{
    'README.md'         = 'English'
    'README.es.md'      = 'Español'
    'README.fr.md'      = 'Français'
    'README.de.md'      = 'Deutsch'
    'README.it.md'      = 'Italiano'
    'README.pt-BR.md'   = 'Português (Brasil)'
    'README.pl.md'      = 'Polski'
    'README.ru.md'      = 'Русский'
    'README.uk.md'      = 'Українська'
    'README.ja.md'      = '日本語'
    'README.ko.md'      = '한국어'
    'README.zh-Hans.md' = '简体中文'
    'README.zh-Hant.md' = '繁體中文（台灣）'
}

function Get-ReadmeLanguageBar([string]$CurrentEdition) {
    $links = foreach ($name in $editions.Keys) {
        $label = $editions[$name]
        if ($name -eq $CurrentEdition) { '<strong>{0}</strong>' -f $label }
        else {
            $href = $name
            if ($CurrentEdition -ceq 'README.md') { $href = "$translationDirectory/$name" }
            elseif ($name -ceq 'README.md') { $href = "../../$name" }
            '<a href="{0}">{1}</a>' -f $href, $label
        }
    }
    $rows = for ($first = 0; $first -lt $links.Count; $first += 7) {
        $last = [Math]::Min($first + 6, $links.Count - 1)
        '  ' + ($links[$first..$last] -join ' · ')
    }
    "<p align=`"center`">`n" + ($rows -join "`n  <br>`n") + "`n</p>"
}

if ($PSCmdlet.ParameterSetName -eq 'Navigation') {
    if (!$editions.Contains($LanguageBar)) { throw "Unknown README edition: $LanguageBar" }
    Get-ReadmeLanguageBar $LanguageBar
    return
}

# Ignore a navigation-only edit. It does not change the English reading text.
$english = [IO.File]::ReadAllText((Join-Path $project 'README.md')) -replace '\r\n?', "`n"
$english = $english -creplace '\A<p align="center">[\s\S]*?</p>\n\n', ''
$bytes = [Text.Encoding]::UTF8.GetBytes($english)
$sha = [Security.Cryptography.SHA256]::Create()
try {
    $hash = [BitConverter]::ToString($sha.ComputeHash($bytes)).Replace('-', '').ToLowerInvariant()
} finally {
    $sha.Dispose()
}
if ($SourceHash) {
    $hash
    return
}

$marker = "<!-- Source README.md SHA256: $hash -->"
$stale = $false
foreach ($name in $editions.Keys) {
    $directory = if ($name -ceq 'README.md') { $project } else { Join-Path $project $translationDirectory }
    $path = Join-Path $directory $name
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) {
        Write-Warning "$name is missing. Add it after reviewing the English README."
        $stale = $true
        continue
    }
    $text = [IO.File]::ReadAllText($path) -replace '\r\n?', "`n"
    if ($name -cne 'README.md') {
        if (!$text.StartsWith($marker + "`n`n", [StringComparison]::Ordinal)) {
            Write-Warning "$name needs review against the current README.md."
            $stale = $true
        }
        $text = $text -creplace '\A<!-- Source README\.md SHA256: [^\n]* -->\n\n', ''
    }
    $navigation = (Get-ReadmeLanguageBar $name) + "`n`n"
    if (!$text.StartsWith($navigation, [StringComparison]::Ordinal)) {
        Write-Warning "$name needs the current language links at the top. Run with -LanguageBar '$name'."
        $stale = $true
    }
}
if ($stale -and $Strict) { throw 'One or more README editions need review.' }
if (!$stale) { 'Verified language links across {0} README editions and source markers for {1} translations.' -f $editions.Count, ($editions.Count - 1) }
