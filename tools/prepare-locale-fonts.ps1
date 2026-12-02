#requires -Version 5.1
[CmdletBinding()]
param([Parameter(Mandatory)][string]$FontDirectory)

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$catalogs = Join-Path $project 'sd/SCRIPTS/BadReflex/locales'
$cache = Join-Path $project '.build/locale-fonts'
[void][IO.Directory]::CreateDirectory($cache)
$compiler = Join-Path $env:WINDIR 'Microsoft.NET/Framework64/v4.0.30319/csc.exe'
$rasterizer = Join-Path $cache 'locale-glyphs.exe'
& $compiler /nologo /optimize+ /reference:System.Drawing.dll "/out:$rasterizer" (Join-Path $PSScriptRoot 'LocaleGlyphs.cs')
if ($LASTEXITCODE -ne 0) { throw 'Locale atlas rasterizer failed to compile.' }

$fonts = @{
    cn = 'NotoSansSC-Regular.otf'; tw = 'NotoSansTC-Regular.otf'
    jp = 'NotoSansJP-Regular.otf'; ko = 'NotoSansKR-Regular.otf'
}
$fontHashes = @{
    'NotoSans-Regular.ttf' = 'DAC8E68FE43FCA59D522FA5F763322CFB4A919C28957656C58E7836D915307D0'
    'NotoSansSC-Regular.otf' = 'FAA6C9DF652116DDE789D351359F3D7E5D2285A2B2A1F04A2D7244DF706D5EA9'
    'NotoSansTC-Regular.otf' = '5BAB0CB3C1CF89DDE07C4A95A4054B195AFBCFE784D69D75C340780712237537'
    'NotoSansJP-Regular.otf' = 'DFF723BA59D57D136764A04B9B2D03205544F7CD785A711442D6D2D085AC5073'
    'NotoSansKR-Regular.otf' = '69975A0AC8472717870AEFEAB0A4D52739308D90856B9955313B2AD5E0148D68'
}
foreach ($catalog in Get-ChildItem -LiteralPath $catalogs -Filter '*.lua' | Sort-Object Name) {
    $name = $fonts[$catalog.BaseName]
    if (!$name) { $name = 'NotoSans-Regular.ttf' }
    $font = Join-Path $FontDirectory $name
    if ((Get-FileHash -LiteralPath $font -Algorithm SHA256).Hash -cne $fontHashes[$name]) {
        throw "Unexpected font version for $name."
    }
    $out = Join-Path $catalogs ($catalog.BaseName + '.bin')
    $pending = Join-Path $cache ($catalog.BaseName + '.bin')
    & $rasterizer $catalog.FullName (Resolve-Path -LiteralPath $font).ProviderPath $pending
    if ($LASTEXITCODE -ne 0) { throw "Could not rasterize $($catalog.BaseName)." }
    Copy-Item -LiteralPath $pending -Destination $out -Force
    Write-Output "$($catalog.BaseName): $((Get-Item -LiteralPath $out).Length) bytes"
}
