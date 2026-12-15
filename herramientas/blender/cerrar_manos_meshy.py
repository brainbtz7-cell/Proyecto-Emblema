"""Añade cierre reversible de dedos al cuerpo original, sin cambiar topología, UV o rig."""
import bpy, json, math, pathlib, sys, hashlib
from mathutils import Vector, Matrix

RAIZ=pathlib.Path(__file__).resolve().parents[2]
opciones=dict(a[2:].split('=',1) for a in sys.argv if a.startswith('--') and '=' in a)
fuente=pathlib.Path(opciones['fuente'])
destino=pathlib.Path(opciones.get('destino',RAIZ/'personajes/modelos/klaimyr/meshy/guardian.glb'))
trabajo=pathlib.Path(opciones.get('trabajo',RAIZ.parent/'Revisiones/DedosMeshy_20261215'))
trabajo.mkdir(parents=True,exist_ok=True)
ajustes=pathlib.Path(opciones.get('ajustes',RAIZ/'arte_fuente/agarres_meshy_20261215/ajustes.json'))
config=json.loads(ajustes.read_text(encoding='utf8'))
bpy.ops.wm.open_mainfile(filepath=str(fuente))
rig=bpy.data.objects['EsqueletoMeshy'];cuerpo=bpy.data.objects['KlaimyrMeshy']
rig.animation_data.action=None
for pista in list(rig.animation_data.nla_tracks):rig.animation_data.nla_tracks.remove(pista)
for pose in rig.pose.bones:pose.matrix_basis.identity()
rig.data.pose_position='REST'
bpy.context.view_layer.update()
assert cuerpo.data.shape_keys is None, 'Usar la fuente intacta, no una copia ya modificada.'
cuerpo.shape_key_add(name='Basis')
registros={}
# El mango cruza el ancho de la mano (Z local); los dedos se cierran en el plano X/Y.
radio=float(config['radio_mango']);base_y=float(config['inicio_dedos']);centro_x=.0
cierre_maximo=math.radians(float(config['cierre_maximo_grados']))
oposicion=math.radians(float(config['oposicion_pulgar_grados']))
assert .02 < radio < .10 and .09 < base_y < .18, 'Ajustes fuera del rango calibrado de esta mano.'
def suave(t):
    t=max(0.,min(1.,t));return t*t*(3-2*t)
for lado,signo in [('Derecho',-1),('Izquierdo',1)]:
    nombre='Agarre'+lado
    clave=cuerpo.shape_key_add(name=nombre)
    clave.slider_min=0;clave.slider_max=1;clave.value=0
    conversion=(rig.matrix_world@rig.data.bones['Mano'+lado].matrix_local).inverted()@cuerpo.matrix_world
    inversa=conversion.inverted()
    grupo=cuerpo.vertex_groups['Mano'+lado].index
    modificados=[]
    for v in cuerpo.data.vertices:
        peso=sum(g.weight for g in v.groups if g.group==grupo)
        if peso<.5:continue
        p=conversion@v.co
        q=p.copy()
        if p.z>.075 and p.y>.06:
            # El pulgar se opone desde el borde lateral, sin arrastrar la muñeca.
            factor=suave((p.y-.065)/.085)*suave((p.z-.065)/.035)
            pivote=Vector((0,.065,.065))
            q=pivote+Matrix.Rotation(signo*oposicion*factor,3,'Y')@(p-pivote)
        elif p.y>base_y:
            angulo=min(cierre_maximo,(p.y-base_y)/radio)
            # Curva continua con tangente inicial recta; mantiene el grosor del dedo y su garra.
            q.x=centro_x+signo*radio*(1-math.cos(angulo))+(p.x-centro_x)*math.cos(angulo)
            q.y=base_y+radio*math.sin(angulo)-signo*(p.x-centro_x)*math.sin(angulo)
        if (q-p).length<1e-7:continue
        clave.data[v.index].co=inversa@q
        modificados.append(v.index)
    assert len(modificados)>40, 'No se identificaron suficientes vértices de dedos: '+lado
    registros[nombre]={'vertices':modificados,'signo':signo,'centro_agarre':[signo*radio,base_y,-.02]}
rig.data.pose_position='POSE'
bpy.context.scene.render.fps=60
bpy.ops.object.select_all(action='DESELECT')
rig.select_set(True);cuerpo.select_set(True);bpy.context.view_layer.objects.active=rig
for accion in bpy.data.actions:accion.use_fake_user=True
bpy.ops.export_scene.gltf(filepath=str(destino),export_format='GLB',use_selection=True,
    export_skins=True,export_apply=False,export_cameras=False,export_lights=False,
    export_yup=True,export_materials='EXPORT',export_morph=True,export_morph_normal=True,
    export_animations=True,export_animation_mode='ACTIONS',export_merge_animation='NONE',
    export_frame_range=False,export_frame_step=1,export_optimize_animation_size=True)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(trabajo/'guardian_con_agarres.blend'))
informe={'fuente':str(fuente),'destino':str(destino),'vertices':len(cuerpo.data.vertices),
    'huesos':len(rig.data.bones),'acciones':[a.name for a in bpy.data.actions],
    'ajustes':config,'claves':registros,'sha256':hashlib.file_digest(destino.open('rb'),'sha256').hexdigest()}
(trabajo/'cierre_manos.json').write_text(json.dumps(informe,ensure_ascii=False,indent=2),encoding='utf8')
print('DEDOS_PREPARADOS',len(cuerpo.data.vertices),len(rig.data.bones),{k:len(v['vertices']) for k,v in registros.items()},flush=True)
