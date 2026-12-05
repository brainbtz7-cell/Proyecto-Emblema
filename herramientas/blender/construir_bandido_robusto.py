"""Estudio del bandido robusto elegido por el creador; Blender 5.2.

Las masas se fusionan en una piel orgánica editable. La escena conserva una
colección de anatomía y otra de indumentaria; no contiene animaciones de juego.
"""
import bpy, bmesh, math, json, sys
from pathlib import Path
from mathutils import Vector
from mathutils.bvhtree import BVHTree

RAIZ = Path(__file__).resolve().parents[2]
sys.path.insert(0,str(Path(__file__).resolve().parent))
from direccion_klaimyr import Direccion
import refinar_portavoz
import rig_portavoz
import hocicos_klaimyr
argumentos_usuario=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
PERFIL=json.loads(Path(argumentos_usuario[argumentos_usuario.index('--perfil')+1]).read_text(encoding='utf-8')) if '--perfil' in argumentos_usuario else {}
DIRECCION=Direccion(PERFIL)
ARCHIVO=PERFIL.get('id','bandido_robusto_estudio')
FUENTE = RAIZ / 'arte_fuente/estudios_klaimyr'
SALIDA = RAIZ.parent / 'EstudioBandidoRobusto_RefinadoRostro'
if PERFIL:
    FUENTE=FUENTE/'catalogo'/ARCHIVO
    SALIDA=RAIZ.parent/'CatalogoKlaimyr'/ARCHIVO
FUENTE.mkdir(parents=True, exist_ok=True)
SALIDA.mkdir(parents=True, exist_ok=True)
PIELES = []
ANATOMIA = []
ROPA = []


def material(nombre, color, rugosidad=.65, metal=0):
    color=DIRECCION.material(nombre,color)
    resultado = bpy.data.materials.new(nombre)
    resultado.diffuse_color = (*color, 1)
    resultado.use_nodes = True
    nodo = resultado.node_tree.nodes.get('Principled BSDF')
    nodo.inputs['Base Color'].default_value = (*color, 1)
    nodo.inputs['Roughness'].default_value = rugosidad
    nodo.inputs['Metallic'].default_value = metal
    if 'Specular IOR Level' in nodo.inputs:
        nodo.inputs['Specular IOR Level'].default_value = .24
    return resultado


def activar(objeto):
    bpy.ops.object.select_all(action='DESELECT')
    objeto.select_set(True)
    bpy.context.view_layer.objects.active = objeto


def suavizar(objeto):
    for cara in objeto.data.polygons:
        cara.use_smooth = True


def ovalo(nombre, posicion, dimensiones, mat, unir=False):
    posicion,dimensiones=DIRECCION.masa(nombre,posicion,dimensiones,unir)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=32, ring_count=20, location=posicion)
    objeto = bpy.context.object
    objeto.name = nombre
    objeto.scale = tuple(v*.5 for v in dimensiones)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    objeto.data.materials.append(mat)
    # Redondeado de planos, no un hocico esférico: conserva aristas anatómicas suaves.
    if nombre in ['Hocico','Mandibula','Menton']:
        potencia = .65 if nombre == 'Hocico' else .78
        for vertice in objeto.data.vertices:
            for eje in range(3):
                radio=dimensiones[eje]*.5
                valor=vertice.co[eje]/radio
                vertice.co[eje]=math.copysign(abs(valor)**potencia,valor)*radio
    suavizar(objeto)
    if unir:
        PIELES.append(objeto)
    return objeto


def interpolar(puntos, pasos=6):
    salida = []
    for i in range(len(puntos)-1):
        a, b = Vector(puntos[max(0,i-1)]), Vector(puntos[i])
        c, d = Vector(puntos[i+1]), Vector(puntos[min(len(puntos)-1,i+2)])
        for j in range(pasos):
            t = j/pasos
            salida.append((b*2+(c-a)*t+(a*2-b*5+c*4-d)*t*t+(-a+b*3-c*3+d)*t*t*t)*.5)
    salida.append(Vector(puntos[-1]))
    return salida


