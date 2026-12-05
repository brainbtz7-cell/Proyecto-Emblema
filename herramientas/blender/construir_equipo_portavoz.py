"""Primer conjunto desmontable: piezas originales provisionales sobre el rig vigente."""
import bpy, sys, math, json, hashlib
from pathlib import Path
from mathutils import Vector
from mathutils.bvhtree import BVHTree
sys.path.insert(0,str(Path(__file__).resolve().parent))
from direccion_klaimyr import Direccion, rgb
from hocicos_klaimyr import suave

RAIZ=Path(__file__).resolve().parents[2]
FUENTE=RAIZ/'arte_fuente/equipo_portavoz'
MODELOS=RAIZ/'objetos/modelos/armaduras/portavoz'
BASE=RAIZ/'arte_fuente/estudios_klaimyr/catalogo/portavoz_klaimyr/portavoz_klaimyr.blend'
CONFIG=FUENTE/'primer_conjunto.json'
bpy.ops.wm.open_mainfile(filepath=str(BASE))
c=json.loads(CONFIG.read_text(encoding='utf-8'))
d=Direccion(json.loads((RAIZ/'arte_fuente/estudios_klaimyr/perfiles/portavoz_klaimyr.json').read_text(encoding='utf-8')))
raiz=bpy.data.objects['portavoz_klaimyr'];rig=bpy.data.objects['RigPortavoz'];cuerpo=bpy.data.objects['Cuerpo_organico']
# Sólo la copia de trabajo: jerarquía explícita para exportar pieles sin búsquedas por nombre.
for o in list(raiz.children_recursive):
    if o.type=='MESH' and any(m.type=='ARMATURE' and m.object==rig for m in o.modifiers):
        global_previa=o.matrix_world.copy();o.parent=rig;o.matrix_world=global_previa
matriz=raiz.matrix_world.inverted()@cuerpo.matrix_world
vertices_cuerpo=[matriz@v.co for v in cuerpo.data.vertices]
cuerpo.data.calc_loop_triangles()
triangulos=[tuple(t.vertices) for t in cuerpo.data.loop_triangles]
bvh=BVHTree.FromPolygons(vertices_cuerpo,triangulos,all_triangles=True)
# La cobertura se ajusta también a escamas y crestas, no sólo a la piel interior.
vs_cobertura=[];fs_cobertura=[]
for o in raiz.children_recursive:
    if o.type!='MESH' or o.name.startswith('Equipo_') or o.name=='Acabado2_Lazo de lino':continue
    m=raiz.matrix_world.inverted()@o.matrix_world;inicio=len(vs_cobertura)
    vs_cobertura.extend(m@v.co for v in o.data.vertices)
    fs_cobertura.extend(tuple(inicio+i for i in p.vertices) for p in o.data.polygons)
cobertura=BVHTree.FromPolygons(vs_cobertura,fs_cobertura,all_triangles=False)
coleccion=bpy.data.collections.new('Primer conjunto desmontable');bpy.context.scene.collection.children.link(coleccion)
piezas={id:[] for id in ['tutorial_piece','casco_sencillo','brazales_sencillos','protector_cola']}


def material(nombre,color,metal=0):
    m=bpy.data.materials.new(nombre);m.use_nodes=True;n=m.node_tree.nodes.get('Principled BSDF')
    n.inputs['Base Color'].default_value=(*rgb(color),1);n.inputs['Metallic'].default_value=metal;n.inputs['Roughness'].default_value=.70
    return m


cuero=material('Cuero del primer conjunto',c['cuero'])
hierro=material('Metal mate costero',c['metal'],.45)
borde=material('Cantos de cuero',c['borde'])
bronce=material('Remaches apagados',c['remaches'],.55)


