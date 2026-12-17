"""Revisión de los clips preparados y archivo de autoría con el instrumento enlazado."""
import bpy,importlib.util,json
from pathlib import Path
from mathutils import Vector
repo=Path(__file__).resolve().parents[2]
base=repo/'arte_fuente/bardo_profeta_krabchio_20261217'
spec=importlib.util.spec_from_file_location('preparador',Path(__file__).with_name('preparar_bardo_profeta_meshy.py'))
p=importlib.util.module_from_spec(spec);spec.loader.exec_module(p)
bpy.ops.wm.open_mainfile(filepath=str(base/'trabajo/bardo_corregido.blend'))
rig=next(o for o in bpy.context.scene.objects if o.type=='ARMATURE')
for o in bpy.context.scene.objects:
    if o.type=='MESH' and not any(m.type=='ARMATURE' for m in o.modifiers):
        if o.constraints.get('SeguirApoyoLaud') is None:
            c=o.constraints.new('COPY_TRANSFORMS');c.name='SeguirApoyoLaud';c.target=rig;c.subtarget='ApoyoLaud'
bpy.context.preferences.filepaths.save_version=0;bpy.context.preferences.filepaths.file_preview_type='NONE'
bpy.ops.wm.save_as_mainfile(filepath=str(base/'trabajo/bardo_corregido.blend'))
for clip in ['TocarDePie','TocarSentado','TocarCaminando']:
    a=bpy.data.actions[clip];rig.animation_data.action=a
    for i,t in enumerate([0,.25,.5,.75]):
        f=float(a.frame_range[0])+(a.frame_range[1]-a.frame_range[0])*t
        bpy.context.scene.frame_set(int(f),subframe=f%1);bpy.context.view_layer.update()
        p.renderizar('bardo_'+clip+'_fase%d'%i,Vector((0,0,.95)),2.35)
for id in ['krabchio','krabchio_especial','krabchio_anomalo']:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(base/'exportaciones'/(id+'.glb')))
    rig=next(o for o in bpy.context.scene.objects if o.type=='ARMATURE')
    for t in list(rig.animation_data.nla_tracks):rig.animation_data.nla_tracks.remove(t)
    datos=json.loads((base/'informes_fauna'/(id+'.json')).read_text(encoding='utf-8'))
    factor=datos['escala_juego']
    raiz=bpy.data.objects.new('EscalaDelJuego',None);bpy.context.scene.collection.objects.link(raiz)
    for o in list(bpy.context.scene.objects):
        if o!=raiz and o.parent is None and o.name!='Icosphere':o.parent=raiz
    raiz.scale=Vector((factor,)*3)
    for clip in ['Reposo','Caminar','Correr','Ataque','Derrota']:
        a=next(a for a in bpy.data.actions if a.name==clip or a.name.endswith('|'+clip));rig.animation_data.action=a
        f=a.frame_range[0]+(a.frame_range[1]-a.frame_range[0])*(1 if clip=='Derrota' else .5)
        bpy.context.scene.frame_set(int(f),subframe=f%1);bpy.context.view_layer.update()
        p.renderizar(id+'_'+clip,Vector((0,0,.5)),3.1)
print('BPK_POSES_REVISADAS 27',flush=True)
