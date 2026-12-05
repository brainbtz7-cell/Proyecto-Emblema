"""Sustituye solo las piezas faciales editables; conserva cuerpo, prendas y rig."""
import bpy,sys,json,hashlib,struct
from pathlib import Path
from mathutils import Matrix
sys.path.insert(0,str(Path(__file__).resolve().parent))
import construir_profeta_y_bardo as g
R=Path(__file__).resolve().parents[2];F=R/'arte_fuente/profeta_y_bardo'
prefijos=['Rostro_esculpido','Oreja','Concha_de_oreja','Ojo_','Iris_','Pupila_','Parpado_superior','Ceja_expresiva','Bigote_retorcido','Patilla','Puente_de_nariz','Punta_de_nariz','Aleta_nasal','Fosa_nasal','Sonrisa','Labio_inferior','Perilla_afilada','Rizo_castano','Mechon_frontal']
archivo=F/'bardo.blend';antes=hashlib.sha256(archivo.read_bytes()).hexdigest()
bpy.ops.wm.open_mainfile(filepath=str(archivo));bpy.context.preferences.filepaths.save_version=0
raiz=bpy.data.objects['bardo'];rig=next(o for o in bpy.context.scene.objects if o.type=='ARMATURE')
restos=[list(b.matrix_local) for b in rig.data.bones]
cuerpo=[o for o in bpy.context.scene.objects if o.type=='MESH' and not any(o.name.startswith(p) for p in prefijos)]
def firma():
    h=hashlib.sha256()
    for o in sorted(cuerpo,key=lambda o:o.name):
        h.update(o.name.encode())
        for v in o.data.vertices:h.update(struct.pack('<3f',*v.co))
    return h.hexdigest()
huella_cuerpo=firma()
for o in list(bpy.context.scene.objects):
    if o.type=='MESH' and any(o.name.startswith(p) for p in prefijos):bpy.data.objects.remove(o,do_unlink=True)
existentes=set(bpy.context.scene.objects)
g.rostro_bardo(bpy.data.materials['Piel calida'],bpy.data.materials['Sombra de piel'],bpy.data.materials['Cabello castano'])
nuevas=set(bpy.context.scene.objects)-existentes
for o in nuevas:
    o.data.transform(o.matrix_world);o.matrix_world=Matrix.Identity(4);o.parent=raiz
    grupo=o.vertex_groups.new(name=o.get('hueso','Cabeza'));grupo.add(list(range(len(o.data.vertices))),1,'REPLACE')
    mod=o.modifiers.new('Piel articulada','ARMATURE');mod.object=rig
assert firma()==huella_cuerpo
assert restos==[list(b.matrix_local) for b in rig.data.bones]
bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=str(archivo))
piezas=[o for o in bpy.context.scene.objects if o.type=='MESH']
vertices=sum(len(o.data.vertices) for o in piezas);cantidad=len(piezas)
g.t.activar(piezas[0])
for o in piezas:o.select_set(True)
bpy.ops.object.join();o=bpy.context.object;o.name='Vestuario_y_anatomia'
matriz=o.matrix_world.copy();o.parent=rig;o.matrix_world=matriz
bpy.ops.object.select_all(action='DESELECT');o.select_set(True);rig.select_set(True);raiz.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(R/'personajes/modelos/profeta_y_bardo/bardo.glb'),export_format='GLB',use_selection=True,export_skins=True,export_animations=False,export_apply=False,export_cameras=False,export_lights=False)
procedencia=json.loads((F/'procedencia.json').read_text(encoding='utf-8'))
for modelo in procedencia['modelos']:
    if modelo['id']=='bardo':modelo.update({'vertices':vertices,'piezas_editables':cantidad,'refinado_rostro':'refinado_rostro.json'})
(F/'procedencia.json').write_text(json.dumps(procedencia,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
(F/'refinado_rostro.json').write_text(json.dumps({'antes_sha256':antes,'cuerpo_sha256':huella_cuerpo,'cuerpo_y_21_huesos_intactos':True,'cambio':'Superficie facial continua con puente/punta nasal, pómulos y cuencas; ojos/bigote ajustados','referencia':'referencias/bardo.png','estado':'Refinado solicitado para revisión, no arte final'},ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print('ROSTRO_BARDO_REFINADO',huella_cuerpo,flush=True)