def pesos_cuerpo(p):
    q,n,indice,_=bvh.find_nearest(p)
    indices=triangulos[indice];a,b,z=[vertices_cuerpo[i] for i in indices]
    u,v,w=b-a,z-a,q-a;uu,uv,vv,wu,wv=u.dot(u),u.dot(v),v.dot(v),w.dot(u),w.dot(v)
    denominador=uu*vv-uv*uv
    bv=(vv*wu-uv*wv)/denominador if abs(denominador)>1e-12 else 0
    bw=(uu*wv-uv*wu)/denominador if abs(denominador)>1e-12 else 0
    factores=[max(0,1-bv-bw),max(0,bv),max(0,bw)];pesos={}
    for i,f in zip(indices,factores):
        for g in cuerpo.data.vertices[i].groups:
            nombre=cuerpo.vertex_groups[g.group].name;pesos[nombre]=pesos.get(nombre,0)+g.weight*f
    elegidos=sorted(pesos.items(),key=lambda p:-p[1])[:4];suma=sum(w for _,w in elegidos)
    return [(n,w/suma) for n,w in elegidos if w>1e-8]


def malla(nombre,vs,fs,mat,id,hueso=None,espesor=None,ribete=None,indices_ribete=None,normal_espesor=None):
    # Las dos caras del espesor necesitan exactamente las mismas diagonales.
    # Un quad no plano triangulado al revés puede cortar su propia cara exterior.
    trianguladas=[];ribetes=set()
    for i,cara in enumerate(fs):
        for j in range(1,len(cara)-1):
            if i in (indices_ribete or []):ribetes.add(len(trianguladas))
            trianguladas.append((cara[0],cara[j],cara[j+1]))
    fs=trianguladas;indices_ribete=ribetes
    # Orientar cada cara según la piel evita interiores oscuros en superficies abiertas.
    caras=[]
    for cara in fs:
        a,b,z=[Vector(vs[i]) for i in cara[:3]];normal=(b-a).cross(z-a)
        _,n,_,_=bvh.find_nearest((a+b+z)/3)
        caras.append(tuple(reversed(cara)) if normal.dot(n)<0 else cara)
    if id=='protector_cola' or normal_espesor is not None:
        # Espesor por la normal de la piel: evita ingletes que se cruzan en los bordes de cola.
        vs=list(vs);cantidad=len(vs);originales=list(caras);aristas={};ribetes=set(indices_ribete or [])
        grosor=c['espesor_prenda'] if espesor is None else espesor
        for p in list(vs):
            _,n,_,_=bvh.find_nearest(p)
            vs.append(Vector(p)-(normal_espesor if normal_espesor is not None else n)*grosor)
        for i,cara in enumerate(originales):
            if i in ribetes:ribetes.add(len(caras))
            caras.append(tuple(j+cantidad for j in reversed(cara)))
            for a,b in zip(cara,cara[1:]+cara[:1]):
                aristas.setdefault(tuple(sorted((a,b))),[]).append((a,b,i))
        for lista in aristas.values():
            if len(lista)!=1:continue
            a,b,i=lista[0]
            if i in ribetes:ribetes.add(len(caras))
            caras.append((a,a+cantidad,b+cantidad,b))
        indices_ribete=ribetes;espesor=0
    datos=bpy.data.meshes.new(nombre);datos.from_pydata(vs,[],caras);datos.update()
    o=bpy.data.objects.new(nombre,datos);coleccion.objects.link(o);o.parent=rig;o.data.materials.append(mat)
    if ribete is not None:
        datos.materials.append(ribete)
        for p in datos.polygons:p.material_index=1 if p.index in indices_ribete else 0
    for n in rig.data.bones:o.vertex_groups.new(name=n.name)
    for v in o.data.vertices:
        pesos=[(hueso,1)] if hueso else pesos_cuerpo(v.co)
        if id=='tutorial_piece':
            if nombre.startswith('Hombrera '):
                brazo='Brazo'+nombre.split(' ')[-1]
                pesos=[('Torax',1-c['hombrera_seguimiento_brazo']),(brazo,c['hombrera_seguimiento_brazo'])]
            else:pesos=[('Columna',1)]
        for n,p in pesos:o.vertex_groups[n].add([v.index],p,'REPLACE')
    if espesor is None:espesor=c['espesor_prenda']
    if espesor:
        mod=o.modifiers.new('Espesor de prenda','SOLIDIFY');mod.thickness=espesor;mod.offset=0
        # Las esquinas agudas de las placas de cola no deben amplificar el grosor.
        mod.use_even_offset=id!='protector_cola';mod.use_quality_normals=True;mod.thickness_clamp=.5
        bpy.context.view_layer.objects.active=o;o.select_set(True);bpy.ops.object.modifier_apply(modifier=mod.name);o.select_set(False)
    mod=o.modifiers.new('Seguir rig Portavoz','ARMATURE');mod.object=rig
    piezas[id].append(o);return o


