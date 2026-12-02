#requires -Version 5.1
[CmdletBinding()]
param([switch]$HeadersOnly)

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$art = Join-Path $project 'art'
$runtime = Join-Path $project 'sd/SCRIPTS/BadReflex'
$ffmpeg = (Get-Command ffmpeg -CommandType Application -ErrorAction Stop).Source
$culture = [Globalization.CultureInfo]::InvariantCulture
$headerGrade = '(0.76+0.24*sin(PI*(X+0.5)/W))'

$bosses = @(
    @{ Key = 'heron'; Source = (Join-Path $runtime 'story-theft.bmp'); X = .580; Y = .320; Width = .70 }
    @{ Key = 'clerk'; Source = (Join-Path $runtime 'story-clerk.bmp'); X = .790; Y = .305; Width = .67 }
    @{ Key = 'bell'; Source = 'bell'; X = .540; Y = .583; Width = .62 }
    @{ Key = 'coat'; Source = 'coat'; X = .490; Y = .375; Width = .58 }
    @{ Key = 'conductor'; Source = 'conductor'; X = .540; Y = .425; Width = .62 }
    @{ Key = 'moon'; Source = 'moon'; X = .540; Y = .450; Width = .64 }
    @{ Key = 'moth'; Source = 'moths'; X = .500; Y = .495; Width = .65 }
    @{ Key = 'unmaker'; Source = 'unmaker'; X = .375; Y = .405; Width = .59 }
    @{ Key = 'sun'; Source = 'sun'; X = .515; Y = .256; Width = .66 }
)

function Write-Bitmap([string]$Source, [string]$Filter, [string]$Name) {
    $sourcePath = (Resolve-Path -LiteralPath $Source).ProviderPath
    & $ffmpeg -hide_banner -loglevel error -y -i $sourcePath -vf $Filter -frames:v 1 -pix_fmt bgr24 (Join-Path $runtime $Name)
    if ($LASTEXITCODE) { throw "Could not render $Name." }
}

foreach ($boss in $bosses) {
    $source = $boss.Source
    if (![IO.Path]::IsPathRooted($source)) { $source = Join-Path $art "campaign/$source.png" }
    $width = $boss.Width.ToString($culture)
    $x = $boss.X.ToString($culture)
    $y = $boss.Y.ToString($culture)
    $crop = "crop=iw*${width}:ow/4:max(0\,min(iw-ow\,iw*$x-ow*0.60)):max(0\,min(ih-oh\,ih*$y-oh*0.48))"
    $filter = "$crop,scale=220:55:flags=lanczos,format=gbrp,geq=r='r(X,Y)*$headerGrade':g='g(X,Y)*$headerGrade':b='b(X,Y)*$headerGrade'"
    Write-Bitmap $source $filter "header-$($boss.Key).bmp"
}

if (!$HeadersOnly) {
    $edge = 'max(abs(2*X/W-1),0.78*abs(2*Y/H-1))'
    $grade = "(0.52+0.34*$edge)"
    $filter = "scale=445:205:force_original_aspect_ratio=increase:flags=lanczos,crop=445:205,format=gbrp,geq=r='r(X,Y)*$grade':g='g(X,Y)*$grade':b='b(X,Y)*$grade'"
    foreach ($boss in $bosses) {
        Write-Bitmap (Join-Path $art "arena/$($boss.Key).png") $filter "arena-$($boss.Key).bmp"
    }
}
