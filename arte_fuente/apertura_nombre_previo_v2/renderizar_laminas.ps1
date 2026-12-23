param([string]$Carpeta=$PSScriptRoot)
Add-Type -AssemblyName System.Drawing
function Color-De([string]$Valor) { [Drawing.ColorTranslator]::FromHtml($Valor) }
function Dentro-Poligono([double]$px,[double]$py,$vertices) {
    $signo=0
    for ($i=0; $i -lt $vertices.Count; $i++) {
        $a=$vertices[$i];$b=$vertices[($i+1)%$vertices.Count]
        $cruz=($b[0]-$a[0])*($py-$a[1])-($b[1]-$a[1])*($px-$a[0])
        if ([Math]::Abs($cruz) -lt 0.01) {continue}
        $actual=[Math]::Sign($cruz)
        if ($signo -ne 0 -and $actual -ne $signo) {return $false}
        $signo=$actual
    }
    return $true
}
foreach ($nombre in @('01_llamado','02_despertar','03_vision_coliseo')) {
    $datos=Get-Content -LiteralPath (Join-Path $Carpeta ($nombre+'.json')) -Raw -Encoding utf8 | ConvertFrom-Json
    $imagen=[Drawing.Bitmap]::new([int]$datos.w,[int]$datos.h)
    $lienzo=[Drawing.Graphics]::FromImage($imagen)
    $lienzo.SmoothingMode=[Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $lienzo.TextRenderingHint=[Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $recortes=[Collections.Generic.Stack[Drawing.Drawing2D.GraphicsState]]::new()
    foreach ($obj in $datos.objetos) {
        if ($obj.t -eq "clipstart") {
            $recortes.Push($lienzo.Save())
            if ($obj.p) {
                [Drawing.PointF[]]$vertices=@($obj.p | ForEach-Object {[Drawing.PointF]::new([float]$_[0],[float]$_[1])})
                $recorte=[Drawing.Drawing2D.GraphicsPath]::new();$recorte.AddPolygon($vertices)
                $lienzo.SetClip($recorte,[Drawing.Drawing2D.CombineMode]::Intersect);$recorte.Dispose()
            } else {$lienzo.SetClip([Drawing.RectangleF]::new([float]$obj.x,[float]$obj.y,[float]$obj.w,[float]$obj.h),[Drawing.Drawing2D.CombineMode]::Intersect)}
            continue
        }
        if ($obj.t -eq "clipend") {$lienzo.Restore($recortes.Pop());continue}
        $brocha=$null; $lapiz=$null
        if ($obj.c -and $obj.c -ne 'none') {$brocha=[Drawing.SolidBrush]::new((Color-De $obj.c))}
        if ($obj.stroke -and $obj.stroke -ne 'none') {$lapiz=[Drawing.Pen]::new((Color-De $obj.stroke),[float]$obj.sw)}
        switch ($obj.t) {
            'image' {
                $ilustracion=[Drawing.Image]::FromFile([string]$obj.archivo)
                $lienzo.InterpolationMode=[Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                $lienzo.DrawImage($ilustracion,[Drawing.RectangleF]::new([float]$obj.x,[float]$obj.y,[float]$obj.w,[float]$obj.h))
                $ilustracion.Dispose()
            }
            'rect' {
                if ($brocha) {$lienzo.FillRectangle($brocha,[float]$obj.x,[float]$obj.y,[float]$obj.w,[float]$obj.h)}
                if ($lapiz) {$lienzo.DrawRectangle($lapiz,[float]$obj.x,[float]$obj.y,[float]$obj.w,[float]$obj.h)}
            }
            'ellipse' {
                if ($brocha) {$lienzo.FillEllipse($brocha,[float]$obj.x,[float]$obj.y,[float]$obj.w,[float]$obj.h)}
                if ($lapiz) {$lienzo.DrawEllipse($lapiz,[float]$obj.x,[float]$obj.y,[float]$obj.w,[float]$obj.h)}
            }
            'poly' {
                [Drawing.PointF[]]$puntos=@($obj.p | ForEach-Object {[Drawing.PointF]::new([float]$_[0],[float]$_[1])})
                if ($brocha) {$lienzo.FillPolygon($brocha,$puntos)}
                if ($lapiz) {$lienzo.DrawPolygon($lapiz,$puntos)}
            }
            'line' {
                [Drawing.PointF[]]$puntos=@($obj.p | ForEach-Object {[Drawing.PointF]::new([float]$_[0],[float]$_[1])})
                $linea=[Drawing.Pen]::new((Color-De $obj.c),[float]$obj.sw)
                $linea.LineJoin=[Drawing.Drawing2D.LineJoin]::Round
                $lienzo.DrawLines($linea,$puntos); $linea.Dispose()
            }
            'text' {
                $fuente=[Drawing.Font]::new([string]$obj.f,[float]$obj.z,[Drawing.FontStyle]::Regular,[Drawing.GraphicsUnit]::Pixel)
                $tamano=$lienzo.MeasureString([string]$obj.s,$fuente)
                $panel=@($datos.paneles | Where-Object {$_.n -eq $obj.panel})[0]
                if (!$panel) {throw ('Texto sin vineta: '+$obj.s)}
                foreach ($punto in @(@($obj.x,$obj.y),@(($obj.x+$tamano.Width),$obj.y),@($obj.x,($obj.y+$tamano.Height)),@(($obj.x+$tamano.Width),($obj.y+$tamano.Height)))) {
                    if (!(Dentro-Poligono $punto[0] $punto[1] $panel.p)) {throw ('Texto fuera de su vineta: '+$obj.s)}
                }
                $lienzo.DrawString([string]$obj.s,$fuente,$brocha,[float]$obj.x,[float]$obj.y)
                $fuente.Dispose()
            }
        }
        if ($lapiz) {$lapiz.Dispose()}; if ($brocha) {$brocha.Dispose()}
    }
    $imagen.Save((Join-Path $Carpeta ($nombre+'.png')),[Drawing.Imaging.ImageFormat]::Png)
    $lienzo.Dispose();$imagen.Dispose()
    Write-Output ($nombre+': PNG preparado, textos contenidos en su vineta, sin abrir ventanas.')
}
