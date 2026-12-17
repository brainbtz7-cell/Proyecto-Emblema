"""Plano documental a partir de posiciones del proyecto; no ejecuta ni modifica Godot."""
from pathlib import Path
import re, json, hashlib, math, html

CARPETA=Path(__file__).resolve().parent
REPO=CARPETA.parents[2]
RUTA=REPO/'mundo/albor/distribucion_espacial.gd'
codigo=RUTA.read_text(encoding='utf-8')
recurso=(REPO/'mundo/albor/distribucion_espacial.tres').read_text(encoding='utf-8')
numero=r'(-?\d+(?:\.\d+)?)'
vector=rf'Vector2\(\s*{numero}\s*,\s*{numero}\s*\)'
def vprop(nombre):
    m=re.search(rf'\b{nombre}\s*:=\s*{vector}',codigo)
    assert m,nombre
    valor=tuple(map(float,m.groups()))
    otro=re.search(rf'^{nombre}\s*=\s*{vector}',recurso,re.M)
    return tuple(map(float,otro.groups())) if otro else valor
def diccionario(nombre):
    m=re.search(rf'\b{nombre}\s*:=\s*\{{(.*?)\}}',codigo)
    assert m,nombre
    return m.group(1)
sx,sz=vprop('separacion')
P=lambda x,z:(60+(x+46)*sx*10.5,210+(z+193)*sz*10.5)
ops=[]
def op(tipo,**datos):ops.append(dict(tipo=tipo,**datos))
def pol(puntos,color,borde=None,grosor=1):op('poligono',puntos=puntos,color=color,borde=borde,grosor=grosor)
def rect(x,y,w,h,color,borde=None):op('rectangulo',x=x,y=y,w=w,h=h,color=color,borde=borde)
def linea(puntos,color,grosor=2):op('linea',puntos=puntos,color=color,grosor=grosor)
def texto(x,y,t,tamano=22,color='#233c3c',fuente='Arial',negrita=False):op('texto',x=x,y=y,texto=t,tamano=tamano,color=color,fuente=fuente,negrita=negrita)
def elipse(x,y,w,h,color,borde=None):op('elipse',x=x,y=y,w=w,h=h,color=color,borde=borde)
def edificio(p,planta,giro,color):
    puntos=[]
    cx,cy=P(*p)
    for x,z in [(-1,-1),(1,-1),(1,1),(-1,1)]:
        dx=x*planta[0]/2; dz=z*planta[1]/2
        puntos.append((cx+(dx*math.cos(giro)+dz*math.sin(giro))*10.5,cy+(-dx*math.sin(giro)+dz*math.cos(giro))*10.5))
    pol(puntos,color,'#62553e',2)
def marca(p,n,color='#c39b50'):
    x,y=P(*p);elipse(x-17,y-17,34,34,color,'#f9edcf');texto(x-7,y-14,str(n),22,'#182c30',negrita=True)

rect(0,0,2200,1360,'#14282d')
texto(62,40,'PUERTO ALBOR',48,'#f2e5c7','Georgia')
texto(64,104,'Distribución implementada · norte arriba · una sola etapa',25,'#c8d6ce')
texto(64,147,'Posiciones leídas del proyecto. Agua y vegetación representadas de forma esquemática.',19,'#a6bbb3')
rect(54,198,1365,1000,'#96a18a','#b0b99d')

# Río según la línea continental: 14 m a cada lado, sin inventar otra ciudad.
trazado=(REPO/'mundo/salbruma/trazado_salbruma.gd').read_text(encoding='utf-8')
cauce=re.search(r'const CAUCE:.*?=\s*\[(.*?)\]',trazado).group(1)
cauce=[tuple(map(float,m)) for m in re.findall(vector,cauce)]
def rio(z):
    for (ax,az),(bx,bz) in zip(cauce,cauce[1:]):
        if z<=bz:return ax+(bx-ax)*(z-az)/(bz-az)
    return cauce[-1][0]
