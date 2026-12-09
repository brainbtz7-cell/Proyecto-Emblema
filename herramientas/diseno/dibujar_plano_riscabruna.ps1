param([string]$Datos = '', [string]$Salida = '')
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$raiz=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if(-not $Datos){$Datos=Join-Path $raiz 'arte_diseno/riscabruna/plano_riscabruna_v01.json'}
if(-not $Salida){$Salida=Split-Path $Datos -Parent}
$plano=Get-Content -LiteralPath $Datos -Raw -Encoding utf8 | ConvertFrom-Json
if($plano.revision.incidencias.Count -gt 0){throw 'Revisar incidencias de distribución antes de dibujar.'}

function Color([string]$hex){return [Drawing.ColorTranslator]::FromHtml($hex)}
function Relleno($hex,$x,$y,$w,$h){
 $b=[Drawing.SolidBrush]::new((Color $hex));$g.FillRectangle($b,[single]$x,[single]$y,[single]$w,[single]$h);$b.Dispose()
}
function Linea($hex,$ancho,$x,$y,$u,$v){
 $p=[Drawing.Pen]::new((Color $hex),[single]$ancho);$p.StartCap='Round';$p.EndCap='Round'
 $g.DrawLine($p,[single]$x,[single]$y,[single]$u,[single]$v);$p.Dispose()
}
function Texto($texto,$x,$y,$tam=24,$hex='#31444c',$w=1000,$h=80,$negrita=$false,$alineacion='Near'){
 $estilo=if($negrita){[Drawing.FontStyle]::Bold}else{[Drawing.FontStyle]::Regular}
 $f=[Drawing.Font]::new('Segoe UI',[single]$tam,$estilo,[Drawing.GraphicsUnit]::Pixel)
 $b=[Drawing.SolidBrush]::new((Color $hex));$formato=[Drawing.StringFormat]::new()
 $formato.Alignment=[Drawing.StringAlignment]::$alineacion;$formato.Trimming='Word'
 $g.DrawString([string]$texto,$f,$b,[Drawing.RectangleF]::new([single]$x,[single]$y,[single]$w,[single]$h),$formato)
 $formato.Dispose();$b.Dispose();$f.Dispose()
}
function Circulo($hex,$x,$y,$radio){
 $b=[Drawing.SolidBrush]::new((Color $hex));$g.FillEllipse($b,[single]($x-$radio),[single]($y-$radio),[single](2*$radio),[single](2*$radio));$b.Dispose()
}
function PX($x){return [single]($mx+($x-$lim[0])*$escala)}
function PY($z){return [single]($my+($z-$lim[1])*$escala)}
function MRect($hex,$r){Relleno $hex (PX $r[0]) (PY $r[1]) ($r[2]*$escala) ($r[3]*$escala)}
function MLinea($hex,$ancho,$a,$b){Linea $hex ($ancho*$escala) (PX $a[0]) (PY $a[1]) (PX $b[0]) (PY $b[1])}
function Contorno($hex,$ancho,$r){
 $x=PX $r[0];$y=PY $r[1];$w=$r[2]*$escala;$h=$r[3]*$escala
 $p=[Drawing.Pen]::new((Color $hex),[single]$ancho);$g.DrawRectangle($p,$x,$y,[single]$w,[single]$h);$p.Dispose()
}
function Terreno($r,$base){
 foreach($margen in @(6,4,2)){
  $rr=@(($r[0]-$margen),($r[1]-$margen),($r[2]+2*$margen),($r[3]+2*$margen))
  MRect '#cec9bc' $rr;Contorno '#a9a99e' 1.4 $rr
 }
 MRect $base $r;Contorno '#92998f' 2 $r
}
function Flecha($hex,$a,$b){
 MLinea $hex .35 $a $b
 $x=PX $b[0];$y=PY $b[1];$ang=[Math]::Atan2(($b[1]-$a[1]),($b[0]-$a[0]))
 foreach($d in @(-.65,.65)){Linea $hex 3 $x $y ($x-16*[Math]::Cos($ang+$d)) ($y-16*[Math]::Sin($ang+$d))}
}
function Casa($e,$detalle){
 $r=$e.rect;$x=PX $r[0];$y=PY $r[1];$w=$r[2]*$escala;$h=$r[3]*$escala
 Relleno '#aaa291' ($x+4) ($y+6) $w $h
 Relleno '#7d8c90' $x $y $w $h
 Relleno '#9caaac' ($x+2) ($y+2) ($w*.5-2) ($h-4)
 $p=[Drawing.Pen]::new((Color '#435a62'),2);$g.DrawRectangle($p,$x,$y,[single]$w,[single]$h);$p.Dispose()
 Linea '#5c6d72' 2 ($x+$w*.5) $y ($x+$w*.5) ($y+$h)
 for($i=12;$i -lt $h;$i+=12){Linea '#89999c' .8 ($x+3) ($y+$i) ($x+$w-3) ($y+$i)}
 $puerta=if($e.interior){'#d6aa5e'}else{'#ede9db'}
 $ancho=2.7*$escala
 switch($e.puerta){
  'N'{Linea $puerta 7 ($x+$w/2-$ancho/2) $y ($x+$w/2+$ancho/2) $y}
  'S'{Linea $puerta 7 ($x+$w/2-$ancho/2) ($y+$h) ($x+$w/2+$ancho/2) ($y+$h)}
  'E'{Linea $puerta 7 ($x+$w) ($y+$h/2-$ancho/2) ($x+$w) ($y+$h/2+$ancho/2)}
  'O'{Linea $puerta 7 $x ($y+$h/2-$ancho/2) $x ($y+$h/2+$ancho/2)}
 }
 $fs=if($detalle){29}else{25}
 Texto $e.id $x ($y+$h/2-$fs*.7) $fs '#ffffff' $w ($fs*2) $true 'Center'
}
function Calle($c){
 $puntos=$c.puntos
 for($i=0;$i -lt $puntos.Count-1;$i++){
  $a=$puntos[$i];$b=$puntos[$i+1]
  if($c.tipo -eq 'enlace'){
   $p=[Drawing.Pen]::new((Color '#4d7e75'),[single]3);$p.DashPattern=@(5.0,4.0)
   $g.DrawLine($p,(PX $a[0]),(PY $a[1]),(PX $b[0]),(PY $b[1]));$p.Dispose();continue
  }
  $tinte=if($c.tipo -eq 'servicio'){'#c9bc99'}elseif($c.tipo -eq 'pasaje'){'#a1aaa4'}else{'#d9d1b9'}
  MLinea '#b4b19f' ($c.ancho+.5) $a $b;MLinea $tinte $c.ancho $a $b
  if($c.tipo -in @('servicio','pasaje')){
   $hex=if($c.tipo -eq 'servicio'){'#4d7e75'}else{'#a86d32'}
   $p=[Drawing.Pen]::new((Color $hex),[single]2.5);$p.DashPattern=@(5.0,4.0)
   $g.DrawLine($p,(PX $a[0]),(PY $a[1]),(PX $b[0]),(PY $b[1]));$p.Dispose()
  }
 }
}
function Escena($id,$p){
 $x=PX $p[0];$y=PY $p[1];Circulo '#684f77' $x $y 22
 Texto $id ($x-22) ($y-16) 22 '#ffffff' 44 34 $true 'Center'
}