def tubo(nombre, puntos, radios, mat, lados=16, pasos=5, unir=False):
    puntos,radios=DIRECCION.trayecto(nombre,puntos,radios,unir)
    centros = interpolar(puntos,pasos)
    vertices, caras = [], []
    for i, centro in enumerate(centros):
        tangente = (centros[min(i+1,len(centros)-1)]-centros[max(0,i-1)]).normalized()
        eje = Vector((1,0,0))
        if abs(tangente.dot(eje)) > .9:
            eje = Vector((0,1,0))
        a = tangente.cross(eje).normalized()
        b = tangente.cross(a).normalized()
        indice = min(int(i/pasos),len(radios)-2)
        t = min(i/pasos-indice,1)
        r = radios[indice]*(1-t)+radios[indice+1]*t
        for j in range(lados):
            angulo = math.tau*j/lados
            vertices.append(tuple(centro+r*(a*math.cos(angulo)+b*math.sin(angulo))))
    for i in range(len(centros)-1):
        for j in range(lados):
            caras.append((i*lados+j,i*lados+(j+1)%lados,(i+1)*lados+(j+1)%lados,(i+1)*lados+j))
    caras.append(tuple(reversed(range(lados))))
    caras.append(tuple((len(centros)-1)*lados+j for j in range(lados)))
    malla = bpy.data.meshes.new(nombre)
    malla.from_pydata(vertices,[],caras)
    malla.update()
    objeto = bpy.data.objects.new(nombre,malla)
    bpy.context.scene.collection.objects.link(objeto)
    objeto.data.materials.append(mat)
    suavizar(objeto)
    if unir:
        PIELES.append(objeto)
    return objeto


def curva(nombre, puntos, radio, mat):
    datos = bpy.data.curves.new(nombre,'CURVE')
    datos.dimensions = '3D'
    datos.resolution_u = 10
    datos.bevel_depth = radio
    datos.bevel_resolution = 3
    spline = datos.splines.new('BEZIER')
    spline.bezier_points.add(len(puntos)-1)
    for p, posicion in zip(spline.bezier_points,puntos):
        p.co = posicion
        p.handle_left_type = 'AUTO'
        p.handle_right_type = 'AUTO'
    objeto = bpy.data.objects.new(nombre,datos)
    bpy.context.scene.collection.objects.link(objeto)
    objeto.data.materials.append(mat)
    activar(objeto)
    bpy.ops.object.convert(target='MESH')
    return bpy.context.object


def superficie(nombre, vertices, caras, mat, grosor=.025, subdivision=2):
    datos = bpy.data.meshes.new(nombre)
    datos.from_pydata(vertices,[],caras)
    datos.update()
    objeto = bpy.data.objects.new(nombre,datos)
    bpy.context.scene.collection.objects.link(objeto)
    objeto.data.materials.append(mat)
    if subdivision:
        modificador = objeto.modifiers.new('Curvatura','SUBSURF')
        modificador.levels = subdivision
    if grosor:
        modificador = objeto.modifiers.new('Espesor','SOLIDIFY')
        modificador.thickness = grosor
        modificador.offset = 0
    activar(objeto)
    for modificador in list(objeto.modifiers):
        bpy.ops.object.modifier_apply(modifier=modificador.name)
    suavizar(objeto)
    return objeto


def membrana(nombre, raiz, contorno, mat):
    raiz,contorno=DIRECCION.aleta(nombre,raiz,contorno)
    if PERFIL:mat=material('Membrana',(.5,.4,.2),.75)
    borde = interpolar(contorno,5)
    r = Vector(raiz)
    vertices = [tuple(r)]
    filas = 5
    for j in range(1,filas+1):
        t = j/filas
        for punto in borde:
            p = r.lerp(punto,t)
            p.y += math.sin(t*math.pi)*.025
            vertices.append(tuple(p))
    caras = [(0,1+i+1,1+i) for i in range(len(borde)-1)]
    for j in range(filas-1):
        for i in range(len(borde)-1):
            a = 1+j*len(borde)+i
            caras.append((a,a+1,a+1+len(borde),a+len(borde)))
    objeto = superficie(nombre,vertices,caras,mat,.022,1)
    ANATOMIA.append(objeto)
    for i,punta in enumerate(contorno):
        if i%2 == 0:
            medio = r.lerp(Vector(punta),.5)
            medio.y -= .008
            radio = curva(nombre+'_radio_'+str(i),[r,medio,Vector(punta)],.012,CREMA)
            ANATOMIA.append(radio)
    return objeto


bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)
PIEL = material('Piel arena',(.60,.47,.29),.72)
CREMA = material('Vientre y membranas',(.76,.64,.43),.72)
HUESO = material('Garras',(.105,.083,.066),.48)
CRESTA = material('Crestas oseas',(.105,.075,.045),.80)
CUERO = material('Chaleco de cuero',(.10,.058,.034),.75)
TELA = material('Faja granate',(.25,.042,.048),.92)
METAL = material('Hebillas envejecidas',(.30,.21,.105),.42,.55)
OJO = material('Ojo reptiliano',(.26,.105,.018),.22)
IRIS = material('Iris ambar',(.73,.29,.038),.25)
PUPILA = material('Pupila',(.003,.002,.001),.2)
PLIEGUE = material('Pliegue natural',(.26,.18,.11),.8)

