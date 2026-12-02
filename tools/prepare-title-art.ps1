#requires -Version 5.1
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$project = Split-Path -Parent $PSScriptRoot
$runtime = Join-Path $project 'sd/SCRIPTS/BadReflex'
$windowsFonts = Join-Path $env:WINDIR 'Fonts'

function Write-TitleType($Graphics, $Family, [string]$Value, $Color, [float]$X, [float]$Y, [float]$Width, [float]$Height) {
    $path = [Drawing.Drawing2D.GraphicsPath]::new()
    $brush = [Drawing.SolidBrush]::new($Color)
    $transform = $null
    try {
        $path.AddString($Value, $Family, 0, 100, [Drawing.PointF]::new(0, 0), [Drawing.StringFormat]::GenericTypographic)
        $bounds = $path.GetBounds()
        $scale = [math]::Min($Width / $bounds.Width, $Height / $bounds.Height)
        $transform = [Drawing.Drawing2D.Matrix]::new($scale, 0, 0, $scale, $X - $bounds.X * $scale, $Y - $bounds.Y * $scale)
        $path.Transform($transform)
        $Graphics.FillPath($brush, $path)
    } finally {
        if ($transform) { $transform.Dispose() }
        $brush.Dispose()
        $path.Dispose()
    }
}

$typefaces = [Drawing.Text.PrivateFontCollection]::new()
$source = [Drawing.Image]::FromFile((Join-Path $runtime 'heron.bmp'))
$cover = [Drawing.Bitmap]::new(480, 185, [Drawing.Imaging.PixelFormat]::Format24bppRgb)
$graphics = [Drawing.Graphics]::FromImage($cover)
$shade = [Drawing.Drawing2D.LinearGradientBrush]::new([Drawing.Rectangle]::new(0, 0, 287, 185),
    [Drawing.Color]::FromArgb(231, 7, 10, 21), [Drawing.Color]::FromArgb(0, 7, 10, 21), 0)
$accent = [Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(255, 210, 99))
try {
    $typefaces.AddFontFile((Join-Path $windowsFonts 'FRAMDCN.TTF'))
    $display = $typefaces.Families[0]
    $studio = [Drawing.FontFamily]::new('Segoe UI')
    try {
        $graphics.DrawImageUnscaled($source, 0, 0)
        $graphics.FillRectangle($shade, 0, 0, 287, 185)
        $graphics.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::AntiAlias
        Write-TitleType $graphics $studio 'VARIABLE GRAVITY' ([Drawing.Color]::FromArgb(141, 195, 212)) 26 51 120 9
        Write-TitleType $graphics $display 'BAD REFLEX' ([Drawing.Color]::FromArgb(246, 246, 237)) 25 72 249 49
        $graphics.FillRectangle($accent, 26, 128, 36, 2)
        $cover.Save((Join-Path $runtime 'title.bmp'), [Drawing.Imaging.ImageFormat]::Bmp)
    } finally { $studio.Dispose() }
} finally {
    $accent.Dispose()
    $shade.Dispose()
    $graphics.Dispose()
    $cover.Dispose()
    $source.Dispose()
    $typefaces.Dispose()
}
