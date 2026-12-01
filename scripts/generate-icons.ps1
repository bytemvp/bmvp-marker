param(
    [string]$PreviewOut = ""
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$Root = Split-Path -Parent $PSScriptRoot
$IconsDir = Join-Path $Root "src-tauri\icons"
New-Item -ItemType Directory -Force -Path $IconsDir | Out-Null

function New-RoundedRectPath {
    param([float]$X, [float]$Y, [float]$W, [float]$H, [float]$R)
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $R * 2.0
    $path.AddArc($X, $Y, $d, $d, 180, 90)
    $path.AddArc($X + $W - $d, $Y, $d, $d, 270, 90)
    $path.AddArc($X + $W - $d, $Y + $H - $d, $d, $d, 0, 90)
    $path.AddArc($X, $Y + $H - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    return $path
}

function New-BracketPath {
    param([float]$CornerX, [float]$CornerY, [float]$Dx, [float]$Dy, [float]$Arm, [float]$Rad)
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $xEnd1 = $CornerX + $Dx * $Arm
    $yEnd2 = $CornerY + $Dy * $Arm
    $xArc = $CornerX + $Dx * $Rad
    $yArc = $CornerY + $Dy * $Rad

    $pStart = New-Object System.Drawing.PointF($CornerX, $yEnd2)
    $pTurn1 = New-Object System.Drawing.PointF($CornerX, $yArc)
    $pTurn2 = New-Object System.Drawing.PointF($xArc, $CornerY)
    $pEnd = New-Object System.Drawing.PointF($xEnd1, $CornerY)

    $path.AddLine($pStart, $pTurn1)
    $path.AddBezier(
        $pTurn1,
        (New-Object System.Drawing.PointF($CornerX, $CornerY)),
        (New-Object System.Drawing.PointF($CornerX, $CornerY)),
        $pTurn2
    )
    $path.AddLine($pTurn2, $pEnd)
    return $path
}

function Render-IconMaster {
    param([bool]$SmallVariant)

    $S = 2048.0
    $bmp = New-Object System.Drawing.Bitmap(2048, 2048, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    $g.Clear([System.Drawing.Color]::Transparent)

    $scale = 2.0 # 1024 -> 2048 coordinate space
    $pad = if ($SmallVariant) { 36.0 * $scale } else { 48.0 * $scale }
    $boxW = $S - $pad * 2.0
    $radius = if ($SmallVariant) { 235.0 * $scale } else { 220.0 * $scale }

    # 1. Squircle dark gradient base
    $bgPath = New-RoundedRectPath -X $pad -Y $pad -W $boxW -H $boxW -R $radius
    $bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.PointF(120, 80)),
        (New-Object System.Drawing.PointF(1920, 1960)),
        [System.Drawing.Color]::FromArgb(255, 11, 17, 32),
        [System.Drawing.Color]::FromArgb(255, 24, 36, 66)
    )
    $g.FillPath($bgBrush, $bgPath)

    # Subtle ambient cyan highlight glow (large soft falloff so edge never clips)
    $glowPath = New-Object System.Drawing.Drawing2D.GraphicsPath
    $glowPath.AddEllipse([float](-400), [float](-450), [float]2600, [float]2600)
    $pgb = New-Object System.Drawing.Drawing2D.PathGradientBrush($glowPath)
    $pgb.CenterPoint = New-Object System.Drawing.PointF(580, 440)
    $pgb.CenterColor = [System.Drawing.Color]::FromArgb(44, 56, 189, 248)
    $pgb.SurroundColors = @([System.Drawing.Color]::FromArgb(0, 56, 189, 248))
    $g.SetClip($bgPath)
    $g.FillRectangle($pgb, 0, 0, 2048, 2048)
    $g.ResetClip()

    # Subtle cyan/slate glass rim
    $rimInset = $pad + 6.0 * $scale
    $rimPath = New-RoundedRectPath -X $rimInset -Y $rimInset -W ($S - $rimInset * 2.0) -H ($S - $rimInset * 2.0) -R ($radius - 6.0 * $scale)
    $rimBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.PointF(160, 160)),
        (New-Object System.Drawing.PointF(1880, 1880)),
        [System.Drawing.Color]::FromArgb(170, 56, 189, 248),
        [System.Drawing.Color]::FromArgb(115, 14, 165, 233)
    )
    $rimW = if ($SmallVariant) { 18.0 * $scale } else { 12.0 * $scale }
    $rimPen = New-Object System.Drawing.Pen($rimBrush, [float]$rimW)
    $g.DrawPath($rimPen, $rimPath)

    # 2. Viewfinder corner brackets (#38BDF8 -> #0EA5E9)
    $margin = if ($SmallVariant) { 166.0 * $scale } else { 192.0 * $scale }
    $far = $S - $margin
    $arm = if ($SmallVariant) { 170.0 * $scale } else { 152.0 * $scale }
    $cRad = if ($SmallVariant) { 64.0 * $scale } else { 56.0 * $scale }
    $fWidth = if ($SmallVariant) { 66.0 * $scale } else { 44.0 * $scale }

    $frameBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.PointF($margin, $margin)),
        (New-Object System.Drawing.PointF($far, $far)),
        [System.Drawing.Color]::FromArgb(255, 56, 189, 248),
        [System.Drawing.Color]::FromArgb(255, 14, 165, 233)
    )
    $framePen = New-Object System.Drawing.Pen($frameBrush, [float]$fWidth)
    $framePen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $framePen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $framePen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round

    $corners = @(
        @($margin, $margin, 1.0, 1.0),
        @($far, $margin, -1.0, 1.0),
        @($margin, $far, 1.0, -1.0),
        @($far, $far, -1.0, -1.0)
    )
    foreach ($c in $corners) {
        $bp = New-BracketPath -CornerX $c[0] -CornerY $c[1] -Dx $c[2] -Dy $c[3] -Arm $arm -Rad $cRad
        $g.DrawPath($framePen, $bp)
        $bp.Dispose()
    }

    # 3. Live Emerald Status Dot (cleanly tucked into top-right viewfinder with breathing room)
    $dotX = if ($SmallVariant) { 746.0 * $scale } else { 754.0 * $scale }
    $dotY = if ($SmallVariant) { 264.0 * $scale } else { 258.0 * $scale }
    $dotR = if ($SmallVariant) { 50.0 * $scale } else { 36.0 * $scale }
    $haloR = $dotR * 1.55
    $haloBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(62, 16, 185, 129))
    $g.FillEllipse($haloBrush, [float]($dotX - $haloR), [float]($dotY - $haloR), [float]($haloR * 2.0), [float]($haloR * 2.0))
    $dotBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 16, 185, 129))
    $g.FillEllipse($dotBrush, [float]($dotX - $dotR), [float]($dotY - $dotR), [float]($dotR * 2.0), [float]($dotR * 2.0))
    if (-not $SmallVariant) {
        $specR = 12.0 * $scale
        $specBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(215, 167, 243, 208))
        $g.FillEllipse($specBrush, [float]($dotX - 10.0 * $scale - $specR), [float]($dotY - 10.0 * $scale - $specR), [float]($specR * 2.0), [float]($specR * 2.0))
        $specBrush.Dispose()
    }

    # 4. Geometric "M" Luminous Marker Stroke
    $mPath = New-Object System.Drawing.Drawing2D.GraphicsPath
    $mPoints = @(
        (New-Object System.Drawing.PointF((298.0 * $scale), (708.0 * $scale))),
        (New-Object System.Drawing.PointF((298.0 * $scale), (398.0 * $scale))),
        (New-Object System.Drawing.PointF((512.0 * $scale), (610.0 * $scale))),
        (New-Object System.Drawing.PointF((726.0 * $scale), (398.0 * $scale))),
        (New-Object System.Drawing.PointF((726.0 * $scale), (708.0 * $scale)))
    )
    $mPath.AddLines($mPoints)

    $mGlowW = if ($SmallVariant) { 142.0 * $scale } else { 112.0 * $scale }
    $mGlowPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(64, 249, 115, 22), [float]$mGlowW)
    $mGlowPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $mGlowPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $mGlowPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $g.DrawPath($mGlowPen, $mPath)

    $mBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.PointF((210.0 * $scale), (780.0 * $scale))),
        (New-Object System.Drawing.PointF((820.0 * $scale), (310.0 * $scale))),
        [System.Drawing.Color]::FromArgb(255, 239, 68, 68),
        [System.Drawing.Color]::FromArgb(255, 251, 191, 36)
    )
    $mBrush.WrapMode = [System.Drawing.Drawing2D.WrapMode]::TileFlipXY
    $mStrokeW = if ($SmallVariant) { 106.0 * $scale } else { 76.0 * $scale }
    $mPen = New-Object System.Drawing.Pen($mBrush, [float]$mStrokeW)
    $mPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $mPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $mPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $g.DrawPath($mPen, $mPath)

    if (-not $SmallVariant) {
        $corePen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(84, 255, 247, 237), [float](18.0 * $scale))
        $corePen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
        $corePen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
        $corePen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
        $g.DrawPath($corePen, $mPath)
        $corePen.Dispose()

        $barPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(115, 56, 189, 248), [float](22.0 * $scale))
        $barPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
        $barPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
        $g.DrawLine($barPen, [float](372.0 * $scale), [float](764.0 * $scale), [float](652.0 * $scale), [float](764.0 * $scale))
        $barPen.Dispose()
    }

    $mPen.Dispose(); $mBrush.Dispose(); $mGlowPen.Dispose(); $mPath.Dispose()
    $dotBrush.Dispose(); $haloBrush.Dispose()
    $framePen.Dispose(); $frameBrush.Dispose()
    $rimPen.Dispose(); $rimBrush.Dispose(); $rimPath.Dispose()
    $pgb.Dispose(); $glowPath.Dispose(); $bgBrush.Dispose(); $bgPath.Dispose()
    $g.Dispose()
    return $bmp
}