# Abdomen, tórax, pelvis y cuello con continuidad de volumen.
for nombre,pos,dim in [
 ('Torax',(0,-.025,2.88),(1.56,1.05,1.05)),
 ('Abdomen',(0,-.14,2.35),(1.66,1.23,1.43)),
 ('Vientre',(0,-.34,2.26),(1.43,1.03,1.28)),
 ('Pelvis',(0,.025,1.78),(1.39,.94,.83)),
 ('Espalda',(0,.17,2.82),(1.39,.91,1.05)),
 ('Cuello',(0,.015,3.37),(.93,.86,.80)),
 ('Craneo',(0,-.065,3.94),(1.04,.91,1.02)),
 ('Frente',(0,-.18,4.22),(.90,.72,.37)),
 ('Hocico',(0,-.58,3.87),(.94,.65,.41)),
 ('Mandibula',(0,-.44,3.65),(.94,.75,.29)),
 ('Menton',(0,-.53,3.55),(.72,.52,.20)),
]:
    ovalo(nombre,pos,dim,PIEL,True)
for lado in [-1,1]:
    ovalo('Mejilla',(lado*.40,-.285,3.89),(.43,.61,.57),PIEL,True)
    ovalo('Pomulo',(lado*.40,-.39,3.92),(.36,.43,.22),PIEL,True)
    ovalo('Parpado inferior',(lado*.405,-.525,3.985),(.31,.18,.105),PIEL,True)
    ceja = ovalo('Arco orbital',(lado*.335,-.50,4.115),(.48,.33,.155),PIEL,True)
    ceja.rotation_euler.y = -lado*PERFIL.get('ceja_inclinacion',.10)
    ovalo('Hombro',(lado*.81,.0,3.03),(.66,.71,.71),PIEL,True)
    ovalo('Brazo',(lado*.97,-.015,2.76),(.58,.59,.80),PIEL,True)
    ovalo('Codo',(lado*1.06,-.025,2.44),(.43,.46,.45),PIEL,True)
    ovalo('Antebrazo',(lado*1.13,-.10,2.20),(.47,.52,.69),PIEL,True)
    ovalo('Muneca',(lado*1.18,-.15,1.88),(.30,.33,.37),PIEL,True)
    ovalo('Palma',(lado*1.18,-.18,1.70),(.39,.34,.43),PIEL,True)
    for dedo in range(3):
        x = lado*(1.18+(dedo-1)*.115)
        largo = .25-(.035 if dedo != 1 else 0)
        tubo('Dedo',[(x,-.19,1.62),(x,-.23,1.50),(x,-.29,1.62-largo)],[.075,.067,.045],PIEL,12,4,True)
    tubo('Pulgar',[(lado*1.02,-.20,1.78),(lado*.93,-.30,1.66),(lado*.98,-.36,1.58)],[.105,.080,.048],PIEL,12,4,True)
    ovalo('Muslo',(lado*.56,.025,1.40),(.75,.83,1.01),PIEL,True)
    ovalo('Rodilla',(lado*.65,-.16,1.01),(.58,.60,.56),PIEL,True)
    ovalo('Pantorrilla',(lado*.67,.07,.69),(.54,.64,.79),PIEL,True)
    ovalo('Tobillo',(lado*.68,-.055,.33),(.39,.46,.48),PIEL,True)
    ovalo('Pie',(lado*.71,-.28,.19),(.63,.87,.30),PIEL,True)
    for dedo in range(3):
        x = lado*.71+(dedo-1)*.20
        ovalo('Dedo del pie',(x,-.59-.025*(dedo==1),.14),(.24,.54,.24),PIEL,True)

DIRECCION.extras_piel(globals())

puntos_cola = [(0,.30,1.68),(0,.77,1.38),(.22,1.25,1.09),(.63,1.63,.91),(1.11,1.80,.89),(1.55,1.81,1.01),(1.94,1.78,1.17)]
tubo('Cola posterior',puntos_cola,[.43,.41,.34,.28,.23,.18,.13],PIEL,24,8,True)

activar(PIELES[0])
for objeto in PIELES:
    objeto.select_set(True)
bpy.ops.object.join()
cuerpo = bpy.context.object
cuerpo.name = 'Cuerpo_organico'
bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
modificador = cuerpo.modifiers.new('Fusion de anatomia','REMESH')
modificador.mode = 'VOXEL'
modificador.voxel_size = .023
modificador.use_smooth_shade = True
bpy.ops.object.modifier_apply(modifier=modificador.name)
modificador = cuerpo.modifiers.new('Transiciones de volumen','SMOOTH')
modificador.factor = .65
modificador.iterations = 7
bpy.ops.object.modifier_apply(modifier=modificador.name)
ANATOMIA.append(cuerpo)
if PERFIL:
    # Una masa desconectada aquí se vería como un brazo o una mano flotante.
    vecinos=[[] for _ in cuerpo.data.vertices]
    for e in cuerpo.data.edges:
        a,b=e.vertices;vecinos[a].append(b);vecinos[b].append(a)
    pendientes=set(range(len(vecinos)));islas=[]
    while pendientes:
        origen=pendientes.pop();cola=[origen];cantidad=0
        while cola:
            actual=cola.pop();cantidad+=1
            for vecino in vecinos[actual]:
                if vecino in pendientes:pendientes.remove(vecino);cola.append(vecino)
        islas.append(cantidad)
    print('PIEL_ISLAS',sorted(islas,reverse=True),flush=True)
    assert len([n for n in islas if n>30])==1,'La anatomía contiene masas desconectadas'

