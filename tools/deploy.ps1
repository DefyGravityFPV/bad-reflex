#requires -Version 5.1
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$SdRoot = 'F:',
    [string]$ZipPath,
    [switch]$NoEject,
    [switch]$Preview,
    [switch]$VerifyAll
)

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
& (Join-Path $project 'scripts/Show-Banner.ps1') -Caption DEPLOY
if ($Preview) { return }
if (!$ZipPath) { $ZipPath = Join-Path $project 'dist/BadReflex-EdgeTX.zip' }
. (Join-Path $PSScriptRoot 'payload.ps1')

function Get-StorageItem([string]$Path, [type]$ExpectedType) {
    $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
    if ($item -and (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -or $item -isnot $ExpectedType)) {
        throw "Unexpected type or link at $Path."
    }
    $item
}

function Read-DeploymentCache([IO.FileInfo]$File) {
    $entries = @{}
    if ($File) {
        try {
            $state = ConvertFrom-Json -InputObject ([IO.File]::ReadAllText($File.FullName))
            if ($state.Version -eq 1 -and $state.Files -is [pscustomobject]) {
                foreach ($property in $state.Files.PSObject.Properties) {
                    $entries[$property.Name] = $property.Value
                }
            }
        } catch {
            # An unreadable record can fall back to checking the card files.
        }
    }
    $entries
}

function Save-DeploymentCache([string]$Path, [hashtable]$Entries) {
    $stage = Join-Path (Split-Path -Parent $Path) ('.badreflex-cache-' + [guid]::NewGuid().ToString('N') + '.tmp')
    try {
        $text = @{ Version = 1; Files = $Entries } | ConvertTo-Json -Depth 4 -Compress
        $bytes = [Text.Encoding]::UTF8.GetBytes($text)
        $handle = [IO.File]::Open($stage, 'CreateNew', 'Write', 'None')
        try {
            $handle.Write($bytes, 0, $bytes.Length)
            $handle.Flush($true)
        } finally { $handle.Dispose() }
        Move-BadReflexFile $stage $Path
    } finally {
        if ([IO.File]::Exists($stage)) { [IO.File]::Delete($stage) }
    }
}

