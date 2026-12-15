"""Mide y presenta los cuatro GLB entregados por Meshy, sin modificar los originales."""
import bpy, json, pathlib, sys
from mathutils import Vector
RAIZ=pathlib.Path(__file__).resolve().parents[2]
SALIDA=RAIZ.parent/'Revisiones/EquipoMeshy_20261214'
SALIDA.mkdir(parents=True,exist_ok=True)
base=RAIZ/'arte_fuente/equipo_meshy_20261214/originales'
registros=[]
for clave in ['torso','arnes','brazal','cola']:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    fuente=next((base/clave).glob('*.glb'))
    bpy.ops.import_scene.gltf(filepath=str(fuente))
    objetos=[o for o in bpy.context.scene.objects if o.type=='MESH']
    vs=[o.matrix_world@v.co for o in objetos for v in o.data.vertices]
    minimo=Vector(tuple(min(p[i] for p in vs) for i in range(3)))
    maximo=Vector(tuple(max(p[i] for p in vs) for i in range(3)))
    triangulos=0
    for o in objetos:o.data.calc_loop_triangles();triangulos+=len(o.data.loop_triangles)
    registro={'pieza':clave,'archivo':str(fuente),'vertices':len(vs),'triangulos':triangulos,
        'minimo':list(minimo),'maximo':list(maximo),'dimensiones':list(maximo-minimo),
        'imagenes':[{'nombre':i.name,'dimensiones':list(i.size)} for i in bpy.data.images if i.type=='IMAGE'],
        'materiales':[m.name for o in objetos for m in o.data.materials]}
    registros.append(registro)
    escena=bpy.context.scene;escena.render.engine='BLENDER_EEVEE'
    escena.render.resolution_x=800;escena.render.resolution_y=800;escena.render.resolution_percentage=100
    escena.world=bpy.data.worlds.new('Fondo');escena.world.color=(.13,.13,.13)
    centro=(minimo+maximo)*.5;talla=max(maximo-minimo)
    for vector,potencia in [((2,-3,4),70),((-3,-1,2),30),((1,3,3),40)]:
        d=bpy.data.lights.new('Luz','AREA');d.energy=potencia*talla*talla;d.size=talla*3
        o=bpy.data.objects.new('Luz',d);escena.collection.objects.link(o);o.location=centro+Vector(vector)*talla
        o.rotation_euler=(centro-o.location).to_track_quat('-Z','Y').to_euler()
    d=bpy.data.cameras.new('Camara');o=bpy.data.objects.new('Camara',d);escena.collection.objects.link(o);escena.camera=o
    o.location=centro+Vector((1.8,-3,1.5))*talla;o.rotation_euler=(centro-o.location).to_track_quat('-Z','Y').to_euler()
    d.type='ORTHO';d.ortho_scale=talla*1.4
    escena.render.filepath=str(SALIDA/('original_'+clave+'.png'));bpy.ops.render.render(write_still=True)
(SALIDA/'medidas_originales.json').write_text(json.dumps(registros,ensure_ascii=False,indent=2),encoding='utf8')
print('MEDIDAS_EQUIPO',json.dumps(registros,ensure_ascii=False),flush=True)
