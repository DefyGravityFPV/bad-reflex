$badReflexBosses = @(
    'heron', 'clerk', 'bell', 'coat', 'conductor', 'moon', 'moth', 'unmaker', 'sun'
)
$badReflexPortraits = @($badReflexBosses | ForEach-Object { "$_-fight.bmp" })
$badReflexHeaders = @($badReflexBosses | ForEach-Object { "header-$_.bmp" })
$badReflexArenas = @($badReflexBosses | ForEach-Object { "arena-$_.bmp" })
$badReflexStoryPanels = @(
    'story-city.bmp', 'story-theft.bmp', 'story-clerk.bmp', 'story-bell.bmp',
    'story-flood.bmp', 'story-coat.bmp', 'story-conductor.bmp', 'story-moon.bmp', 'story-dawn.bmp',
    'story-moths.bmp', 'story-unmaker.bmp', 'story-sun.bmp', 'story-window.bmp'
)
$badReflexStoryCues = @($badReflexStoryPanels | ForEach-Object { $_.Replace('story-', 'scene-').Replace('.bmp', '.wav') })
$badReflexNoticePaths = @('SCRIPTS/BadReflex/LICENSE', 'SCRIPTS/BadReflex/NOTICE.md')
$badReflexLauncherPath = 'SCRIPTS/TOOLS/Bad Reflex.lua'

$badReflexGamePaths = @(
    'SCRIPTS/BadReflex/fight.lua'
    'SCRIPTS/BadReflex/view.lua'
    'SCRIPTS/BadReflex/story.lua'
    'SCRIPTS/BadReflex/title.bmp'
)
$badReflexCalloutKeys = @(
    'stairs', 'hall', 'orbit', 'practice', 'stamps', 'ladders', 'doors',
    'bell', 'coats', 'conductor', 'tide', 'moths', 'seam', 'eclipse'
)
$badReflexSpeechPaths = @($badReflexCalloutKeys | ForEach-Object { "SCRIPTS/BadReflex/call-$_.wav" })
$badReflexVoicePaths = @($badReflexCalloutKeys | ForEach-Object { "SCRIPTS/BadReflex/voice-$_.wav" })
$badReflexEffectPaths = @('pattern', 'charge', 'guard', 'hit', 'clear' | ForEach-Object { "SCRIPTS/BadReflex/effect-$_.wav" })
$badReflexAssetPaths = @(
    foreach ($name in $badReflexPortraits + $badReflexStoryPanels + $badReflexHeaders + $badReflexArenas + $badReflexStoryCues) {
        "SCRIPTS/BadReflex/$name"
    }
    $badReflexLauncherPath
)
$badReflexControllerPaths = @('SCRIPTS/BadReflex/radio.lua', 'SCRIPTS/BadReflex/display.lua')
$badReflexLegacyPaths = $badReflexGamePaths + $badReflexSpeechPaths + $badReflexAssetPaths
$badReflexBasePaths = $badReflexControllerPaths + $badReflexGamePaths + $badReflexAssetPaths
$badReflexFirstChapterPaths = $badReflexBasePaths + $badReflexVoicePaths + $badReflexEffectPaths
$badReflexEncoreBosses = @(
    'bellmouth', 'wax-usher', 'organ', 'widow', 'porcelain', 'knock', 'chairs', 'minute-eater', 'clock',
    'teeth', 'stairwell', 'lantern-eel', 'cabinet', 'winder', 'glass-choir', 'count-door', 'seamstress', 'audience'
)
$badReflexEncoreSound = $badReflexEncoreBosses + @('end2', 'end3', 'incoming', 'reply', 'phrase', 'rewind', 'hit', 'clear',
    'lane-1', 'lane-2', 'lane-3', 'lane-4')
