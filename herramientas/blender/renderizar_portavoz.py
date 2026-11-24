"""Presentación del Portavoz nativo, sin guardar cambios en el .blend."""
import bpy
from pathlib import Path
from mathutils import Vector

raiz=Path(__file__).resolve().parents[2]
salida=raiz.parent/'RefinadoPortavoz'
salida.mkdir(exist_ok=True)
bpy.ops.wm.open_mainfile(filepath=str(raiz/'arte_fuente/estudios_klaimyr/catalogo/portavoz_klaimyr/portavoz_klaimyr.blend'))
escena=bpy.context.scene;camara=escena.camera
escena.cycles.samples=16
escena.render.resolution_x=1000;escena.render.resolution_y=1000
escena.render.resolution_percentage=100
foco=bpy.data.objects['FocoRostro'].matrix_world.translation.copy()
vistas=[('blender_frente',Vector((0,-7,1.0)),Vector((.18,.05,1.14)),2.95),
        ('blender_tres_cuartos',Vector((3,-7,1.4)),Vector((.15,.05,1.14)),2.95),
        ('blender_rostro',Vector((1.8,-7,.40)),foco,1.02),
        ('blender_perfil',Vector((7,-.7,1)),Vector((.15,.05,1.14)),2.95),
        ('blender_espalda',Vector((0,7,1)),Vector((.15,.05,1.14)),2.95)]
for nombre,direccion,centro,escala in vistas:
    camara.location=centro+direccion
    camara.rotation_euler=(centro-camara.location).to_track_quat('-Z','Y').to_euler()
    camara.data.ortho_scale=escala
    escena.render.filepath=str(salida/(nombre+'.png'))
    bpy.ops.render.render(write_still=True)
print('PORTAVOZ_RENDERS: cinco vistas del archivo nativo; malla sin modificaciones',flush=True)
