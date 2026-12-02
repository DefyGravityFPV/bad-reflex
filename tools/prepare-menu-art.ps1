#requires -Version 5.1
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$source = Join-Path $project 'art/chapter-menu.png'
$target = Join-Path $project 'sd/SCRIPTS/BadReflex/chapter-menu.bmp'
$ffmpeg = (Get-Command ffmpeg -CommandType Application -ErrorAction Stop).Source

& $ffmpeg -hide_banner -loglevel error -y -i $source -vf 'scale=136:176:force_original_aspect_ratio=increase:flags=lanczos,crop=136:176' -frames:v 1 -pix_fmt bgr24 $target
if ($LASTEXITCODE -ne 0) { throw 'Could not render the chapter menu bitmap.' }
