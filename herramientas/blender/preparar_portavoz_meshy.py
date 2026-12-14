"""Convierte la copia FBX del creador; conserva sus acciones y adapta el equipo existente."""
import bpy
import hashlib
import json
import math
import pathlib
import sys
import zipfile
from mathutils import Vector, Matrix

RAIZ = pathlib.Path(__file__).resolve().parents[2]
OPCIONES = dict(a[2:].split('=', 1) for a in sys.argv if a.startswith('--') and '=' in a)
FUENTE = pathlib.Path(OPCIONES['fuente'])
DESTINO = pathlib.Path(OPCIONES.get('destino', RAIZ / 'personajes/modelos/klaimyr/meshy'))
DESTINO.mkdir(parents=True, exist_ok=True)
TRABAJO = pathlib.Path(OPCIONES.get('trabajo',RAIZ.parent/'Revisiones/Meshy_20261214'))
TRABAJO.mkdir(parents=True,exist_ok=True)
entrada = FUENTE
if FUENTE.suffix.lower() == '.zip':
    originales = TRABAJO/'original';originales.mkdir(exist_ok=True)
    with zipfile.ZipFile(FUENTE) as paquete:
        for archivo in paquete.infolist():
            if archivo.is_dir():continue
            nombre = pathlib.PurePosixPath(archivo.filename).name
            if pathlib.Path(nombre).suffix.lower() not in ['.fbx','.png']:continue
            copia = originales/nombre
            contenido = paquete.read(archivo)
            if copia.exists():
                assert copia.read_bytes() == contenido, 'Ya existe una fuente distinta: '+str(copia)
            else:copia.write_bytes(contenido)
    entrada = next(originales.glob('*.fbx'))
if entrada.suffix.lower() == '.blend':
    bpy.ops.wm.open_mainfile(filepath=str(entrada))
else:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=str(entrada))
rig = next(o for o in bpy.context.scene.objects if o.type == 'ARMATURE')
cuerpo = next(o for o in bpy.context.scene.objects if o.type == 'MESH')
rig.animation_data.action = None
for pista in list(rig.animation_data.nla_tracks):
    rig.animation_data.nla_tracks.remove(pista)
rig.data.pose_position = 'REST'
bpy.context.view_layer.update()
NOMBRES = {
    'Hips':'Pelvis', 'Spine':'Columna', 'Spine1':'ColumnaAlta', 'Spine2':'Torax',
    'Neck':'Cuello', 'Head':'Cabeza', 'HeadTop_End':'Corona', 'headfront':'Frente',
}
for ingles, espanol in [('Left','Izquierdo'), ('Right','Derecho')]:
    for origen, destino in [('Shoulder','Clavicula'), ('Arm','Brazo'), ('ForeArm','Antebrazo'),
                            ('Hand','Mano'), ('HandMiddle4','PuntaMano'), ('UpLeg','Muslo'),
                            ('Leg','Pierna'), ('Foot','Pie'), ('ToeBase','DedosPie'), ('Toe_End','PuntaPie')]:
        NOMBRES[ingles+origen] = destino+espanol
cambios = {}
for hueso in rig.data.bones:
    original = hueso.name
    nuevo = NOMBRES.get(original.replace('mixamorig:', ''), original)
    cambios[original] = nuevo
    hueso.name = nuevo
for grupo in cuerpo.vertex_groups:
    grupo.name = cambios.get(grupo.name, grupo.name)
for accion in bpy.data.actions:
    for capa in accion.layers:
        for franja in capa.strips:
            for canal in franja.channelbags:
                for curva in canal.fcurves:
                    for original, nuevo in cambios.items():
                        curva.data_path = curva.data_path.replace('pose.bones["'+original+'"]', 'pose.bones["'+nuevo+'"]')
    accion.name = accion.name.split('|')[-1]