# Órbitas y narinas excavadas en la piel, en vez de ojos o nariz pegados encima.
for lado in [-1,1]:
    for nombre,pos,dim in [
        ('Orbita',(lado*.405,-.54,4.055),(.245,.27,.126)),
        ('Narina',(lado*.31,-.846,4.005),(.09,.16,.065)),
    ]:
        cortador = ovalo(nombre,pos,dim,PIEL)
        if nombre == 'Narina':
            cortador.rotation_euler=Vector((0,-1,0)).rotation_difference(Vector((lado*.7,-.68,.22)).normalized()).to_euler()
        activar(cuerpo)
        booleano = cuerpo.modifiers.new(nombre,'BOOLEAN')
        booleano.operation = 'DIFFERENCE'
        booleano.solver = 'EXACT'
        booleano.object = cortador
        bpy.ops.object.modifier_apply(modifier=booleano.name)
        bpy.data.objects.remove(cortador,do_unlink=True)
    normal = Vector((lado*.52,-.85,.035)).normalized()
    centro = Vector((lado*.405,-.52,4.055))
    globo = ovalo('Ojo_'+str(lado),centro,(.19,.19,.172),OJO)
    iris = ovalo('Iris_'+str(lado),centro+normal*.086,(.112,.021,.115),IRIS)
    iris.rotation_euler = Vector((0,-1,0)).rotation_difference(normal).to_euler()
    pupila = ovalo('Pupila_'+str(lado),centro+normal*.099,(.022,.010,.084),PUPILA)
    pupila.rotation_euler = iris.rotation_euler
    ANATOMIA.extend([globo,iris,pupila])

# Densidad local de escultura: agrega detalle al rostro sin cambiar el volumen corporal.
bm=bmesh.new()
bm.from_mesh(cuerpo.data)
bmesh.ops.subdivide_edges(bm,edges=[e for e in bm.edges if all(v.co.z>3.30 for v in e.verts)],cuts=1,use_grid_fill=True)
bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
bm.to_mesh(cuerpo.data)
bm.free()
cuerpo.data.update()

for i in range(3):
    y = -.16+i*.28
    z = 4.38-i*.045
    cresta = tubo('Cresta craneal',[(0,y,z),(0,y+.13,z+.23),(0,y+.36,z+.34)],[.16-i*.012,.105-i*.01,.003],CRESTA,16,6)
    cresta.scale.x = .72
    ANATOMIA.append(cresta)
for lado in [-1,1]:
    for dedo in range(3):
        x = lado*(1.18+(dedo-1)*.115)
        largo = .25-(.035 if dedo != 1 else 0)
        z = 1.62-largo
        ANATOMIA.append(tubo('Garra de mano',[(x,-.28,z+.025),(x,-.34,z-.045),(x,-.33,z-.11)],[.053,.038,.003],HUESO,12,5))
    ANATOMIA.append(tubo('Garra de pulgar',[(lado*.98,-.36,1.59),(lado*1.02,-.40,1.52),(lado*1.08,-.39,1.50)],[.054,.032,.003],HUESO,12,5))
    for dedo in range(3):
        x = lado*.71+(dedo-1)*.20
        y = -.80-.025*(dedo==1)
        ANATOMIA.append(tubo('Garra del pie',[(x,y,.16),(x,y-.12,.13),(x,y-.22,.045)],[.090,.065,.003],HUESO,16,6))
    raiz = (lado*1.22,.08,2.25)
    contorno = [(lado*1.25,.10,2.79),(lado*1.40,.11,2.59),(lado*1.54,.11,2.61),(lado*1.46,.10,2.39),(lado*1.57,.09,2.33),(lado*1.41,.08,2.13),(lado*1.30,.05,2.02)]
    membrana('Aleta de antebrazo_'+str(lado),raiz,contorno,CREMA)
membrana('Aleta caudal',(1.91,1.78,1.16),[(2.30,1.81,1.75),(2.89,1.82,1.97),(2.67,1.80,1.57),(2.58,1.79,1.22),(2.67,1.80,.88),(2.92,1.83,.48),(2.32,1.81,.68)],CREMA)
for i,(x,y,z) in enumerate(puntos_cola[2:-1]):
    ANATOMIA.append(tubo('Lamina dorsal de cola',[(x,y,z+.18),(x+.07,y+.08,z+.30),(x+.18,y+.15,z+.35)],[.10,.065,.004],CREMA,12,4))

