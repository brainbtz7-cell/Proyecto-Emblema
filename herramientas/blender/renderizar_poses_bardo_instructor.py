"""Renderiza vértices deformados medidos en Godot headless, sin abrir el juego."""
import bpy,json,sys
from pathlib import Path
from mathutils import Vector
R=Path(__file__).resolve().parents[2]
S=R.parent/'EncuentrosBardo20261205'/'Poses'
figuras=[('bardo_sentado',.86,2.5),('instructor_refinado',.98,2.35)]
if '--solo-bardo' in sys.argv:figuras=figuras[:1]
for nombre,alto,ancho in figuras:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for i,s in enumerate(json.loads((S/(nombre+'.json')).read_text(encoding='utf-8'))):
        indices=s['indices'];caras=[tuple(reversed(indices[j:j+3])) for j in range(0,len(indices),3)]
        m=bpy.data.meshes.new('Superficie');m.from_pydata(s['vertices'],[],caras);m.update()
        o=bpy.data.objects.new('Pieza',m);bpy.context.collection.objects.link(o)
        mat=bpy.data.materials.new('Color');mat.diffuse_color=s['color'];mat.use_nodes=True
        mat.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=s['color']
        mat.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value=.82
        o.data.materials.append(mat)
        for p in m.polygons:p.use_smooth=True
    if nombre=='bardo_sentado':
        bpy.ops.mesh.primitive_cylinder_add(vertices=24,radius=.24,depth=1.25,location=(0,0,.24),rotation=(0,1.5707963,0))
        mat=bpy.data.materials.new('Tronco');mat.diffuse_color=(.2,.13,.075,1);mat.use_nodes=True
        mat.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=mat.diffuse_color
        bpy.context.object.data.materials.append(mat)
    escena=bpy.context.scene;escena.render.engine='CYCLES';escena.cycles.device='CPU';escena.cycles.samples=16;escena.cycles.use_denoising=True
    escena.render.threads_mode='FIXED';escena.render.threads=4
    escena.render.resolution_x=900;escena.render.resolution_y=1000;escena.render.resolution_percentage=100
    escena.world=bpy.data.worlds.new('Estudio');escena.world.use_nodes=True
    escena.world.node_tree.nodes['Background'].inputs[0].default_value=(.58,.63,.66,1)
    escena.world.node_tree.nodes['Background'].inputs[1].default_value=.35
    escena.view_settings.view_transform='AgX'
    bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.012))
    mat=bpy.data.materials.new('Fondo');mat.diffuse_color=(.52,.55,.56,1);bpy.context.object.data.materials.append(mat)
    for id,pos,potencia in [('Principal',(3,4,5),500),('Relleno',(-3,2,3),300),('Recorte',(0,-3,4),550)]:
        luz=bpy.data.lights.new(id,'AREA');luz.energy=potencia;luz.size=4
        o=bpy.data.objects.new(id,luz);escena.collection.objects.link(o);o.location=pos
        o.rotation_euler=(Vector((0,0,alto))-o.location).to_track_quat('-Z','Y').to_euler()
    cam=bpy.data.cameras.new('Revision');o=bpy.data.objects.new('Revision',cam);escena.collection.objects.link(o);escena.camera=o
    cam.type='ORTHO';cam.ortho_scale=ancho;o.location=(2.2,6,2.4)
    o.rotation_euler=(Vector((0,0,alto))-o.location).to_track_quat('-Z','Y').to_euler()
    escena.render.filepath=str(S/(nombre+'.png'));bpy.ops.render.render(write_still=True)
print('POSES_REVISADAS',flush=True)
