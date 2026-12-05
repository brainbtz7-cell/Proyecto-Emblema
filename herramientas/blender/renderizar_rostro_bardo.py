"""Primeros planos de la fuente antes/después, sin abrir Blender ni Godot."""
import bpy
from pathlib import Path
from mathutils import Vector
R=Path(__file__).resolve().parents[2];S=R.parent/'EncuentrosBardo20261205'
for id,fuente,vistas in [('antes',S/'bardo_antes_rostro.blend',[('tres_cuartos',(3.2,4,1.9))]),('refinado',R/'arte_fuente/profeta_y_bardo/bardo.blend',[('tres_cuartos',(3.2,4,1.9)),('frente',(0,4,1.9)),('perfil',(4,.45,1.9))])]:
    bpy.ops.wm.open_mainfile(filepath=str(fuente))
    escena=bpy.context.scene;escena.render.engine='CYCLES';escena.cycles.device='CPU';escena.cycles.samples=16;escena.cycles.use_denoising=True
    escena.render.threads_mode='FIXED';escena.render.threads=4
    escena.render.resolution_x=800;escena.render.resolution_y=800;escena.render.resolution_percentage=100
    escena.world=bpy.data.worlds.new('Estudio facial');escena.world.use_nodes=True
    escena.world.node_tree.nodes['Background'].inputs[0].default_value=(.42,.47,.50,1)
    escena.world.node_tree.nodes['Background'].inputs[1].default_value=.20
    escena.view_settings.view_transform='AgX'
    objetivo=Vector((0,0,1.84))
    for n,pos,potencia,tamano in [('Principal',(2,4,3.2),450,2),('Relleno',(-3,1,2.7),100,2),('Recorte',(0,-2,3),300,2)]:
        luz=bpy.data.lights.new(n,'AREA');luz.energy=potencia;luz.size=tamano
        o=bpy.data.objects.new(n,luz);escena.collection.objects.link(o);o.location=pos
        o.rotation_euler=(objetivo-o.location).to_track_quat('-Z','Y').to_euler()
    cam=bpy.data.cameras.new('Revision facial');o=bpy.data.objects.new('Revision facial',cam);escena.collection.objects.link(o);escena.camera=o
    cam.type='ORTHO';cam.ortho_scale=.60
    for vista,pos in vistas:
        o.location=pos;o.rotation_euler=(objetivo-o.location).to_track_quat('-Z','Y').to_euler()
        escena.render.filepath=str(S/('rostro_'+id+'_'+vista+'.png'));bpy.ops.render.render(write_still=True)
print('ROSTRO_REVISADO',flush=True)