# Ajuste de proporción: cabeza más baja y robusta, conservando continuidad del cuello.
for objeto in ANATOMIA:
    matriz=objeto.matrix_world.copy()
    inversa=matriz.inverted()
    for vertice in objeto.data.vertices:
        p=matriz@vertice.co
        t=max(0,min(1,(p.z-3.30)/.30))
        t=t*t*(3-2*t)
        p.z -= max(0,p.z-3.53)*.18*t
        p.x *= 1-.055*t
        vertice.co=inversa@p
    objeto.data.update()
# Pliegues ventrales de bajo relieve, tallados en la piel.
for vertice in cuerpo.data.vertices:
    x,y,z=vertice.co
    if 1.98<z<3.27 and y<-.30:
        peso=max(0,min(1,(.68-abs(x))/.2))*max(0,min(1,(-y-.30)/.20))
        surco=0
        for nivel in [2.10,2.32,2.55,2.78,3.01,3.20]:
            dz=z-nivel-.16*x*x
            surco+=.015*math.exp(-dz*dz/(.025*.025))
        vertice.co.y += peso*(surco+.008*math.exp(-x*x/.0009))
cuerpo.data.update()
# Boca cerrada, esculpida como una depresión suave de la piel en lugar de una ranura abierta.
for vertice in cuerpo.data.vertices:
    x,y,z=vertice.co
    if z<3.55 or y>-.70:
        continue
    x_original=x/.945
    z_original=3.53+(z-3.53)/.82
    if abs(x_original)>.44:
        continue
    nivel=3.758-.035*(abs(x_original)/.43)**1.2
    ancho=.012
    surco=math.exp(-((z_original-nivel)/ancho)**2)
    apoyo=math.exp(-((z_original-(nivel-.022))/.022)**2)
    peso=max(0,min(1,(-y-.70)/.12))
    vertice.co.y+=peso*(.008*surco-.0025*apoyo)
cuerpo.data.update()

