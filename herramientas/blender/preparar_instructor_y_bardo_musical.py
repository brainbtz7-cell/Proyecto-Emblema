"""Copias visuales acotadas: hombros del instructor y laúd independiente para tocar."""
import bpy, bmesh, sys, math, json, hashlib
from pathlib import Path
from mathutils import Vector, Matrix
sys.path.insert(0, str(Path(__file__).resolve().parent))
import taller_costero as t
from preparar_habitantes_animados import componentes, suave
R = Path(__file__).resolve().parents[2]
F = R/'arte_fuente/servicios_pueblos'

def exportar(archivo, salida):
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.file.pack_all()
    bpy.ops.wm.save_as_mainfile(filepath=str(F/archivo))
    # Una sola piel evita colisiones de nombres entre piezas (Cuello) y huesos.
    piezas=[o for o in bpy.context.scene.objects if o.type=='MESH']
    t.activar(piezas[0])
    for o in piezas:o.select_set(True)
    bpy.ops.object.join()
    unida=bpy.context.object;unida.name='Vestuario_y_anatomia'
    rig=next(o for o in bpy.context.scene.objects if o.type=='ARMATURE')
    matriz=unida.matrix_world.copy();unida.parent=rig;unida.matrix_world=matriz
    bpy.ops.object.select_all(action='DESELECT')
    for o in bpy.context.scene.objects:
        if o.type in {'MESH', 'ARMATURE'} or o.name in {'mostaza', 'bardo'}:o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(R/salida),export_format='GLB',use_selection=True,export_skins=True,export_animations=False,export_apply=False,export_cameras=False,export_lights=False)

bpy.ops.wm.open_mainfile(filepath=str(R/'arte_fuente/habitantes_animados/mostaza.blend'))
raiz=bpy.data.objects['mostaza'];rig=next(o for o in bpy.context.scene.objects if o.type=='ARMATURE')
chaleco=bpy.data.materials['Tela principal'];lino=bpy.data.materials['Camisa y ribetes']
nuevas=[]
# Las mangas anteriores terminaban en un corte plano junto al hombro.
for objeto in list(bpy.context.scene.objects):
    if objeto.type!='MESH' or not objeto.data.materials or objeto.data.materials[0]!=lino:continue
    borrar=[]
    for grupo in componentes(objeto.data):
        centro=sum((objeto.data.vertices[i].co for i in grupo),Vector())/len(grupo)
        if .27<abs(centro.x)<.36 and 1.06<centro.z<1.14:borrar.extend(grupo)
    if borrar:
        bm=bmesh.new();bm.from_mesh(objeto.data);bm.verts.ensure_lookup_table()
        bmesh.ops.delete(bm,geom=[bm.verts[i] for i in borrar],context='VERTS')
        bm.to_mesh(objeto.data);bm.free()
for lado in [-1,1]:
    hombro=Vector((lado*.272,0,1.21));codo=Vector((lado*.385,-.005,.98))
    puntos=[hombro.lerp(codo,q) for q in [-.20,-.10,.05,.30,.65,1.0]]
    nuevas.append(t.curva('Manga_de_hombro_redondeado',puntos,[.003,.070,.095,.092,.080,.070],lino,lados=20))
n=32;v=[]
for z,rx,ry in [(1.26,.34*.88,.18),(1.325,.095,.115)]:
    for j in range(n+1):
        a=.36+(math.tau-.72)*j/n
        v.append((rx*math.sin(a),-ry*math.cos(a),z))
f=[(j,j+1,n+2+j,n+1+j) for j in range(n)]
o=t.superficie('Canesu_continuo_del_chaleco',v,f,chaleco)
mod=o.modifiers.new('Espesor del canesú','SOLIDIFY');mod.thickness=.012
t.activar(o);bpy.ops.object.modifier_apply(modifier=mod.name);nuevas.append(o)
for o in nuevas:
    o.parent=raiz
    grupos={n:o.vertex_groups.new(name=n) for n in ['Torax','BrazoDerecho','BrazoIzquierdo','AntebrazoDerecho','AntebrazoIzquierdo']}
    for vertice in o.data.vertices:
        p=o.matrix_basis@vertice.co
        suf='Derecho' if p.x<0 else 'Izquierdo'
        if o.name.startswith('Manga'):
            brazo=suave(.98,1.08,p.z);torax=suave(1.17,1.27,p.z)*.20
            pesos={'Torax':torax,'Brazo'+suf:brazo*(1-torax),'Antebrazo'+suf:(1-brazo)*(1-torax)}
        else:
            peso=max(0,min(.65,(abs(p.x)-.18)/.15));pesos={'Torax':1-peso,'Brazo'+suf:peso}
        for n,peso in pesos.items():
            if peso:grupos[n].add([vertice.index],peso,'REPLACE')
    mod=o.modifiers.new('Piel articulada','ARMATURE');mod.object=rig
exportar('instructor_albatros.blend','personajes/modelos/habitantes/animados/instructor_albatros.glb')

origen=R/'arte_fuente/profeta_y_bardo/bardo.blend'
huella=hashlib.sha256(origen.read_bytes()).hexdigest()
bpy.ops.wm.open_mainfile(filepath=str(origen))
rig=next(o for o in bpy.context.scene.objects if o.type=='ARMATURE')
prefijos=['Caja_abombada_del_laud','Tapa_armonica','Filete_del_laud','Roseta_de_laud','Boca_de_laud','Calado_de_roseta','Mastil','Puente','Clavijero_curvado','Cuerda','Traste','Clavija']
# «Puente_de_nariz» pertenece a Cabeza: el nombre por sí solo no identifica el laúd.
instrumento=[o for o in bpy.context.scene.objects if o.type=='MESH' and o.get('hueso')=='ManoDerecho' and any(o.name.startswith(p) for p in prefijos)]
assert len(instrumento)>25
puente=next(o for o in instrumento if o.name=='Puente')
base=sum((v.co for v in puente.data.vertices),Vector())/len(puente.data.vertices)
destino=Vector((-.11,-.35,1.02))
cambio=Matrix.Translation(destino)@Matrix.Rotation(math.radians(60),4,'Y')@Matrix.Translation(-base)
for o in instrumento:
    o.data.transform(cambio)
    o.vertex_groups.clear()
    grupo=o.vertex_groups.new(name='Laud');grupo.add(list(range(len(o.data.vertices))),1,'REPLACE')
    o['hueso']='Laud'
t.activar(rig);bpy.ops.object.mode_set(mode='EDIT')
objetivos={'Laud':destino,'ApoyoManoDerecho':destino+Vector((.07,-.025,.09)),'ApoyoManoIzquierdo':destino+Vector((.44,.015,.25))}
for n,p in objetivos.items():
    h=rig.data.edit_bones.new(n);h.head=p;h.tail=p+Vector((0,0,.08));h.parent=rig.data.edit_bones['Torax']
bpy.ops.object.mode_set(mode='OBJECT')
exportar('bardo_musical.blend','personajes/modelos/profeta_y_bardo/bardo_musical.glb')
assert hashlib.sha256(origen.read_bytes()).hexdigest()==huella
(F/'adaptaciones.json').write_text(json.dumps({'instructor':'Copia de mostaza con unión de mangas y canesú, 21 huesos, originales intactos','bardo':'Copia con laúd independiente y dos apoyos de manos; pose sentada y rasgueo en Godot','sha256_bardo_original':huella,'estado':'Ajustes originales para revisión, sin descargas ni cambios en las mecánicas'},ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print('INSTRUCTOR_Y_BARDO_LISTOS',flush=True)
