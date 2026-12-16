param([string]$ArchivoImagenes = 'C:/Users/Emi/Desktop/Emblema/Emblema_Imagenes/01_Fauna_Toon')
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies ([System.Drawing.Bitmap].Assembly.Location),([System.Drawing.Rectangle].Assembly.Location) -TypeDefinition @'
public static class BordesFauna {
 public static System.Drawing.Rectangle Buscar(System.Drawing.Bitmap b) {
  int x0=b.Width,y0=b.Height,x1=0,y1=0;
  for(int y=0;y<b.Height;y+=2) for(int x=0;x<b.Width;x+=2) {
   var c=b.GetPixel(x,y);
   if(c.R<220||c.G<220||c.B<220) { x0=System.Math.Min(x0,x); y0=System.Math.Min(y0,y); x1=System.Math.Max(x1,x); y1=System.Math.Max(y1,y); }
  }
  x0=System.Math.Max(0,x0-7);y0=System.Math.Max(0,y0-7);
  return new System.Drawing.Rectangle(x0,y0,System.Math.Min(b.Width-1,x1+7)-x0+1,System.Math.Min(b.Height-1,y1+7)-y0+1);
 }
}
'@
$trabajos = @((Get-Content -Raw -LiteralPath "$PSScriptRoot/tareas_imagen.json" | ConvertFrom-Json)) + @((Get-Content -Raw -LiteralPath "$PSScriptRoot/tareas_correccion_alas.json" | ConvertFrom-Json))
$trabajos += @((Get-Content -Raw -LiteralPath "$PSScriptRoot/tareas_serrabeak_alas_atras.json" | ConvertFrom-Json))
$porId=@{};foreach($t in $trabajos){$porId[$t.id]=$t}
$fuentes=@{
 uscita='Gacela costera estilizada en cuatro vistas.png'; escarion='Escarión en estilo toon 3D.png'; escarion_profundidades='Escarión de las Profundidades, modelo toon.png';
 krabchio='Krabchio cristalino en estilo toon 3D.png'; desgarracarnes='Desgarracarnes en estilo toon 3D.png'; serrabeak='Serrabeak alado en toon 3D.png'
}
$cortes=@{
 uscita=@{frente=@(670,0,370,793);espalda=@(1050,0,350,793)}
 escarion=@{izquierda=@(0,0,744,724);frente=@(744,0,310,724);derecha=@(1054,0,750,724);espalda=@(1804,0,368,724)}
 escarion_profundidades=@{izquierda=@(0,0,960,500);frente=@(970,0,566,500);derecha=@(0,510,970,514);espalda=@(980,510,556,514)}
}
$nuevas=@{
 uscita=@{izquierda='fauna_uscita_izq';derecha='uscita_derecha'}
 krabchio=@{frente='krabchio_frente_v2';izquierda='krabchio_izquierda';espalda='krabchio_espalda';derecha='krabchio_derecha'}
 desgarracarnes=@{frente='desgarracarnes_frente';izquierda='desgarracarnes_izquierda';espalda='desgarracarnes_espalda';derecha='desgarracarnes_derecha'}
 serrabeak=@{frente='serrabeak_frente_v3';izquierda='serrabeak_izquierda_v3';espalda='serrabeak_espalda_v3';derecha='serrabeak_derecha_v3'}
}
$orden=@('uscita','escarion','escarion_profundidades','krabchio','desgarracarnes','serrabeak')
$vistas=@('frente','izquierda','espalda','derecha')
New-Item -ItemType Directory -Force -Path "$PSScriptRoot/fuentes","$PSScriptRoot/generadas","$PSScriptRoot/prompts","$PSScriptRoot/vistas","$PSScriptRoot/revision" | Out-Null
$registros=@()
foreach($especie in $orden){
 Copy-Item -LiteralPath (Join-Path $ArchivoImagenes $fuentes[$especie]) -Destination "$PSScriptRoot/fuentes/$especie.png" -Force
 New-Item -ItemType Directory -Force -Path "$PSScriptRoot/vistas/$especie" | Out-Null
 $preparadas=@();$aspectoMayor=0.0
 foreach($vista in $vistas){
  $metodo='recorte de lámina aprobada';$origen="fuentes/$especie.png";$tarea=$null
  if($nuevas.ContainsKey($especie) -and $nuevas[$especie].ContainsKey($vista)){
   $tarea=$porId[$nuevas[$especie][$vista]]
   if($null -eq $tarea){throw "Falta $especie $vista"}
   $origen="generadas/$($tarea.id).png"
   Copy-Item -LiteralPath $tarea.archivo -Destination "$PSScriptRoot/$origen" -Force
   Set-Content -LiteralPath "$PSScriptRoot/prompts/$($tarea.id).txt" -Value $tarea.prompt -Encoding utf8
   $metodo='vista nueva con image_gen a partir de referencia aprobada'
  }
  $imagen=[System.Drawing.Bitmap]::FromFile("$PSScriptRoot/$origen")
  if($null -eq $tarea){
   $c=$cortes[$especie][$vista]
   $recorte=$imagen.Clone([System.Drawing.Rectangle]::new($c[0],$c[1],$c[2],$c[3]),[System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  }else{$recorte=[System.Drawing.Bitmap]::new($imagen)}
  $imagen.Dispose()
  # Excluir puntas de figuras vecinas que se solapan con los recuadros de la lámina.
  if(($especie -eq 'uscita' -and $vista -eq 'frente') -or ($especie -eq 'escarion' -and $vista -eq 'izquierda')){
   $mascara=[System.Drawing.Graphics]::FromImage($recorte)
   if($especie -eq 'uscita'){$mascara.FillRectangle([System.Drawing.Brushes]::White,0,210,30,400)}
   else{$mascara.FillRectangle([System.Drawing.Brushes]::White,720,480,24,244)}
   $mascara.Dispose()
  }
  $limites=[BordesFauna]::Buscar($recorte)
  $limpia=$recorte.Clone($limites,[System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $recorte.Dispose()
  $aspectoMayor=[Math]::Max($aspectoMayor,$limpia.Width/[double]$limpia.Height)
  $preparadas+=@{vista=$vista;imagen=$limpia;origen=$origen;metodo=$metodo;limites=@($limites.X,$limites.Y,$limites.Width,$limites.Height)}
 }
 # Igual altura de referencia y línea de apoyo dentro de cada especie, sin deformar proporciones.
 $altoObjetivo=[int][Math]::Min(1680,1800/$aspectoMayor)
 $montaje=[System.Drawing.Bitmap]::new(1200,1260)
 $gm=[System.Drawing.Graphics]::FromImage($montaje);$gm.Clear([System.Drawing.Color]::White)
 $indice=0
 foreach($p in $preparadas){
  $ancho=[int][Math]::Round($p.imagen.Width*$altoObjetivo/[double]$p.imagen.Height)
  $lienzo=[System.Drawing.Bitmap]::new(2048,2048)
  $g=[System.Drawing.Graphics]::FromImage($lienzo);$g.Clear([System.Drawing.Color]::White)
  $g.InterpolationMode=[System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.DrawImage($p.imagen,[System.Drawing.Rectangle]::new([int]((2048-$ancho)/2),1840-$altoObjetivo,$ancho,$altoObjetivo))
  $g.Dispose();$p.imagen.Dispose()
  $archivo=('vistas/{0}/{1:00}_{2}.png' -f $especie,($indice+1),$p.vista)
  $lienzo.Save("$PSScriptRoot/$archivo",[System.Drawing.Imaging.ImageFormat]::Png)
  $gm.DrawImage($lienzo,[System.Drawing.Rectangle]::new(($indice%2)*600,([int][Math]::Floor($indice/2))*630+30,600,600))
  $fuenteLetra=[System.Drawing.Font]::new('Arial',16)
  $gm.DrawString($p.vista,$fuenteLetra,[System.Drawing.Brushes]::Black,($indice%2)*600+18,([int][Math]::Floor($indice/2))*630)
  $fuenteLetra.Dispose();$lienzo.Dispose()
  $registros+=@{especie=$especie;vista=$p.vista;archivo=$archivo;dimensiones=@(2048,2048);metodo=$p.metodo;origen=$p.origen;sha256=(Get-FileHash -LiteralPath "$PSScriptRoot/$archivo" -Algorithm SHA256).Hash.ToLower();alto_referencia_px=$altoObjetivo;linea_apoyo_px=1840}
  $indice++
 }
 $gm.Dispose();$montaje.Save("$PSScriptRoot/revision/$especie.png",[System.Drawing.Imaging.ImageFormat]::Png);$montaje.Dispose()
}
$registros | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath "$PSScriptRoot/archivos.json" -Encoding utf8
Write-Output "Preparadas $($registros.Count) vistas individuales."
