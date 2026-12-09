"""Biblioteca individual de los 28 solares del plano aprobado. Sin descargas.

Comparte técnicas de construcción con las fachadas; cada solar tiene revisión propia.
Blender --background --python herramientas/blender/construir_ciudad_riscabruna.py
"""
import bpy, math, json, importlib.util, hashlib
import runpy
from pathlib import Path

RAIZ=Path(__file__).resolve().parents[2]
spec=importlib.util.spec_from_file_location('fachadas',Path(__file__).with_name('construir_fachadas_riscabruna.py'))
f=importlib.util.module_from_spec(spec);spec.loader.exec_module(f)
SALIDA=RAIZ/'mundo/riscabruna_ciudad/modelos'
FUENTE=RAIZ/'arte_fuente/riscabruna_ciudad'
SALIDA.mkdir(parents=True,exist_ok=True);FUENTE.mkdir(parents=True,exist_ok=True)
plano=json.loads((RAIZ/'arte_diseno/riscabruna/plano_riscabruna_v01.json').read_text(encoding='utf8'))

# Rol, revoque, muro, plantas, cubierta, galería y revisión individual.
REVISIONES={
'A01':('almacen','marfil',5.7,1,'dos_aguas',False,'Portón de carga, ventilación y lucarna; acopios laterales, eje de descarga libre.'),
'A02':('registro','salvia',5.3,1,'lima',True,'Galería cívica de tres vanos; mesa pública y tablillas bajo techo.'),
'A03':('taberna','ocre',4.8,1,'lima',True,'Frente largo y galería de madera; mesas, banco y señal común de descanso.'),
'A04':('cuidados','marfil',3.9,1,'lima',True,'Volumen bajo, acceso ancho y lino crudo; estancia tranquila para cuidados.'),
'A05':('mercado','terracota',4.0,1,'dos_aguas',True,'Toldo largo con exposición lateral, portón central y estantes de mercancías.'),
'A06':('herreria','marfil',4.9,1,'dos_aguas',False,'Fachada industrial, chimenea alta y patio de herramientas; entrada sin toldo sobre la calle.'),
'A07':('textiles','salvia',4.6,1,'lima',False,'Bastidores con lino/lana y umbral corto; acceso despejado junto al circuito.'),
'A08':('deposito','ocre',4.5,1,'dos_aguas',False,'Portón sencillo, ventilación alta y paquetes ordenados sin chimenea.'),
'A09':('vivienda','marfil',3.35,1,'lima',False,'Casa baja, teja a cuatro aguas y pequeño umbral de piedra.'),
'A10':('vivienda','terracota',6.5,2,'dos_aguas',False,'Casa estrecha de dos plantas, ventanas altas y franja entre pisos.'),
'A11':('vivienda','ocre',3.85,1,'dos_aguas',False,'Vivienda más alta de una planta, postigos y banco lateral.'),
'A12':('vivienda','salvia',6.8,2,'lima',False,'Casa de esquina de dos plantas, acceso orientado al oeste y ventanas laterales.'),
'A13':('cobertizo','marfil',3.2,1,'dos_aguas',False,'Cobertizo bajo con herramientas en bastidor y doble hoja sencilla.'),
'A14':('puesto','terracota',3.45,1,'lima',False,'Puesto pequeño de llegada, nicho de avisos y umbral de piedra.'),
'B01':('jefe','marfil',7.65,2,'lima',True,'Casa cívica de dos plantas, galería central y despacho con mesa grande.'),
'B02':('archivo','salvia',7.4,2,'dos_aguas',True,'Archivo vertical, ventanas superiores, estantes y galería de tres arcos.'),
'B03':('galeria','marfil',5.3,1,'lima',True,'Sala pública abierta sobre columnas: no es otra casa con ventanas.'),
'B04':('constructor','ocre',4.4,1,'dos_aguas',False,'Taller de planos, caballetes y estantes; acceso ancho sin pórtico monumental.'),
'B05':('anclajes','terracota',4.2,1,'dos_aguas',True,'Nave de oficio con toldo, herramientas y acopios; trabajo visible bajo cubierta.'),
'B06':('familias','ocre',6.8,2,'lima',True,'Casa comunitaria de dos plantas, entrada amplia y sala de bancos.'),
'B07':('vivienda','salvia',3.4,1,'lima',False,'Casa baja de canteros, umbral corto que no invade el callejón.'),
'B08':('vivienda','marfil',6.5,2,'dos_aguas',False,'Vivienda alta con dos ventanas superiores, distinta a la vecina baja.'),
'B09':('vivienda','terracota',3.7,1,'dos_aguas',False,'Vivienda de patio, postigos oscuros y banco fuera del acceso.'),
'B10':('vivienda','ocre',6.9,2,'lima',False,'Casa de esquina alta y techo a cuatro aguas; ropa tendida al costado.'),
'B11':('almacen','marfil',4.7,1,'dos_aguas',False,'Almacén horizontal de piedra cortada, portón y apoyo de carga lateral.'),
'B12':('cooperativa','salvia',5.35,1,'lima',True,'Edificio de oficios con galería de reunión y mesa comunitaria.'),
'B13':('vivienda','terracota',6.4,2,'lima',False,'Casa del encargado de dos plantas, fachada estrecha y porche eliminado del paso.'),
'B14':('cobertizo','ocre',3.25,1,'dos_aguas',False,'Pequeño cobertizo con banco de herramientas y puerta orientada al callejón.'),
}

