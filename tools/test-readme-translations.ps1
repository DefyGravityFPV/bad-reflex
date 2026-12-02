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
    'README.md'         = @{ Name = 'English'; MenuLabel = 'Languages' }
    'README.es.md'      = @{ Name = 'Español'; MenuLabel = 'Idiomas' }
    'README.fr.md'      = @{ Name = 'Français'; MenuLabel = 'Langues' }
    'README.de.md'      = @{ Name = 'Deutsch'; MenuLabel = 'Sprachen' }
    'README.it.md'      = @{ Name = 'Italiano'; MenuLabel = 'Lingue' }
    'README.pt-BR.md'   = @{ Name = 'Português (Brasil)'; MenuLabel = 'Idiomas' }
    'README.pl.md'      = @{ Name = 'Polski'; MenuLabel = 'Języki' }
    'README.ru.md'      = @{ Name = 'Русский'; MenuLabel = 'Языки' }
    'README.uk.md'      = @{ Name = 'Українська'; MenuLabel = 'Мови' }
    'README.ja.md'      = @{ Name = '日本語'; MenuLabel = '言語' }
    'README.ko.md'      = @{ Name = '한국어'; MenuLabel = '언어' }
    'README.zh-Hans.md' = @{ Name = '简体中文'; MenuLabel = '语言' }
    'README.zh-Hant.md' = @{ Name = '繁體中文（台灣）'; MenuLabel = '語言' }
}

function Get-ReadmeLanguageBar([string]$CurrentEdition) {
    $links = foreach ($name in $editions.Keys) {
        $label = $editions[$name].Name
        if ($name -eq $CurrentEdition) { '<strong>{0}</strong>' -f $label }
        else {
            $href = $name
            if ($CurrentEdition -ceq 'README.md') { $href = "$translationDirectory/$name" }
            elseif ($name -ceq 'README.md') { $href = "../../$name" }
            '<a href="{0}">{1}</a>' -f $href, $label
        }
    }
    $current = $editions[$CurrentEdition]
    @(
        '<details>'
        ('<summary>🌐 {0} · <strong>{1}</strong></summary>' -f $current.MenuLabel, $current.Name)
        ''
        '<p>'
        ('  ' + ($links -join ' · '))
        '</p>'
        ''
        '</details>'
    ) -join "`n"
}

if ($PSCmdlet.ParameterSetName -eq 'Navigation') {
    if (!$editions.Contains($LanguageBar)) { throw "Unknown README edition: $LanguageBar" }
    Get-ReadmeLanguageBar $LanguageBar
    return
}

# Ignore a navigation-only edit. It does not change the English reading text.
$english = [IO.File]::ReadAllText((Join-Path $project 'README.md')) -replace '\r\n?', "`n"
$english = $english -creplace '\A<details>\n<summary>[^\n]*</summary>\n[\s\S]*?</details>\n\n', ''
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
