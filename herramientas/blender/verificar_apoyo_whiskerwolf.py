"""Verifica la copia exportada y las interpolaciones sin abrir ventanas ni renderizar."""
import bpy, pathlib, json, hashlib, struct, array, sys, math
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent))
from apoyos_piel_lineal import MuestreadorApoyos

opciones = dict(a[2:].split('=',1) for a in sys.argv if a.startswith('--') and '=' in a)
archivo = pathlib.Path(opciones['archivo'])
salida = pathlib.Path(opciones['salida'])
referencia = pathlib.Path(opciones['referencia']) if 'referencia' in opciones else None
pasos = int(opciones.get('pasos','2'))

def abrir(ruta):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if ruta.suffix == '.blend':bpy.ops.wm.open_mainfile(filepath=str(ruta))
    else:bpy.ops.import_scene.fbx(filepath=str(ruta),automatic_bone_orientation=False)
    rig = next(o for o in bpy.data.objects if o.type=='ARMATURE')
    malla = next(o for o in bpy.data.objects if o.type=='MESH')
    rig.data.pose_position='POSE'
    return rig,malla

def huellas(rig,malla):
    vertices = array.array('f',[0])*(3*len(malla.data.vertices))
    malla.data.vertices.foreach_get('co',vertices)
    topologia = array.array('i',[0])*len(malla.data.loops)
    malla.data.loops.foreach_get('vertex_index',topologia)
    pesos=hashlib.sha256();enlace=hashlib.sha256()
    for v in malla.data.vertices:
        for g in v.groups:pesos.update(struct.pack('<IIf',v.index,g.group,g.weight))
    for b in rig.data.bones:
        enlace.update(b.name.encode())
        enlace.update(struct.pack('<16f',*(x for fila in b.matrix_local for x in fila)))
    return {'vertices':hashlib.sha256(vertices.tobytes()).hexdigest(),'topologia':hashlib.sha256(topologia.tobytes()).hexdigest(),'pesos':pesos.hexdigest(),'enlace':enlace.hexdigest()}

def curvas(a):return [f for l in a.layers for s in l.strips for c in s.channelbags for f in c.fcurves]
def huella_clip(a):
    h=hashlib.sha256()
    for c in curvas(a):
        h.update((c.data_path+str(c.array_index)).encode())
        for p in c.keyframe_points:h.update(struct.pack('<ff',*p.co));h.update(p.interpolation.encode())
    return h.hexdigest()

informe={'archivo':str(archivo),'clips':{},'fallos':[]}
original=None;huella_caminar=None
caminar_referencia=[]
nado_referencia=[]
if referencia:
    rig,malla=abrir(referencia)
    original=huellas(rig,malla)
    huella_caminar=huella_clip(next(a for a in bpy.data.actions if a.name.endswith('dog_walk')))
    huella_nado=huella_clip(next(a for a in bpy.data.actions if a.name.endswith('horse_Swim_Forward')))
    caminar=next(a for a in bpy.data.actions if a.name.endswith('dog_walk'))
    rig.animation_data.action=caminar;rig.animation_data.action_slot=caminar.slots[0]
    for i in range(21):
        t=caminar.frame_range[0]+(caminar.frame_range[1]-caminar.frame_range[0])*i/20
        bpy.context.scene.frame_set(int(t),subframe=t-int(t));bpy.context.view_layer.update()
        caminar_referencia.append({b.name:list((rig.matrix_world@b.matrix).translation) for b in rig.pose.bones})
    nado=next(a for a in bpy.data.actions if a.name.endswith('horse_Swim_Forward'))
    rig.animation_data.action=nado;rig.animation_data.action_slot=nado.slots[0]
    for i in range(21):
        t=round(nado.frame_range[0]+(nado.frame_range[1]-nado.frame_range[0])*i/20)
        bpy.context.scene.frame_set(t);bpy.context.view_layer.update()
        nado_referencia.append(((t-nado.frame_range[0])/(nado.frame_range[1]-nado.frame_range[0]),{b.name:list((rig.matrix_world@b.matrix).translation) for b in rig.pose.bones}))
rig,malla=abrir(archivo)
informe['huesos']=len(rig.data.bones);informe['vertices']=len(malla.data.vertices)
if original is not None and archivo.suffix=='.blend':
    nuevas=huellas(rig,malla)
    informe['preservacion']={k:original[k]==nuevas[k] for k in original}
    for k,v in informe['preservacion'].items():
        if not v:informe['fallos'].append('Cambió '+k)
    caminar=next(a for a in bpy.data.actions if a.name.endswith('dog_walk'))
    informe['caminar_identica']=huella_clip(caminar)==huella_caminar
    if not informe['caminar_identica']:informe['fallos'].append('Cambió caminar')
    nado=next(a for a in bpy.data.actions if a.name.endswith('horse_Swim_Forward'))
    informe['nado_identica']=huella_clip(nado)==huella_nado
    if not informe['nado_identica']:informe['fallos'].append('Cambió nado')
