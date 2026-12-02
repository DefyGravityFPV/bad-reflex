#requires -Version 5.1
[CmdletBinding()]
param([string]$LuaPath)

$ErrorActionPreference = 'Stop'
if ($LuaPath) {
    $lua = (Resolve-Path -LiteralPath $LuaPath).ProviderPath
} else {
    $command = Get-Command lua5.3, lua, lua5.4 -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if (!$command) { throw 'Put Lua 5.3 or 5.4 on PATH or pass -LuaPath.' }
    $lua = $command.Source
}

Push-Location -LiteralPath (Split-Path -Parent $PSScriptRoot)
try {
    foreach ($test in 'launcher-smoke.lua', 'radio-profile-smoke.lua', 'display-smoke.lua', 'art-smoke.lua', 'save-smoke.lua', 'locale-smoke.lua',
        'replay.lua', 'signal-smoke.lua', 'encore-smoke.lua') {
        & $lua (Join-Path $PSScriptRoot $test)
        if ($LASTEXITCODE -ne 0) { throw "$test failed (Lua exited with code $LASTEXITCODE)." }
    }
} finally {
    Pop-Location
}