function Resize-ToPngBytes {
    param([System.Drawing.Bitmap]$Src, [int]$Size)
    $dst = New-Object System.Drawing.Bitmap($Size, $Size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($dst)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    $g.Clear([System.Drawing.Color]::Transparent)
    $g.DrawImage($Src, 0, 0, $Size, $Size)
    $g.Dispose()

    $ms = New-Object System.IO.MemoryStream
    $dst.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
    $dst.Dispose()
    return $ms.ToArray()
}

function Resize-ToDibIcoBytes {
    param([System.Drawing.Bitmap]$Src, [int]$Size)
    $dst = New-Object System.Drawing.Bitmap($Size, $Size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($dst)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    $g.Clear([System.Drawing.Color]::Transparent)
    $g.DrawImage($Src, 0, 0, $Size, $Size)
    $g.Dispose()

    $rect = New-Object System.Drawing.Rectangle(0, 0, $Size, $Size)
    $bd = $dst.LockBits($rect, [System.Drawing.Imaging.ImageLockMode]::ReadOnly, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $rawLen = [Math]::Abs($bd.Stride) * $Size
    $raw = New-Object byte[] $rawLen
    [System.Runtime.InteropServices.Marshal]::Copy($bd.Scan0, $raw, 0, $rawLen)
    $stride = $bd.Stride
    $dst.UnlockBits($bd)
    $dst.Dispose()

    $andRowBytes = [int]([Math]::Ceiling($Size / 32.0) * 4)
    $xorSize = $Size * $Size * 4
    $andSize = $andRowBytes * $Size

    $ms = New-Object System.IO.MemoryStream
    $bw = New-Object System.IO.BinaryWriter($ms)
    # BITMAPINFOHEADER (40 bytes)
    $bw.Write([uint32]40)                 # biSize
    $bw.Write([int32]$Size)               # biWidth
    $bw.Write([int32]($Size * 2))         # biHeight (XOR + AND)
    $bw.Write([uint16]1)                  # biPlanes
    $bw.Write([uint16]32)                 # biBitCount
    $bw.Write([uint32]0)                  # biCompression = BI_RGB
    $bw.Write([uint32]($xorSize + $andSize)) # biSizeImage
    $bw.Write([int32]0)                   # biXPelsPerMeter
    $bw.Write([int32]0)                   # biYPelsPerMeter
    $bw.Write([uint32]0)                  # biClrUsed
    $bw.Write([uint32]0)                  # biClrImportant

    # Bottom-up 32-bit BGRA XOR mask
    $rowBytes = $Size * 4
    for ($y = $Size - 1; $y -ge 0; $y--) {
        $srcOffset = $y * $stride
        $bw.Write($raw, $srcOffset, $rowBytes)
    }

    # Bottom-up 1-bit AND mask (set bit = transparent where alpha == 0)
    $andRow = New-Object byte[] $andRowBytes
    for ($y = $Size - 1; $y -ge 0; $y--) {
        [Array]::Clear($andRow, 0, $andRowBytes)
        $rowStart = $y * $stride
        for ($x = 0; $x -lt $Size; $x++) {
            $alpha = $raw[$rowStart + $x * 4 + 3]
            if ($alpha -eq 0) {
                $byteIdx = [int][Math]::Floor($x / 8)
                $bitMask = [byte](1 -shl (7 - ($x % 8)))
                $andRow[$byteIdx] = $andRow[$byteIdx] -bor $bitMask
            }
        }
        $bw.Write($andRow, 0, $andRowBytes)
    }

    $bw.Flush()
    $out = $ms.ToArray()
    $bw.Dispose(); $ms.Dispose()
    return $out
}

$masterFull = Render-IconMaster -SmallVariant $false
$masterSmall = Render-IconMaster -SmallVariant $true

$pngMap = @{}
foreach ($sz in @(16, 24, 32)) {
    $pngMap[$sz] = Resize-ToPngBytes -Src $masterSmall -Size $sz
}
foreach ($sz in @(48, 64, 128, 256, 512)) {
    $pngMap[$sz] = Resize-ToPngBytes -Src $masterFull -Size $sz
}

[System.IO.File]::WriteAllBytes((Join-Path $IconsDir "32x32.png"), $pngMap[32])
[System.IO.File]::WriteAllBytes((Join-Path $IconsDir "128x128.png"), $pngMap[128])
[System.IO.File]::WriteAllBytes((Join-Path $IconsDir "128x128@2x.png"), $pngMap[256])
[System.IO.File]::WriteAllBytes((Join-Path $IconsDir "icon.png"), $pngMap[512])

# Build 7-layer hybrid ICO: 16-128px as uncompressed 32-bit BGRA DIB + 256px as PNG
$icoPayloadMap = @{}
foreach ($sz in @(16, 24, 32)) {
    $icoPayloadMap[$sz] = Resize-ToDibIcoBytes -Src $masterSmall -Size $sz
}
foreach ($sz in @(48, 64, 128)) {
    $icoPayloadMap[$sz] = Resize-ToDibIcoBytes -Src $masterFull -Size $sz
}
$icoPayloadMap[256] = $pngMap[256]

$icoSizes = @(16, 24, 32, 48, 64, 128, 256)
$icoMs = New-Object System.IO.MemoryStream
$bw = New-Object System.IO.BinaryWriter($icoMs)
$bw.Write([uint16]0) # reserved
$bw.Write([uint16]1) # type = ICO
$bw.Write([uint16]$icoSizes.Count)

$offset = 6 + 16 * $icoSizes.Count
foreach ($sz in $icoSizes) {
    $bytes = $icoPayloadMap[$sz]
    $dimByte = if ($sz -ge 256) { [byte]0 } else { [byte]$sz }
    $bw.Write($dimByte)
    $bw.Write($dimByte)
    $bw.Write([byte]0) # color count
    $bw.Write([byte]0) # reserved
    $bw.Write([uint16]1) # planes
    $bw.Write([uint16]32) # bpp
    $bw.Write([uint32]$bytes.Length)
    $bw.Write([uint32]$offset)
    $offset += $bytes.Length
}
foreach ($sz in $icoSizes) {
    [byte[]]$bytes = $icoPayloadMap[$sz]
    $bw.Write($bytes, 0, $bytes.Length)
}
$bw.Flush()
[System.IO.File]::WriteAllBytes((Join-Path $IconsDir "icon.ico"), $icoMs.ToArray())
$bw.Dispose(); $icoMs.Dispose()

if (-not [string]::IsNullOrWhiteSpace($PreviewOut)) {
    $pDir = Split-Path -Parent $PreviewOut
    New-Item -ItemType Directory -Force -Path $pDir | Out-Null
    $sheet = New-Object System.Drawing.Bitmap(920, 440, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $sg = [System.Drawing.Graphics]::FromImage($sheet)
    $sg.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $sg.FillRectangle((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 24, 24, 27))), 0, 0, 460, 440)
    $sg.FillRectangle((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 241, 245, 249))), 460, 0, 460, 440)

    foreach ($halfX in @(0, 460)) {
        $sg.DrawImage($masterFull, $halfX + 28, 36, 256, 256)
        $sg.DrawImage($masterFull, $halfX + 312, 36, 64, 64)
        $sg.DrawImage($masterSmall, $halfX + 312, 124, 32, 32)
        $sg.DrawImage($masterSmall, $halfX + 364, 124, 24, 24)
        $sg.DrawImage($masterSmall, $halfX + 404, 124, 16, 16)
    }
    $sg.Dispose()
    $sheet.Save($PreviewOut, [System.Drawing.Imaging.ImageFormat]::Png)
    $sheet.Dispose()
}

$masterFull.Dispose()
$masterSmall.Dispose()
Write-Host "Icons generated successfully in $IconsDir"
