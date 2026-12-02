#requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string] $SourceRoot,
    [Parameter(Mandatory = $true)][string] $MediaDirectory
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'payload.ps1')
Add-Type -AssemblyName System.Drawing
$SourceRoot = (Resolve-Path -LiteralPath $SourceRoot).ProviderPath
$MediaDirectory = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($MediaDirectory)
[void][IO.Directory]::CreateDirectory($MediaDirectory)

foreach ($name in $badReflexPortraits) {
    $portraitPath = Join-Path $SourceRoot $name
    $portrait = [Drawing.Bitmap]::new($portraitPath)
    try {
        if ($portrait.Width -ne 124 -or $portrait.Height -ne 55 -or
            $portrait.PixelFormat -ne [Drawing.Imaging.PixelFormat]::Format24bppRgb) {
            throw "Unexpected portrait format in $name. Cabinet portraits use 124 x 55 pixels and 24-bit RGB."
        }
    } finally {
        $portrait.Dispose()
    }
    [IO.File]::Copy($portraitPath, (Join-Path $MediaDirectory $name), $true)
}

function Write-CabinetBitmap([string]$Name, [int]$Width, [int]$Height) {
    $original = [Drawing.Bitmap]::new((Join-Path $SourceRoot $Name))
    try {
        $output = [Drawing.Bitmap]::new($Width, $Height, [Drawing.Imaging.PixelFormat]::Format24bppRgb)
        try {
            $graphics = [Drawing.Graphics]::FromImage($output)
            try {
                $graphics.InterpolationMode = [Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                $graphics.PixelOffsetMode = [Drawing.Drawing2D.PixelOffsetMode]::Half
                $graphics.DrawImage($original, 0, 0, $Width, $Height)
            } finally {
                $graphics.Dispose()
            }
            $panelStream = [IO.File]::Create((Join-Path $MediaDirectory $Name))
            try {
                $output.Save($panelStream, [Drawing.Imaging.ImageFormat]::Bmp)
            } finally {
                $panelStream.Dispose()
            }
        } finally {
            $output.Dispose()
        }
    } finally {
        $original.Dispose()
    }
}

function Write-CabinetBackdrop([string]$Name, [string]$Key) {
    $original = [Drawing.Bitmap]::new((Join-Path $SourceRoot $Name))
    $output = [Drawing.Bitmap]::new(480, 320, [Drawing.Imaging.PixelFormat]::Format24bppRgb)
    try {
        $graphics = [Drawing.Graphics]::FromImage($output)
        try {
            $graphics.InterpolationMode = [Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $graphics.PixelOffsetMode = [Drawing.Drawing2D.PixelOffsetMode]::Half
            $width = [int][Math]::Min($original.Width, $original.Height * 1.5)
            $height = [int][Math]::Min($original.Height, $original.Width / 1.5)
            $x = [int](($original.Width - $width) / 2)
            $y = [int](($original.Height - $height) / 2)
            $graphics.DrawImage($original, [Drawing.Rectangle]::new(0, 0, 480, 320),
                $x, $y, $width, $height, [Drawing.GraphicsUnit]::Pixel)
        } finally { $graphics.Dispose() }
        for ($top = 0; $top -lt 320; $top += 16) {
            $height = [Math]::Min(18, 320 - $top)
            $band = $output.Clone([Drawing.Rectangle]::new(0, $top, 480, $height), [Drawing.Imaging.PixelFormat]::Format24bppRgb)
            try {
                $file = Join-Path $MediaDirectory ('backdrop-{0}_{1:000}.bmp' -f $Key, $top)
                $band.Save($file, [Drawing.Imaging.ImageFormat]::Bmp)
            } finally { $band.Dispose() }
        }
    } finally {
        $output.Dispose()
        $original.Dispose()
    }
}

foreach ($name in $badReflexStoryPanels) { Write-CabinetBitmap $name 160 73 }
foreach ($name in $badReflexHeaders) { Write-CabinetBitmap $name 218 55 }
foreach ($name in $badReflexStoryCues) {
    [IO.File]::Copy((Join-Path $SourceRoot $name), (Join-Path $MediaDirectory $name), $true)
}

$cues = [ordered]@{
    beam = 'effect-charge.wav'
    hit = 'effect-hit.wav'
    pattern = 'effect-pattern.wav'
    guard = 'effect-guard.wav'
    clear = 'effect-clear.wav'
}
foreach ($name in $cues.Keys) {
    [IO.File]::Copy((Join-Path $SourceRoot $cues[$name]), (Join-Path $MediaDirectory "$name.wav"), $true)
}
foreach ($path in $badReflexVoicePaths) {
    $name = Split-Path -Leaf $path
    [IO.File]::Copy((Join-Path $SourceRoot $name), (Join-Path $MediaDirectory $name), $true)
}

# Each Encore frame displays either a small story image or one combat portrait.
Write-CabinetBitmap 'chapter-menu.bmp' 91 124
foreach ($boss in $badReflexEncoreBosses) {
    Write-CabinetBitmap "encore-$boss.bmp" 160 73
    Write-CabinetBitmap "encore-head-$boss.bmp" 172 54
}
foreach ($name in $badReflexStoryPanels + @($badReflexEncoreBosses | ForEach-Object { "encore-$_.bmp" })) {
    Write-CabinetBackdrop $name ([IO.Path]::GetFileNameWithoutExtension($name))
}
foreach ($name in $badReflexFullPanels) {
    Write-CabinetBackdrop $name ([IO.Path]::GetFileNameWithoutExtension($name).Substring(9))
}
foreach ($cue in $badReflexEncoreSound + @('lesson-watch', 'lesson-play', 'finish-2', 'finish-3')) {
    $name = "encore-$cue.wav"
    [IO.File]::Copy((Join-Path $SourceRoot $name), (Join-Path $MediaDirectory $name), $true)
}