$badReflexEncorePaths = @(
    'SCRIPTS/BadReflex/encore.lua'
    'SCRIPTS/BadReflex/encore-mode.lua'
    'SCRIPTS/BadReflex/encore-view.lua'
    'SCRIPTS/BadReflex/signal.lua'
    foreach ($name in $badReflexEncoreBosses) {
        "SCRIPTS/BadReflex/encore-$name.bmp"
        "SCRIPTS/BadReflex/encore-head-$name.bmp"
        "SCRIPTS/BadReflex/encore-arena-$name.bmp"
    }
    foreach ($name in $badReflexEncoreSound) { "SCRIPTS/BadReflex/encore-$name.wav" }
)
$badReflexUnabridgedPaths = $badReflexFirstChapterPaths + $badReflexEncorePaths
$badReflexQuickPaths = @(
    'SCRIPTS/BadReflex/chapter-end.lua'
    foreach ($name in 'lesson-watch', 'lesson-play', 'finish-1', 'finish-2', 'finish-3') {
        "SCRIPTS/BadReflex/encore-$name.wav"
    }
)
$badReflexPreviousPaths = $badReflexUnabridgedPaths + $badReflexQuickPaths
$badReflexWardenPath = 'SCRIPTS/BadReflex/quiet-warden.bmp'
$badReflexSafetyPaths = @('SCRIPTS/BadReflex/safety.lua', $badReflexWardenPath)
$badReflexSavePaths = @('SCRIPTS/BadReflex/save-auth.lua', 'SCRIPTS/BadReflex/saved-progress.lua')
$badReflexPreLocalePaths = $badReflexPreviousPaths + 'SCRIPTS/BadReflex/art.lua' + $badReflexSafetyPaths + $badReflexSavePaths
$badReflexLocalePaths = @(
    'SCRIPTS/BadReflex/locale.lua'
    'SCRIPTS/BadReflex/locale-catalog.lua'
    'SCRIPTS/BadReflex/locale-font.lua'
    'SCRIPTS/BadReflex/locales/FONT-LICENSES.txt'
    foreach ($code in 'cn', 'de', 'es', 'fr', 'it', 'jp', 'ko', 'pl', 'pt', 'ru', 'tw') {
        "SCRIPTS/BadReflex/locales/$code.brl"
        "SCRIPTS/BadReflex/locales/$code.bin"
    }
)
$badReflexUkrainianPaths = @('SCRIPTS/BadReflex/locales/uk.brl', 'SCRIPTS/BadReflex/locales/uk.bin')
$badReflexChapterMenuPath = 'SCRIPTS/BadReflex/chapter-menu.bmp'
$badReflexMenuPaths = @('SCRIPTS/BadReflex/menu-design.lua', $badReflexChapterMenuPath)
$badReflexLegacyTemplatePaths = @('TEMPLATES/EdgeTX Games/EdgeTX Games.yml', 'TEMPLATES/EdgeTX Games/LICENSE.txt')
$badReflexTemplatePaths = $badReflexLegacyTemplatePaths + @(
    'TEMPLATES/EdgeTX Games/about.txt', 'TEMPLATES/EdgeTX Games/EdgeTX Games.txt', 'IMAGES/GamePad.png'
)
$badReflexTemplateUrl = 'https://raw.githubusercontent.com/DefyGravityFPV/game-portfolio/main/edgetx/EdgeTX-Games-Template.zip'
$badReflexPaths = $badReflexPreLocalePaths + $badReflexLocalePaths + $badReflexUkrainianPaths + $badReflexMenuPaths
$badReflexBandStride = 20
$badReflexBandOverlap = 2

function Get-BadReflexBandPath([string]$Panel, [int]$Top) {
    'SCRIPTS/BadReflex/bands/{0}_{1}.bmp' -f [IO.Path]::GetFileNameWithoutExtension($Panel), $Top
}

$badReflexStoryBandPanels = $badReflexStoryPanels + @($badReflexEncoreBosses | ForEach-Object { "encore-$_.bmp" })
$badReflexBandPanels = [ordered]@{}
foreach ($panel in $badReflexStoryBandPanels) {
    $badReflexBandPanels[$panel] = @{ Width = 480; Height = 220 }
}
$badReflexBandPanels['title.bmp'] = @{ Width = 480; Height = 185 }
$badReflexBandPanels['quiet-warden.bmp'] = @{ Width = 128; Height = 160 }
$badReflexFullPanels = @('finish-fuse', 'finish-bell', 'finish-dawn', 'signal-hall', 'undertone-lock' | ForEach-Object { "backdrop-$_.bmp" })
foreach ($panel in $badReflexFullPanels) { $badReflexBandPanels[$panel] = @{ Width = 480; Height = 320 } }

