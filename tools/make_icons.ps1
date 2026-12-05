# Рисует иконки приложения: icon-180.png (iPhone) и icon-512.png (манифест).
Add-Type -AssemblyName System.Drawing
$out = Split-Path $PSScriptRoot -Parent

function New-RoundRect([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $p.AddArc($x, $y, $d, $d, 180, 90)
    $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $p.CloseFigure()
    return $p
}

foreach ($size in 180, 512) {
    $bmp = New-Object System.Drawing.Bitmap $size, $size
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'
    $g.TextRenderingHint = 'AntiAliasGridFit'
    $s = $size / 100.0

    $g.Clear([System.Drawing.Color]::FromArgb(37, 99, 217))

    # задняя карточка, повёрнута
    $g.TranslateTransform(50 * $s, 50 * $s)
    $g.RotateTransform(-10)
    $back = New-RoundRect (-26 * $s) (-30 * $s) (50 * $s) (58 * $s) (7 * $s)
    $g.FillPath((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(150, 255, 255, 255))), $back)
    $g.ResetTransform()

    # передняя карточка
    $g.TranslateTransform(54 * $s, 54 * $s)
    $g.RotateTransform(6)
    $front = New-RoundRect (-25 * $s) (-29 * $s) (50 * $s) (58 * $s) (7 * $s)
    $g.FillPath([System.Drawing.Brushes]::White, $front)
    $font = New-Object System.Drawing.Font 'Segoe UI', (34 * $s), ([System.Drawing.FontStyle]::Bold), ([System.Drawing.GraphicsUnit]::Pixel)
    $fmt = New-Object System.Drawing.StringFormat
    $fmt.Alignment = 'Center'; $fmt.LineAlignment = 'Center'
    $brush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(37, 99, 217))
    $g.DrawString('?', $font, $brush, (New-Object System.Drawing.RectangleF (-25 * $s), (-29 * $s), (50 * $s), (58 * $s)), $fmt)
    $g.ResetTransform()

    $g.Dispose()
    $path = Join-Path $out "icon-$size.png"
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    "Создано: $path"
}