# La cola es la única región nueva de pesos; el resto del rig/acciones del creador se conserva.
vertices = [cuerpo.matrix_world @ v.co for v in cuerpo.data.vertices]
cola = [(v, p) for v, p in zip(cuerpo.data.vertices, vertices) if p.y > .20 and p.z < 1.14]
limite = max(p.y for _, p in cola)
puntos = [Vector((0, .11, .91))]
for i in range(1, 7):
    y = .11 + (limite-.11)*i/6
    cercanos = sorted((p for _, p in cola), key=lambda p: abs(p.y-y))[:max(8, len(cola)//30)]
    z = sum(p.z for p in cercanos)/len(cercanos)
    puntos.append(Vector((0, y, z)))
bpy.context.view_layer.objects.active = rig
rig.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
raiz = rig.data.edit_bones.new('Raiz')
raiz.head = (0,0,0); raiz.tail = (0,.15,0)
rig.data.edit_bones['Pelvis'].parent = raiz
for i in range(6):
    hueso = rig.data.edit_bones.new('Cola'+str(i))
    hueso.head = rig.matrix_world.inverted() @ puntos[i]
    hueso.tail = rig.matrix_world.inverted() @ puntos[i+1]
    hueso.parent = rig.data.edit_bones['Pelvis' if i == 0 else 'Cola'+str(i-1)]
bpy.ops.object.mode_set(mode='OBJECT')
grupos_cola = [cuerpo.vertex_groups.new(name='Cola'+str(i)) for i in range(6)]
for vertice, p in cola:
    factor = max(0., min(1., (p.y-.20)/.16))
    factor = factor*factor*(3-2*factor)
    previos = [(g.group, g.weight) for g in vertice.groups]
    for indice, peso in previos:
        cuerpo.vertex_groups[indice].add([vertice.index], peso*(1-factor), 'REPLACE')
    t = max(0., min(5., (p.y-.11)/(limite-.11)*6-.5))
    a = int(t); b = min(a+1,5); mezcla = t-a
    grupos_cola[a].add([vertice.index],factor*(1-mezcla), 'REPLACE')
    if b != a: grupos_cola[b].add([vertice.index],factor*mezcla, 'REPLACE')

rig.name = 'EsqueletoMeshy'
cuerpo.name = 'KlaimyrMeshy'
rig.data.pose_position = 'POSE'
bpy.context.scene.render.fps = 60
acciones = list(bpy.data.actions)
for accion in acciones: accion.use_fake_user = True
exportacion = dict(export_format='GLB', use_selection=True, export_skins=True,
                   export_apply=False, export_cameras=False, export_lights=False,
                   export_yup=True, export_materials='EXPORT')
bpy.ops.object.select_all(action='DESELECT')
rig.select_set(True); cuerpo.select_set(True)
bpy.context.view_layer.objects.active = rig
bpy.ops.export_scene.gltf(filepath=str(DESTINO/'guardian.glb'), export_animations=True,
    export_animation_mode='ACTIONS', export_merge_animation='NONE', export_frame_range=False,
    export_frame_step=1, export_optimize_animation_size=True, **exportacion)

# Las prendas se reconstruyen contra esta superficie; trasladar las antiguas no respeta sus proporciones.
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from equipo_meshy import construir
registros = construir(rig,cuerpo,RAIZ/'objetos/modelos/armaduras/meshy')
reposos = {b.name:rig.matrix_world @ b.matrix_local for b in rig.data.bones}

rig.data.pose_position = 'POSE'
rig.animation_data.action = None
for o in rig.pose.bones:o.matrix_basis.identity()
bpy.context.scene.frame_set(1)
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(TRABAJO/'guardian_preparado.blend'))
informe = {'fuente':str(FUENTE),'cambios_huesos':cambios,'huesos':list(reposos),
           'cadena_cola':[list(p) for p in puntos], 'acciones':[{'nombre':a.name,'cuadros':list(a.frame_range)} for a in acciones],
           'equipo':registros,'sha256_glb':hashlib.file_digest((DESTINO/'guardian.glb').open('rb'),'sha256').hexdigest()}
(TRABAJO/'preparacion_meshy.json').write_text(json.dumps(informe,ensure_ascii=False,indent=2),encoding='utf8')
print('MESHY_PREPARADO',json.dumps(informe,ensure_ascii=False),flush=True)