def borrar_parte(root,prefijo):
    for o in list(root.children):
        if o.name.startswith(prefijo):bpy.data.objects.remove(o,do_unlink=True)

def cubierta_lima(root,w,d,h,subida):
    m=f.Malla();w+=.85;d+=.85
    medio=abs(w-d)*.5
    corto=min(w,d)*.5
    orientado_x=w>=d
    def z(x,y):return h+subida*max(0,min((d*.5-abs(y))/corto,(w*.5-abs(x))/corto))
    nx=math.ceil(w/.45);ny=math.ceil(d/.5)
    for j in range(ny):
        for i in range(nx):
            x0=-w/2+w*i/nx;x1=-w/2+w*(i+1)/nx
            y0=-d/2+d*j/ny;y1=-d/2+d*(j+1)/ny
            puntos=[(x0,y0,z(x0,y0)),(x1,y0,z(x1,y0)),(x1,y1,z(x1,y1)),(x0,y1,z(x0,y1))]
            m.cara(puntos,f.TEJA)
            # Juntas elevadas, con soporte continuo debajo: nunca perforan el techo.
            for k in range(5):
                a=k*math.pi/5;b=(k+1)*math.pi/5;r=.045
                xx0=x0+r*math.cos(a);xx1=x0+r*math.cos(b)
                m.cara([(xx0,y0,z(x0,y0)+r*math.sin(a)+.012),(xx1,y0,z(x0,y0)+r*math.sin(b)+.012),
                        (xx1,y1,z(x0,y1)+r*math.sin(b)+.012),(xx0,y1,z(x0,y1)+r*math.sin(a)+.012)],f.TEJA)
    for s in [-1,1]:
        m.caja((0,s*d/2,h-.06),(w,.15,.18),f.MADERA)
        m.caja((s*w/2,0,h-.06),(.15,d,.18),f.MADERA)
        for t in [-1,1]:
            inicio=(s*medio,0,h+subida+.04) if orientado_x else (0,t*medio,h+subida+.04)
            m.palo(inicio,(s*w/2,t*d/2,h+.04),.075,f.TEJA_CLARA,lados=8)
    if medio>.1:
        a=(-medio,0,h+subida+.04) if orientado_x else (0,-medio,h+subida+.04)
        b=(medio,0,h+subida+.04) if orientado_x else (0,medio,h+subida+.04)
        m.palo(a,b,.09,f.TEJA_CLARA,lados=10)
    m.objeto('CubiertaLima',root)

