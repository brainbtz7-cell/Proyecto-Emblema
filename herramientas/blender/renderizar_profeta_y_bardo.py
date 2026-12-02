"""Vistas de revisión en CPU; no abre Blender ni el juego."""
import bpy, math
from pathlib import Path
from mathutils import Vector
R=Path(__file__).resolve().parents[2];S=R.parent/'ProfetaYBardo';S.mkdir(exist_ok=True)
for id in ['profeta','bardo']:
    bpy.ops.wm.open_mainfile(filepath=str(R/'arte_fuente/profeta_y_bardo'/(id+'.blend')))
    escena=bpy.context.scene
    escena.render.engine='CYCLES';escena.cycles.device='CPU';escena.cycles.samples=24;escena.cycles.use_denoising=True
    escena.render.resolution_x=800;escena.render.resolution_y=1000;escena.render.resolution_percentage=100
    escena.world=bpy.data.worlds.new('Estudio neutro');escena.world.use_nodes=True;escena.world.node_tree.nodes['Background'].inputs[0].default_value=(.65,.69,.72,1);escena.world.node_tree.nodes['Background'].inputs[1].default_value=.35
    escena.view_settings.view_transform='AgX'
    bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.009));suelo=bpy.context.object
    m=bpy.data.materials.new('Fondo marfil');m.diffuse_color=(.55,.58,.59,1);suelo.data.materials.append(m)
    for nombre,pos,potencia,tamano in [('Principal',(3,4,5),500,4),('Relleno',(-3,2,3),300,3),('Recorte',(0,-3,4),550,3)]:
        luz=bpy.data.lights.new(nombre,'AREA');luz.energy=potencia;luz.shape='DISK';luz.size=tamano
        obj=bpy.data.objects.new(nombre,luz);escena.collection.objects.link(obj);obj.location=pos;obj.rotation_euler=(Vector((0,0,1.2))-obj.location).to_track_quat('-Z','Y').to_euler()
    cam=bpy.data.cameras.new('Revision');obj=bpy.data.objects.new('Revision',cam);escena.collection.objects.link(obj);escena.camera=obj;cam.type='ORTHO';cam.ortho_scale=2.80
    for vista,pos in [('frente',(.15,6,2.2)),('tres_cuartos',(3.7,6,2.6))]:
        obj.location=pos;obj.rotation_euler=(Vector((0,0,1.18))-obj.location).to_track_quat('-Z','Y').to_euler()
        escena.render.filepath=str(S/(id+'_'+vista+'.png'));bpy.ops.render.render(write_still=True)
print('RENDERS_LISTOS',flush=True)