function Eject-EdgeTX([string]$Root) {
    $drive = $Root.TrimEnd('\')
    $shell = New-Object -ComObject Shell.Application
    $computer = $shell.NameSpace(17)
    $volume = if ($computer) { $computer.ParseName($drive) }
    if (!$volume) { throw "Windows could not find $drive for ejection." }
    $volume.InvokeVerb('Eject')
    $watch = [Diagnostics.Stopwatch]::StartNew()
    $mount = [IO.DriveInfo]::new($Root)
    while ($mount.IsReady) {
        if ($watch.Elapsed.TotalSeconds -ge 15) {
            throw "$drive is still mounted. Close any open files and eject it in Windows before unplugging."
        }
        Start-Sleep -Milliseconds 250
    }
    Write-Output "Ejected $drive."
}

if ($SdRoot -match '^[A-Za-z]:$') { $SdRoot += '\' }
$rootItem = Get-StorageItem $SdRoot ([IO.DirectoryInfo])
if (!$rootItem) { throw "EdgeTX SD root does not exist: $SdRoot." }
$root = $rootItem.FullName
$driveRoot = $root -match '^[A-Za-z]:\\$'
if ($driveRoot -and $root.TrimEnd('\') -ieq $env:SystemDrive) {
    throw 'Select the radio SD card. The Windows system drive is excluded.'
}
if (!$driveRoot -and !$NoEject) { throw 'Ejection requires a Windows drive root. For a local SD test folder, use -NoEject.' }
if (!(Get-StorageItem (Join-Path $root 'edgetx.sdcard.version') ([IO.FileInfo]))) {
    throw "EdgeTX SD marker edgetx.sdcard.version is missing at $root."
}
foreach ($folder in 'SCRIPTS', 'SCRIPTS/BadReflex', 'SCRIPTS/TOOLS') {
    [void](Get-StorageItem (Join-Path $root $folder) ([IO.DirectoryInfo]))
}

$package = (Resolve-Path -LiteralPath $ZipPath).ProviderPath
$statePath = Join-Path $root 'SCRIPTS/BadReflex/.badreflex-deploy-cache.json'
$archive = [IO.Compression.ZipFile]::OpenRead($package)
$files = [Collections.Generic.List[object]]::new()
$mutex = $null
$locked = $false
try {
    $items = @(Get-BadReflexItems $archive)
    foreach ($folder in 'SCRIPTS/BadReflex/bands', 'SCRIPTS/BadReflex/locales') {
        if ($items.Path -like "$folder/*") {
            [void](Get-StorageItem (Join-Path $root $folder) ([IO.DirectoryInfo]))
        }
    }
    if ($items.Path -like 'TEMPLATES/EdgeTX Games/*') {
        foreach ($folder in 'TEMPLATES', 'TEMPLATES/EdgeTX Games') {
            [void](Get-StorageItem (Join-Path $root $folder) ([IO.DirectoryInfo]))
        }
    }

    if ($items.Path -ccontains 'IMAGES/GamePad.png') {
        [void](Get-StorageItem (Join-Path $root 'IMAGES') ([IO.DirectoryInfo]))
    }

    $action = 'Install and verify Bad Reflex'
    if (!$NoEject) { $action += ', then eject' }
    if (!$PSCmdlet.ShouldProcess($root, $action)) { return }

    $identity = [IO.MemoryStream]::new([Text.Encoding]::UTF8.GetBytes($root.ToUpperInvariant()), $false)
    try { $lockName = 'Local\BadReflexDeploy-' + (Get-BadReflexHash $identity) }
    finally { $identity.Dispose() }
    $mutex = [Threading.Mutex]::new($false, $lockName)
    try { $locked = $mutex.WaitOne(0) }
    catch [Threading.AbandonedMutexException] { $locked = $true }
    if (!$locked) { throw "Another Bad Reflex deployment is using $root." }

    $stateFile = Get-StorageItem $statePath ([IO.FileInfo])
    $previous = if ($VerifyAll) { @{} } else { Read-DeploymentCache $stateFile }
    $payloadChanges = $false
    $copied = 0
    $reused = 0
    foreach ($item in $items) {
        $destination = Join-Path $root $item.Path
        $existing = Get-StorageItem $destination ([IO.FileInfo])
        $bytecode = if ([IO.Path]::GetExtension($destination) -ieq '.lua') {
            Get-StorageItem ([IO.Path]::ChangeExtension($destination, '.luac')) ([IO.FileInfo])
        }
        $record = $previous[$item.Path]
        $cached = $existing -and $record -and [string]$record.Hash -ceq $item.Hash -and
            [string]$record.Size -ceq [string]$existing.Length -and
            [string]$record.WriteTime -ceq [string]$existing.LastWriteTimeUtc.Ticks
        $current = $cached -or ($existing -and $existing.Length -eq $item.Entry.Length -and
            (Get-BadReflexFileHash $destination) -ceq $item.Hash)
        $refresh = $existing -and $bytecode -and $existing.LastWriteTimeUtc -le $bytecode.LastWriteTimeUtc
        $payloadChanges = $payloadChanges -or !$current -or $refresh
        if ($cached) { ++$reused }
        $files.Add([pscustomobject]@{
            Item = $item
            Destination = $destination
            Observed = $existing
            Current = $current
            Bytecode = $bytecode
            Stage = $null
        })
    }

    if ($payloadChanges -and $stateFile) {
        # Flush an invalid record before any payload writes, including staged files.
        $handle = [IO.File]::Open($statePath, 'Truncate', 'Write', 'None')
        try { $handle.Flush($true) }
        finally { $handle.Dispose() }
    }

    foreach ($file in $files) {
        if ($file.Current) { continue }
        $parent = Split-Path -Parent $file.Destination
        [void][IO.Directory]::CreateDirectory($parent)
        $file.Stage = Join-Path $parent ('.badreflex-' + [guid]::NewGuid().ToString('N') + '.tmp')
        [IO.Compression.ZipFileExtensions]::ExtractToFile($file.Item.Entry, $file.Stage)
        if ((Get-BadReflexFileHash $file.Stage) -cne $file.Item.Hash) {
            throw "Staged file verification failed for $($file.Item.Path)."
        }
        $handle = [IO.File]::Open($file.Stage, 'Open', 'ReadWrite', 'None')
        try { $handle.Flush($true) }
        finally { $handle.Dispose() }
    }

    # Dependencies are installed first. The Tools launcher is the final ZIP entry.
    $verified = @{}
    foreach ($file in $files) {
        if ($file.Stage) {
            Move-BadReflexFile $file.Stage $file.Destination
            $file.Stage = $null
            ++$copied
        }
        $installed = $file.Observed
        if (!$file.Current) {
            $installed = Get-StorageItem $file.Destination ([IO.FileInfo])
            if (!$installed -or (Get-BadReflexFileHash $file.Destination) -cne $file.Item.Hash) {
                throw "Installed file verification failed for $($file.Item.Path)."
            }
        }
        if ($file.Bytecode -and $installed.LastWriteTimeUtc -le $file.Bytecode.LastWriteTimeUtc) {
            # Keep user files intact and give the new script precedence over cached bytecode.
            [IO.File]::SetLastWriteTimeUtc($file.Destination, $file.Bytecode.LastWriteTimeUtc.AddSeconds(4))
            $installed.Refresh()
            if ($installed.LastWriteTimeUtc -le $file.Bytecode.LastWriteTimeUtc) {
                throw "Could not give $($file.Item.Path) precedence over cached bytecode."
            }
        }
        $verified[$file.Item.Path] = @{
            Hash = $file.Item.Hash
            Size = [string]$installed.Length
            WriteTime = [string]$installed.LastWriteTimeUtc.Ticks
        }
    }
    if ($payloadChanges -or $reused -lt $files.Count) { Save-DeploymentCache $statePath $verified }

    $archive.Dispose()
    Write-Output "Installed and verified $($files.Count) Bad Reflex files at $root. Copied $copied; reused $reused verified files."
    if (!$NoEject) { Eject-EdgeTX $root }
} finally {
    try {
        $archive.Dispose()
        foreach ($file in $files) {
            if ($file.Stage -and [IO.File]::Exists($file.Stage)) { [IO.File]::Delete($file.Stage) }
        }
    } finally {
        if ($locked) { $mutex.ReleaseMutex() }
        if ($mutex) { $mutex.Dispose() }
    }
}
