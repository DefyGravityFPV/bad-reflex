[CmdletBinding()]
param(
    [string] $SimulatorPath,
    [string] $ZipPath,
    [switch] $PrepareOnly
)

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$source = Join-Path $project 'sd'
$stage = Join-Path $project '.build\tx15-simulator'
$launchScript = Join-Path $source 'SCRIPTS\TOOLS\Bad Reflex.lua'
if ($ZipPath) {
    $ZipPath = (Resolve-Path -LiteralPath $ZipPath).ProviderPath
} elseif (-not (Test-Path -LiteralPath $launchScript -PathType Leaf)) {
    throw "Bad Reflex's EdgeTX launcher is missing at $launchScript"
}

if (-not $PrepareOnly) {
    if (-not $SimulatorPath) {
        $installRoots = @(${env:ProgramFiles(x86)}, $env:ProgramFiles) |
            Where-Object { $_ } | Select-Object -Unique
        $SimulatorPath = foreach ($installRoot in $installRoots) {
            $installed = Join-Path $installRoot 'EdgeTX\Companion 3.0\bin\simulator.exe'
            if (Test-Path -LiteralPath $installed -PathType Leaf) {
                $installed
                break
            }
        }
    }
    if (-not $SimulatorPath -or -not (Test-Path -LiteralPath $SimulatorPath -PathType Leaf)) {
        throw 'EdgeTX Companion 3.0 simulator.exe was not found. Use -SimulatorPath for another installation.'
    }
    $SimulatorPath = (Resolve-Path -LiteralPath $SimulatorPath).Path
}

$radioDirectory = Join-Path $stage 'RADIO'
$modelsDirectory = Join-Path $stage 'MODELS'
foreach ($directory in (Join-Path $project '.build'), $stage, $radioDirectory, $modelsDirectory) {
    $existing = Get-Item -LiteralPath $directory -Force -ErrorAction SilentlyContinue
    if ($existing -and (!$existing.PSIsContainer -or ($existing.Attributes -band [IO.FileAttributes]::ReparsePoint))) {
        throw "Simulator data must stay in a local directory: $directory"
    }
    [void][IO.Directory]::CreateDirectory($directory)
}
if ($ZipPath) {
    $marker = Join-Path $stage 'edgetx.sdcard.version'
    if (!(Test-Path -LiteralPath $marker)) { Set-Content -LiteralPath $marker -Value '3.0.0' -Encoding Ascii }
    & (Join-Path $PSScriptRoot 'deploy.ps1') -SdRoot $stage -ZipPath $ZipPath -NoEject
} else {
    Copy-Item -LiteralPath (Join-Path $source 'SCRIPTS') -Destination $stage -Recurse -Force
}

# The stored stick mode is zero-based. Mode 2 springs the right axes and left X,
# and initializes left Y at the bottom with vertical spring return disabled.
$radio = @'
manuallyEdited: 1
semver: 3.0.0
board: tx15
currModelFilename: "model01.yml"
stickMode: 1
splashMode: 0
disableAlarmWarning: 1
disableMemoryWarning: 1
backlightMode: backlight_mode_all
calib:
  LH:
    mid: 1023
    spanNeg: 1008
    spanPos: 1008
  LV:
    mid: 1023
    spanNeg: 1008
    spanPos: 1008
  RH:
    mid: 1023
    spanNeg: 1008
    spanPos: 1008
  RV:
    mid: 1023
    spanNeg: 1008
    spanPos: 1008
'@
$model = @'
semver: 3.0.0
header:
  name: "Bench"
disableThrottleWarning: 1
disableTelemetryWarning: 1
screenData:
  0:
    LayoutId: "Layout2P1"
'@
$labels = @'
Sort: 0
Models:
  model01.yml:
    name: "Bench"
    labels: ""
'@
Set-Content -LiteralPath (Join-Path $radioDirectory 'radio.yml') -Value $radio -Encoding Ascii
Set-Content -LiteralPath (Join-Path $modelsDirectory 'model01.yml') -Value $model -Encoding Ascii
Set-Content -LiteralPath (Join-Path $modelsDirectory 'labels.yml') -Value $labels -Encoding Ascii

if ($PrepareOnly) {
    $stage
    return
}

& (Join-Path $project 'scripts\Show-Banner.ps1') -Caption PLAYTEST
Write-Host 'In the simulated TX15, open SYS > Tools and choose Bad Reflex.'
# The positional path also supplies a local data folder if the current Companion profile has none.
$arguments = @('--radio', 'edgetx-tx15', '--sd-path', ('"' + $stage + '"'), '--start-with', 'sd', ('"' + $stage + '"'))
Start-Process -FilePath $SimulatorPath -WorkingDirectory (Split-Path -Parent $SimulatorPath) -ArgumentList $arguments
