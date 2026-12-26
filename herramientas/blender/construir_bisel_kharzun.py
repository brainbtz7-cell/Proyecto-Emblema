import bpy
from pathlib import Path
r=Path(__file__).resolve().parents[2]
f=r/'arte_fuente/kharzun_acabado_blender';f.mkdir(parents=True,exist_ok=True)
s=r/'mundo/kharzun/acabado';s.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.mesh.primitive_cube_add(size=1)
o=bpy.context.object;o.name='Bloque_Biselado'
b=o.modifiers.new('Aristas_desgastadas','BEVEL');b.width=.025;b.segments=2
bpy.ops.object.modifier_apply(modifier=b.name)
for p in o.data.polygons:p.use_smooth=False
bpy.ops.wm.save_as_mainfile(filepath=str(f/'Bloque_Biselado.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(s/'bloque_biselado.glb'),export_format='GLB',use_selection=True,export_animations=False,export_materials='NONE')
print('BISEL_KHARZUN_FINAL')