# La pigmentación sigue células amplias e irregulares, sin placas flotantes.
cache = {}
def semilla(celda):
    clave = tuple(celda)
    if clave not in cache:
        n = ((celda[0]*73856093)^(celda[1]*19349663)^(celda[2]*83492791)) & 0xffffffff
        cache[clave] = (((n%997)/997),((n//997%991)/991),((n//988027%983)/983),n%100)
    return cache[clave]

def tono_piel(p):
    if PERFIL.get('acabado_portavoz'):
        return refinar_portavoz.pigmento(p,DIRECCION)
    escala = .145
    c = [math.floor(v/escala) for v in p]
    menor,marca = 1e10,0
    for dx in [-1,0,1]:
        for dy in [-1,0,1]:
            for dz in [-1,0,1]:
                q = (c[0]+dx,c[1]+dy,c[2]+dz)
                r = semilla(q)
                distancia = sum((p[k]/escala-q[k]-(.15+.70*r[k]))**2 for k in range(3))
                if distancia < menor:
                    menor,marca = distancia,r[3]
    tono = Vector(DIRECCION.color('piel',(.45,.30,.15)))
    if marca < (15 if PERFIL.get('escamas') else 31):
        tono = Vector(DIRECCION.color('sombra',(.205,.135,.072)))
    elif marca < 47:
        tono = Vector(DIRECCION.color('piel',(.32,.22,.115)))*.78 if PERFIL else Vector((.32,.22,.115))
    crema = 0
    x,y,z = p
    if 1.93 < z < 3.30 and y < -.34:
        crema = max(0,min(1,(.72-abs(x))/.22))*max(0,min(1,(-y-.32)/.18))
    if 3.30 < z < 3.75 and y < -.20:
        crema = max(crema,max(0,min(1,(-y-.18)/.22)))
    if z > 3.51 and y < -.62:
        crema = max(crema,.95)
    tono = tono.lerp(Vector(DIRECCION.color('vientre',(.68,.50,.29))),crema)
    if z>3.53:
        x_original=x/.945
        z_original=3.53+(z-3.53)/.82
        if abs(x_original)<.44 and y<-.70:
            nivel_boca=3.758-.035*(abs(x_original)/.43)**1.2
            peso=math.exp(-((z_original-nivel_boca)/.008)**2)*.50
            tono=tono.lerp(Vector((.20,.115,.055)),peso)
        if -.89<y<-.72:
            peso=math.exp(-((abs(x_original)-.31)/.040)**2-((z_original-4.005)/.032)**2)*.75
            tono=tono.lerp(Vector((.15,.09,.045)),peso)
    return (*tono,1)

# Escamas en bajo relieve sobre frente y pómulos, integradas a la piel de escultura.
def detalle_facial(p):
    if PERFIL.get('acabado_portavoz'):
        return 0
    if p.z<3.68:
        return 0
    z_original=3.53+(p.z-3.53)/.82
    x_original=p.x/.945
    frente=max(0,min(1,(z_original-4.00)/.13))
    mejilla=max(0,min(1,(abs(x_original)-.32)/.12))*max(0,min(1,(z_original-3.75)/.12))
    nariz=max(0,min(1,(z_original-3.94)/.10)) if p.y<-.72 else 0
    peso=max(frente,mejilla*.85,nariz*.65)
    distancia_ojo=min((Vector((lado*.405,-.52,4.055))-Vector((x_original,p.y,z_original))).length for lado in [-1,1])
    peso*=max(0,min(1,(distancia_ojo-.14)/.07))
    if peso<=0:
        return 0
    escala=.085
    c=[math.floor(v/escala) for v in p]
    menores=[1e10,1e10]
    for dx in [-1,0,1]:
        for dy in [-1,0,1]:
            for dz in [-1,0,1]:
                q=(c[0]+dx,c[1]+dy,c[2]+dz)
                r=semilla(q)
                d=sum((p[k]/escala-q[k]-(.15+.70*r[k]))**2 for k in range(3))
                if d<menores[0]:
                    menores=[d,menores[0]]
                elif d<menores[1]:
                    menores[1]=d
    borde=(math.sqrt(menores[1])-math.sqrt(menores[0]))*escala
    t=max(0,min(1,borde/.025))
    t=t*t*(3-2*t)
    return peso*(-.0015+.0075*t)

normales=[v.normal.copy() for v in cuerpo.data.vertices]
for vertice,normal in zip(cuerpo.data.vertices,normales):
    vertice.co+=normal*detalle_facial(vertice.co)
cuerpo.data.update()

cuerpo.data.materials.clear()
cuerpo.data.materials.append(PIEL)
colores = cuerpo.data.color_attributes.new(name='Color',type='FLOAT_COLOR',domain='POINT')
for v,color in zip(cuerpo.data.vertices,colores.data):
    color.color = tono_piel(v.co)
nodo_color = PIEL.node_tree.nodes.new('ShaderNodeVertexColor')
nodo_color.layer_name = 'Color'
PIEL.node_tree.links.new(nodo_color.outputs['Color'],PIEL.node_tree.nodes.get('Principled BSDF').inputs['Base Color'])
suavizar(cuerpo)
print('ANATOMIA_FUSIONADA',len(cuerpo.data.vertices),'vertices',flush=True)

# Indumentaria separada para poder estudiar la anatomía sin taparla.
bvh = BVHTree.FromObject(cuerpo,bpy.context.evaluated_depsgraph_get())
def apoyo(angulo,z,margen=.045):
    origen=Vector((0,-.05,z))
    direccion=Vector((math.sin(angulo),-math.cos(angulo),0))
    punto,normal,_,_=bvh.ray_cast(origen,direccion,2)
    return punto+normal*margen if punto is not None else origen+direccion*.75

# Chaleco de una sola superficie, conformado sobre la piel y abierto en las axilas.
vertices=[]
caras=[]
usados={}
for cara in cuerpo.data.polygons:
    centro=cara.center
    x,y,z=centro
    factor_chaleco={'delgado':.55,'medio':.80,'femenino':.7,'femenino_fino':.65,'fornido':1.06}.get(PERFIL.get('cuerpo'),1)
    abertura=(.43 if z<2.80 else .43-(z-2.80)*.30)*factor_chaleco
    if not (2.18<z<3.34 and abs(x)<.79*factor_chaleco):
        continue
    if y<-.05 and abs(x)<abertura:
        continue
    indices=[]
    for indice in cara.vertices:
        if indice not in usados:
            vertice=cuerpo.data.vertices[indice]
            usados[indice]=len(vertices)
            vertices.append(tuple(vertice.co+vertice.normal*.045))
        indices.append(usados[indice])
    caras.append(tuple(indices))
ROPA.append(superficie('Chaleco de cuero',vertices,caras,CUERO,.045,1))
for lado in [-1,1]:
    for z in [2.43,3.02]:
        x=lado*(.47 if z<2.80 else .40)
        p,normal,_,_=bvh.ray_cast(Vector((x,-2,z)),Vector((0,1,0)),4)
        if p is None:
            continue
        p+=normal*.09
        puntos=[p+Vector((-.040,0,-.046)),p+Vector((.040,0,-.046)),p+Vector((.040,0,.046)),p+Vector((-.040,0,.046)),p+Vector((-.040,0,-.046))]
        ROPA.append(curva('Broche del chaleco',puntos,.011,METAL))

vertices=[]
for j in range(5):
    z=1.83+j*.077
    for i in range(65):
        a=math.tau*i/64
        p=apoyo(a,z,.07+.025*math.sin(a*4+j*.9))
        p.z += .045*math.sin(a*2+.3)
        vertices.append(tuple(p))
caras=[]
for j in range(4):
    for i in range(64):
        n=j*65+i
        caras.append((n,n+1,n+66,n+65))
ROPA.append(superficie('Faja granate',vertices,caras,TELA,.025,1))
# Panel de tela central, con pliegues suaves y borde irregular.
vertices=[]
for j in range(9):
    t=j/8
    for i in range(9):
        u=(i-4)/4
        ancho=PERFIL.get('pano_ancho',.40)*(1-.44*t)
        z=1.94-t*(PERFIL.get('pano_largo',.92)-.15*abs(u)+.025*math.sin(i*2.3))
        vertices.append((u*ancho,-.72-.035*math.cos(u*7)-.025*t,z))
caras=[]
for j in range(8):
    for i in range(8):
        n=j*9+i
        caras.append((n,n+1,n+10,n+9))
ROPA.append(superficie('Pano frontal',vertices,caras,TELA,.02,2))
vertices=[]
for j,z in enumerate([1.91,2.075]):
    for i in range(65):
        a=math.tau*i/64
        p=apoyo(a,z,.115)
        p.z += .045*math.sin(a*2+.3)
        vertices.append(tuple(p))
caras=[(i,i+1,i+66,i+65) for i in range(64)]
ROPA.append(superficie('Cinturon',vertices,caras,CUERO,.045,1))
ROPA.append(curva('Hebilla del cinturon',[(-.16,-.97,1.925),(.16,-.97,1.925),(.16,-.97,2.10),(-.16,-.97,2.10),(-.16,-.97,1.925)],.026,METAL))
ROPA.append(curva('Aguja de hebilla',[(0,-.994,1.935),(0,-.994,2.09)],.015,METAL))

DIRECCION.finalizar(globals())
refinar_portavoz.construir(globals())
hocicos_klaimyr.aplicar(ANATOMIA,DIRECCION)

# Colecciones y archivo nativo: la indumentaria se puede ocultar sin borrar piel.
coleccion_anatomia = bpy.data.collections.new('01_Anatomia')
coleccion_ropa = bpy.data.collections.new('02_Indumentaria')
coleccion_referencia = bpy.data.collections.new('03_Referencia_elegida')
for coleccion in [coleccion_anatomia,coleccion_ropa,coleccion_referencia]:
    bpy.context.scene.collection.children.link(coleccion)
raiz = bpy.data.objects.new(PERFIL.get('id','BandidoRobusto_Estudio'),None)
bpy.context.scene.collection.objects.link(raiz)
for lista,coleccion in [(ANATOMIA,coleccion_anatomia),(ROPA,coleccion_ropa)]:
    for objeto in lista:
        if lista is ROPA:
            objeto.name = 'Equipo_'+objeto.name
        for previa in list(objeto.users_collection):
            previa.objects.unlink(objeto)
        coleccion.objects.link(objeto)
        objeto.parent = raiz
raiz.scale = (.45,)*3
bpy.context.view_layer.update()

imagen = bpy.data.images.load(str(RAIZ/PERFIL.get('referencia','arte_fuente/referencias_aprobadas/bandido_robusto_manos_vacias_referencia.png')))
imagen.pack()
referencia = bpy.data.objects.new('Referencia_'+PERFIL.get('id','12_confirmada_por_creador'),None)
coleccion_referencia.objects.link(referencia)
referencia.empty_display_type = 'IMAGE'
referencia.data = imagen
referencia.empty_display_size = 2.1
referencia.location = (-1.7,.25,1.1)
referencia.rotation_euler = (math.pi*.5,0,0)
referencia.hide_render = True
referencia['origen'] = PERFIL.get('archivo_original','Bandido reptiliano de manos vacías.png')
referencia['seleccion'] = PERFIL.get('nombre','Número 12 elegido explícitamente por el creador el 24/11/2026')
raiz['estado'] = 'Estudio de forma pendiente de revisión visual; no integrado en campaña'
raiz['anatomia'] = 'Bípedo: dos piernas, dos brazos, una cola posterior con aleta'

foco=None
if PERFIL:
    foco=bpy.data.objects.new('FocoRostro',None)
    bpy.context.scene.collection.objects.link(foco)
    foco.parent=raiz
    foco.location=DIRECCION.punto(Vector((0,-.15,3.88)))

# Exportación de la pieza visible; no exportar el estudio de luces o la referencia.
activar(raiz)
for objeto in ANATOMIA+ROPA:
    objeto.select_set(True)
if foco is not None:foco.select_set(True)
exportacion=RAIZ/'personajes/modelos/klaimyr/catalogo'/(ARCHIVO+'.glb') if PERFIL else RAIZ/'personajes/modelos/klaimyr/bandido_robusto_estudio.glb'
argumentos_exportacion = dict(filepath=str(exportacion),export_format='GLB',use_selection=True,export_animations=False,export_cameras=False,export_lights=False,export_apply=True,export_materials='EXPORT')
propiedades = bpy.ops.export_scene.gltf.get_rna_type().properties.keys()
if 'export_all_vertex_colors' in propiedades:
    argumentos_exportacion['export_all_vertex_colors'] = True
bpy.ops.export_scene.gltf(**argumentos_exportacion)
rig_portavoz.construir(globals(),raiz,argumentos_exportacion)

limites=[o.matrix_world@Vector(v) for o in ANATOMIA+ROPA for v in o.bound_box]
minimo=Vector(tuple(min(p[i] for p in limites) for i in range(3)))
maximo=Vector(tuple(max(p[i] for p in limites) for i in range(3)))
centro=(minimo+maximo)*.5
escena=bpy.context.scene
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,minimo.z-.006))
piso=bpy.context.object
piso.name='Piso_del_estudio'
piso.data.materials.append(material('Fondo neutro',(.115,.13,.135),.95))
escena.world.color=(.19,.19,.19)
for nombre,pos,energia,tamano in [('Luz_principal',(-3,-4,4),500,3.5),('Luz_relleno',(4,-2,2.5),260,3),('Luz_recorte',(1,3,3.5),600,2.5)]:
    datos=bpy.data.lights.new(nombre,'AREA')
    datos.energy=energia
    datos.shape='DISK'
    datos.size=tamano
    luz=bpy.data.objects.new(nombre,datos)
    escena.collection.objects.link(luz)
    luz.location=centro+Vector(pos)
    luz.rotation_euler=(centro-luz.location).to_track_quat('-Z','Y').to_euler()
datos=bpy.data.cameras.new('Camara_estudio')
camara=bpy.data.objects.new('Camara_estudio',datos)
escena.collection.objects.link(camara)
escena.camera=camara
camara.data.type='ORTHO'
camara.data.ortho_scale=max(maximo.z-minimo.z,maximo.x-minimo.x)*1.22
camara.location=centro+Vector((3.4,-6,1.4))
camara.rotation_euler=(centro-camara.location).to_track_quat('-Z','Y').to_euler()
# Encuadre en el plano de la cámara: incluir la aleta posterior sin recortarla.
rotacion=camara.rotation_euler.to_quaternion()
derecha=rotacion@Vector((1,0,0))
arriba=rotacion@Vector((0,1,0))
xs=[p.dot(derecha) for p in limites]
ys=[p.dot(arriba) for p in limites]
desplazamiento=derecha*((min(xs)+max(xs))*.5-centro.dot(derecha))+arriba*((min(ys)+max(ys))*.5-centro.dot(arriba))
centro+=desplazamiento
camara.location=centro+Vector((3.4,-6,1.4))
camara.data.ortho_scale=max(max(xs)-min(xs),max(ys)-min(ys))*1.20
escena.render.engine='CYCLES'
escena.cycles.samples=24
escena.cycles.use_denoising=True
escena.render.resolution_x=1100
escena.render.resolution_y=1100
escena.render.resolution_percentage=100
escena.view_settings.view_transform='AgX'
activar(cuerpo)
for espacio in bpy.data.screens:
    for area in espacio.areas:
        if area.type=='VIEW_3D':
            area.spaces.active.region_3d.view_perspective='CAMERA'
            area.spaces.active.shading.type='MATERIAL'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(FUENTE/(ARCHIVO+'.blend')))

