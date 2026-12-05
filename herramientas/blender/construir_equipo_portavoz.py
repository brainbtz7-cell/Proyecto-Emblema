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
bvh=BVHTree.FromPolygons(vertices_cuerpo,[tuple(p.vertices) for p in cuerpo.data.polygons],all_triangles=False)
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
    indices=cuerpo.data.polygons[indice].vertices
    vertice=min(indices,key=lambda i:(vertices_cuerpo[i]-q).length_squared)
    return [(cuerpo.vertex_groups[g.group].name,g.weight) for g in cuerpo.data.vertices[vertice].groups]


def malla(nombre,vs,fs,mat,id,hueso=None,espesor=.015):
    # Orientar cada cara según la piel evita interiores oscuros en superficies abiertas.
    caras=[]
    for cara in fs:
        a,b,z=[Vector(vs[i]) for i in cara[:3]];normal=(b-a).cross(z-a)
        _,n,_,_=bvh.find_nearest((a+b+z)/3)
        caras.append(tuple(reversed(cara)) if normal.dot(n)<0 else cara)
    datos=bpy.data.meshes.new(nombre);datos.from_pydata(vs,[],caras);datos.update()
    o=bpy.data.objects.new(nombre,datos);coleccion.objects.link(o);o.parent=rig;o.data.materials.append(mat)
    for n in rig.data.bones:o.vertex_groups.new(name=n.name)
    for v in o.data.vertices:
        pesos=[(hueso,1)] if hueso else pesos_cuerpo(v.co)
        for n,p in pesos:o.vertex_groups[n].add([v.index],p,'REPLACE')
    if espesor:
        mod=o.modifiers.new('Espesor de prenda','SOLIDIFY');mod.thickness=espesor;mod.offset=0
        bpy.context.view_layer.objects.active=o;o.select_set(True);bpy.ops.object.modifier_apply(modifier=mod.name);o.select_set(False)
    mod=o.modifiers.new('Seguir rig Portavoz','ARMATURE');mod.object=rig
    piezas[id].append(o);return o


def proyectar(origen,direccion,distancia=4):
    p,n,_,_=bvh.ray_cast(Vector(origen),Vector(direccion),distancia)
    return None if p is None else p+n*c['separacion_piel']


def rejilla(nombre,filas,columnas,funcion,mat,id,hueso=None):
    vs=[];indices={};fs=[]
    for i in range(filas):
        for j in range(columnas):
            p=funcion(i/(filas-1),j/(columnas-1))
            if p is not None:indices[i,j]=len(vs);vs.append(p)
    for i in range(filas-1):
        for j in range(columnas-1):
            cuad=[(i,j),(i,j+1),(i+1,j+1),(i+1,j)]
            if all(p in indices for p in cuad):fs.append(tuple(indices[p] for p in cuad))
    if fs:return malla(nombre,vs,fs,mat,id,hueso)


def remache(nombre,p,id,hueso=None):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=10,ring_count=6,radius=c['radio_remache'],location=p)
    o=bpy.context.object;vs=[o.matrix_world@v.co for v in o.data.vertices];fs=[tuple(p.vertices) for p in o.data.polygons]
    bpy.data.objects.remove(o,do_unlink=True)
    return malla(nombre,vs,fs,bronce,id,hueso,0)


# Brazales delanteros: dejan libres el codo, las manos y las aletas exteriores.
for lado,sufijo in [(-1,'Derecho'),(1,'Izquierdo')]:
    hueso='Antebrazo'+sufijo;b=rig.data.bones[hueso];a,z=b.head_local,b.tail_local;e=(z-a).normalized()
    frente=Vector((0,-1,0));frente=(frente-e*frente.dot(e)).normalized();lateral=e.cross(frente).normalized()
    def superficie(t,u):
        centro=a.lerp(z,.24+t*.53);angulo=(u-.5)*math.radians(130);n=frente*math.cos(angulo)+lateral*math.sin(angulo)
        return proyectar(centro+n*.65,-n,1.2)
    rejilla('Brazal '+sufijo,6,11,superficie,hierro,'brazales_sencillos',hueso)
    for t0 in [0,.88]:
        rejilla('Ribete brazal '+sufijo,2,11,lambda t,u:superficie(t0+t*.12,u),cuero,'brazales_sencillos',hueso)
    for t in [.12,.86]:
        p=superficie(t,.5)
        if p is not None:remache('Remache brazal',p+frente*.012,'brazales_sencillos',hueso)