zs=list(range(-193,-109,2))
izq=[P(rio(z)-14,z) for z in zs]
der=[P(rio(z)+14,z) for z in reversed(zs)]
pol(izq+der,'#426f7a','#7fa3a4',3)
for z in range(-189,-113,5):
    x,y=P(rio(z),z);linea([(x-35,y),(x-12,y-3),(x+12,y),(x+35,y-3)],'#608b92',2)
texto(1222,850,'RÍO',26,'#e0ebe0','Georgia')
texto(1158,590,'Otra ribera',19,'#263f39')

# Terreno firme urbano: contorno indicativo, sin alterar las posiciones reales.
pol([P(-40,-164),P(-14,-164),P(11,-162),P(14,-153),P(15,-143),P(14,-133),P(12,-119),P(-39,-117)],'#c7b993')
for x in range(-40,51,10):linea([P(x,-191),P(x,-116)],'#a5ac91',.6)
for z in range(-190,-115,10):linea([P(-43,z),P(59,z)],'#a5ac91',.6)

# Ramal técnico separado del pueblo: el guardia y la transición no se juntan.
edificio((-11,-174),(7,32*sz),0,'#c6b792')
calles=[]
campo=re.search(r'@export var calles:.*?= (.*?)\n',codigo).group(1)
for bloque in re.findall(r'PackedVector2Array\(\[(.*?)\]\)',campo):
    puntos=[tuple(map(float,m)) for m in re.findall(vector,bloque)]
    calles.append(puntos);linea([P(*p) for p in puntos],'#e1cda3',52 if len(calles)==1 else 42)
plaza=vprop('plaza');x,y=P(*plaza);elipse(x-92,y-73,184,146,'#ddc9a2')
texto(*P(-12,-146),'PLAZA',19,'#74623e','Georgia')

# Edificios: cinco casas con plantas y giros tomados de su constructor.
solares={tuple(map(float,m[:2])):tuple(map(float,m[2:])) for m in re.findall(vector+r'\s*:\s*'+vector,diccionario('solares'))}
elementos=(REPO/'mundo/salbruma/elementos_de_salbruma.gd').read_text(encoding='utf-8')
sector=elementos.split('func _puerto_albor()')[1].split('func _cayo_de_salcristal()')[0]
casas=[]
giros={tuple(map(float,m[:2])):float(m[2]) for m in re.findall(vector+r'\s*:\s*deg_to_rad\('+numero+r'\)',diccionario('giros'))}
for i,m in enumerate(re.findall(r'_casa\('+vector+r',\s*'+vector+r',\s*'+numero+r',\s*deg_to_rad\('+numero+r'\)',sector),1):
    a,b,w,h,alto,giro=map(float,m);destino=solares[(a,b)]
    giro=giros.get((a,b),giro)
    edificio(destino,(w,h),math.radians(giro),'#a78d5e');cx,cy=P(*destino);texto(cx-12,cy-11,'V'+str(i),17,'#fff0ce',negrita=True)
    casas.append(dict(id='V'+str(i),posicion=destino,planta=[w,h],giro=giro))
actores={m[0]:(float(m[1]),float(m[2])) for m in re.findall(r'"([^"]+)"\s*:\s*'+vector,diccionario('actores'))}
taberna=actores['DescansoAlbor'];edificio(taberna,(6.8,5),math.radians(4),'#a67b4e');tx,ty=P(*taberna);texto(tx-32,ty-8,'TABERNA',13,'#fff0ce',negrita=True)
patio=vprop('patio');edificio(patio,(13*sx,12*sz),0,'#c3ae7c');tx,ty=P(*patio);texto(tx-65,ty-27,'AYUNTAMIENTO',17,'#433c2d',negrita=True);texto(tx-52,ty+3,'Patio del líder',17,'#433c2d')
for z in [patio[1]-1.6,patio[1],patio[1]+1.6]:
    x,y=P(patio[0]+8.4,z);elipse(x-4,y-4,8,8,'#755041')
