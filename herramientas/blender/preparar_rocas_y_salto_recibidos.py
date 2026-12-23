"""Preparación local del lote recibido. Ejecutar solo con permiso para la carga de CPU."""
import bpy
import hashlib
import json
from pathlib import Path
import sys
from zipfile import ZipFile
from mathutils import Matrix, Vector

opciones=dict(a[2:].split('=',1) for a in sys.argv if a.startswith('--') and '=' in a)
raiz=Path(__file__).resolve().parents[2]
plan=json.loads((raiz/'arte_fuente/recepcion_costera_20261219/plan_preparacion.json').read_text(encoding='utf-8'))
modo=opciones['modo']
assert modo in ['salto','rocas'],'Modo no reconocido'
trabajo=Path(opciones['trabajo']).resolve()
trabajo.mkdir(parents=True,exist_ok=True)
informes=[]
for ficha in plan['fuentes']:
    if (ficha['id']=='portavoz')!=(modo=='salto'):continue
    origen=Path(ficha['fuente'])
    assert hashlib.file_digest(origen.open('rb'),'sha256').hexdigest()==ficha['sha256'],'Cambió el ZIP recibido'
    originales=trabajo/ficha['id'];originales.mkdir(exist_ok=True)
    with ZipFile(origen) as paquete:
        for entrada in paquete.infolist():
            if entrada.is_dir():continue
            archivo=originales/Path(entrada.filename).name
            if archivo.suffix.lower() in ['.fbx','.png']:archivo.write_bytes(paquete.read(entrada))
    entrada=next(f for f in originales.glob('*.fbx') if 'character_mixamo' not in f.name)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=str(entrada))
    if modo=='salto':
        rig=next(o for o in bpy.context.scene.objects if o.type=='ARMATURE')
        cambios={'Hips':'Pelvis','Spine':'Columna','Spine1':'ColumnaAlta','Spine2':'Torax','Neck':'Cuello','Head':'Cabeza','HeadTop_End':'Corona','headfront':'Frente'}
        for ingles,espanol in [('Left','Izquierdo'),('Right','Derecho')]:
            for a,b in [('Shoulder','Clavicula'),('Arm','Brazo'),('ForeArm','Antebrazo'),('Hand','Mano'),('HandMiddle4','PuntaMano'),('UpLeg','Muslo'),('Leg','Pierna'),('Foot','Pie'),('ToeBase','DedosPie'),('Toe_End','PuntaPie')]:cambios[ingles+a]=b+espanol
        nombres={h.name:cambios.get(h.name.replace('mixamorig:',''),h.name) for h in rig.data.bones}
        for hueso in rig.data.bones:hueso.name=nombres[hueso.name]
        for accion in bpy.data.actions:
            for capa in accion.layers:
                for franja in capa.strips:
                    for canal in franja.channelbags:
                        for curva in canal.fcurves:
                            for antes,despues in nombres.items():curva.data_path=curva.data_path.replace('pose.bones["'+antes+'"]','pose.bones["'+despues+'"]')
            accion.name='Salto_meshy';accion.use_fake_user=True
        for objeto in list(bpy.context.scene.objects):
            if objeto!=rig:bpy.data.objects.remove(objeto,do_unlink=True)
        bpy.context.view_layer.objects.active=rig;rig.select_set(True)
        bpy.ops.object.mode_set(mode='EDIT')
        nuevo=rig.data.edit_bones.new('Raiz');nuevo.head=(0,0,0);nuevo.tail=(0,.15,0)
        rig.data.edit_bones['Pelvis'].parent=nuevo
        bpy.ops.object.mode_set(mode='OBJECT');rig.name='EsqueletoMeshy'
        # Una malla mínima conserva el contenedor Skeleton3D al exportar; nunca reemplaza al personaje.
        malla=bpy.data.meshes.new('SoporteDeExportacion');malla.from_pydata([(0,0,0),(.001,0,0),(0,.001,0)],[],[(0,1,2)])
        soporte=bpy.data.objects.new('SoporteDeExportacion',malla);bpy.context.collection.objects.link(soporte);soporte.parent=rig
        soporte.vertex_groups.new(name='Pelvis').add([0,1,2],1,'REPLACE');soporte.modifiers.new('Rig','ARMATURE').object=rig
        destino=trabajo/'salto_meshy.glb'
        duracion_fuente=json.loads((raiz/'arte_fuente/recepcion_costera_20261219/portavoz_inspeccion.json').read_text(encoding='utf-8'))['animaciones'][0]['duracion_segundos']
        for accion in bpy.data.actions:
            primero,ultimo=accion.frame_range
            factor=duracion_fuente*60/max(.001,ultimo-primero)
            for capa in accion.layers:
                for franja in capa.strips:
                    for canal in franja.channelbags:
                        for curva in canal.fcurves:
                            for punto in curva.keyframe_points:
                                punto.co.x=primero+(punto.co.x-primero)*factor
                                punto.handle_left.x=primero+(punto.handle_left.x-primero)*factor
                                punto.handle_right.x=primero+(punto.handle_right.x-primero)*factor
        bpy.context.scene.render.fps=60
        bpy.ops.export_scene.gltf(filepath=str(destino),export_format='GLB',export_animation_mode='ACTIONS',export_frame_range=False,export_def_bones=False,export_cameras=False,export_lights=False)
        informes.append({'id':ficha['id'],'salida':str(destino),'huesos':list(nombres.values()),'acciones':[a.name for a in bpy.data.actions]})
        continue
    objetos=[o for o in bpy.context.scene.objects if o.type=='MESH']
    for objeto in list(bpy.context.scene.objects):
        if objeto not in objetos:bpy.data.objects.remove(objeto,do_unlink=True)
    for objeto in objetos:
        puntos=[objeto.matrix_world@v.co for v in objeto.data.vertices]
        minimo=Vector(tuple(min(v[i] for v in puntos) for i in range(3)))
        maximo=Vector(tuple(max(v[i] for v in puntos) for i in range(3)))
        factor=plan['rocas']['largo_maximo_metros']/max(maximo-minimo)
        origen_base=Vector(((minimo.x+maximo.x)/2,(minimo.y+maximo.y)/2,minimo.z))
        for vertice,punto in zip(objeto.data.vertices,puntos):vertice.co=(punto-origen_base)*factor
        objeto.matrix_world=Matrix.Identity(4)
        bpy.context.view_layer.objects.active=objeto
        triangulos=sum(len(c.vertices)-2 for c in objeto.data.polygons)
        reducir=objeto.modifiers.new('PresupuestoCostero','DECIMATE');reducir.ratio=min(1,plan['rocas']['triangulos_objetivo_por_modelo']/max(1,triangulos));reducir.use_collapse_triangulate=True
        bpy.ops.object.modifier_apply(modifier=reducir.name)
        for cara in objeto.data.polygons:cara.use_smooth=True
    # Reusar y reducir las texturas del propio paquete; los originales quedan intactos.
    for imagen in bpy.data.images:
        if imagen.size[0]>plan['rocas']['texturas_maximas'] or imagen.size[1]>plan['rocas']['texturas_maximas']:
            factor=plan['rocas']['texturas_maximas']/max(imagen.size)
            imagen.scale(round(imagen.size[0]*factor),round(imagen.size[1]*factor))
    destino=trabajo/(ficha['id']+'_ligera.glb')
    bpy.ops.export_scene.gltf(filepath=str(destino),export_format='GLB',export_animations=False,export_cameras=False,export_lights=False,export_tangents=True)
    informes.append({'id':ficha['id'],'salida':str(destino),'triangulos':sum(len(c.vertices)-2 for o in objetos for c in o.data.polygons),'texturas':[{'nombre':i.name,'medida':list(i.size)} for i in bpy.data.images if i.size[0]>0]})
(trabajo/('preparacion_'+modo+'.json')).write_text(json.dumps(informes,ensure_ascii=False,indent=2),encoding='utf-8')
print('LOTE_RECIBIDO_PREPARADO',json.dumps(informes,ensure_ascii=False),flush=True)