# Cola: placas laterales articuladas; aleta, espinas y articulaciones quedan libres.
for indice in c['tramos_cola']:
    hueso='Cola'+str(indice);b=rig.data.bones[hueso];a,z=b.head_local,b.tail_local;e=(z-a).normalized()
    arriba=Vector((0,0,1));arriba=(arriba-e*arriba.dot(e)).normalized();lateral=e.cross(arriba).normalized()
    for lado in [-1,1]:
        def superficie(t,u):
            centro=a.lerp(z,.18+t*.62);angulo=lado*math.pi*.5+(u-.5)*math.radians(65);n=arriba*math.cos(angulo)+lateral*math.sin(angulo)
            p=proyectar(centro+n*.75,-n,1.5)
            if p is None or (p-centro).length>.50:return None
            if sum(w for n,w in pesos_cuerpo(p) if n.startswith('Cola'))<.45:return None
            return p
        rejilla('Lamina cola %d %d'%(indice,lado),5,7,superficie,hierro,'protector_cola',hueso)
        for t0 in [0,.88]:rejilla('Cuero cola',2,7,lambda t,u:superficie(t0+t*.12,u),cuero,'protector_cola',hueso)

# Torso ligero: paneles sobre la piel y por debajo del tirante que ya lleva el modelo.
for atras in [False,True]:
    def superficie(t,u):
        altura=2.19+t*.88;ancho=.48+.10*suave(2.40,3.0,altura);x=(u-.5)*ancho*2
        return proyectar((x,3 if atras else -3,d.alto(altura)),(0,-1 if atras else 1,0),5)
    rejilla('Espalda acolchada' if atras else 'Peto de cuero',12,13,superficie,cuero,'tutorial_piece')
    for u0 in [0,.94]:rejilla('Costura torso',12,2,lambda t,u:superficie(t,u0+u*.06),borde,'tutorial_piece')
    for u in [.12,.88]:
        p=superficie(.90,u)
        if p is not None:remache('Remache torso',p+Vector((0,.010 if atras else -.010,0)),'tutorial_piece')

# Casco abierto: banda frontal y dos guardas temporales, sin tapar mirada o melena.
rejilla('Frente casco abierto',3,13,lambda t,u:proyectar(((u-.5)*.49,-3,d.alto(4.145+t*.082)),(0,1,0),4),cuero,'casco_sencillo','Cabeza')
for lado in [-1,1]:
    rejilla('Guarda temporal '+str(lado),6,6,lambda t,u:proyectar((lado*2,-.40+u*.27,d.alto(4.045+t*.22)),(-lado,0,0),3),hierro,'casco_sencillo','Cabeza')
for x in [-.19,0,.19]:
    p=proyectar((x,-3,d.alto(4.19)),(0,1,0),4)
    if p is not None:remache('Remache casco',p+Vector((0,-.012,0)),'casco_sencillo','Cabeza')

FUENTE.mkdir(parents=True,exist_ok=True);MODELOS.mkdir(parents=True,exist_ok=True)
registros=[]
for id,objetos in piezas.items():
    bpy.ops.object.select_all(action='DESELECT')
    for o in objetos:o.select_set(True)
    bpy.context.view_layer.objects.active=objetos[0];bpy.ops.object.join();o=bpy.context.object;o.name='Armadura_'+id
    # Join conserva grupos por nombre; solo queda un modificador de armadura.
    bpy.ops.object.select_all(action='DESELECT');raiz.select_set(True);rig.select_set(True);o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(MODELOS/(id+'.glb')),export_format='GLB',use_selection=True,export_animations=False,export_skins=True,export_apply=False,export_cameras=False,export_lights=False)
    registros.append({'id':id,'vertices':len(o.data.vertices),'huesos':len(rig.data.bones)})
bpy.context.preferences.filepaths.save_version=0;bpy.ops.wm.save_as_mainfile(filepath=str(FUENTE/'primer_conjunto.blend'))
(FUENTE/'procedencia.json').write_text(json.dumps({'estado':'Piezas originales provisionales; sin arte final aprobado','base_sha256':hashlib.sha256(BASE.read_bytes()).hexdigest(),'modelos':registros},ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print('EQUIPO_PORTAVOZ_OK',registros,flush=True)
