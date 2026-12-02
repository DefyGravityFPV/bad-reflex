# Generate standard 24-bit BMP bands without altering the project artwork.
function Get-BadReflexStoryBands([string]$SourceRoot) {
    foreach ($panel in $badReflexBandPanels.Keys) {
        $path = Join-Path $SourceRoot "SCRIPTS/BadReflex/$panel"
        $source = [IO.File]::ReadAllBytes($path)
        $size = $badReflexBandPanels[$panel]
        $layout = Get-BadReflexBitmapLayout $source $source.Length $size.Width $size.Height $path

        for ($top = 0; $top -lt $size.Height; $top += $badReflexBandStride) {
            $bandPath = Get-BadReflexBandPath $panel $top
            $height = $badReflexBandSpecs[$bandPath].Height
            $pixelBytes = $layout.RowBytes * $height
            $bytes = [byte[]]::new(54 + $pixelBytes)
            $writer = [IO.BinaryWriter]::new([IO.MemoryStream]::new($bytes))
            try {
                $writer.Write([uint16]0x4D42)
                $writer.Write([uint32]$bytes.Length)
                $writer.Write([uint32]0)
                $writer.Write([uint32]54)
                $writer.Write([uint32]40)
                $writer.Write([int]$size.Width)
                $writer.Write([int]$height)
                $writer.Write([uint16]1)
                $writer.Write([uint16]24)
                $writer.Write([uint32]0)
                $writer.Write([uint32]$pixelBytes)
            } finally {
                $writer.Dispose()
            }
            for ($row = 0; $row -lt $height; $row++) {
                $y = $top + $row
                $sourceRow = if ($layout.BottomUp) { $size.Height - 1 - $y } else { $y }
                [Array]::Copy($source, ($layout.Offset + $layout.RowBytes * $sourceRow), $bytes,
                    (54 + $layout.RowBytes * ($height - 1 - $row)), $layout.RowBytes)
            }
            [pscustomobject]@{ Path = $bandPath; Bytes = $bytes }
        }
    }
}
