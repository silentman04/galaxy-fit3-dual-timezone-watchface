<#
.SYNOPSIS
    Generates a 256x402 rounded-rectangle dual-timezone analog watch face PNG
    for the Samsung Galaxy Fit3 (SM-R390) via FitFace Studio.

.EXAMPLE
    .\generate_watchface.ps1 -OffsetHours 5.5 -LocalLabel "UK LOCAL" -RemoteLabel "IST +5:30" -Color green -OutPath "..\assets\gmt-plus530\fit3_green_gmt530.png"
#>
param(
    [Parameter(Mandatory = $false)]
    [double]$OffsetHours = 5.5,

    [Parameter(Mandatory = $false)]
    [string]$LocalLabel = "UK LOCAL",

    [Parameter(Mandatory = $false)]
    [string]$RemoteLabel = "IST +5:30",

    [Parameter(Mandatory = $false)]
    [ValidateSet("amber", "green", "red", "blue")]
    [string]$Color = "green",

    [Parameter(Mandatory = $false)]
    [string]$OutPath = ".\watchface.png"
)

Add-Type -AssemblyName System.Drawing

function Get-SuperellipsePoint {
    param(
        [double]$Cx, [double]$Cy,
        [double]$A, [double]$B,
        [double]$P, [double]$AngleDeg
    )
    $rad = $AngleDeg * [Math]::PI / 180.0
    $dx = [Math]::Sin($rad)
    $dy = -[Math]::Cos($rad)
    $termA = [Math]::Pow([Math]::Abs($dx) / $A, $P)
    $termB = [Math]::Pow([Math]::Abs($dy) / $B, $P)
    $r = [Math]::Pow($termA + $termB, -1.0 / $P)
    return @{
        X  = [float]($Cx + $r * $dx)
        Y  = [float]($Cy + $r * $dy)
        Dx = $dx
        Dy = $dy
    }
}

function Draw-Superellipse {
    param(
        [System.Drawing.Graphics]$G,
        [System.Drawing.Pen]$Pen,
        [double]$Cx, [double]$Cy,
        [double]$A, [double]$B,
        [double]$P
    )
    $pts = New-Object System.Collections.Generic.List[System.Drawing.PointF]
    for ($deg = 0; $deg -lt 360; $deg += 2) {
        $pt = Get-SuperellipsePoint -Cx $Cx -Cy $Cy -A $A -B $B -P $P -AngleDeg $deg
        $pts.Add([System.Drawing.PointF]::new($pt.X, $pt.Y))
    }
    $G.DrawPolygon($Pen, $pts.ToArray())
}

$palette = @{
    "amber" = @(255, 170, 20)
    "green" = @(74, 235, 135)
    "red"   = @(255, 105, 105)
    "blue"  = @(56, 195, 255)
}
$rgb = $palette[$Color]

$w = 256
$h = 402
$cx = 128.0
$cy = 196.0
$p = 3.2

$bmp = New-Object System.Drawing.Bitmap($w, $h, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$g.Clear([System.Drawing.Color]::Black)

$accent = [System.Drawing.Color]::FromArgb(255, $rgb[0], $rgb[1], $rgb[2])
$accentSoft = [System.Drawing.Color]::FromArgb(95, $rgb[0], $rgb[1], $rgb[2])

$outerPen = New-Object System.Drawing.Pen($accentSoft, 1.5)
Draw-Superellipse -G $g -Pen $outerPen -Cx $cx -Cy $cy -A 123.0 -B 171.0 -P $p

$divPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(165, 130, 130, 130), 1.4)
Draw-Superellipse -G $g -Pen $divPen -Cx $cx -Cy $cy -A 93.0 -B 132.0 -P $p

$majorTickPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(245, 240, 240, 240), 2.2)
$minorTickPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(150, 135, 135, 135), 1.2)
for ($i = 0; $i -lt 60; $i++) {
    $deg = $i * 6.0
    $isMajor = ($i % 5 -eq 0)
    $ptOuter = Get-SuperellipsePoint -Cx $cx -Cy $cy -A 92.0 -B 131.0 -P $p -AngleDeg $deg
    $len = if ($isMajor) { 9.5 } else { 4.5 }
    $x2 = [float]($ptOuter.X - $len * $ptOuter.Dx)
    $y2 = [float]($ptOuter.Y - $len * $ptOuter.Dy)
    $pen = if ($isMajor) { $majorTickPen } else { $minorTickPen }
    $g.DrawLine($pen, $ptOuter.X, $ptOuter.Y, $x2, $y2)
}

$sfCenter = New-Object System.Drawing.StringFormat
$sfCenter.Alignment = [System.Drawing.StringAlignment]::Center
$sfCenter.LineAlignment = [System.Drawing.StringAlignment]::Center

$sfLeft = New-Object System.Drawing.StringFormat
$sfLeft.Alignment = [System.Drawing.StringAlignment]::Near
$sfLeft.LineAlignment = [System.Drawing.StringAlignment]::Center

$sfRight = New-Object System.Drawing.StringFormat
$sfRight.Alignment = [System.Drawing.StringAlignment]::Far
$sfRight.LineAlignment = [System.Drawing.StringAlignment]::Center

$outerFont = New-Object System.Drawing.Font("Arial", 19.5, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$innerFont = New-Object System.Drawing.Font("Arial", 18.5, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$minFont   = New-Object System.Drawing.Font("Arial", 13.5, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$labelFont = New-Object System.Drawing.Font("Arial", 12.0, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)

$whiteBrush  = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
$accentBrush = New-Object System.Drawing.SolidBrush($accent)
$mutedBrush  = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(230, 200, 200, 200))

# Inner ring: local hours (1..12)
for ($hr = 1; $hr -le 12; $hr++) {
    $deg = ($hr % 12) * 30.0
    $pt = Get-SuperellipsePoint -Cx $cx -Cy $cy -A 70.0 -B 101.0 -P $p -AngleDeg $deg
    $g.DrawString("$hr", $innerFont, $whiteBrush, $pt.X, $pt.Y, $sfCenter)
}

# Innermost ring: minute offset (calculated from fractional part of OffsetHours)
$offsetMinShift = [int][Math]::Round(($OffsetHours - [Math]::Floor($OffsetHours)) * 60)
if ($offsetMinShift -ne 0) {
    for ($pos = 0; $pos -lt 12; $pos++) {
        $deg = $pos * 30.0
        $remoteMin = ((($pos * 5) + $offsetMinShift) % 60 + 60) % 60
        $minStr = $remoteMin.ToString("00")
        $pt = Get-SuperellipsePoint -Cx $cx -Cy $cy -A 44.0 -B 66.0 -P $p -AngleDeg $deg
        $g.DrawString($minStr, $minFont, $accentBrush, $pt.X, $pt.Y, $sfCenter)
    }
}

# Outer ring: remote hours shifted by OffsetHours
for ($hr = 1; $hr -le 12; $hr++) {
    $deg = ($hr - $OffsetHours) * 30.0
    $pt = Get-SuperellipsePoint -Cx $cx -Cy $cy -A 108.0 -B 152.0 -P $p -AngleDeg $deg
    $g.DrawString("$hr", $outerFont, $accentBrush, $pt.X, $pt.Y, $sfCenter)
}

$g.DrawString($LocalLabel, $labelFont, $mutedBrush, [float]20.0, [float]15.0, $sfLeft)
$g.DrawString($RemoteLabel, $labelFont, $accentBrush, [float]236.0, [float]384.0, $sfRight)

$parentDir = Split-Path -Parent $OutPath
if ($parentDir -and !(Test-Path $parentDir)) {
    New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
}
$bmp.Save($OutPath, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose()
$bmp.Dispose()
