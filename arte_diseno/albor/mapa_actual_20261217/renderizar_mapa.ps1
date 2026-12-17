$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$trazos=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'trazos.json') -Raw -Encoding utf8 | ConvertFrom-Json
$lienzo=[System.Drawing.Bitmap]::new(2200,1360)
$grafico=[System.Drawing.Graphics]::FromImage($lienzo)
$grafico.SmoothingMode=[System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$grafico.TextRenderingHint=[System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
foreach($trazo in $trazos) {
    $color=[System.Drawing.ColorTranslator]::FromHtml($trazo.color)
    $pincel=[System.Drawing.SolidBrush]::new($color)
    $contorno=$null
    if($trazo.borde){$contorno=[System.Drawing.Pen]::new([System.Drawing.ColorTranslator]::FromHtml($trazo.borde),[single]1)}
    switch($trazo.tipo) {
        'rectangulo' {$grafico.FillRectangle($pincel,[single]$trazo.x,[single]$trazo.y,[single]$trazo.w,[single]$trazo.h);if($contorno){$grafico.DrawRectangle($contorno,[single]$trazo.x,[single]$trazo.y,[single]$trazo.w,[single]$trazo.h)}}
        'elipse' {$grafico.FillEllipse($pincel,[single]$trazo.x,[single]$trazo.y,[single]$trazo.w,[single]$trazo.h);if($contorno){$grafico.DrawEllipse($contorno,[single]$trazo.x,[single]$trazo.y,[single]$trazo.w,[single]$trazo.h)}}
        'texto' {$estilo=if($trazo.negrita){[System.Drawing.FontStyle]::Bold}else{[System.Drawing.FontStyle]::Regular};$fuente=[System.Drawing.Font]::new($trazo.fuente,[single]$trazo.tamano,$estilo,[System.Drawing.GraphicsUnit]::Pixel);$grafico.DrawString($trazo.texto,$fuente,$pincel,[single]$trazo.x,[single]$trazo.y);$fuente.Dispose()}
        default {
            [System.Drawing.PointF[]]$puntos=@($trazo.puntos | ForEach-Object {[System.Drawing.PointF]::new([single]$_[0],[single]$_[1])})
            if($trazo.tipo -eq 'poligono'){$grafico.FillPolygon($pincel,$puntos);if($contorno){$contorno.Width=[single]$trazo.grosor;$grafico.DrawPolygon($contorno,$puntos)}}
            else{$pluma=[System.Drawing.Pen]::new($color,[single]$trazo.grosor);$pluma.StartCap=[System.Drawing.Drawing2D.LineCap]::Round;$pluma.EndCap=[System.Drawing.Drawing2D.LineCap]::Round;$pluma.LineJoin=[System.Drawing.Drawing2D.LineJoin]::Round;$grafico.DrawLines($pluma,$puntos);$pluma.Dispose()}
        }
    }
    $pincel.Dispose()
    if($contorno){$contorno.Dispose()}
}
$salida=Join-Path $PSScriptRoot 'albor_distribucion_actual.png'
$lienzo.Save($salida,[System.Drawing.Imaging.ImageFormat]::Png)
$grafico.Dispose()
$lienzo.Dispose()
Write-Output $salida
