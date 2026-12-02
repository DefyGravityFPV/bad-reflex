#requires -Version 5.1
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$catalogs = Join-Path $project 'sd/SCRIPTS/BadReflex/locales'
$utf8 = [Text.UTF8Encoding]::new($false, $true)
$stringLiteral = '"(?:[^"\\\x00-\x1f]|\\["\\bfnrt])*"'
$assignment = '^\s*\[(' + $stringLiteral + ')\]\s*=\s*(' + $stringLiteral + '),\s*$'

foreach ($source in Get-ChildItem -LiteralPath $catalogs -Filter '*.lua' | Sort-Object Name) {
    $entries = [Collections.Generic.SortedDictionary[string, object]]::new([StringComparer]::Ordinal)
    $state = 'opening'
    $length = 0
    foreach ($line in [IO.File]::ReadLines($source.FullName, $utf8)) {
        if ($line -match '^\s*(--.*)?$') { continue }
        if ($state -eq 'opening' -and $line -cmatch '^\s*return\s*\{\s*$') {
            $state = 'entries'
            continue
        }
        if ($state -eq 'entries' -and $line -match '^\s*\}\s*$') {
            $state = 'closed'
            continue
        }
        if ($state -ne 'entries' -or $line -notmatch $assignment) {
            throw "Unsupported catalog syntax in $($source.Name): $line"
        }
        $entry = ConvertFrom-Json -InputObject ('{"key":' + $Matches[1] + ',"value":' + $Matches[2] + '}')
        $key = $utf8.GetBytes([string]$entry.key)
        $value = $utf8.GetBytes([string]$entry.value)
        if ($key.Length -lt 1 -or $key.Length -gt 255 -or $value.Length -lt 1) {
            throw "Invalid phrase length in $($source.Name): $($entry.key)"
        }

        $placeholders = [regex]::Matches($entry.key, '\{\d\}').Value | Sort-Object -Unique
        $printf = [regex]::Matches($entry.key, '%(?:0\d+)?[ds]').Count
        if ($printf) { $placeholders = 1..$printf | ForEach-Object { "{$_}" } }
        $translated = [regex]::Matches($entry.value, '\{\d\}').Value | Sort-Object -Unique
        if (($placeholders -join ' ') -cne ($translated -join ' ')) {
            throw "Placeholder mismatch in $($source.Name): $($entry.key)"
        }

        # Hex preserves byte order independently of PowerShell's current culture.
        $sortableKey = [BitConverter]::ToString($key)
        if ($entries.ContainsKey($sortableKey)) { throw "Duplicate key in $($source.Name): $($entry.key)" }
        $entries.Add($sortableKey, @{ Key = $key; Value = $value })
        $length += 1 + $key.Length + $value.Length
    }
    if ($state -ne 'closed' -or $entries.Count -lt 1 -or $entries.Count -gt 1024 -or $length -gt 65535) {
        throw "$($source.Name) is empty, unterminated, or too large for BRL1."
    }

    $buffer = [IO.MemoryStream]::new()
    $binary = [IO.BinaryWriter]::new($buffer)
    try {
        $binary.Write([Text.Encoding]::ASCII.GetBytes('BRL1'))
        $binary.Write([uint16]$entries.Count)
        $binary.Write([uint16]$length)
        $offset = 0
        foreach ($entry in $entries.Values) {
            $binary.Write([uint16]$offset)
            $offset += 1 + $entry.Key.Length + $entry.Value.Length
        }
        $binary.Write([uint16]$offset)
        foreach ($entry in $entries.Values) {
            $binary.Write([byte]$entry.Key.Length)
            $binary.Write([byte[]]$entry.Key)
            $binary.Write([byte[]]$entry.Value)
        }
        $destination = [IO.Path]::ChangeExtension($source.FullName, '.brl')
        [IO.File]::WriteAllBytes($destination, $buffer.ToArray())
        Write-Output "$($source.BaseName): $($entries.Count) entries, $($buffer.Length) bytes"
    } finally {
        $binary.Dispose()
    }
}
