#requires -Version 5.1
[CmdletBinding()]
param(
    [switch]$NoDeploy,
    [string]$TemplateZip
)

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'payload.ps1')
. (Join-Path $PSScriptRoot 'prepare-strips.ps1')
& (Join-Path $project 'scripts/Show-Banner.ps1') -Caption BUILD

$sourceRoot = Join-Path $project 'sd'
$distribution = Join-Path $project 'dist'
$package = Join-Path $distribution 'BadReflex-EdgeTX.zip'
$temporary = Join-Path $distribution ('.badreflex-' + [guid]::NewGuid().ToString('N') + '.tmp')
$sources = [ordered]@{}
foreach ($path in $badReflexNoticePaths) {
    $sources[$path] = Join-Path $project (Split-Path -Leaf $path)
}
foreach ($path in $badReflexPaths) {
    $sources[$path] = Join-Path $sourceRoot $path
}
$hashes = @{}
foreach ($path in $sources.Keys) {
    $hashes[$path] = Get-BadReflexFileHash $sources[$path]
}

function Write-StandaloneEntry($Archive, [string]$Path, [IO.Stream]$InputStream) {
    $entry = $Archive.CreateEntry($Path, 'Optimal')
    $entry.LastWriteTime = [DateTimeOffset]::new(2000, 1, 1, 0, 0, 0, [TimeSpan]::Zero)
    $entry.ExternalAttributes = 0
    $output = $entry.Open()
    try { $InputStream.CopyTo($output) }
    finally { $output.Dispose() }
}

function Write-StandaloneFile($Archive, [string]$Path) {
    $inputFile = [IO.File]::OpenRead($sources[$Path])
    try { Write-StandaloneEntry $Archive $Path $inputFile }
    finally { $inputFile.Dispose() }
}

[void][IO.Directory]::CreateDirectory($distribution)
$templatePath = Join-Path $distribution ('.edgetx-template-' + [guid]::NewGuid().ToString('N') + '.zip')
$portfolio = $null
try {
    if ($TemplateZip) {
        Copy-Item -LiteralPath $TemplateZip -Destination $templatePath
    } else {
        Save-BadReflexTemplateArchive $templatePath
    }
    $portfolio = [IO.Compression.ZipFile]::OpenRead($templatePath)
    $templateItems = @(Get-BadReflexTemplateItems $portfolio)
    Write-Output "Shared EdgeTX Games ZIP SHA-256 $(Get-BadReflexFileHash $templatePath)"

    $archive = [IO.Compression.ZipFile]::Open($temporary, 'Create')
    try {
        foreach ($path in $sources.Keys | Where-Object { $_ -ne $badReflexLauncherPath }) {
            Write-StandaloneFile $archive $path
        }
        foreach ($item in $templateItems) {
            $hashes[$item.Path] = $item.Hash
            $stream = $item.Entry.Open()
            try { Write-StandaloneEntry $archive $item.Path $stream }
            finally { $stream.Dispose() }
        }
        Get-BadReflexStoryBands $sourceRoot | ForEach-Object {
            $stream = [IO.MemoryStream]::new($_.Bytes, $false)
            try {
                $hashes[$_.Path] = Get-BadReflexHash $stream
                $stream.Position = 0
                Write-StandaloneEntry $archive $_.Path $stream
            } finally { $stream.Dispose() }
        }
        Write-StandaloneFile $archive $badReflexLauncherPath
    } finally { $archive.Dispose() }
    $archive = [IO.Compression.ZipFile]::OpenRead($temporary)
    try {
        foreach ($item in @(Get-BadReflexItems $archive -RequireCurrent)) {
            if ($item.Hash -cne $hashes[$item.Path]) { throw "ZIP verification failed for $($item.Path)." }
        }
    } finally { $archive.Dispose() }
    Move-BadReflexFile $temporary $package
} finally {
    if ($portfolio) { $portfolio.Dispose() }
    if ([IO.File]::Exists($templatePath)) { [IO.File]::Delete($templatePath) }
    if ([IO.File]::Exists($temporary)) { [IO.File]::Delete($temporary) }
}
Write-Output "Built and verified $package"
& (Join-Path $PSScriptRoot 'export-arcade.ps1')

if (!$NoDeploy) {
    if ([IO.Directory]::Exists('F:\')) {
        & (Join-Path $PSScriptRoot 'deploy.ps1') -SdRoot 'F:' -ZipPath $package
    } else {
        Write-Output 'No F: volume is mounted. Build kept locally.'
    }
}
