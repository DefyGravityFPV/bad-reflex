#requires -Version 5.1
[CmdletBinding()]
param(
    [string]$LuaPath,
    [string]$TemplateZip,
    [ValidateNotNullOrEmpty()][string]$ExpectedTelegraph
)

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'payload.ps1')
if ($LuaPath) {
    $lua = (Resolve-Path -LiteralPath $LuaPath).ProviderPath
} else {
    $command = Get-Command lua5.3, lua -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if (!$command) { throw 'Put Lua 5.3 on PATH or pass -LuaPath.' }
    $lua = $command.Source
}

$luaVersion = & $lua -v
if ($LASTEXITCODE -ne 0 -or $luaVersion -notmatch '^Lua 5\.3(?:\.|\s|$)') {
    throw 'Select a Lua 5.3 interpreter.'
}
Write-Output $luaVersion

$trial = Join-Path $project ('.build/sd-check-' + [guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($trial)
$templateSnapshot = Join-Path $trial 'EdgeTX-Games-Template.zip'
if ($TemplateZip) {
    Copy-Item -LiteralPath $TemplateZip -Destination $templateSnapshot
} else {
    Save-BadReflexTemplateArchive $templateSnapshot
}

Push-Location -LiteralPath $project
try {
    & (Join-Path $PSScriptRoot 'build.ps1') -NoDeploy -TemplateZip $templateSnapshot
    & (Join-Path $PSScriptRoot 'test.ps1') -LuaPath $lua

    $cabinetArgs = @('dist/arcade-cabinet/bad-reflex')
    $launcherArgs = @()
    if ($PSBoundParameters.ContainsKey('ExpectedTelegraph')) {
        $cabinetArgs += $ExpectedTelegraph
        $launcherArgs += $ExpectedTelegraph
    }
    & $lua (Join-Path $PSScriptRoot 'arcade-smoke.lua') @cabinetArgs
    if ($LASTEXITCODE -ne 0) { throw 'Cabinet smoke failed.' }
    & $lua (Join-Path $PSScriptRoot 'arcade-encore-smoke.lua') $cabinetArgs[0]
    if ($LASTEXITCODE -ne 0) { throw 'Cabinet campaign smoke failed.' }
    & (Join-Path $PSScriptRoot 'test-readme-translations.ps1') -Strict

    $sd = Join-Path $trial 'sd'
    [void](New-Item -ItemType Directory -Path $sd -Force)
    Set-Content -LiteralPath (Join-Path $sd 'edgetx.sdcard.version') -Value '3.0.0' -Encoding Ascii
    $models = Join-Path $sd 'MODELS'
    [void][IO.Directory]::CreateDirectory($models)
    $existingModel = Join-Path $models 'model1.yml'
    Set-Content -LiteralPath $existingModel -Encoding Ascii -Value 'header:', '   name: "Existing test model"'
    $modelHash = (Get-FileHash -LiteralPath $existingModel -Algorithm SHA256).Hash
    & (Join-Path $PSScriptRoot 'install-edgetx.cmd') -SdRoot $sd -NoEject
    if ($LASTEXITCODE -ne 0) { throw 'Isolated install failed.' }
    if ((Get-FileHash -LiteralPath $existingModel -Algorithm SHA256).Hash -cne $modelHash) {
        throw 'Installing the shared template must preserve existing radio models.'
    }

    $templateFolder = 'TEMPLATES/EdgeTX Games'
    $portfolio = [IO.Compression.ZipFile]::OpenRead($templateSnapshot)
    try {
        foreach ($item in @(Get-BadReflexTemplateItems $portfolio)) {
            $installed = Get-BadReflexFileHash (Join-Path $sd $item.Path)
            if ($installed -cne $item.Hash) { throw "The installed file differs from the portfolio template: $($item.Path)." }
        }
    } finally { $portfolio.Dispose() }
    $template = Get-Content -LiteralPath (Join-Path $sd "$templateFolder/EdgeTX Games.yml") -Raw
    if ($template -cnotmatch '(?m)^usbJoystickExtMode: 0\r?$' -or
        $template -cnotmatch '(?m)^moduleData:\r?\n   0:\r?\n      type: TYPE_NONE\r?\n   1:\r?\n      type: TYPE_NONE\r?$') {
        throw 'The game model must use Classic USB and disable both RF modules.'
    }
    $expected = @('Ail', 'Ele', 'Thr', 'Rud')
    foreach ($switch in 'SA', 'SB', 'SC', 'SD', 'SE', 'SF') { $expected += "$($switch)0", "$($switch)2" }
    $mixes = [regex]::Matches($template, '(?m)^ -\r?\n   destCh: (?<channel>[0-9]+)\r?\n   srcRaw: "(?<source>[^"\r\n]+)"\r?\n(?<parameters>(?:^   [^\r\n]*\r?\n)*)')
    for ($index = 0; $index -lt $expected.Count; $index++) {
        $channel = if ($index -lt 4) { $index } else { $index + 4 }
        $assigned = @($mixes | Where-Object { [int]$_.Groups['channel'].Value -eq $channel })
        if ($assigned.Count -ne 1) { throw "Expected one shared USB template mix for CH$($channel + 1)." }
        $mix = $assigned[0].Groups
        $parameters = $mix['parameters'].Value
        $valid = if ($index -lt 4) { $mix['source'].Value -ceq $expected[$index] }
            else { $mix['source'].Value -ceq 'MAX' -and $parameters -cmatch ('(?m)^   swtch: "' + $expected[$index] + '"\r?$') }
        if (!$valid -or $parameters -cnotmatch '(?m)^   weight: 100\r?$') {
            throw "Unexpected USB template mix for CH$($channel + 1)."
        }
    }
    Write-Output 'Verified the installed portfolio template files, four stick channels, twelve switch endpoints, Classic USB and RF off.'

    Push-Location -LiteralPath $trial
    try {
        & $lua (Join-Path $PSScriptRoot 'launcher-smoke.lua') @launcherArgs
        if ($LASTEXITCODE -ne 0) { throw 'Installed launcher smoke failed.' }
        & $lua (Join-Path $PSScriptRoot 'locale-smoke.lua')
        if ($LASTEXITCODE -ne 0) { throw 'Installed locale smoke failed.' }
        & $lua (Join-Path $PSScriptRoot 'replay.lua')
        if ($LASTEXITCODE -ne 0) { throw 'Installed replay failed.' }
    } finally {
        Pop-Location
    }
    Write-Output "Contribution checks passed. Installed SD fixture: $sd"
} finally {
    Pop-Location
}