foreach($modo in @('general','carga_oficios','canteros_anclajes')){
 $general=$modo -eq 'general';$detalle=-not $general
 $w=if($general){3200}else{2700};$h=if($general){2400}else{2100}
 $imagen=[Drawing.Bitmap]::new($w,$h);$imagen.SetResolution(160,160)
 $g=[Drawing.Graphics]::FromImage($imagen);$g.SmoothingMode='AntiAlias';$g.TextRenderingHint='AntiAliasGridFit';$g.Clear((Color '#f4f0e5'))
 $lim=if($general){@(-180,-80,350,168)}elseif($modo -eq 'carga_oficios'){@(-15,-62,165,129)}else{@(-153,-70,166,128)}
 $mx=130;$my=330;$anchoMapa=if($general){2940}else{1870};$altoMapa=if($general){1410}else{1510}
 $escala=[Math]::Min($anchoMapa/$lim[2],$altoMapa/$lim[3])
 Texto 'RISCABRUNA' 100 48 62 '#263d47' 2000 90 $true
 $titulo=if($general){'Plano general · Dos mitades de una ciudad minera'}elseif($modo -eq 'carga_oficios'){'A · Distrito de Carga y Oficios · Misiones 1–7'}else{'B · Distrito de Canteros y Anclajes · Misiones 8–14'}
 Texto $titulo 103 130 34 '#52666a' 2500 58
 Texto 'Propuesta v0.1 · 09/12/2026 · Distribución para revisar, todavía no construida en el juego' 104 190 23 '#687576' 2500 45
 Linea '#9baba6' 2 104 248 ($w-104) 248

 # Terreno de base y plataformas. Las cotas no son coordenadas del mapa regional.
 if($general -or $modo -eq 'carga_oficios'){Terreno @(6,-54,130,115) '#e4ddc7'}
 if($general -or $modo -eq 'canteros_anclajes'){Terreno @(-136,-64,130,108) '#d7ded5'}
 foreach($p in $plano.plazas){
  if($general -or ($modo -eq 'carga_oficios' -and $p.rect[0] -ge 0) -or ($modo -eq 'canteros_anclajes' -and $p.rect[0] -lt 0)){MRect '#eee5cd' $p.rect}
 }
 $estadoMapa=$g.Save()
 if($detalle){$g.SetClip([Drawing.RectangleF]::new(45,320,2000,1490))}
 foreach($c in $plano.calles){
  if($general -or $c.id -eq 'pasaje_M7' -or ($modo -eq 'carga_oficios' -and ($c.id.StartsWith('A_') -or $c.id -in @('gruta','ramal_cantera'))) -or ($modo -eq 'canteros_anclajes' -and $c.id.StartsWith('B_'))){Calle $c}
 }
 $g.Restore($estadoMapa)
 foreach($e in $plano.edificios){if($general -or ($modo -eq 'carga_oficios' -and $e.id.StartsWith('A')) -or ($modo -eq 'canteros_anclajes' -and $e.id.StartsWith('B'))){Casa $e $detalle}}

 # Hitos del espacio público, fuera de los ejes de paso.
 if($general -or $modo -eq 'carga_oficios'){
  Circulo '#678e91' (PX 53) (PY -9) (2.6*$escala)
  Escena 'V1' @(28,-10);Escena 'V2' @(48,7)
  Texto 'CARGA' (PX 96) (PY 7) 22 '#6f756c' 250 35
  if($general){Texto 'A · CARGA Y OFICIOS' (PX 13) (PY -65) 31 '#3b555d' 1100 55 $true;Texto 'Cota base · 14 edificios / 6 interiores' (PX 13) (PY -60) 21 '#607174' 1000 40}
  Flecha '#536f73' @(146,0) @(135,0)
  if($general){Texto "DESDE EL PASO`nDE LOS VIENTOS" (PX 140) (PY -20) 22 '#3b555d' 240 80 $true}
  if($detalle){Texto 'Entrada desde el Paso →' (PX 96) (PY -51) 23 '#3b555d' 400 60;Texto 'Plaza de oficios' (PX 30) (PY -19) 21 '#6f756c' 400 40}
 }
 if($general -or $modo -eq 'canteros_anclajes'){
  Escena 'V3' @(-81,-25)
  if($general){Texto 'B · CANTEROS Y ANCLAJES' (PX -132) (PY -76) 31 '#3b555d' 1100 55 $true;Texto 'Terraza +6 m · 14 edificios / 4 interiores' (PX -132) (PY -71) 21 '#607174' 1000 40}
  if($detalle){Texto 'Plaza alta' (PX -96) (PY -19) 22 '#6f756c' 300 40;Texto 'Patio de anclajes' (PX -131) (PY 24) 20 '#6f756c' 390 40}
 }
 # El paso interno no es otra entrada desde el exterior.
 Circulo '#a86d32' (PX 6) (PY 0) 17
 Texto '7' ((PX 6)-17) ((PY 0)-17) 23 '#ffffff' 34 36 $true 'Center'
 if($general -or $modo -eq 'canteros_anclajes'){
  Circulo '#a86d32' (PX -145) (PY -10) 17
  Texto '7' ((PX -145)-17) ((PY -10)-17) 23 '#ffffff' 34 36 $true 'Center'
 }
 if($general){
  Texto '7 · Pasaje cubierto y atajo de B: abren al entregar M7' 1460 278 24 '#925e2e' 1450 48 $true
  Texto 'La rampa cubierta une las dos terrazas; ambos accesos conservan retorno.' 1460 321 21 '#6e7268' 1450 48
  Flecha '#4d7e75' @(-157,20) @(-157,-10)
  Texto "A CANTERAS`nDesde M1 por el ramal inferior" 38 (PY -2) 22 '#3b685e' 285 100 $true
  Texto 'Galerías y Nidal continúan fuera de este plano' 40 (PY 10) 19 '#64736a' 300 85
  Texto 'Gruta Olvidada' (PX 140) (PY 48) 21 '#3b555d' 270 48
  Texto 'Línea verde fina: conexión exterior esquemática, fuera de escala · viaje con transición' (PX -112) (PY 65) 22 '#426f64' 2200 45
 } else {
  Texto '7 · Acceso cubierto entre A y B' 145 1825 23 '#925e2e' 1100 45 $true
 }
 # Norte, escala y distinción entre hipótesis y mapa regional.
 $nx=$w-150;$ny=290;Linea '#3b555d' 3 $nx ($ny+60) $nx $ny
 Linea '#3b555d' 3 $nx $ny ($nx-10) ($ny+16);Linea '#3b555d' 3 $nx $ny ($nx+10) ($ny+16)
 Texto 'N' ($nx-18) ($ny-38) 27 '#3b555d' 36 40 $true 'Center'
 $sx=145;$sy=if($general){1760}else{1880};Linea '#52666a' 5 $sx $sy ($sx+20*$escala) $sy
 Linea '#52666a' 3 $sx ($sy-8) $sx ($sy+8);Linea '#52666a' 3 ($sx+20*$escala) ($sy-8) ($sx+20*$escala) ($sy+8)
 Texto '20 m orientativos' $sx ($sy+12) 21 '#687576' 400 35

 if($general){
  $ly=1860;Texto 'A · CARGA Y OFICIOS' 120 1800 28 '#3b555d' 1400 50 $true
  Texto 'B · CANTEROS Y ANCLAJES' 1680 1800 28 '#3b555d' 1400 50 $true
  foreach($prefix in @('A','B')){
   $x=if($prefix -eq 'A'){120}else{1680};$i=0
   foreach($e in $plano.edificios | Where-Object {$_.id.StartsWith($prefix)}){
    $marca=if($e.interior){'  · interior'}elseif($e.id -in @('A02','B03','B05')){'  · abierto'}else{''}
    Texto ($e.id+'  '+$e.nombre+$marca) $x ($ly+$i*29) 23 '#465b60' 1400 40
    $i++
   }
  }
  Texto 'V1: llegada / La Voz     V2: convocatoria M6–7     V3: respaldo y verdad M11/14' 120 2300 25 '#684f77' 2950 45
 } else {
  $sx=2110;Texto 'EDIFICIOS Y ACCESOS' $sx 285 28 '#3b555d' 530 50 $true
  $prefix=if($modo -eq 'carga_oficios'){'A'}else{'B'};$i=0
  foreach($e in $plano.edificios | Where-Object {$_.id.StartsWith($prefix)}){
   Texto $e.id $sx (350+$i*90) 27 '#3b555d' 65 50 $true
   Texto $e.nombre ($sx+78) (350+$i*90) 25 '#465b60' 430 64
   if($e.interior){Texto 'Interior transitable' ($sx+78) (385+$i*90) 18 '#99703e' 430 34}
   $i++
  }
  Texto 'Las marcas doradas indican entradas.' $sx 1650 21 '#99703e' 510 70
  $nota=if($prefix -eq 'A'){'V1 · Primer encuentro con el constructor y La Voz. V2 · Reunir a los oficios y dirigir la reapertura.'}else{'V3 · Escena pública del compañero: M11 y M14. El jefe se traslada a B01 tras abrir el distrito.'}
  Texto $nota $sx 1740 23 '#684f77' 510 160
  $pie=if($prefix -eq 'A'){'Salida a Canteras desde M1 por el ramal inferior. El distrito B abre al entregar M7.'}else{'El acceso a B desde A y el atajo desde Canteras comparten el desbloqueo de M7.'}
  Texto $pie 145 1980 24 '#426f64' 2300 50
 }
 $archivo=Join-Path $Salida ('Riscabruna_'+$modo+'_v01.png')
 $imagen.Save($archivo,[Drawing.Imaging.ImageFormat]::Png)
 $g.Dispose();$imagen.Dispose();Write-Output $archivo
}
