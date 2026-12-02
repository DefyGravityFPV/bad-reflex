#requires -Version 5.1
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$art = Join-Path $project 'art/backdrops'
$runtime = Join-Path $project 'sd/SCRIPTS/BadReflex'
$ffmpeg = (Get-Command ffmpeg -CommandType Application -ErrorAction Stop).Source

foreach ($name in 'finish-fuse', 'finish-bell', 'finish-dawn', 'signal-hall', 'undertone-lock') {
    $scale = 'scale=480:320:force_original_aspect_ratio=increase:flags=lanczos,crop=480:320'
    if ($name -eq 'signal-hall') { $scale = 'crop=1350:900:186:0,' + $scale }
    & $ffmpeg -hide_banner -loglevel error -nostdin -y -i (Join-Path $art "$name.png") -an -vf $scale `
        -threads 1 -frames:v 1 -pix_fmt bgr24 (Join-Path $runtime "backdrop-$name.bmp")
    if ($LASTEXITCODE) { throw "Could not prepare Bad Reflex backdrop $name." }
}