if caminar_referencia:
    caminar=next(a for a in bpy.data.actions if a.name.endswith('dog_walk'))
    rig.animation_data.action=caminar;rig.animation_data.action_slot=caminar.slots[0]
    error=0.0
    for i,puntos in enumerate(caminar_referencia):
        t=caminar.frame_range[0]+(caminar.frame_range[1]-caminar.frame_range[0])*i/20
        bpy.context.scene.frame_set(int(t),subframe=t-int(t));bpy.context.view_layer.update()
        for nombre,punto in puntos.items():
            actual=(rig.matrix_world@rig.pose.bones[nombre].matrix).translation
            error=max(error,math.sqrt(sum((actual[j]-punto[j])**2 for j in range(3))))
    informe['error_trayectoria_caminar_metros']=error
    if error>.0001:informe['fallos'].append('Caminar cambió su trayectoria')
if nado_referencia:
    nado=next(a for a in bpy.data.actions if a.name.endswith('horse_Swim_Forward'))
    rig.animation_data.action=nado;rig.animation_data.action_slot=nado.slots[0]
    error=0.0
    for fraccion,puntos in nado_referencia:
        t=nado.frame_range[0]+(nado.frame_range[1]-nado.frame_range[0])*fraccion
        bpy.context.scene.frame_set(int(t),subframe=t-int(t));bpy.context.view_layer.update()
        for nombre,punto in puntos.items():
            actual=(rig.matrix_world@rig.pose.bones[nombre].matrix).translation
            error=max(error,math.sqrt(sum((actual[j]-punto[j])**2 for j in range(3))))
    informe['error_trayectoria_nado_metros']=error
    if error>.0001:informe['fallos'].append('Nado cambió su trayectoria')
caminar=next(a for a in bpy.data.actions if a.name.endswith('dog_walk'))
rig.animation_data.action=caminar;rig.animation_data.action_slot=caminar.slots[0]
bpy.context.scene.frame_set(int(caminar.frame_range[0]));bpy.context.view_layer.update()
regiones={}
for lado in ['R','L']:
    for prefijo,nombres in [('delantera',['frontLeg.'+lado+'_04','other.'+lado+'_01']),('trasera',['rearFoot.'+lado+'_01'])]:
        ids={malla.vertex_groups[n].index for n in nombres}
        regiones[prefijo+lado]=[v.index for v in malla.data.vertices if (malla.matrix_world@v.co).z<.145 and sum(g.weight for g in v.groups if g.group in ids)>.55]
        assert regiones[prefijo+lado], 'No se identificó la suela: '+prefijo+lado
acciones=list(bpy.data.actions)
muestreador=MuestreadorApoyos(rig,malla,regiones)
for modificador in malla.modifiers:modificador.show_viewport=False
for accion in acciones:
    nombre=accion.name.split('|')[-1]
    if nombre in ['dog_walk','horse_Swim_Forward']:continue
    rig.animation_data.action=accion;rig.animation_data.action_slot=accion.slots[0]
    inicio,fin=map(int,accion.frame_range)
    minimo=math.inf;peor=None;escala=0.0
    for paso in range((fin-inicio)*pasos+1):
        t=inicio+paso/pasos
        bpy.context.scene.frame_set(int(t),subframe=t-int(t));bpy.context.view_layer.update()
        for n,bajo in muestreador.alturas().items():
            if bajo<minimo:minimo=bajo;peor={'pata':n,'fotograma':t}
        for b in rig.pose.bones:
            escala=max(escala,max(abs(float(s)-1.0) for s in b.scale))
    # Contrasta el peor caso con la deformación completa de Blender, no sólo el muestreador.
    t=peor['fotograma'];bpy.context.scene.frame_set(int(t),subframe=t-int(t))
    for modificador in malla.modifiers:modificador.show_viewport=True
    bpy.context.view_layer.update()
    evaluado=malla.evaluated_get(bpy.context.evaluated_depsgraph_get());piel=evaluado.to_mesh()
    real=min((evaluado.matrix_world@piel.vertices[i].co).z for i in regiones[peor['pata']])
    evaluado.to_mesh_clear()
    for modificador in malla.modifiers:modificador.show_viewport=False
    informe['clips'][nombre]={'minimo_apoyo':minimo,'peor':peor,'muestras':(fin-inicio)*pasos+1,'desviacion_escala_maxima':escala,'error_muestreador_vs_malla':abs(real-minimo)}
    if abs(real-minimo)>.00002:informe['fallos'].append(nombre+' difiere del modificador de piel')
    if minimo<-.001:informe['fallos'].append(nombre+' penetra '+str(minimo))
    if escala>.01:informe['fallos'].append(nombre+' cambia proporciones '+str(escala))
    print('VERIFICADO',nombre,json.dumps(informe['clips'][nombre]),flush=True)
informe['animaciones']=len(acciones)
if len(acciones)!=6:informe['fallos'].append('No hay seis animaciones')
salida.write_text(json.dumps(informe,ensure_ascii=False,indent=2),encoding='utf8')
print('VERIFICACION_FINAL',json.dumps(informe,ensure_ascii=False),flush=True)
if informe['fallos']:raise RuntimeError(informe['fallos'])
