from pathlib import Path
import json,struct,html,shutil
r=Path.cwd();d=r/'arte_fuente/vinetas_ilustradas';datos=json.loads((r/'interfaz/narrativa/paginas_vinetas.json').read_text(encoding='utf-8'))
for clave,nombre in [('primera','01_primera_vision'),('segunda','02_segunda_vision')]:
 pagina=datos[clave];objetos=[];svg=['<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="1600" height="1400" viewBox="0 0 1600 1400">','<rect width="1600" height="1400" fill="#000000"/>']
 for i,p in enumerate(pagina['paneles']):
  nombre_imagen=Path(p['imagen']).name;archivo=r/str(p['imagen']).removeprefix('res://');png=archivo.read_bytes();iw,ih=struct.unpack('>II',png[16:24])
  x,y,w,h=p['marco'];rel=w/h;ir=iw/ih;uw=min(1,rel/ir);uh=min(1,ir/rel);fx,fy=p['foco'];u=max(0,min(fx-uw/2,1-uw));v=max(0,min(fy-uh/2,1-uh));ix=x-u*w/uw;iy=y-v*h/uh;dw=w/uw;dh=h/uh
  puntos=' '.join(f'{px},{py}' for px,py in p['poligono']);svg.append(f'<defs><clipPath id="p{i}"><polygon points="{puntos}"/></clipPath></defs><g data-panel="{i+1}" clip-path="url(#p{i})"><image x="{ix}" y="{iy}" width="{dw}" height="{dh}" preserveAspectRatio="none" xlink:href="imagenes/{nombre_imagen}"/></g>')
  objetos.extend([dict(t='clipstart',p=p['poligono']),dict(t='image',archivo=str(archivo),x=ix,y=iy,w=dw,h=dh),dict(t='clipend')])
 for borde in pagina['bordes']:
  svg.append(f'<line x1="{borde[0][0]}" y1="{borde[0][1]}" x2="{borde[1][0]}" y2="{borde[1][1]}" stroke="#071116" stroke-width="8"/>');objetos.append(dict(t='line',p=borde,c='#071116',sw=8))
 textos=pagina['dialogos'].copy()
 if clave=='primera':textos.append(dict(panel=2,rect=pagina['respuesta_nombre'],habla='{nombre}',texto='Me llamo {nombre}.'))
 for dialogo in textos:
  x,y,w,h=dialogo['rect'];svg.append(f'<g data-panel="{dialogo["panel"]+1}" clip-path="url(#p{dialogo["panel"]})"><rect x="{x}" y="{y}" width="{w}" height="{h}" fill="#13232a" fill-opacity=".94" stroke="#89958b" stroke-width="1"/><text x="{x+15}" y="{y+31}" font-size="23" fill="#c2cbb9" font-family="Georgia">{html.escape(dialogo["habla"])}</text><text x="{x+15}" y="{y+80}" font-size="35" fill="#eee6d2" font-family="Georgia">{html.escape(dialogo["texto"])}</text></g>')
  objetos.extend([dict(t='clipstart',p=pagina['paneles'][dialogo['panel']]['poligono']),dict(t='rect',x=x,y=y,w=w,h=h,c='#13232a',stroke='#89958b',sw=1),dict(t='text',x=x+15,y=y+9,s=dialogo['habla'],z=23,c='#c2cbb9',f='Georgia',panel=dialogo['panel']+1),dict(t='text',x=x+15,y=y+46,s=dialogo['texto'],z=35,c='#eee6d2',f='Georgia',panel=dialogo['panel']+1),dict(t='clipend')])
 svg.append('</svg>');(d/(nombre+'.svg')).write_text('\n'.join(svg)+'\n',encoding='utf-8');(d/(nombre+'.json')).write_text(json.dumps(dict(w=1600,h=1400,objetos=objetos,paneles=[dict(n=i+1,p=p['poligono']) for i,p in enumerate(pagina['paneles'])]),ensure_ascii=False)+'\n',encoding='utf-8')
renderer=(r/'arte_diseno/kharzun/vinetas_secuencias_v3/renderizar_paginas.ps1').read_text(encoding='utf-8-sig').replace("@('01_primer_sueno_comic','02_segunda_vision_comic')","@('01_primera_vision','02_segunda_vision')")
renderer=renderer.replace("        switch ($obj.t) {","""        switch ($obj.t) {
            'image' {
                $ilustracion=[Drawing.Image]::FromFile([string]$obj.archivo)
                $lienzo.InterpolationMode=[Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                $lienzo.DrawImage($ilustracion,[Drawing.RectangleF]::new([float]$obj.x,[float]$obj.y,[float]$obj.w,[float]$obj.h))
                $ilustracion.Dispose()
            }""")
(d/'renderizar_montajes.ps1').write_text(renderer,encoding='utf-8')
(d/'imagenes').mkdir(exist_ok=True)
for f in (r/'interfaz/narrativa/arte_vinetas').glob('*.png'):shutil.copy2(f,d/'imagenes'/f.name)
print('Montajes preparados a partir de las ilustraciones y geometrías del lector.')