# Galerías/puntos de acceso ilustrados solo para los servicios existentes.
linea([P(patio[0]+6.5,patio[1]),P(patio[0]+9,patio[1])],'#9d8e6c',24)

# Las tres pasarelas existentes y el bote de viaje al Cayo.
for a,b,ancho in [((9,-142),(17,-142),3.8),((17,-142),(27,-142),3.8),((26,-150),(26,-134),2.5)]:
    linea([P(*a),P(*b)],'#66533b',ancho*10.5+4);linea([P(*a),P(*b)],'#b19b70',ancho*10.5)
for p in [(29,-137),(22.5,-147.5)]:
    x,y=P(*p);pol([(x,y-21),(x+11,y-10),(x+11,y+15),(x,y+22),(x-11,y+15),(x-11,y-10)],'#805c3e','#dbc18a',2)
for nombre,p in actores.items():
    if nombre=='DescansoAlbor':continue
    x,y=P(*p);elipse(x-5,y-5,10,10,'#755041','#f6e2b0')
for i in range(24):
    x=-40+i*2.8
    for z in [-164,-117]:
        if z==-164 and abs(x+11)<4.8:continue
        if x>rio(z)-15:continue
        a,b=P(x,z);pol([(a-13,b-3),(a-6,b-11),(a+11,b-6),(a+14,b+6),(a-8,b+9)],'#80877a','#6e786b')

puntos=[(actores['IntrigaAlbor/TablonAlbor'],1),(actores['MercaderAlbor'],2),(actores['InstructorAlbor'],3),((taberna[0]-5,taberna[1]+1),4),((patio[0]-5,patio[1]-8),5),((25,-134),6),((-11,-177),7),((-34,-135),8)]
for p,n in puntos:marca(p,n)
linea([P(-14.5,-179),P(-7.5,-179)],'#8f553f',6)
linea([P(-11,-187),P(-11,-190)],'#e8c983',5)
x,y=P(-11,-190);pol([(x,y-14),(x-9,y+2),(x+9,y+2)],'#e8c983')
texto(*P(-34,-191),'A PRADERAS DE PIEDRA',21,'#223d37',negrita=True)
texto(*P(-34,-188.5),'Después: Bardo → Riscabruna',19,'#29473f')
texto(*P(-32,-183),'Fundido al salir del recinto',16,'#42534a')
texto(*P(-41,-131),'Al Sendero',17,'#354d42');texto(*P(-41,-128.8),'de los Faros',17,'#354d42')

# Columna separada: los rótulos no tapan edificios ni pasos.
rect(1450,198,690,1000,'#1e363a','#526e69')
texto(1485,230,'REFERENCIAS',29,'#f0dfb8','Georgia')
leyenda=[('1','Tablón de encargos',['Visible desde la llegada.']),('2','Mercader',['Junto a la plaza, al norte.']),('3','Instructor',['Espacio de práctica al sureste.']),('4','Taberna',['Interior y descanso conservados.']),('5','Ayuntamiento',['Líder y acceso con tres aldeanos.']),('6','Muelle y bote al Cayo',['Tierra firme hasta la pasarela.']),('7','Guardia de Praderas',['Bloquea el ramal hasta entregar','los siete encargos de Albor.']),('8','Entrada / salida oeste',['El guardia del veto está en el','acceso exterior al pueblo.'])]
yy=291
for numero,titulo,lineas in leyenda:
    elipse(1485,yy,34,34,'#c39b50');texto(1495,yy+3,numero,22,'#182c30',negrita=True)
    texto(1540,yy,titulo,23,'#f0dfb8',negrita=True)
    for j,linea_ in enumerate(lineas):texto(1540,yy+32+j*25,linea_,19,'#c0d1c6')
    yy+=97 if len(lineas)>1 else 85