resumen={'revision_visual':1 if PERFIL else 2,'prioridad':'Adaptación del diseño por referencia' if PERFIL else 'Rostro, elegida por el creador','referencia':PERFIL.get('archivo_original','Bandido reptiliano de manos vacías.png'),'numero_confirmado':PERFIL.get('numero_referencia',12),'perfil':PERFIL.get('id','robusto_aprobado'),'vertices_piel':len(cuerpo.data.vertices),'caras_piel':len(cuerpo.data.polygons),'objetos_anatomia':len(ANATOMIA),'objetos_indumentaria':len(ROPA),'altura_exportada':maximo.z-minimo.z,'minimo':list(minimo),'maximo':list(maximo),'estado':'Portavoz jugable con rig inicial; animación procedural en Godot' if PERFIL.get('rig_jugable') else 'Estudio; sin rig ni animaciones, pendiente de revisión del creador'}
resumen['ajuste_hocico']=hocicos_klaimyr.configuracion(DIRECCION)
(FUENTE/(ARCHIVO+'.json')).write_text(json.dumps(resumen,ensure_ascii=False,indent=2),encoding='utf-8')
if PERFIL.get('acabado_portavoz') and PERFIL.get('rig_jugable'):
    import refinar_portavoz_actual
    refinar_portavoz_actual.construir()
    resumen=json.loads((FUENTE/(ARCHIVO+'.json')).read_text(encoding='utf-8'))
print('ESTUDIO_GUARDADO',json.dumps(resumen),flush=True)
argumentos=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
if '--sin-render' not in argumentos:
    escena.render.filepath=str(SALIDA/'01_estudio_tres_cuartos.png')
    bpy.ops.render.render(write_still=True)
print('BANDIDO_ROBUSTO_CONSTRUIDO',flush=True)
