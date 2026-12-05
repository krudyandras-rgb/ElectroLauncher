$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$root = Join-Path $PSScriptRoot '..\..\packages\oneclient_app\icons'
$root = [IO.Path]::GetFullPath($root)
$sizes = @(16, 24, 32, 48, 64, 128, 256, 512)
$pngs = @{}

foreach ($size in $sizes) {
    $bitmap = [Drawing.Bitmap]::new($size, $size, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $graphics = [Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.Clear([Drawing.Color]::Transparent)
    $scale = [single]($size / 64.0)
    $rect = [Drawing.RectangleF]::new(2*$scale, 2*$scale, 60*$scale, 60*$scale)
    $radius = 17*$scale
    $path = [Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddArc($rect.X, $rect.Y, $radius, $radius, 180, 90)
    $path.AddArc($rect.Right-$radius, $rect.Y, $radius, $radius, 270, 90)
    $path.AddArc($rect.Right-$radius, $rect.Bottom-$radius, $radius, $radius, 0, 90)
    $path.AddArc($rect.X, $rect.Bottom-$radius, $radius, $radius, 90, 90)
    $path.CloseFigure()
    $brush = [Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(99,217,255))
    $background = [Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(17,23,34))
    $graphics.FillPath($background, $path)
    $points = @(
        [Drawing.PointF]::new(39*$scale,7*$scale), [Drawing.PointF]::new(16*$scale,36*$scale),
        [Drawing.PointF]::new(31*$scale,36*$scale), [Drawing.PointF]::new(26*$scale,57*$scale),
        [Drawing.PointF]::new(49*$scale,26*$scale), [Drawing.PointF]::new(34*$scale,26*$scale)
    )
    $graphics.FillPolygon($brush, $points)
    $stream = [IO.MemoryStream]::new()
    $bitmap.Save($stream, [Drawing.Imaging.ImageFormat]::Png)
    $pngs[$size] = $stream.ToArray()
    $stream.Dispose(); $graphics.Dispose(); $bitmap.Dispose(); $brush.Dispose(); $background.Dispose(); $path.Dispose()
}

foreach ($entry in @(@(32,'32x32.png'), @(64,'64x64.png'), @(128,'128x128.png'), @(256,'128x128@2x.png'), @(512,'512x512.png'))) {
    [IO.File]::WriteAllBytes((Join-Path $root $entry[1]), $pngs[$entry[0]])
}
[IO.File]::WriteAllBytes((Join-Path $root 'icon.png'), $pngs[512])
[IO.File]::WriteAllBytes((Join-Path $root 'StoreLogo.png'), $pngs[512])

$icoPath = Join-Path $root 'icon.ico'
$file = [IO.File]::Create($icoPath)
$writer = [IO.BinaryWriter]::new($file)
$icoSizes = @(16, 24, 32, 48, 64, 128, 256)
$writer.Write([UInt16]0); $writer.Write([UInt16]1); $writer.Write([UInt16]$icoSizes.Count)
$offset = 6 + 16*$icoSizes.Count
foreach ($size in $icoSizes) {
    $dimension = if ($size -eq 256) { [byte]0 } else { [byte]$size }
    $writer.Write($dimension); $writer.Write($dimension); $writer.Write([byte]0); $writer.Write([byte]0)
    $writer.Write([UInt16]1); $writer.Write([UInt16]32); $writer.Write([UInt32]$pngs[$size].Length); $writer.Write([UInt32]$offset)
    $offset += $pngs[$size].Length
}
foreach ($size in $icoSizes) { $writer.Write([byte[]]$pngs[$size]) }
$writer.Dispose(); $file.Dispose()
Write-Output "Generated Electro Launcher Windows and PNG icons in $root"