texto(1485,1045,'V1–V5  ·  Las cinco viviendas existentes',20,'#e6d7b4')
texto(1485,1082,'●  Vecinos y puestos habituales',20,'#c0d1c6')
texto(1485,1120,'El pueblo conserva una sola etapa.',20,'#c0d1c6')

# Norte y escala en metros físicos del recinto, después de la separación X/Z.
linea([(1340,320),(1340,248)],'#eee0b7',4);pol([(1340,233),(1330,253),(1350,253)],'#eee0b7');texto(1329,205,'N',23,'#eee0b7',negrita=True)
linea([(76,1240),(286,1240)],'#e4d3ae',5);linea([(76,1233),(76,1247)],'#e4d3ae',3);linea([(286,1233),(286,1247)],'#e4d3ae',3)
texto(76,1260,'20 m · escala de posiciones',19,'#c7d4c8')
texto(445,1224,'No es una captura: plano documental de la versión implementada.',22,'#e6dbc0')
texto(445,1262,'Edificios actuales; las cuatro fachadas propuestas para Meshy aún no están generadas.',20,'#b4c7bd')

svg=['<svg xmlns="http://www.w3.org/2000/svg" width="2200" height="1360" viewBox="0 0 2200 1360">']
for o in ops:
    c=o.get('color','none');b=o.get('borde') or 'none';g=o.get('grosor',1)
    if o['tipo']=='rectangulo':svg.append(f'<rect x="{o["x"]}" y="{o["y"]}" width="{o["w"]}" height="{o["h"]}" fill="{c}" stroke="{b}"/>')
    elif o['tipo']=='elipse':svg.append(f'<ellipse cx="{o["x"]+o["w"]/2}" cy="{o["y"]+o["h"]/2}" rx="{o["w"]/2}" ry="{o["h"]/2}" fill="{c}" stroke="{b}"/>')
    elif o['tipo'] in ['poligono','linea']:
        puntos=' '.join(f'{x:.2f},{y:.2f}' for x,y in o['puntos']);tag='polygon' if o['tipo']=='poligono' else 'polyline'
        svg.append(f'<{tag} points="{puntos}" fill="{c if tag=="polygon" else "none"}" stroke="{b if tag=="polygon" else c}" stroke-width="{g}" stroke-linecap="round" stroke-linejoin="round"/>')
    else:svg.append(f'<text x="{o["x"]}" y="{o["y"]+o["tamano"]}" font-family="{o["fuente"]}" font-size="{o["tamano"]}" font-weight="{"bold" if o["negrita"] else "normal"}" fill="{c}">{html.escape(o["texto"])}</text>')
svg.append('</svg>')
(CARPETA/'albor_distribucion_actual.svg').write_text('\n'.join(svg),encoding='utf-8')
(CARPETA/'trazos.json').write_text(json.dumps(ops,ensure_ascii=False),encoding='utf-8')
fuentes=['mundo/albor/distribucion_espacial.gd','mundo/albor/distribucion_espacial.tres','mundo/albor/albor.gd','mundo/albor/salida_a_praderas.gd','mundo/salbruma/elementos_de_salbruma.gd','mundo/salbruma/trazado_salbruma.gd']
datos=dict(fecha='2026-12-17',fuentes={f:hashlib.sha256((REPO/f).read_bytes()).hexdigest() for f in fuentes},solares=casas,actores=actores,patio=patio,plaza=plaza,calles=calles,separacion=[sx,sz],nota='Posiciones reales; costa, rocas y vegetación son una representación esquemática. Recinto técnico Z+1500 omitido.')
(CARPETA/'datos_del_mapa.json').write_text(json.dumps(datos,ensure_ascii=False,indent=2),encoding='utf-8')
assert len(casas)==5 and len(calles)==5 and len(actores)==8
print('Plano SVG y datos: cinco casas, cinco calles y ocho posiciones de servicios leídas del proyecto.')
