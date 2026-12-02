#requires -Version 5.1
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$originals = Join-Path $project 'art/campaign'
$runtime = Join-Path $project 'sd/SCRIPTS/BadReflex'
$ffmpeg = (Get-Command ffmpeg -CommandType Application -ErrorAction Stop).Source

$art = @(
    @{ Key = 'bell'; Portrait = 'bell'; X = .540; Y = .597; Width = .45 }
    @{ Key = 'flood' }
    @{ Key = 'coat'; Portrait = 'coat'; X = .520; Y = .420; Width = .43 }
    @{ Key = 'conductor'; Portrait = 'conductor'; X = .515; Y = .445; Width = .43 }
    @{ Key = 'moon'; Portrait = 'moon'; X = .530; Y = .500; Width = .53 }
    @{ Key = 'dawn' }
    @{ Key = 'moths'; Portrait = 'moth'; X = .500; Y = .440; Width = .50 }
    @{ Key = 'unmaker'; Portrait = 'unmaker'; X = .515; Y = .440; Width = .46 }
    @{ Key = 'sun'; Portrait = 'sun'; X = .515; Y = .325; Width = .56 }
    @{ Key = 'window' }
)

function Write-Bitmap([string]$Source, [string]$Filter, [string]$Name) {
    $target = Join-Path $runtime $Name
    & $ffmpeg -hide_banner -loglevel error -y -i $Source -vf $Filter -frames:v 1 -pix_fmt bgr24 $target
    if ($LASTEXITCODE) { throw "Could not render $Name." }
}

$culture = [Globalization.CultureInfo]::InvariantCulture
foreach ($asset in $art) {
    $source = (Resolve-Path -LiteralPath (Join-Path $originals ($asset.Key + '.png'))).ProviderPath
    Write-Bitmap $source 'scale=480:220:force_original_aspect_ratio=increase:flags=lanczos,crop=480:220' "story-$($asset.Key).bmp"
    if (!$asset.Portrait) { continue }

    $x = $asset.X.ToString($culture)
    $y = $asset.Y.ToString($culture)
    $width = $asset.Width.ToString($culture)
    $crop = "crop=iw*${width}:ow*55/124:max(0\,min(iw-ow\,iw*$x-ow/2)):max(0\,min(ih-oh\,ih*$y-oh/2))"
    Write-Bitmap $source "$crop,scale=124:55:flags=lanczos" "$($asset.Portrait)-fight.bmp"
}
