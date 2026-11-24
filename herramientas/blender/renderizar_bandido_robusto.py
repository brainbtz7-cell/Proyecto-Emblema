"""Renderiza el archivo nativo del estudio, sin regenerar ni modificar su malla."""
import bpy
from pathlib import Path
from mathutils import Vector
RAIZ=Path(__file__).resolve().parents[2]
SALIDA=RAIZ.parent/'EstudioBandidoRobusto'
SALIDA.mkdir(exist_ok=True)
bpy.ops.wm.open_mainfile(filepath=str(RAIZ/'arte_fuente/estudios_klaimyr/bandido_robusto_estudio.blend'))
escena=bpy.context.scene
camara=escena.camera
escena.cycles.samples=16
escena.render.resolution_x=1100
escena.render.resolution_y=1100
escena.render.resolution_percentage=100
escena.render.filepath=str(SALIDA/'01_estudio_tres_cuartos.png')
bpy.ops.render.render(write_still=True)
arcilla=bpy.data.materials.new('Arcilla para revisar volumen')
arcilla.use_nodes=True
nodo=arcilla.node_tree.nodes.get('Principled BSDF')
nodo.inputs['Base Color'].default_value=(.32,.36,.35,1)
nodo.inputs['Roughness'].default_value=.8
nodo.inputs['Specular IOR Level'].default_value=.22
for objeto in bpy.data.collections['02_Indumentaria'].objects:
    objeto.hide_render=True
for objeto in bpy.data.collections['01_Anatomia'].objects:
    if objeto.type=='MESH':
        for i in range(len(objeto.data.materials)):
            objeto.data.materials[i]=arcilla
escena.render.filepath=str(SALIDA/'02_anatomia_arcilla.png')
bpy.ops.render.render(write_still=True)
centro=Vector((0,-.15,1.745))
camara.location=centro+Vector((2,-6,.55))
camara.rotation_euler=(centro-camara.location).to_track_quat('-Z','Y').to_euler()
camara.data.ortho_scale=.82
escena.render.filepath=str(SALIDA/'03_rostro_arcilla.png')
bpy.ops.render.render(write_still=True)
print('RENDERS_ESTUDIO_TERMINADOS',flush=True)