def proyectar(origen,direccion,distancia=4,piel=False,separacion=None):
    p,n,_,_=(bvh if piel else cobertura).ray_cast(Vector(origen),Vector(direccion),distancia)
    return None if p is None else p+n*(c['separacion_piel'] if separacion is None else separacion)


def rejilla(nombre,filas,columnas,funcion,mat,id,hueso=None,ribete=None,eje_ribete='filas',normal_espesor=None,espesor=None):
    vs=[];indices={};fs=[];ribetes=set()
    for i in range(filas):
        for j in range(columnas):
            p=funcion(i/(filas-1),j/(columnas-1))
            if p is not None:indices[i,j]=len(vs);vs.append(p)
    for i in range(filas-1):
        for j in range(columnas-1):
            cuad=[(i,j),(i,j+1),(i+1,j+1),(i+1,j)]
            if all(p in indices for p in cuad):
                if (eje_ribete=='filas' and i in [0,filas-2]) or (eje_ribete=='columnas' and j in [0,columnas-2]):ribetes.add(len(fs))
                fs.append(tuple(indices[p] for p in cuad))
    if fs:return malla(nombre,vs,fs,mat,id,hueso,espesor=espesor,ribete=ribete,indices_ribete=ribetes,normal_espesor=normal_espesor)


def remache(nombre,p,id,hueso=None):
    _,n,_,_=cobertura.find_nearest(p)
    p=p+n*(c['radio_remache']+c['espesor_prenda']*.5+.003)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=10,ring_count=6,radius=c['radio_remache'],location=p)
    o=bpy.context.object;vs=[o.matrix_world@v.co for v in o.data.vertices];fs=[tuple(p.vertices) for p in o.data.polygons]
    bpy.data.objects.remove(o,do_unlink=True)
    return malla(nombre,vs,fs,bronce,id,hueso,0)


# Brazales delanteros: dejan libres el codo, las manos y las aletas exteriores.
for lado,sufijo in [(-1,'Derecho'),(1,'Izquierdo')]:
    hueso='Antebrazo'+sufijo;b=rig.data.bones[hueso];a,z=b.head_local,b.tail_local;e=(z-a).normalized()
    frente=Vector((0,-1,0));frente=(frente-e*frente.dot(e)).normalized();lateral=e.cross(frente).normalized()
    def superficie(t,u):
        centro=a.lerp(z,c['brazal_inicio']+t*c['brazal_largo']);angulo=(u-.5)*math.radians(c['brazal_apertura_grados']);n=frente*math.cos(angulo)+lateral*math.sin(angulo)
        return proyectar(centro+n*.65,-n,1.2)
    rejilla('Brazal '+sufijo,13,21,superficie,hierro,'brazales_sencillos',hueso,ribete=cuero)
    for t in [.12,.86]:
        p=superficie(t,.5)
        if p is not None:remache('Remache brazal',p,'brazales_sencillos',hueso)

