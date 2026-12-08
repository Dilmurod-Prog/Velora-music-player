Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
$windows = Join-Path $root 'assets\windows'
$tray = Join-Path $root 'assets\tray'

function New-RoundedRectanglePath([float] $size, [float] $radius) {
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $diameter = $radius * 2
    $path.AddArc(0, 0, $diameter, $diameter, 180, 90)
    $path.AddArc($size - $diameter, 0, $diameter, $diameter, 270, 90)
    $path.AddArc($size - $diameter, $size - $diameter, $diameter, $diameter, 0, 90)
    $path.AddArc(0, $size - $diameter, $diameter, $diameter, 90, 90)
    $path.CloseFigure()
    return $path
}

function New-VeloraBitmap([int] $size, [bool] $background) {
    $bitmap = [System.Drawing.Bitmap]::new(
        $size,
        $size,
        [System.Drawing.Imaging.PixelFormat]::Format32bppArgb
    )
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.Clear([System.Drawing.Color]::Transparent)

    if ($background) {
        $fill = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 17, 24, 39))
        $shape = New-RoundedRectanglePath $size ($size * 0.1875)
        $graphics.FillPath($fill, $shape)
        $shape.Dispose()
        $fill.Dispose()
    }

    $pen = [System.Drawing.Pen]::new(
        [System.Drawing.Color]::FromArgb(255, 167, 243, 208),
        [Math]::Max(2, $size * 0.047)
    )
    $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round

    $xs = @(0.2083, 0.3542, 0.5, 0.6458, 0.7917)
    $tops = @(0.2656, 0.3594, 0.4531, 0.3594, 0.2656)
    $bottoms = @(0.7344, 0.6406, 0.5469, 0.6406, 0.7344)
    for ($i = 0; $i -lt $xs.Count; $i++) {
        $graphics.DrawLine(
            $pen,
            [float]($size * $xs[$i]),
            [float]($size * $tops[$i]),
            [float]($size * $xs[$i]),
            [float]($size * $bottoms[$i])
        )
    }

    $pen.Dispose()
    $graphics.Dispose()
    return $bitmap
}

function Get-PngBytes([int] $size, [bool] $background) {
    $bitmap = New-VeloraBitmap $size $background
    $stream = [System.IO.MemoryStream]::new()
    $bitmap.Save($stream, [System.Drawing.Imaging.ImageFormat]::Png)
    $bitmap.Dispose()
    $bytes = $stream.ToArray()
    $stream.Dispose()
    return $bytes
}

$sizes = @(16, 24, 32, 48, 64, 128, 256)
$entries = foreach ($size in $sizes) {
    [PSCustomObject]@{ Size = $size; Bytes = (Get-PngBytes $size $true) }
}

$iconPath = Join-Path $windows 'sonora.ico'
$stream = [System.IO.File]::Create($iconPath)
$writer = [System.IO.BinaryWriter]::new($stream)
$writer.Write([uint16]0)
$writer.Write([uint16]1)
$writer.Write([uint16]$entries.Count)
$offset = 6 + (16 * $entries.Count)
foreach ($entry in $entries) {
    $writer.Write([byte]($(if ($entry.Size -ge 256) { 0 } else { $entry.Size })))
    $writer.Write([byte]($(if ($entry.Size -ge 256) { 0 } else { $entry.Size })))
    $writer.Write([byte]0)
    $writer.Write([byte]0)
    $writer.Write([uint16]1)
    $writer.Write([uint16]32)
    $writer.Write([uint32]$entry.Bytes.Length)
    $writer.Write([uint32]$offset)
    $offset += $entry.Bytes.Length
}
foreach ($entry in $entries) {
    $writer.Write([byte[]]$entry.Bytes)
}
$writer.Dispose()
$stream.Dispose()

[System.IO.File]::WriteAllBytes((Join-Path $tray 'sonora.png'), (Get-PngBytes 32 $true))
[System.IO.File]::WriteAllBytes((Join-Path $tray 'template-32.png'), (Get-PngBytes 32 $false))
[System.IO.File]::WriteAllBytes((Join-Path $tray 'template-64.png'), (Get-PngBytes 64 $false))

Write-Output 'Velora Windows and tray icons generated.'