$badReflexBandSpecs = [ordered]@{}
$badReflexStoryBandPaths = @(
    foreach ($panel in $badReflexBandPanels.Keys) {
        $size = $badReflexBandPanels[$panel]
        for ($top = 0; $top -lt $size.Height; $top += $badReflexBandStride) {
            $path = Get-BadReflexBandPath $panel $top
            $height = [Math]::Min($badReflexBandStride + $badReflexBandOverlap, $size.Height - $top)
            $badReflexBandSpecs[$path] = @{ Width = $size.Width; Height = $height }
            if ($panel -in $badReflexStoryBandPanels) { $path }
        }
    }
)
$badReflexStandaloneDependencies = @($badReflexPaths | Where-Object { $_ -ne $badReflexLauncherPath })
$badReflexStandalonePaths = $badReflexStandaloneDependencies + @($badReflexBandSpecs.Keys)
$badReflexCurrentPaths = $badReflexStandalonePaths + $badReflexTemplatePaths + $badReflexLauncherPath
$badReflexPreFullTemplatePaths = $badReflexStandalonePaths + $badReflexLegacyTemplatePaths + $badReflexLauncherPath
$badReflexPreUkrainianPaths = @($badReflexPreFullTemplatePaths | Where-Object { $_ -notin $badReflexUkrainianPaths })
$badReflexPreTemplatePaths = @($badReflexPreUkrainianPaths | Where-Object { $_ -notin $badReflexLegacyTemplatePaths })
$badReflexPreTuningPaths = @($badReflexPreTemplatePaths | Where-Object { $_ -notlike 'SCRIPTS/BadReflex/bands/backdrop-undertone-lock_*' })
$badReflexPreBackdropPaths = @($badReflexPreTemplatePaths | Where-Object { $_ -notlike 'SCRIPTS/BadReflex/bands/backdrop-*' })
$badReflexPreMenuStripedPaths = @($badReflexPreBackdropPaths | Where-Object { $_ -notin $badReflexMenuPaths })
$badReflexPreLocaleStripedPaths = @($badReflexPreMenuStripedPaths | Where-Object { $_ -notin $badReflexLocalePaths })
$badReflexStoryStripedPaths = @($badReflexPreLocalePaths | Where-Object { $_ -ne $badReflexLauncherPath }) +
    $badReflexStoryBandPaths + $badReflexLauncherPath
$badReflexPreAuthPaths = @($badReflexStoryStripedPaths | Where-Object { $_ -notin $badReflexSavePaths })
$badReflexBandedPaths = @($badReflexPreAuthPaths | Where-Object { $_ -notin $badReflexSafetyPaths })

function Get-BadReflexBitmapLayout(
    [byte[]]$Header, [long]$Length, [int]$Width, [int]$Height, [string]$Path, [switch]$GeneratedBand
) {
    if ($Header.Length -lt 54 -or [BitConverter]::ToUInt16($Header, 0) -ne 0x4D42 -or
        [BitConverter]::ToInt32($Header, 18) -ne $Width -or
        [Math]::Abs([long][BitConverter]::ToInt32($Header, 22)) -ne $Height -or
        [BitConverter]::ToUInt16($Header, 26) -ne 1 -or [BitConverter]::ToUInt16($Header, 28) -ne 24 -or
        [BitConverter]::ToUInt32($Header, 30) -ne 0) {
        throw "Expected an uncompressed $($Width)x$Height 24-bit bitmap: $Path"
    }
    $offset = [BitConverter]::ToUInt32($Header, 10)
    $dibSize = [BitConverter]::ToUInt32($Header, 14)
    $signedHeight = [BitConverter]::ToInt32($Header, 22)
    $rowBytes = (3 * $Width + 3) -band (-bnot 3)
    $pixelBytes = $rowBytes * $Height
    if ($dibSize -lt 40 -or $offset -lt ($dibSize + 14) -or $offset -gt ($Length - $pixelBytes)) {
        throw "Invalid bitmap pixel data: $Path"
    }
    if ($GeneratedBand -and ($dibSize -ne 40 -or $offset -ne 54 -or $signedHeight -ne $Height -or
            $Length -ne (54 + $pixelBytes) -or [BitConverter]::ToUInt32($Header, 2) -ne $Length -or
            [BitConverter]::ToUInt32($Header, 34) -ne $pixelBytes)) {
        throw "Invalid generated bitmap band: $Path"
    }
    [pscustomobject]@{ Offset = $offset; RowBytes = $rowBytes; BottomUp = $signedHeight -gt 0 }
}

