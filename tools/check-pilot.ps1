#requires -Version 5.1
[CmdletBinding()]
param(
    [string]$CandidatePath,
    [string]$LuaPath,
    [ValidateRange(1, 2147483647)][int[]]$Seed
)

$ErrorActionPreference = 'Stop'
if (!$CandidatePath) {
    $project = Split-Path -Parent $PSScriptRoot
    $CandidatePath = Join-Path $project '.build/cabinet-pilots/current/bad-reflex'
}
if ($LuaPath) {
    $interpreter = (Resolve-Path -LiteralPath $LuaPath).ProviderPath
} else {
    $interpreter = (Get-Command lua5.3, lua -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
    if (!$interpreter) { throw 'Specify a Lua 5.3 executable using -LuaPath.' }
}
$package = (Resolve-Path -LiteralPath $CandidatePath).ProviderPath
$digest = (Get-FileHash -LiteralPath (Join-Path $package 'arcade.lua') -Algorithm SHA256).Hash.ToLowerInvariant()
& $interpreter (Join-Path $PSScriptRoot 'check-pilot.lua') $package $digest @Seed
if ($LASTEXITCODE -ne 0) { throw "Pilot smoke failed ($LASTEXITCODE)." }
