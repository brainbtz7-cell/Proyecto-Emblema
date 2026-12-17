"""Inventario de archivos recibidos, rigs y clips. No modifica las fuentes."""
import bpy,json,sys
from pathlib import Path
from mathutils import Vector

repo=Path(__file__).resolve().parents[2]
base=repo/'arte_fuente/bardo_profeta_krabchio_20261217'
informes=[]
solo=next((a.split('=',1)[1] for a in sys.argv if a.startswith('--solo=')),None)
if solo and (base/'inspeccion.json').exists():informes=[a for a in json.loads((base/'inspeccion.json').read_text(encoding='utf-8')) if a['id']!=solo]

def curvas(a):
    return [c for capa in a.layers for tira in capa.strips for bolsa in tira.channelbags for c in bolsa.fcurves]

for ficha in json.loads((base/'fuentes.json').read_text(encoding='utf-8')):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    id=ficha['id']
    if solo and id!=solo:continue
    if id=='laud_anterior_referencia':continue
    if id in ['bardo','profeta','laud']:
        archivos=list((base/'fuentes'/ficha.get('carpeta_extraida',id)).rglob('*.fbx'))
        fuente=next((p for p in archivos if 'All_animation.fbx' in p.name),archivos[0])
        bpy.ops.import_scene.fbx(filepath=str(fuente))
    else:
        fuente=Path(ficha['archivo']);bpy.ops.import_scene.gltf(filepath=str(fuente))
    rigs=[o for o in bpy.context.scene.objects if o.type=='ARMATURE']
    mallas=[o for o in bpy.context.scene.objects if o.type=='MESH' and (not rigs or any(m.type=='ARMATURE' for m in o.modifiers))]
    for rig in rigs:rig.data.pose_position='REST'
    bpy.context.view_layer.update()
    puntos=[o.matrix_world@v.co for o in mallas for v in o.data.vertices]
    bajo=Vector(tuple(min(p[i] for p in puntos) for i in range(3)));alto=Vector(tuple(max(p[i] for p in puntos) for i in range(3)))
    bones=[]
    for rig in rigs:
        for b in rig.data.bones:
            bones.append({'nombre':b.name,'padre':b.parent.name if b.parent else None,'cabeza':list(rig.matrix_world@b.head_local),'cola':list(rig.matrix_world@b.tail_local)})
    acciones=[]
    for a in bpy.data.actions:
        acciones.append({'nombre':a.name,'fotogramas':list(a.frame_range),'curvas':len(curvas(a)),'huesos':sorted(set(c.data_path.split('"')[1] for c in curvas(a) if 'pose.bones[' in c.data_path))})
    informe={'id':id,'archivo_importado':str(fuente),'minimo':list(bajo),'maximo':list(alto),'tamano':list(alto-bajo),'fps':bpy.context.scene.render.fps,'mallas':[{'nombre':o.name,'vertices':len(o.data.vertices),'caras':len(o.data.polygons),'grupos':len(o.vertex_groups)} for o in mallas],'huesos':bones,'animaciones':acciones}
    if id=='bardo':
        cabeza=next(b for b in bones if b['nombre'].endswith(':Head') or b['nombre']=='Head' or b['nombre'].endswith('mixamorigHead'))
        altura=cabeza['cabeza'][2];grupos={}
        for o in mallas:
            for v in o.data.vertices:
                p=o.matrix_world@v.co
                if p.z>altura and abs(p.x)<(alto.z-bajo.z)*.12:
                    for g in v.groups:
                        n=o.vertex_groups[g.group].name;grupos[n]=grupos.get(n,0)+g.weight
        informe['influencias_cabeza']=dict(sorted(grupos.items(),key=lambda p:-p[1]))
    informes.append(informe)
    print('INSPECCION',id,'tamano',list(alto-bajo),'huesos',len(bones),'acciones',[(a['nombre'],a['fotogramas']) for a in acciones],flush=True)
(base/'inspeccion.json').write_text(json.dumps(informes,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print('INSPECCION_BPK_FINAL',len(informes),flush=True)
