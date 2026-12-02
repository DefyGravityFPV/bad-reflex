[CmdletBinding()]
param(
    [ValidateSet('DEPLOY', 'BUILD', 'PLAYTEST')]
    [string] $Caption = 'DEPLOY'
)

$width = 76
$title = @(
    '####   ###  ####     ####  ##### ##### ##    ##### ## ##'
    '## ## ## ## ## ##    ## ## ##    ##    ##    ##    ## ##'
    '## ## ## ## ## ##    ## ## ##    ##    ##    ##     ### '
    '####  ##### ## ##    ####  ####  ####  ##    ####    #  '
    '## ## ## ## ## ##    ## #  ##    ##    ##    ##     ### '
    '## ## ## ## ## ##    ## ## ##    ##    ##    ##    ## ##'
    '####  ## ## ####     ## ## ##### ##    ##### ##### ## ##'
)
$captionText = '[ ' + $Caption.ToUpperInvariant() + ' ]'
$frame = '+' + ('-' * ($width - 2)) + '+'
$blank = '|' + (' ' * ($width - 2)) + '|'
$lines = @($frame, $blank) + @(
    foreach ($row in $title + @('', $captionText, '')) {
        $padding = $width - 2 - $row.Length
        $left = [int][Math]::Floor($padding / 2)
        '|' + (' ' * $left) + $row + (' ' * ($padding - $left)) + '|'
    }
) + @($frame)

$useColor = -not [Console]::IsOutputRedirected -and $null -eq $env:NO_COLOR -and $env:TERM -ne 'dumb'
if ($useColor) {
    # PowerShell stream redirects do not change the console's stdout handle.
    foreach ($call in Get-PSCallStack) {
        $invocation = $call.InvocationInfo
        if ([string]::IsNullOrWhiteSpace($invocation.Statement)) {
            continue
        }
        $statement = [System.Management.Automation.Language.Parser]::ParseInput(
            $invocation.Statement, [ref]$null, [ref]$null
        )
        $redirect = $statement.Find({
            param($node)
            $node -is [System.Management.Automation.Language.RedirectionAst] -and
                $node.FromStream -in 'Output', 'All'
        }, $false)
        if ($redirect -or $invocation.PipelinePosition -lt $invocation.PipelineLength) {
            $useColor = $false
            break
        }
    }
}

if (-not $useColor) {
    $lines
    return
}

$trueColor = $Host.UI.PSObject.Properties['SupportsVirtualTerminal'] -and
    $Host.UI.SupportsVirtualTerminal -and
    ($env:OS -eq 'Windows_NT' -or $env:COLORTERM -in 'truecolor', '24bit' -or $env:TERM -match '-direct$')
$escape = [char]27
$palette = @(
    @(255, 240, 201), # FFF0C9, cream
    @(249, 183, 90),  # F9B75A, brass
    @(255, 104, 79)   # FF684F, vermilion
)
$consolePalette = @('White', 'Yellow', 'Red')

$rowWeight = 2.5 # Account for terminal cells being taller than they are wide.
$span = ($width - 1) + $rowWeight * ($lines.Count - 1)
for ($row = 0; $row -lt $lines.Count; $row++) {
    $line = $lines[$row]
    $segment = [System.Text.StringBuilder]::new()
    $foreground = $null
    for ($column = 0; $column -lt $width; $column++) {
        $character = $line[$column]
        if ($character -eq ' ') {
            [void]$segment.Append($character)
            continue
        }

        $position = ($column + $rowWeight * $row) / $span * ($palette.Count - 1)
        if ($trueColor) {
            $stop = [Math]::Min([int][Math]::Floor($position), $palette.Count - 2)
            $fraction = $position - $stop
            $rgb = for ($channel = 0; $channel -lt 3; $channel++) {
                $start = $palette[$stop][$channel]
                $end = $palette[$stop + 1][$channel]
                [int][Math]::Round($start + $fraction * ($end - $start))
            }
            [void]$segment.Append("${escape}[38;2;$($rgb -join ';')m")
        }
        else {
            $closest = $consolePalette[[int][Math]::Round($position)]
            if ($null -ne $foreground -and $closest -ne $foreground) {
                Write-Host $segment.ToString() -NoNewline -ForegroundColor $foreground
                [void]$segment.Clear()
            }
            $foreground = $closest
        }
        [void]$segment.Append($character)
    }
    if ($trueColor) {
        [void]$segment.Append("${escape}[0m")
        Write-Host $segment.ToString()
    }
    else {
        # Write-Host restores the previous console color after each segment.
        Write-Host $segment.ToString() -ForegroundColor $foreground
    }
}