function Get-BadReflexHash([IO.Stream]$Stream) {
    $sha = [Security.Cryptography.SHA256]::Create()
    try { [BitConverter]::ToString($sha.ComputeHash($Stream)).Replace('-', '') }
    finally { $sha.Dispose() }
}

function Get-BadReflexFileHash([string]$Path) {
    $stream = [IO.File]::OpenRead($Path)
    try { Get-BadReflexHash $stream }
    finally { $stream.Dispose() }
}

function Get-BadReflexEntryHash($Entry) {
    $stream = $Entry.Open()
    try { Get-BadReflexHash $stream }
    finally { $stream.Dispose() }
}

function Save-BadReflexTemplateArchive([string]$Destination) {
    if ($PSVersionTable.PSEdition -eq 'Desktop') { Add-Type -AssemblyName System.Net.Http }
    $client = [Net.Http.HttpClient]::new()
    try {
        $client.Timeout = [TimeSpan]::FromSeconds(30)
        $client.MaxResponseContentBufferSize = 1MB
        $client.DefaultRequestHeaders.CacheControl = [Net.Http.Headers.CacheControlHeaderValue]::new()
        $client.DefaultRequestHeaders.CacheControl.NoCache = $true
        $bytes = $client.GetByteArrayAsync($badReflexTemplateUrl).GetAwaiter().GetResult()
        [IO.File]::WriteAllBytes($Destination, $bytes)
    } catch {
        throw "Could not fetch the shared EdgeTX Games template from $badReflexTemplateUrl. $($_.Exception.Message) For an unpublished or offline template, rerun with -TemplateZip <path>."
    } finally { $client.Dispose() }
}

function Get-BadReflexTemplateItems($Archive) {
    foreach ($path in $badReflexTemplatePaths) {
        $entries = @($Archive.Entries | Where-Object FullName -CEQ $path)
        if ($entries.Count -ne 1 -or $entries[0].Length -lt 1 -or $entries[0].Length -gt 256KB) {
            throw "Missing, duplicate, or invalid entry in the shared EdgeTX Games ZIP: $path"
        }
        $entry = $entries[0]
        [pscustomobject]@{ Path = $path; Entry = $entry; Hash = Get-BadReflexEntryHash $entry }
    }
}

