param([string]$Capturas='', [string]$Salida='')
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$raiz=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if(-not $Capturas){$Capturas=Join-Path $raiz '../CiudadRiscabruna/Capturas'}
if(-not $Salida){$Salida=Join-Path $raiz 'arte_diseno/riscabruna/ciudad/Revision_28_edificios.png'}
$datos=Get-Content -LiteralPath (Join-Path $raiz 'mundo/riscabruna_ciudad/distribucion.json') -Raw -Encoding utf8 | ConvertFrom-Json
$carpeta=Split-Path $Salida -Parent
New-Item -ItemType Directory -Force -Path $carpeta | Out-Null
$imagen=[Drawing.Bitmap]::new(2160,2730)
$g=[Drawing.Graphics]::FromImage($imagen)
$g.Clear([Drawing.ColorTranslator]::FromHtml('#f1eddf'))
$g.InterpolationMode='HighQualityBicubic'
$g.TextRenderingHint='AntiAliasGridFit'
$titulo=[Drawing.Font]::new('Segoe UI',38,[Drawing.FontStyle]::Bold,[Drawing.GraphicsUnit]::Pixel)
$letra=[Drawing.Font]::new('Segoe UI',22,[Drawing.FontStyle]::Regular,[Drawing.GraphicsUnit]::Pixel)
$oscuro=[Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml('#334943'))
$g.DrawString('RISCABRUNA / 28 EDIFICIOS INDIVIDUALES',$titulo,$oscuro,40,22)
$g.DrawString('Render real de Godot · Cada solar conserva su función, proporciones, cubierta y color · 09/12/2026',$letra,$oscuro,42,76)
$i=0
foreach($edificio in $datos.edificios){
 $x=40+($i%4)*520;$y=140+[Math]::Floor($i/4)*360
 $ruta=Join-Path $Capturas ('Solar_'+$edificio.id+'.png')
 if(-not (Test-Path -LiteralPath $ruta)){throw "Falta captura del solar $($edificio.id)"}
 $foto=[Drawing.Image]::FromFile($ruta)
 $ancho=500;$alto=$ancho*$foto.Height/$foto.Width
 if($alto -gt 285){$ancho*=285/$alto;$alto=285}
 $g.DrawImage($foto,[Drawing.RectangleF]::new(($x+(500-$ancho)/2),$y,$ancho,$alto))
 $foto.Dispose()
 $texto=$edificio.id+' · '+$edificio.nombre
 $g.DrawString($texto,$letra,$oscuro,[Drawing.RectangleF]::new($x,($y+$alto+4),500,56))
 $i++
}
$g.DrawString('Construcción urbana recorrible independiente · Las misiones de la aventura todavía no se migraron a esta ciudad.',$letra,$oscuro,40,2685)
$imagen.Save($Salida,[Drawing.Imaging.ImageFormat]::Png)
$g.Dispose();$imagen.Dispose();$titulo.Dispose();$letra.Dispose();$oscuro.Dispose()
Write-Output $Salida
