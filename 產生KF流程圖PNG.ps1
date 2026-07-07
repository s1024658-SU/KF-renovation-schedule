Add-Type -AssemblyName System.Drawing

$width = 1400
$height = 1500
$bmp = New-Object System.Drawing.Bitmap($width, $height)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit

$fontFamily = New-Object System.Drawing.FontFamily("Microsoft JhengHei")
$titleFont = New-Object System.Drawing.Font($fontFamily, 30, [System.Drawing.FontStyle]::Bold)
$labelFont = New-Object System.Drawing.Font($fontFamily, 20, [System.Drawing.FontStyle]::Bold)
$dateFont = New-Object System.Drawing.Font($fontFamily, 16, [System.Drawing.FontStyle]::Regular)

$bgBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
$textBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(31, 41, 51))
$dateBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(82, 97, 111))
$linePen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(47, 58, 69), 2.2)
$joinPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(47, 58, 69), 2.2)

$sf = New-Object System.Drawing.StringFormat
$sf.Alignment = [System.Drawing.StringAlignment]::Center
$sf.LineAlignment = [System.Drawing.StringAlignment]::Center

function New-Brush($hex) {
    return New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml($hex))
}

function New-Pen($hex) {
    return New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml($hex), 2)
}

function Draw-RoundedRect($graphics, $rect, $radius, $brush, $pen) {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $radius * 2
    $path.AddArc($rect.X, $rect.Y, $d, $d, 180, 90)
    $path.AddArc($rect.Right - $d, $rect.Y, $d, $d, 270, 90)
    $path.AddArc($rect.Right - $d, $rect.Bottom - $d, $d, $d, 0, 90)
    $path.AddArc($rect.X, $rect.Bottom - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    $graphics.FillPath($brush, $path)
    $graphics.DrawPath($pen, $path)
    $path.Dispose()
}

function Draw-Node($x, $y, $w, $h, $label, $date, $kind) {
    switch ($kind) {
        "milestone" {
            $brush = New-Brush "#fff7e6"
            $pen = New-Pen "#b36b00"
        }
        "test" {
            $brush = New-Brush "#f4fff6"
            $pen = New-Pen "#35864b"
        }
        "final" {
            $brush = New-Brush "#fff3f3"
            $pen = New-Pen "#a43d3d"
        }
        default {
            $brush = New-Brush "#f7fbff"
            $pen = New-Pen "#2d6f9f"
        }
    }

    $rect = New-Object System.Drawing.RectangleF($x, $y, $w, $h)
    Draw-RoundedRect $g $rect 8 $brush $pen
    $g.DrawString($label, $labelFont, $textBrush, (New-Object System.Drawing.RectangleF($x, ($y + 12), $w, 30)), $sf)
    $g.DrawString($date, $dateFont, $dateBrush, (New-Object System.Drawing.RectangleF($x, ($y + 42), $w, 24)), $sf)
    $brush.Dispose()
    $pen.Dispose()
}

function Draw-Line($x1, $y1, $x2, $y2) {
    $g.DrawLine($joinPen, [float]$x1, [float]$y1, [float]$x2, [float]$y2)
}

function Draw-Arrow($x1, $y1, $x2, $y2) {
    $g.DrawLine($linePen, [float]$x1, [float]$y1, [float]$x2, [float]$y2)
    $angle = [Math]::Atan2($y2 - $y1, $x2 - $x1)
    $len = 12
    $spread = 0.45
    $p1 = New-Object System.Drawing.PointF(
        [float]($x2 - $len * [Math]::Cos($angle - $spread)),
        [float]($y2 - $len * [Math]::Sin($angle - $spread))
    )
    $p2 = New-Object System.Drawing.PointF([float]$x2, [float]$y2)
    $p3 = New-Object System.Drawing.PointF(
        [float]($x2 - $len * [Math]::Cos($angle + $spread)),
        [float]($y2 - $len * [Math]::Sin($angle + $spread))
    )
    $arrowBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(47, 58, 69))
    $g.FillPolygon($arrowBrush, [System.Drawing.PointF[]]@($p1, $p2, $p3))
    $arrowBrush.Dispose()
}