# Cola: placas laterales articuladas; aleta, espinas y articulaciones quedan libres.
for indice in c['tramos_cola']:
    hueso='Cola'+str(indice);b=rig.data.bones[hueso];a,z=b.head_local,b.tail_local;e=(z-a).normalized()
    arriba=Vector((0,0,1));arriba=(arriba-e*arriba.dot(e)).normalized();lateral=e.cross(arriba).normalized()
    for lado in [-1,1]:
        # Huellas disjuntas de la propia piel: no puentear dos tramos cercanos con rayos.
        vs=[];fs=[];mapa={};ribetes=set()
        for tri in triangulos:
            q=sum((vertices_cuerpo[i] for i in tri),Vector())/3
            t=(q-a).dot(e)/(z-a).length
            if not .22<t<.78:continue
            pesos=pesos_cuerpo(q)
            if max(pesos,key=lambda p:p[1])[0]!=hueso:continue
            n=q-(a+e*(q-a).dot(e));angulo=math.atan2(n.dot(lateral),n.dot(arriba))
            if abs(angulo-lado*math.pi*.5)>math.radians(30):continue
            cara=[]
            for i in tri:
                if i not in mapa:
                    normal=matriz.to_3x3().inverted().transposed()@cuerpo.data.vertices[i].normal
                    mapa[i]=len(vs);vs.append(vertices_cuerpo[i]+normal.normalized()*c['separacion_piel'])
                cara.append(mapa[i])
            if t<.29 or t>.71:ribetes.add(len(fs))
            fs.append(tuple(cara))
        if fs:
            # El metal sigue el volumen general, sin amplificar pequeñas arrugas de la piel.
            vecinos=[set() for _ in vs]
            for cara in fs:
                for i in cara:vecinos[i].update(j for j in cara if j!=i)
            for _ in range(8):
                vs=[p.lerp(sum((vs[j] for j in vecinos[i]),Vector())/len(vecinos[i]),.45) if vecinos[i] else p for i,p in enumerate(vs)]
            for i,p in enumerate(vs):
                q,n,_,_=bvh.find_nearest(p)
                if (p-q).dot(n)<.026:vs[i]=q+n*.030
            malla('Lamina cola %d %d'%(indice,lado),vs,fs,hierro,'protector_cola',ribete=cuero,indices_ribete=ribetes)

# Torso ligero: paneles sobre la piel; el tirante se ajusta después a su superficie.
for atras in [False,True]:
    normal=Vector((0,1 if atras else -1,0))
    def superficie(t,u):
        altura=2.19+t*.88;ancho=.48+.10*suave(2.40,3.0,altura);x=(u-.5)*ancho*2
        p,_,_,_=cobertura.ray_cast(Vector((x,3 if atras else -3,d.alto(altura))),-normal,5)
        return None if p is None else p+normal*c['separacion_piel']
    rejilla('Espalda acolchada' if atras else 'Peto de cuero',25,29,superficie,cuero,'tutorial_piece',ribete=borde,eje_ribete='columnas',normal_espesor=normal)
    for u in [.12,.88]:
        p=superficie(.90,u)
        if p is not None:remache('Remache torso',p,'tutorial_piece')

# El tirante tiene una versión ajustada al peto; el original se restituye al quitarlo.
vs_prenda=[];fs_prenda=[]
for o in piezas['tutorial_piece']:
    inicio=len(vs_prenda);vs_prenda.extend(v.co.copy() for v in o.data.vertices)
    fs_prenda.extend(tuple(inicio+i for i in p.vertices) for p in o.data.polygons)
prenda=BVHTree.FromPolygons(vs_prenda,fs_prenda,all_triangles=False)
def tirante(t,u):
    altura=2.20+t*1.10;x=(-.48+t*1.05)*d.p.get('lado_tirante',1)+(u-.5)*.18;z=d.alto(altura)
    a,n,_,_=cobertura.ray_cast(Vector((x,-3,z)),Vector((0,1,0)),5)
    b,nb,_,_=prenda.ray_cast(Vector((x,-3,z)),Vector((0,1,0)),5)
    if a is None:return None
    if b is not None and b.y<a.y:a,n=b,nb
    return a+Vector((0,-1,0))*(c['separacion_tirante']+c['espesor_prenda']*.5)
