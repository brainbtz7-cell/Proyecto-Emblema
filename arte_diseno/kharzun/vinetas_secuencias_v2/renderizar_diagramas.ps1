param([string]$Carpeta=$PSScriptRoot)
Add-Type -AssemblyName System.Drawing
function Color-De([string]$Valor) { [Drawing.ColorTranslator]::FromHtml($Valor) }
foreach ($nombre in @('01_primer_sueno','02_segunda_vision')) {
    $datos=Get-Content -LiteralPath (Join-Path $Carpeta ($nombre+'.json')) -Raw -Encoding utf8 | ConvertFrom-Json
    $imagen=[Drawing.Bitmap]::new([int]$datos.w,[int]$datos.h)
    $lienzo=[Drawing.Graphics]::FromImage($imagen)
    $lienzo.SmoothingMode=[Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $lienzo.TextRenderingHint=[Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $recortes=[Collections.Generic.Stack[Drawing.Drawing2D.GraphicsState]]::new()
    foreach ($obj in $datos.objetos) {
        if ($obj.t -eq "clipstart") {$recortes.Push($lienzo.Save());$lienzo.SetClip([Drawing.RectangleF]::new([float]$obj.x,[float]$obj.y,[float]$obj.w,[float]$obj.h));continue}
        if ($obj.t -eq "clipend") {$lienzo.Restore($recortes.Pop());continue}
        $brocha=$null; $lapiz=$null
        if ($obj.c -and $obj.c -ne 'none') {$brocha=[Drawing.SolidBrush]::new((Color-De $obj.c))}
        if ($obj.stroke -and $obj.stroke -ne 'none') {$lapiz=[Drawing.Pen]::new((Color-De $obj.stroke),[float]$obj.sw)}
        switch ($obj.t) {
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
                if (($obj.x+$tamano.Width) -gt ($datos.w-20)) {throw ('Texto fuera de la lamina: '+$obj.s)}
                $lienzo.DrawString([string]$obj.s,$fuente,$brocha,[float]$obj.x,[float]$obj.y)
                $fuente.Dispose()
            }
        }
        if ($lapiz) {$lapiz.Dispose()}; if ($brocha) {$brocha.Dispose()}
    }
    $imagen.Save((Join-Path $Carpeta ($nombre+'.png')),[Drawing.Imaging.ImageFormat]::Png)
    $lienzo.Dispose();$imagen.Dispose()
    Write-Output ($nombre+': PNG 1900 x 1300 preparado, sin abrir ventanas.')
}
