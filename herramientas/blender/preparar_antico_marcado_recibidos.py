"""Normaliza copias de los FBX recibidos: metros, clips en sitio y apoyo de pies."""
import bpy,json,math,sys
from pathlib import Path
from mathutils import Matrix,Vector
import numpy as np

base=Path(next((a.split('=',1)[1] for a in sys.argv if a.startswith('--base=')),r'C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/AnticoMarcado'))
id=next(a.split('=',1)[1] for a in sys.argv if a.startswith('--id='))
salida=base/'preparados';salida.mkdir(exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
fuente=next((base/'fuentes'/id).glob('*All_animation.fbx'))
bpy.ops.import_scene.fbx(filepath=str(fuente),use_anim=True)
rig=next(o for o in bpy.context.scene.objects if o.type=='ARMATURE')
mallas=[o for o in bpy.context.scene.objects if o.type=='MESH']
originales=list(bpy.data.actions)
fps_fuente=bpy.context.scene.render.fps
rig.animation_data.action=None
for t in list(rig.animation_data.nla_tracks):rig.animation_data.nla_tracks.remove(t)
rig.data.pose_position='REST';bpy.context.view_layer.update()
pts=[o.matrix_world@v.co for o in mallas for v in o.data.vertices]
bajo=Vector(tuple(min(p[i] for p in pts) for i in range(3)));alto=Vector(tuple(max(p[i] for p in pts) for i in range(3)))
altura_objetivo=2.0 if id=='antico' else 2.2
factor=altura_objetivo/(alto.z-bajo.z)
origen=Vector((0,0,bajo.z));normalizar=Matrix.Scale(factor,4)@Matrix.Translation(-origen)
matriz_rig=rig.matrix_world.copy();escala_importada=matriz_rig.to_scale().x
assert max(matriz_rig.to_scale())-min(matriz_rig.to_scale())<1e-4
for o in mallas:
    matriz=o.matrix_world.copy()
    for v in o.data.vertices:v.co=normalizar@matriz@v.co
    o.parent=None;o.matrix_world=Matrix.Identity(4)
rig.data.transform(normalizar@matriz_rig);rig.matrix_world=Matrix.Identity(4)
def curvas(a):return [c for l in a.layers for t in l.strips for b in t.channelbags for c in b.fcurves]
for a in originales:
    for c in curvas(a):
        if c.data_path.endswith('.location'):
            for k in c.keyframe_points:k.co.y*=factor*escala_importada;k.handle_left.y*=factor*escala_importada;k.handle_right.y*=factor*escala_importada

nombres={'Hips':'Pelvis','Spine':'Columna','Spine1':'ColumnaAlta','Spine2':'Torax','Neck':'Cuello','Head':'Cabeza','HeadTop_End':'Corona'}
for en,es in [('Left','Izquierdo'),('Right','Derecho')]:
    for a,b in [('Shoulder','Clavicula'),('Arm','Brazo'),('ForeArm','Antebrazo'),('Hand','Mano'),('UpLeg','Muslo'),('Leg','Pierna'),('Foot','Pie'),('ToeBase','DedosPie'),('Toe_End','PuntaPie')]:nombres[en+a]=b+es
    for a,b in [('Thumb','Pulgar'),('Index','Indice'),('Middle','Medio'),('Ring','Anular'),('Pinky','Menique')]:
        for i in range(1,5):nombres[en+'Hand'+a+str(i)]=b+str(i)+es
cambios={}
for b in rig.data.bones:
    viejo=b.name;nuevo=nombres.get(viejo.replace('mixamorig:',''),viejo);cambios[viejo]=nuevo;b.name=nuevo
for o in mallas:
    for g in o.vertex_groups:g.name=cambios.get(g.name,g.name)
for a in originales:
    for c in curvas(a):
        for viejo,nuevo in cambios.items():c.data_path=c.data_path.replace('pose.bones["'+viejo+'"]','pose.bones["'+nuevo+'"]')

tri_antes=sum(sum(len(p.vertices)-2 for p in o.data.polygons) for o in mallas)
for o in mallas:
    tri=sum(len(p.vertices)-2 for p in o.data.polygons)
    presupuesto=60000*tri/max(1,tri_antes)
    if tri>presupuesto:
        mod=o.modifiers.new('PresupuestoDeJuego','DECIMATE');mod.ratio=presupuesto/tri;mod.use_collapse_triangulate=True
        bpy.context.view_layer.objects.active=o
        while o.modifiers[0]!=mod:bpy.ops.object.modifier_move_up(modifier=mod.name)
        bpy.ops.object.modifier_apply(modifier=mod.name)
    o.data.validate(verbose=True,clean_customdata=False);o.data.update()
    assert all(math.isfinite(c) for v in o.data.vertices for c in v.co)
    o.name='Cuerpo'+id.title()
    o.parent=rig;o.matrix_parent_inverse=Matrix.Identity(4);o.matrix_world=Matrix.Identity(4)
tri_despues=sum(sum(len(p.vertices)-2 for p in o.data.polygons) for o in mallas)
rig.name='Esqueleto'+id.title();rig.data.name='Articulaciones'+id.title();rig.data.pose_position='POSE'
for b in rig.pose.bones:b.rotation_mode='QUATERNION'
inversas={b.name:np.array(b.matrix_local.inverted(),dtype=np.float64) for b in rig.data.bones}
perdidas=[]
for o in mallas:
    for v in o.data.vertices:
        grupos=sorted([(g.group,g.weight) for g in v.groups if o.vertex_groups[g.group].name in inversas],key=lambda p:-p[1])
        mejores=grupos[:8];suma=sum(w for _,w in mejores)
        perdidas.append(sum(w for _,w in grupos[8:]))
        for indice,peso in grupos[8:]:o.vertex_groups[indice].remove([v.index])
        for indice,peso in mejores:o.vertex_groups[indice].add([v.index],peso/max(1e-8,suma),'REPLACE')
pies=[]
for o in mallas:
    puntos=[];grupos={}
    for v in o.data.vertices:
        influencias=[(o.vertex_groups[g.group].name,g.weight) for g in v.groups if o.vertex_groups[g.group].name in inversas]
        if sum(w for n,w in influencias if n.startswith(('Pie','DedosPie','PuntaPie')))<.4:continue
        i=len(puntos);puntos.append(list(v.co)+[1.])
        mejores=sorted(influencias,key=lambda g:-g[1])[:8];suma=sum(w for _,w in mejores)
        for n,w in mejores:grupos.setdefault(n,[]).append((i,w/max(1e-8,suma)))
    puntos=np.array(puntos,dtype=np.float64)
    grupos={n:(np.array([i for i,w in v],dtype=np.int32),np.array([w for i,w in v])) for n,v in grupos.items()}
    pies.append((puntos,grupos))
def minimo_pies():
    resultado=[]
    for puntos,grupos in pies:
        acumulados=np.zeros_like(puntos)
        for n,(indices,pesos) in grupos.items():
            mat=np.array(rig.pose.bones[n].matrix,dtype=np.float64)@inversas[n]
            acumulados[indices]+=(puntos[indices]@mat.T)*pesos[:,None]
        if len(acumulados):resultado.append(float(acumulados[:,2].min()))
    return min(resultado)

mapa={'Idle_9':'Reposo','Idle_02':'Reposo','Walking':'Caminar','Running':'Correr','Attack':'Ataque','Axe_Spin_Attack':'Giro','Axe_Stance':'Guardia','mage_soell_cast_3':'Conjurar','Walk_Fight_Forward':'PasoCombate'}
capturas=[]
pelvis=rig.pose.bones['Pelvis'];reposo_pelvis=rig.data.bones['Pelvis'].matrix_local.translation.copy()
for a in originales:
    rig.animation_data.action=a
    f0,f1=a.frame_range;nombre=mapa.get(a.name.split('|')[-1],a.name.split('|')[-1])
    muestras=max(2,round((f1-f0)/fps_fuente*30)+1)
    fotogramas=[];correcciones=[];pisadas=[];recorrido=[]
    for i in range(muestras):
        f=f0+(f1-f0)*i/(muestras-1);bpy.context.scene.frame_set(math.floor(f),subframe=f%1)
        bpy.context.view_layer.update();m=pelvis.matrix.copy();recorrido.append(list(m.translation))
        # Los movimientos reales los controla Godot. Se conservan el balanceo vertical y las articulaciones.
        m.translation.x=reposo_pelvis.x;m.translation.y=reposo_pelvis.y;pelvis.matrix=m
        bpy.context.view_layer.update();minimo=minimo_pies()
        ajuste=-minimo if minimo<.12 else 0.0
        m=pelvis.matrix.copy();m.translation.z+=ajuste;pelvis.matrix=m;bpy.context.view_layer.update()
        correcciones.append(ajuste);pisadas.append(minimo_pies())
        fotogramas.append({b.name:(b.location.copy(),b.rotation_quaternion.copy(),b.scale.copy()) for b in rig.pose.bones})
    capturas.append({'origen':a.name,'nombre':nombre,'fotogramas':fotogramas,'apoyo_minimo':min(pisadas),'apoyo_maximo':max(pisadas),'ajuste_pelvis_maximo':max(abs(v) for v in correcciones),'recorrido_fuente':[recorrido[0],recorrido[-1]]})
rig.animation_data.action=None
for a in originales:bpy.data.actions.remove(a)
bpy.context.scene.render.fps=30
informe=[]
for datos in capturas:
    a=bpy.data.actions.new(datos['nombre']);rig.animation_data.action=a
    for frame,pose in enumerate(datos['fotogramas'],1):
        for nombre,(p,q,s) in pose.items():
            b=rig.pose.bones[nombre];b.location=p;b.rotation_quaternion=q;b.scale=s
            b.keyframe_insert('location',frame=frame,group=nombre);b.keyframe_insert('rotation_quaternion',frame=frame,group=nombre);b.keyframe_insert('scale',frame=frame,group=nombre)
    for c in curvas(a):
        for k in c.keyframe_points:k.interpolation='LINEAR'
    a.use_fake_user=True
    informe.append({k:v for k,v in datos.items() if k!='fotogramas'})
rig.animation_data.action=bpy.data.actions.get('Reposo');bpy.context.scene.frame_set(1)
# Conservar mapas de 4096 originales. La preparación nativa aplica compresión GPU sin repintarlos.
for imagen in bpy.data.images:
    if imagen.has_data:imagen.pack()
bpy.ops.object.select_all(action='DESELECT');rig.select_set(True)
for o in mallas:o.select_set(True)
bpy.context.view_layer.objects.active=rig
bpy.ops.export_scene.gltf(filepath=str(salida/(id+'.glb')),export_format='GLB',use_selection=True,export_animations=True,export_animation_mode='ACTIONS',export_frame_range=False,export_skins=True,export_all_influences=True,export_morph=False,export_apply=False,export_cameras=False,export_lights=False)
resultado={'id':id,'fuente':str(fuente),'altura_objetivo':altura_objetivo,'factor':factor,'triangulos_fuente':tri_antes,'triangulos_juego':tri_despues,'huesos':len(rig.data.bones),'influencias_maximas':8,'peso_descartado_maximo':max(perdidas),'peso_descartado_medio':sum(perdidas)/len(perdidas),'fps_fuente':fps_fuente,'fps_juego':30,'clips':informe,'texturas_originales_4k':True,'glb_bytes':(salida/(id+'.glb')).stat().st_size}
(salida/(id+'.json')).write_text(json.dumps(resultado,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print('PERSONAJE_PREPARADO_FINAL',json.dumps(resultado,ensure_ascii=False),flush=True)