rejilla('Tirante ajustado al peto',51,7,tirante,cuero,'tutorial_piece',normal_espesor=Vector((0,-1,0)))
vs_soporte=[];fs_soporte=[]
for o in piezas['tutorial_piece']:
    inicio=len(vs_soporte);vs_soporte.extend(v.co.copy() for v in o.data.vertices)
    fs_soporte.extend(tuple(inicio+i for i in p.vertices) for p in o.data.polygons)
soporte=BVHTree.FromPolygons(vs_soporte,fs_soporte,all_triangles=False)
original=bpy.data.objects['Equipo_Hebilla circular pecho']
centro=sum((raiz.matrix_world.inverted()@original.matrix_world@v.co for v in original.data.vertices),Vector())/len(original.data.vertices)
p,_,_,_=prenda.ray_cast(Vector((centro.x,-3,centro.z)),Vector((0,1,0)),5)
if p is not None:centro.y=p.y-c['separacion_tirante']-c['separacion_hebilla']
bpy.ops.mesh.primitive_torus_add(major_segments=24,minor_segments=8,major_radius=.10,minor_radius=.016,location=centro,rotation=(math.pi/2,0,0))
o=bpy.context.object;vs=[o.matrix_world@v.co for v in o.data.vertices];fs=[tuple(p.vertices) for p in o.data.polygons]
apoyos=[soporte.ray_cast(Vector((v.x,-3,v.z)),Vector((0,1,0)),5)[0] for v in vs]
frente=min(p.y for p in apoyos if p is not None)-c['separacion_hebilla']
vs=[Vector((v.x,frente+(v.y-centro.y),v.z)) for v in vs]
bpy.data.objects.remove(o,do_unlink=True)
malla('Hebilla ajustada al peto',vs,fs,bronce,'tutorial_piece',espesor=0)

# Hombreras independientes: siguen la articulación y dejan abierta la axila.
for sufijo in ['Derecho','Izquierdo']:
    hueso='Brazo'+sufijo;b=rig.data.bones[hueso];a,z=b.head_local,b.tail_local
    centro=a.lerp(z,c['hombrera_inicio']);lado=-1 if a.x<0 else 1
    def hombrera(t,u):
        elevacion=math.radians(c['hombrera_elevacion_desde']+t*(c['hombrera_elevacion_hasta']-c['hombrera_elevacion_desde']))
        angulo=(u-.5)*math.radians(c['hombrera_apertura_grados'])
        n=Vector((lado*math.cos(angulo)*math.cos(elevacion),math.sin(angulo)*math.cos(elevacion),math.sin(elevacion)))
        p,_,_,_=bvh.ray_cast(centro+n*.65,-n,1.2)
        if p is None or (p-centro).length>.48:return None
        return p+n*c['hombrera_separacion']
    rejilla('Hombrera '+sufijo,17,25,hombrera,cuero,'tutorial_piece',ribete=borde)

# Arnés abierto: guardas detrás de los ojos, correas bajas y nuca bajo la cresta.
# El ID histórico conserva propiedad, entregas y guardados del antiguo casco.
arnes=c['arnes_cabeza'];acolchado=material('Acolchado del arnes',arnes['acolchado'])
zona_sienes=[tri for tri in triangulos if
    max(vertices_cuerpo[i].y for i in tri)>=arnes['sien_y_desde'] and min(vertices_cuerpo[i].y for i in tri)<=arnes['sien_y_hasta'] and
    max(vertices_cuerpo[i].z for i in tri)>=d.alto(arnes['sien_altura_desde']) and min(vertices_cuerpo[i].z for i in tri)<=d.alto(arnes['sien_altura_hasta'])]