$g.FillRectangle($bgBrush, 0, 0, $width, $height)
$g.DrawString("KF-2 翻新專案流程圖", $titleFont, $textBrush, (New-Object System.Drawing.RectangleF(0, 24, $width, 44)), $sf)

Draw-Node 590 80 220 76 "接收" "2026/1/28" "milestone"
Draw-Node 260 230 240 76 "拆卸發電機" "2026/2/9 - 2026/2/11" "box"
Draw-Node 900 230 240 76 "拆卸模組" "2026/2/23 - 2026/3/3" "box"
Draw-Node 260 380 240 76 "發電機翻新" "2026/3/1 - 2026/10/31" "box"
Draw-Node 900 380 240 76 "車廂分離" "2026/3/3 - 2026/3/4" "box"
Draw-Node 560 550 220 76 "製作線材" "2026/3/4 - 2026/4/4" "box"
Draw-Node 840 550 220 76 "製作水管" "2026/3/4 - 2026/5/4" "box"
Draw-Node 1120 550 220 76 "環控翻新作業" "2026/3/4 - 2026/6/1" "box"
Draw-Node 900 720 240 76 "模組組裝作業" "2026/7/1 - 2026/7/30" "box"
Draw-Node 900 870 240 76 "導波管構改作業" "2026/7/1 - 2026/7/31" "box"
Draw-Node 885 1020 270 76 "QC 介電及功能測試" "2026/7/13 - 2026/7/31" "test"
Draw-Node 885 1170 270 76 "發射機單機測試" "2026/8/1 - 2026/9/1" "test"
Draw-Node 885 1320 270 76 "運回飛勤場" "2026/9/26 - 2026/9/28" "box"
Draw-Node 565 1170 270 76 "全系統聯測（使用市電）" "2026/9/29 - 2026/10/14" "test"
Draw-Node 245 1170 270 76 "SICO-72 小時驗測" "2026/11/9 - 2026/11/20" "test"
Draw-Node 245 1320 270 76 "連隊接裝作業" "2026/12/21" "final"

Draw-Line 700 156 700 190
Draw-Line 380 190 1020 190
Draw-Arrow 380 190 380 230
Draw-Arrow 1020 190 1020 230
Draw-Arrow 380 306 380 380
Draw-Arrow 1020 306 1020 380
Draw-Line 1020 456 1020 500
Draw-Line 670 500 1230 500
Draw-Arrow 670 500 670 550
Draw-Arrow 950 500 950 550
Draw-Arrow 1230 500 1230 550
Draw-Line 670 626 670 675
Draw-Line 950 626 950 675
Draw-Line 1230 626 1230 675
Draw-Line 670 675 1230 675
Draw-Arrow 1020 675 1020 720
Draw-Arrow 1020 796 1020 870
Draw-Arrow 1020 946 1020 1020
Draw-Arrow 1020 1096 1020 1170
Draw-Arrow 1020 1246 1020 1320
Draw-Line 1020 1396 1020 1430
Draw-Line 700 1430 1020 1430
Draw-Arrow 700 1430 700 1246
Draw-Line 700 1170 700 1130
Draw-Line 380 456 380 1130
Draw-Line 380 1130 700 1130
Draw-Arrow 380 1130 380 1170
Draw-Arrow 380 1246 380 1320

$output = Join-Path $PSScriptRoot "KF流程圖.png"
$bmp.Save($output, [System.Drawing.Imaging.ImageFormat]::Png)

$g.Dispose()
$bmp.Dispose()
$linePen.Dispose()
$joinPen.Dispose()
$bgBrush.Dispose()
$textBrush.Dispose()
$dateBrush.Dispose()
$titleFont.Dispose()
$labelFont.Dispose()
$dateFont.Dispose()
$fontFamily.Dispose()

Write-Output $output
