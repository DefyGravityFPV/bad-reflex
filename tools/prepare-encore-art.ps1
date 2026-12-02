#requires -Version 5.1
$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$source = Join-Path $project 'art\encore'
$destination = Join-Path $project 'sd\SCRIPTS\BadReflex'
$ffmpeg = (Get-Command ffmpeg -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source

function Write-Panel($Key, $Prefix, $Width, $Height, $Framing, $Tone) {
    $inputImage = Join-Path $source "$Key.png"
    $outputImage = Join-Path $destination "$Prefix$Key.bmp"
    $filter = "${Framing}scale=${Width}:${Height}:force_original_aspect_ratio=increase:flags=lanczos,crop=${Width}:${Height}:(iw-ow)/2:(ih-oh)*.43${Tone}"
    & $ffmpeg -hide_banner -loglevel error -nostdin -y -i $inputImage -an -vf $filter -threads 1 -frames:v 1 -c:v bmp -pix_fmt bgr24 $outputImage
    if ($LASTEXITCODE -ne 0) { throw "Could not prepare $outputImage." }
}

$subjects = @(
    'bellmouth','wax-usher','organ','widow','porcelain','knock','chairs','minute-eater','clock',
    'teeth','stairwell','lantern-eel','cabinet','winder','glass-choir','count-door','seamstress','audience'
)
foreach ($key in $subjects) {
    Write-Panel $key 'encore-' 480 220 '' ''
    Write-Panel $key 'encore-head-' 172 54 'crop=iw*.78:ih*.74:(iw-ow)/2:(ih-oh)*.40,' ''
    Write-Panel $key 'encore-arena-' 448 158 '' ",format=rgb24,lutrgb=r='5+val*.22':g='7+val*.24':b='14+val*.28'"
}

$readmeImage = Join-Path $project 'docs\media\chapter2-bellmouth.webp'
& $ffmpeg -hide_banner -loglevel error -nostdin -y -i (Join-Path $source 'bellmouth.png') -an -vf 'scale=1000:400:force_original_aspect_ratio=increase:flags=lanczos,crop=1000:400:(iw-ow)/2:(ih-oh)*.43' -c:v libwebp -quality 88 -frames:v 1 $readmeImage
if ($LASTEXITCODE -ne 0) { throw "Could not prepare $readmeImage." }

Write-Output "Prepared $($subjects.Count * 3) chapter bitmaps in sd\SCRIPTS\BadReflex."
