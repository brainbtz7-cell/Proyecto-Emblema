"""Inspección local de los GLB descargados. No modifica ni regenera modelos de Meshy."""
import bpy, json, sys, math
from pathlib import Path
from mathutils import Vector

argumentos=sys.argv[sys.argv.index('--')+1:]
repo=Path(argumentos[0]).resolve()
base=repo/'arte_fuente/albor_meshy_20261217'
datos=json.loads((base/'resultados_meshy.json').read_text(encoding='utf-8'))
informes=[]
for ficha in datos['modelos']:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(repo/Path(ficha['archivo_relativo'])))
    mallas=[o for o in bpy.context.scene.objects if o.type=='MESH']
    puntos=[o.matrix_world@v.co for o in mallas for v in o.data.vertices]
    minimo=Vector(tuple(min(p[i] for p in puntos) for i in range(3)))
    maximo=Vector(tuple(max(p[i] for p in puntos) for i in range(3)))
    dimensiones=maximo-minimo
    caras=0;pisos={}
    for o in mallas:
        o.data.calc_loop_triangles();caras+=len(o.data.loop_triangles)
        for p in o.data.polygons:
            if (o.matrix_world.to_3x3()@p.normal).z<.9:continue
            z=(o.matrix_world@p.center).z
            if z<minimo.z+.03 or z>minimo.z+dimensiones.z*.3:continue
            clave=round(z/.05)*.05;pisos[clave]=pisos.get(clave,0)+p.area
        for mat in o.data.materials:
            if not mat or not mat.use_nodes:continue
            shader=next((n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED'),None)
            if shader and shader.inputs['Base Color'].links:
                mat.node_tree.nodes.active=shader.inputs['Base Color'].links[0].from_node
    informe={'id':ficha['id'],'dimensiones_blender_z_arriba':list(dimensiones),'minimo':list(minimo),'maximo':list(maximo),'triangulos':caras,'imagenes':[{ 'nombre':i.name,'medida':list(i.size)} for i in bpy.data.images if i.type=='IMAGE'],'pisos_planos_bajos':sorted(pisos.items(),key=lambda p:-p[1])[:7]}
    informes.append(informe)
    print('ALBOR_INSPECCION',json.dumps(informe),flush=True)
    if ficha['id']!='fachada_civica':continue
    carpeta=base/'revision';carpeta.mkdir(parents=True,exist_ok=True)
    escena=bpy.context.scene
    escena.render.engine='BLENDER_WORKBENCH'
    escena.render.resolution_x=640;escena.render.resolution_y=480;escena.render.resolution_percentage=100
    escena.display.shading.light='STUDIO'
    escena.display.shading.color_type='TEXTURE'
    escena.display.shading.show_shadows=True
    escena.display.shading.show_cavity=False
    escena.display.shading.background_type='WORLD'
    escena.world=bpy.data.worlds.new('Fondo de inspección')
    escena.world.color=(.13,.15,.16)
    objetivo=(minimo+maximo)*.5
    radio=max(dimensiones)*1.65
    for nombre,direccion in [('mas_x',(1,0,.35)),('menos_y',(0,-1,.35)),('menos_x',(-1,0,.35)),('mas_y',(0,1,.35))]:
        cam=bpy.data.objects.new('Camara_'+nombre,bpy.data.cameras.new('Camara'))
        escena.collection.objects.link(cam)
        cam.location=objetivo+Vector(direccion).normalized()*radio
        cam.rotation_euler=(objetivo-cam.location).to_track_quat('-Z','Y').to_euler()
        cam.data.type='ORTHO';cam.data.ortho_scale=max(dimensiones)*1.35
        escena.camera=cam;escena.render.filepath=str(carpeta/('fachada_'+nombre+'.png'))
        bpy.ops.render.render(write_still=True)
(base/'inspeccion_originales.json').write_text(json.dumps(informes,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print('ALBOR_INSPECCION_FINAL',len(informes),flush=True)