apoyo_sien=max(abs(vertices_cuerpo[i].x) for tri in zona_sienes for i in tri)+arnes['separacion_sienes']
for lado in [-1,1]:
    normal=Vector((lado,0,0))
    def sien(t,u):
        altura=arnes['sien_altura_desde']+t*(arnes['sien_altura_hasta']-arnes['sien_altura_desde'])
        ancho=(arnes['sien_y_hasta']-arnes['sien_y_desde'])*(.65+.35*math.sin(math.pi*t))
        y=(arnes['sien_y_desde']+arnes['sien_y_hasta'])*.5+(u-.5)*ancho
        return Vector((lado*(apoyo_sien+.012*math.sin(math.pi*t)*math.sin(math.pi*u)),y,d.alto(altura)))
    rejilla('Guarda acolchada sien '+str(lado),15,17,sien,acolchado,'casco_sencillo','Cabeza',ribete=cuero,normal_espesor=normal,espesor=arnes['grosor_sienes'])

# Una sola tira curva une ambos lados por debajo de la mandíbula.
def correa_inferior(t,u):
    lateral=u*2-1;angulo=lateral*math.radians(arnes['correa_arco_grados']*.5)
    altura=arnes['correa_altura_desde']+(arnes['correa_altura_extremos']-arnes['correa_altura_desde'])*lateral*lateral+(t-.5)*arnes['correa_ancho']
    n=Vector((math.sin(angulo),-math.cos(angulo),0));centro=Vector((0,-.10,d.alto(altura)))
    p,_,_,_=bvh.ray_cast(centro+n*2,-n,3)
    if p is None:return None
    p+=n*arnes['separacion_sienes']
    enlace=suave(.65,1,abs(lateral))
    p.x=p.x*(1-enlace)+(1 if lateral>=0 else -1)*max(abs(p.x),apoyo_sien)*enlace
    return p
rejilla('Correa continua bajo mandibula',5,65,correa_inferior,cuero,'casco_sencillo','Cabeza')

def nuca(t,u):
    altura=arnes['nuca_altura_desde']+t*(arnes['nuca_altura_hasta']-arnes['nuca_altura_desde'])
    x=(u-.5)*arnes['nuca_ancho']*(.8+.2*math.sin(math.pi*t))
    p,_,_,_=bvh.ray_cast(Vector((x,3,d.alto(altura))),Vector((0,-1,0)),4)
    return None if p is None else p+Vector((0,arnes['nuca_separacion'],0))
rejilla('Guarda baja de nuca',9,17,nuca,acolchado,'casco_sencillo','Cuello',ribete=cuero,normal_espesor=Vector((0,1,0)))

for nombres in c['reemplazos'].values():
    for nombre in nombres:bpy.data.objects[nombre].hide_render=True

FUENTE.mkdir(parents=True,exist_ok=True);MODELOS.mkdir(parents=True,exist_ok=True)
registros=[]
solo=next((a.split('=',1)[1] for a in sys.argv if a.startswith('--pieza=')),None)
assert solo is None or solo in piezas,'ID de apariencia desconocido'
for id,objetos in piezas.items():
    bpy.ops.object.select_all(action='DESELECT')
    for o in objetos:o.select_set(True)
    bpy.context.view_layer.objects.active=objetos[0];bpy.ops.object.join();o=bpy.context.object;o.name='Armadura_'+id
    # Join conserva grupos por nombre; solo queda un modificador de armadura.
    bpy.ops.object.select_all(action='DESELECT');raiz.select_set(True);rig.select_set(True);o.select_set(True)
    if solo is None or solo==id:
        bpy.ops.export_scene.gltf(filepath=str(MODELOS/(id+'.glb')),export_format='GLB',use_selection=True,export_animations=False,export_skins=True,export_apply=False,export_cameras=False,export_lights=False)
    registros.append({'id':id,'vertices':len(o.data.vertices),'huesos':len(rig.data.bones)})
bpy.context.preferences.filepaths.save_version=0;bpy.ops.wm.save_as_mainfile(filepath=str(FUENTE/'primer_conjunto.blend'))
(FUENTE/'procedencia.json').write_text(json.dumps({'estado':'Piezas originales provisionales; sin arte final aprobado','base_sha256':hashlib.sha256(BASE.read_bytes()).hexdigest(),'modelos':registros},ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print('EQUIPO_PORTAVOZ_OK',registros,flush=True)
