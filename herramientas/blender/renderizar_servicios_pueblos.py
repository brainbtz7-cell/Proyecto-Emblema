"""Revisión de las fuentes reales en segundo plano; no modifica los modelos."""
import bpy
import sys
from pathlib import Path
from mathutils import Vector

RAIZ = Path(__file__).resolve().parents[2]
SALIDA = RAIZ.parent / 'AuditoriaPueblos20261205' / 'Galeria'
SALIDA.mkdir(parents=True, exist_ok=True)

def estudio(nombre, objetivo, posicion, ancho):
    escena = bpy.context.scene
    for objeto in list(bpy.data.objects):
        if objeto.type in {'CAMERA', 'LIGHT'}:
            bpy.data.objects.remove(objeto, do_unlink=True)
    escena.render.engine = 'CYCLES'
    escena.cycles.device = 'CPU'
    escena.cycles.samples = 16
    escena.cycles.use_denoising = True
    escena.render.threads_mode = 'FIXED'
    escena.render.threads = 4
    escena.render.resolution_x = 1100
    escena.render.resolution_y = 900
    escena.render.resolution_percentage = 100
    escena.world = bpy.data.worlds.new('Estudio neutro')
    escena.world.use_nodes = True
    fondo = escena.world.node_tree.nodes['Background']
    fondo.inputs[0].default_value = (.65, .69, .72, 1)
    fondo.inputs[1].default_value = .35
    escena.view_settings.view_transform = 'AgX'
    bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, -.012))
    material = bpy.data.materials.new('Fondo de revisión')
    material.diffuse_color = (.53, .56, .57, 1)
    bpy.context.object.data.materials.append(material)
    for id, pos, energia in [('Principal', (3, 4, 5), 600), ('Relleno', (-3, 2, 3), 350), ('Recorte', (0, -3, 4), 550)]:
        luz = bpy.data.lights.new(id, 'AREA')
        luz.energy = energia
        luz.size = 4
        objeto = bpy.data.objects.new(id, luz)
        escena.collection.objects.link(objeto)
        objeto.location = pos
        objeto.rotation_euler = (Vector(objetivo)-objeto.location).to_track_quat('-Z', 'Y').to_euler()
    camara = bpy.data.cameras.new('Revisión')
    objeto = bpy.data.objects.new('Revisión', camara)
    escena.collection.objects.link(objeto)
    escena.camera = objeto
    camara.type = 'ORTHO'
    camara.ortho_scale = ancho
    objeto.location = posicion
    objeto.rotation_euler = (Vector(objetivo)-objeto.location).to_track_quat('-Z', 'Y').to_euler()
    escena.render.filepath = str(SALIDA/(nombre+'.png'))
    bpy.ops.render.render(write_still=True)

if '--solo-tablon' not in sys.argv:
    bpy.ops.wm.open_mainfile(filepath=str(RAIZ/'arte_fuente/habitantes_animados/mostaza.blend'))
    with bpy.data.libraries.load(str(RAIZ/'arte_fuente/servicios_pueblos/utileria_costera.blend')) as (origen, destino):
        destino.objects = origen.objects
    for objeto in destino.objects:
        bpy.context.scene.collection.objects.link(objeto)
        if objeto.parent is None:
            if objeto.name.startswith('SoporteDePractica'):
                objeto.location = (1.05, -.5, 0)
            else:
                objeto.hide_render = True
                for hijo in objeto.children_recursive:
                    hijo.hide_render = True
    estudio('instructor_albatros', (.4, 0, 1.03), (3.1, 6, 2.8), 3.6)

bpy.ops.wm.open_mainfile(filepath=str(RAIZ/'arte_fuente/servicios_pueblos/utileria_costera.blend'))
soporte = bpy.data.objects['SoporteDePractica']
soporte.hide_render = True
for hijo in soporte.children_recursive:
    hijo.hide_render = True
estudio('tablon_costero', (0, 0, 1.1), (2.2, 6, 2.9), 3.7)
print('REVISION_SERVICIOS_LISTA', flush=True)