def galeria_publica(nombre,w,d,h):
    root=f.raiz(nombre);base=f.Malla();f.cimentar(base,w,d)
    base.caja((0,0,.30),(w,d,.16),f.CLARA)
    base.objeto('Basamento',root,.015)
    columnas=f.Malla();vanos=4;paso=(w-1.2)/vanos
    for y in [-d/2+.4,d/2-.4]:
        for i in range(vanos+1):
            x=-w/2+.6+i*paso
            columnas.caja((x,y,.55),(.82,.82,.35),f.CLARA)
            columnas.palo((x,y,.72),(x,y,3.3),.25,f.CLARA,.21,14)
            columnas.caja((x,y,3.4),(.7,.7,.22),f.CLARA)
        for i in range(vanos):f.arco(columnas,-w/2+.6+(i+.5)*paso,y,3.55,paso/2-.35,.20,.40)
        columnas.caja((0,y,h-.12),(w,.5,.35),f.CLARA)
    for x in [-w/2+.6,w/2-.6]:columnas.caja((x,0,h-.12),(.5,d,.35),f.CLARA)
    columnas.objeto('ColumnasYArcos',root,.01)
    cubierta_lima(root,w,d,h,1.7)
    return root

def detalles_de_oficio(root,rol,w,d,h,pisos):
    m=f.Malla();frente=-d/2
    if rol in ['almacen','deposito','anclajes']:
        for i in range(4):
            x=-w*.34+(i%2)*.72
            m.caja((x,frente-.55,(i//2)*.66+.34),(.66,.75,.64),f.MADERA_CLARA)
            for sx in [-.22,.22]:m.caja((x+sx,frente-.96,(i//2)*.66+.34),(.055,.04,.62),f.MADERA)
        for s in [-1,1]:m.palo((s*(w*.35),frente-.21,1.7),(s*(w*.35),frente-.21,2.6),.08,f.HIERRO,lados=8)
        if rol=='almacen' and w>18:
            m.caja((0,0,h+2.05),(w*.28,1.8,.7),f.MADERA)
            for s in [-1,1]:m.caja((0,s*.92,h+2.03),(w*.25,.04,.37),f.SOMBRA)
            f.techo(m,w*.28,1.8,h+2.40,.45)
    if rol in ['taberna','familias','galeria']:
        for s in [-1,1]:
            x=s*w*.31;y=frente-1.0 if rol!='galeria' else s*d*.24
            f.banco(m,x,y)
            if rol=='taberna':
                m.palo((x,y+.9,.10),(x,y+.9,.77),.13,f.MADERA,lados=10)
                m.palo((x,y+.9,.77),(x,y+.9,.85),.55,f.MADERA_CLARA,lados=16)
                f.vasija(m,(x,y+.9,.86),.11)
        if rol=='taberna':
            m.caja((-w*.34,d/2,h+.5),(1.2,1.0,2.0),f.OSCURA)
            m.caja((-w*.34,d/2,h+1.55),(1.45,1.25,.2),f.CLARA)
    if rol in ['cuidados','textiles','cooperativa']:
        for s in [-1,1]:
            x=s*w*.33
            m.palo((x-.60,frente-.5,.1),(x-.60,frente-.5,2.4),.045,f.MADERA)
            m.palo((x+.60,frente-.5,.1),(x+.60,frente-.5,2.4),.045,f.MADERA)
            m.caja((x,frente-.50,1.65),(1.1,.055,1.35),f.LINO if s<0 else f.TELA)
    if rol=='mercado':
        for s in [-1,1]:
            x=s*w*.31
            m.caja((x,frente-.7,.7),(2.2,1.0,.18),f.MADERA)
            for i in range(4):f.vasija(m,(x+(i-1.5)*.45,frente-.7,.8),.16)
    if rol in ['herreria','constructor','cobertizo']:
        x=-w*.32;y=frente-.65
        m.caja((x,y,.8),(2.2,.85,.18),f.MADERA_CLARA)
        for s in [-1,1]:m.caja((x+s*.8,y,.4),(.15,.7,.8),f.MADERA)
        for i in range(4):
            m.palo((x-.75+i*.45,y,.93),(x-.55+i*.45,y,1.16),.045,f.HIERRO,lados=6)
        if rol=='constructor':m.caja((x,y,.91),(1.3,.65,.02),f.LINO)
        if rol=='herreria':
            # La nave nueva es más alta que la muestra: el tiro debe superar su cubierta.
            alto=h+2.9
            m.caja((w/2-.8,.7,alto-.75),(.78,.78,1.5),f.OSCURA)
            m.caja((w/2-.8,.7,alto+.04),(1.05,1.05,.18),f.CLARA)
            m.caja((w/2-.8,.7,alto+.15),(.64,.64,.04),f.SOMBRA)
    if rol in ['registro','archivo','jefe','puesto']:
        for s in [-1,1]:
            x=s*w*.33
            m.caja((x,frente-.25,2.0),(1.1,.14,1.3),f.MADERA)
            for k in range(3):m.caja((x,frente-.34,1.65+k*.3),(.85,.04,.22),f.LINO)
    if rol=='vivienda':
        f.banco(m,-w*.30,frente-.55)
        f.vasija(m,(w*.34,frente-.40,0),.25)
        if pisos==2:
            # Alero corto de la puerta, distinto del porche de las muestras iniciales.
            f.faldon(m,-1.4,1.4,frente-.1,frente-.95,3.1,2.95,f.TEJA)
    m.objeto('OficioYPatio',root,.012)

modelos=[]
for e in plano['edificios']:
    clave=e['id'];rol,color,h,pisos,techo,porche,revision=REVISIONES[clave]
    x,z,w,d=e['rect'];lado=e['puerta'];giro={'S':0,'N':math.pi,'E':math.pi/2,'O':-math.pi/2}[lado]
    if lado in ['E','O']:w,d=d,w
    w-=.9;d-=.9
    familia='civico' if rol in ['registro','jefe','archivo','cooperativa'] else 'taller' if rol in ['almacen','deposito','mercado','herreria','anclajes','constructor','cobertizo'] else 'vivienda'
    cfg={'familia':familia,'color':color,'ancho':w,'fondo':d,'muro':h,'pisos':pisos,'subida_techo':1.45 if h<4 else 1.9,'puertas_separadas':True,
         'radio_puerta':1.3 if e['interior'] else .95,'arranque_puerta':1.8}
    root=galeria_publica('Edificio_'+clave,w,d,h) if rol=='galeria' else f.construir('Edificio_'+clave,cfg)
    borrar_parte(root,'Utileria')
    if not porche:borrar_parte(root,'Galeria')
    if rol!='herreria' and familia=='taller':
        # La chimenea pertenece a la herrería; las otras naves no heredan una fragua genérica.
        for o in root.children:
            if o.name.startswith('Basamento'):
                m=f.Malla();f.cimentar(m,w,d)
                replacement=m.objeto('BaseDePiedra',root,.015);bpy.data.objects.remove(o,do_unlink=True);break
        # Las coronas de chimenea están en carpintería: se filtran por su volumen trasero.
        for o in root.children:
            if o.name.startswith('PiedraYCarpinteria'):
                import bmesh
                bm=bmesh.new();bm.from_mesh(o.data)
                caras=[p for p in bm.faces if all(abs(v.co.x-(w/2-.8))<.86 and abs(v.co.y-.7)<.86 and v.co.z>5 for v in p.verts)]
                bmesh.ops.delete(bm,geom=caras,context='FACES');bm.to_mesh(o.data);bm.free()
    if techo=='lima' and rol!='galeria':
        borrar_parte(root,'Cubierta');cubierta_lima(root,w,d,h,cfg['subida_techo'])
    if porche and rol in ['taberna','cuidados','familias']:
        # Galería de madera más ancha, construida por función; no se escala la puerta.
        borrar_parte(root,'Galeria');m=f.Malla();prof=1.5
        for xx in [-w*.38,-2,2,w*.38]:m.palo((xx,-d/2-prof,.0),(xx,-d/2-prof,2.8),.105,f.MADERA)
        f.faldon(m,-w*.43,w*.43,-d/2-.05,-d/2-prof-.3,3.1,2.9,f.TEJA)
        m.caja((0,-d/2-prof,2.77),(w*.86,.20,.20),f.MADERA)
        m.objeto('GaleriaDeMadera',root,.012)
    detalles_de_oficio(root,rol,w,d,h,pisos)
    # Tres peldaños cortos dejan la puerta conectada; la colisión posterior será una rampa.
    if not porche and rol!='galeria':
        m=f.Malla()
        for i in range(3):m.caja((0,-d/2-.25-i*.28,.26-i*.08),(2.7,.65,.14),f.CLARA)
        m.objeto('Umbral',root,.012)
    bpy.ops.object.select_all(action='DESELECT');root.select_set(True)
    for o in root.children_recursive:o.select_set(True)
    bpy.context.view_layer.objects.active=root
    ruta=SALIDA/(clave+'.glb')
    bpy.ops.export_scene.gltf(filepath=str(ruta),use_selection=True,export_format='GLB',export_yup=True,export_apply=True,export_cameras=False,export_lights=False)
    e.update({'rol':rol,'color':color,'altura':h,'pisos':pisos,'cubierta':techo,'galeria':porche,'revision':revision,
              'modelo_ancho':w,'modelo_fondo':d,'giro':giro,'radio_puerta':cfg['radio_puerta'],'modelo':'res://mundo/riscabruna_ciudad/modelos/'+clave+'.glb'})
    puntos=[]
    for o in root.children:
        if o.type!='MESH':continue
        for v in o.data.vertices:
            xx,zz=v.co.x,-v.co.y
            puntos.append((x+e['rect'][2]/2+math.cos(giro)*xx+math.sin(giro)*zz,
                           z+e['rect'][3]/2-math.sin(giro)*xx+math.cos(giro)*zz))
    limites=[min(p[0] for p in puntos),min(p[1] for p in puntos),max(p[0] for p in puntos),max(p[1] for p in puntos)]
    modelos.append({'id':clave,'sha256':hashlib.sha256(ruta.read_bytes()).hexdigest(),'revision':revision,'limites_visuales':limites})
    print('CIUDAD_EXPORTADA',clave,rol,color,h,flush=True)

plano['estado']='Construcción urbana independiente: no migra todavía misiones o guardados de aventura.'
(SALIDA.parent/'distribucion.json').write_text(json.dumps(plano,ensure_ascii=False,indent=2),encoding='utf8')
incidencias=[]
for i,a in enumerate(modelos):
    for b in modelos[i+1:]:
        if a['id'][0]!=b['id'][0]:continue
        x,z,u,v=a['limites_visuales'];xx,zz,uu,vv=b['limites_visuales']
        if min(u,uu)>max(x,xx)+.02 and min(v,vv)>max(z,zz)+.02:incidencias.append([a['id'],b['id']])
(FUENTE/'revisiones_por_edificio.json').write_text(json.dumps({'edificios':modelos,'solapamientos_de_envolventes':incidencias},ensure_ascii=False,indent=2),encoding='utf8')
bpy.context.preferences.filepaths.save_version=0;bpy.context.preferences.filepaths.file_preview_type='NONE'
bpy.ops.wm.save_as_mainfile(filepath=str(FUENTE/'Ciudad_Riscabruna.blend'))
print('CIUDAD_FINAL',len(modelos),'modelos individuales',flush=True)
print('CIUDAD_ENVOLVENTES',incidencias,flush=True)
runpy.run_path(str(RAIZ/'herramientas/diseno/generar_solares_riscabruna.py'),run_name='__main__')