function Get-BadReflexItems($Archive, [switch]$RequireCurrent) {
    $count = $Archive.Entries.Count
    $baseWithNotices = $badReflexNoticePaths + $badReflexBasePaths
    if ($count -eq ($badReflexCurrentPaths.Count + $badReflexNoticePaths.Count)) {
        $paths = $badReflexNoticePaths + $badReflexCurrentPaths
    } elseif ($RequireCurrent) {
        throw 'The current Bad Reflex ZIP requires the shared radio template, menu, languages, audio, artwork, safety checks, and verified saves.'
    } elseif ($count -eq ($badReflexPreFullTemplatePaths.Count + $badReflexNoticePaths.Count)) {
        $paths = $badReflexNoticePaths + $badReflexPreFullTemplatePaths
    } elseif ($count -eq ($badReflexPreUkrainianPaths.Count + $badReflexNoticePaths.Count)) {
        $paths = $badReflexNoticePaths + $badReflexPreUkrainianPaths
    } elseif ($count -eq ($badReflexPreTemplatePaths.Count + $badReflexNoticePaths.Count)) {
        $paths = $badReflexNoticePaths + $badReflexPreTemplatePaths
    } elseif ($count -eq ($badReflexPreTuningPaths.Count + $badReflexNoticePaths.Count)) {
        $paths = $badReflexNoticePaths + $badReflexPreTuningPaths
    } elseif ($count -eq ($badReflexPreBackdropPaths.Count + $badReflexNoticePaths.Count)) {
        $paths = $badReflexNoticePaths + $badReflexPreBackdropPaths
    } elseif ($count -eq ($badReflexPreMenuStripedPaths.Count + $badReflexNoticePaths.Count)) {
        $paths = $badReflexNoticePaths + $badReflexPreMenuStripedPaths
    } elseif ($count -eq ($badReflexPreLocaleStripedPaths.Count + $badReflexNoticePaths.Count)) {
        $paths = $badReflexNoticePaths + $badReflexPreLocaleStripedPaths
    } elseif ($count -eq ($badReflexStoryStripedPaths.Count + $badReflexNoticePaths.Count)) {
        $paths = $badReflexNoticePaths + $badReflexStoryStripedPaths
    } elseif ($count -eq ($badReflexPreAuthPaths.Count + $badReflexNoticePaths.Count)) {
        $paths = $badReflexNoticePaths + $badReflexPreAuthPaths
    } elseif ($count -eq ($badReflexBandedPaths.Count + $badReflexNoticePaths.Count)) {
        $paths = $badReflexNoticePaths + $badReflexBandedPaths
    } elseif ($count -eq ($badReflexPreviousPaths.Count + $badReflexNoticePaths.Count)) {
        $paths = $badReflexNoticePaths + $badReflexPreviousPaths
    } elseif ($count -eq ($badReflexUnabridgedPaths.Count + $badReflexNoticePaths.Count)) {
        $paths = $badReflexNoticePaths + $badReflexUnabridgedPaths
    } elseif ($count -eq ($badReflexFirstChapterPaths.Count + $badReflexNoticePaths.Count)) {
        $paths = $badReflexNoticePaths + $badReflexFirstChapterPaths
    } elseif ($count -eq $baseWithNotices.Count) {
        $paths = $baseWithNotices
    } elseif ($count -eq ($baseWithNotices.Count + $badReflexVoicePaths.Count)) {
        # The previous voices-only and legacy speech layouts have equal entry counts.
        $paths = if ($Archive.GetEntry($badReflexVoicePaths[0])) {
            $baseWithNotices + $badReflexVoicePaths
        } else {
            $baseWithNotices + $badReflexSpeechPaths
        }
    } elseif ($count -eq $badReflexLegacyPaths.Count) {
        $paths = $badReflexLegacyPaths
    } else {
        throw 'Unexpected Bad Reflex ZIP layout.'
    }
    foreach ($path in $paths) {
        $entry = $Archive.GetEntry($path)
        $limit = if ($path.EndsWith('.bmp')) { 512KB } else { 256KB }
        if (!$entry -or $entry.Length -lt 1 -or $entry.Length -gt $limit) {
            throw "Missing or invalid ZIP entry: $path"
        }
        $band = $badReflexBandSpecs[$path]
        if ($band -or $path -eq $badReflexWardenPath -or $path -eq $badReflexChapterMenuPath) {
            $size = if ($band) { $band }
                elseif ($path -eq $badReflexChapterMenuPath) { @{ Width = 136; Height = 176 } }
                else { $badReflexBandPanels['quiet-warden.bmp'] }
            $reader = [IO.BinaryReader]::new($entry.Open())
            try { $header = $reader.ReadBytes(54) }
            finally { $reader.Dispose() }
            [void](Get-BadReflexBitmapLayout $header $entry.Length $size.Width $size.Height $path -GeneratedBand:([bool]$band))
        }
        [pscustomobject]@{ Path = $path; Entry = $entry; Hash = Get-BadReflexEntryHash $entry }
    }
}

function Move-BadReflexFile([string]$Source, [string]$Destination) {
    if ($PSVersionTable.PSEdition -eq 'Desktop') {
        [Microsoft.VisualBasic.FileIO.FileSystem]::MoveFile($Source, $Destination, $true)
    } else {
        [IO.File]::Move($Source, $Destination, $true)
    }
}

if ($PSVersionTable.PSEdition -eq 'Desktop') {
    Add-Type -AssemblyName System.IO.Compression.FileSystem, Microsoft.VisualBasic
}
