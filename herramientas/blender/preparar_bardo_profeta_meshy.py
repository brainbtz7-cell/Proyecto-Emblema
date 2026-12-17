"""Adapta las fuentes recibidas sin modificarlas: piel, clips, manos y laúd separado."""
import bpy,json,math,sys,statistics
from pathlib import Path
import numpy as np
from mathutils import Matrix,Vector,Quaternion
from mathutils.bvhtree import BVHTree

repo=Path(__file__).resolve().parents[2]
base=repo/'arte_fuente/bardo_profeta_krabchio_20261217'
salida=base/'exportaciones';salida.mkdir(exist_ok=True)
trabajo=base/'trabajo';trabajo.mkdir(exist_ok=True)
revision=base/'revision';revision.mkdir(exist_ok=True)
SOLO=next((a.split('=',1)[1] for a in sys.argv if a.startswith('--solo=')),None)
FPS=30
AJUSTES=json.loads(Path(__file__).with_name('ajustes_bardo_profeta.json').read_text(encoding='utf-8'))

def curvas(a):return [c for l in a.layers for t in l.strips for b in t.channelbags for c in b.fcurves]
def suave(t):t=max(0,min(1,t));return t*t*(3-2*t)
def cajas(mallas):
    pts=[o.matrix_world@v.co for o in mallas for v in o.data.vertices]
    return Vector(tuple(min(p[i] for p in pts) for i in range(3))),Vector(tuple(max(p[i] for p in pts) for i in range(3)))
def importar(id):
    carpeta=base/'fuentes'/('laud_remesh' if id=='laud' else id)
    archivos=list(carpeta.glob('*.fbx'))
    fuente=next((p for p in archivos if 'All_animation.fbx' in p.name),archivos[0])
    bpy.ops.import_scene.fbx(filepath=str(fuente))
    return fuente
def texturas(mallas):
    usadas=set()
    for o in mallas:
        for mat in o.data.materials:
            if mat and mat.use_nodes:
                for n in mat.node_tree.nodes:
                    if n.type=='TEX_IMAGE' and n.image:usadas.add(n.image)
    for i,img in enumerate(usadas):
        w,h=img.size
        assert w>0 and h>0,('textura ausente',img.filepath)
        if max(w,h)>2048:
            factor=2048/max(w,h);img.scale(round(w*factor),round(h*factor))
        img.name='Mapa%d'%i;img.pack()
def exportar(id,objetos):
    for o in bpy.context.scene.objects:o.select_set(False)
    for o in objetos:o.select_set(True)
    bpy.context.view_layer.objects.active=objetos[0]
    bpy.ops.export_scene.gltf(filepath=str(salida/(id+'.glb')),export_format='GLB',use_selection=True,export_animations=True,export_animation_mode='ACTIONS',export_frame_range=False,export_skins=True,export_all_influences=False,export_morph=False,export_apply=False,export_cameras=False,export_lights=False)
def renderizar(nombre,centro,distancia=2.4,perfil=False):
    s=bpy.context.scene;s.render.engine='BLENDER_WORKBENCH';s.render.resolution_x=850;s.render.resolution_y=1000;s.render.resolution_percentage=100
    s.display.shading.light='STUDIO';s.display.shading.color_type='TEXTURE';s.display.shading.show_shadows=True
    for mat in bpy.data.materials:
        if mat.use_nodes:
            bsdf=next((n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED'),None)
            if bsdf and bsdf.inputs['Base Color'].links:mat.node_tree.nodes.active=bsdf.inputs['Base Color'].links[0].from_node
    s.world=bpy.data.worlds.new('FondoDeRevision');s.world.color=(.20,.22,.23);s.display.shading.background_type='WORLD'
    cam=bpy.data.objects.new('CamaraDeRevision',bpy.data.cameras.new('Camara'));s.collection.objects.link(cam)
    cam.location=Vector(centro)+Vector((1.8,-.4,.20) if perfil else (.8,-2.1,.45)).normalized()*distancia
    cam.rotation_euler=(Vector(centro)-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=distancia;s.camera=cam
    s.render.filepath=str(revision/(nombre+'.png'));bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(cam,do_unlink=True)

def preparar_laud():
    bpy.ops.wm.read_factory_settings(use_empty=True);fuente=importar('laud')
    mallas=[o for o in bpy.context.scene.objects if o.type=='MESH']
    bajo,alto=cajas(mallas);factor=AJUSTES['laud_largo']/(alto.z-bajo.z);centro=(bajo+alto)*.5;centro.z=bajo.z
    caras_antes=sum(len(o.data.polygons) for o in mallas)
    for o in mallas:
        original=o.matrix_world.copy()
        for v in o.data.vertices:v.co=(original@v.co-centro)*factor
        o.parent=None;o.matrix_world=Matrix.Identity(4)
        if len(o.data.polygons)>AJUSTES['laud_caras_juego']:
            mod=o.modifiers.new('DetalleConservadoParaJuego','DECIMATE');mod.ratio=AJUSTES['laud_caras_juego']/len(o.data.polygons);mod.use_collapse_triangulate=True
            bpy.context.view_layer.objects.active=o;bpy.ops.object.modifier_apply(modifier=mod.name)
        o.name='LaudRemesh'
    texturas(mallas);exportar('laud',mallas)
    bajo,alto=cajas(mallas)
    informe={'fuente':str(fuente),'archivo':'laud.glb','tamano':list(alto-bajo),'caras_recibidas':caras_antes,'caras_juego':sum(len(o.data.polygons) for o in mallas),'largo_objetivo':.75,'pivote':'centro inferior','frente_blender':'-Y'}
    (base/'laud.json').write_text(json.dumps(informe,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    renderizar('laud_remesh',Vector((0,0,.36)),.95)
    print('LAUD_REMESH_FINAL',informe,flush=True)

NOMBRES={'Hips':'Pelvis','Spine':'Columna','Spine1':'ColumnaAlta','Spine2':'Torax','Neck':'Cuello','Head':'Cabeza','HeadTop_End':'Corona'}
for en,es in [('Left','Izquierdo'),('Right','Derecho')]:
    for a,b in [('Shoulder','Clavicula'),('Arm','Brazo'),('ForeArm','Antebrazo'),('Hand','Mano'),('UpLeg','Muslo'),('Leg','Pierna'),('Foot','Pie'),('ToeBase','DedosPie'),('Toe_End','PuntaPie')]:NOMBRES[en+a]=b+es
    for a,b in [('Thumb','Pulgar'),('Index','Indice'),('Middle','Medio'),('Ring','Anular'),('Pinky','Menique')]:
        for i in range(1,5):NOMBRES[en+'Hand'+a+str(i)]=b+str(i)+es

def preparar_personaje(id):
    bpy.ops.wm.read_factory_settings(use_empty=True);fuente=importar(id)
    rig=next(o for o in bpy.context.scene.objects if o.type=='ARMATURE')
    mallas=[o for o in bpy.context.scene.objects if o.type=='MESH' and any(m.type=='ARMATURE' for m in o.modifiers)]
    acciones=list(bpy.data.actions)
    rig.animation_data.action=None
    for pista in list(rig.animation_data.nla_tracks):rig.animation_data.nla_tracks.remove(pista)
    rig.data.pose_position='REST';bpy.context.view_layer.update()
    # Normalizar centímetros del FBX a metros, conservando la geometría en reposo.
    matriz=rig.matrix_world.copy();escala=matriz.to_scale().x
    assert max(matriz.to_scale())-min(matriz.to_scale())<1e-5
    for o in mallas:
        anterior=o.matrix_world.copy()
        for v in o.data.vertices:v.co=anterior@v.co
        o.parent=None;o.matrix_world=Matrix.Identity(4)
    rig.data.transform(matriz);rig.matrix_world=Matrix.Identity(4)
    for a in acciones:
        for c in curvas(a):
            if c.data_path.endswith('.location'):
                for k in c.keyframe_points:
                    k.co.y*=escala;k.handle_left.y*=escala;k.handle_right.y*=escala
    cambios={}
    for b in rig.data.bones:
        antiguo=b.name;nuevo=NOMBRES.get(antiguo.replace('mixamorig:',''),antiguo);cambios[antiguo]=nuevo;b.name=nuevo
    for o in mallas:
        for g in o.vertex_groups:g.name=cambios.get(g.name,g.name)
    for a in acciones:
        for c in curvas(a):
            for antiguo,nuevo in cambios.items():c.data_path=c.data_path.replace('pose.bones["'+antiguo+'"]','pose.bones["'+nuevo+'"]')
    rig.data.pose_position='POSE';bpy.context.view_layer.update()
    pb=rig.pose.bones;reposos={b.name:b.matrix_local.copy() for b in rig.data.bones}
    for b in pb:b.rotation_mode='QUATERNION'
    corregidos=0
    if id=='bardo':
        for o in mallas:
            cabeza=o.vertex_groups.get('Cabeza')
            uv_por_vertice={}
            if o.data.uv_layers.active:
                for lazo in o.data.loops:
                    if lazo.vertex_index not in uv_por_vertice:uv_por_vertice[lazo.vertex_index]=o.data.uv_layers.active.data[lazo.index].uv.copy()
            mat=o.data.materials[0]
            bsdf=next(n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
            imagen=bsdf.inputs['Base Color'].links[0].from_node.image
            ancho,alto=imagen.size
            pixeles=np.empty(ancho*alto*4,dtype=np.float32)
            imagen.pixels.foreach_get(pixeles)
            for v in o.data.vertices:
                p=v.co;mezcla=suave((p.z-1.53)/.11)
                if p.z<1.64:mezcla*=max(0,min(1,(.26-abs(p.x))/.09))
                if abs(p.x)<.17 and p.y<.04:
                    inferior,superior=AJUSTES['mandibula_mezcla_z']
                    uv=uv_por_vertice.get(v.index)
                    piel=True
                    if uv is not None and 1.51<p.z<1.64:
                        ix=min(ancho-1,max(0,int(uv.x*ancho)));iy=min(alto-1,max(0,int(uv.y*alto)));k=(iy*ancho+ix)*4
                        rojo,verde,azul=pixeles[k:k+3]
                        piel=(rojo>verde*1.12 and verde>azul*1.08) or max(rojo,verde,azul)<.18
                    # El cuello blanco conserva sus pesos: no debe seguir al cráneo rígidamente.
                    if piel:mezcla=max(mezcla,suave((p.z-inferior)/(superior-inferior)))
                    elif p.z<1.64:mezcla=0
                if mezcla<=.001:continue
                peso_anterior=0
                for g in list(v.groups):
                    if g.group==cabeza.index:peso_anterior=g.weight
                    o.vertex_groups[g.group].add([v.index],g.weight*(1-mezcla),'REPLACE')
                cabeza.add([v.index],peso_anterior*(1-mezcla)+mezcla,'REPLACE');corregidos+=1
    bajos,altos=cajas(mallas)
    # Marcadores animados: el instrumento y los controles de mano comparten el mismo rig.
    laud=[];arbol_laud=None;matriz_reposo=Matrix.Identity(4);matriz_carga=Matrix.Identity(4)
    if id=='bardo':
        bpy.ops.import_scene.gltf(filepath=str(salida/'laud.glb'))
        laud=[o for o in bpy.context.scene.objects if o.type=='MESH' and o not in mallas and o.name!='Icosphere']
        pts=[];pol=[]
        for o in laud:
            inicio=len(pts);pts.extend(o.matrix_world@v.co for v in o.data.vertices);pol.extend(tuple(inicio+i for i in p.vertices) for p in o.data.polygons)
        arbol_laud=BVHTree.FromPolygons(pts,pol)
        matriz_reposo=reposos['Torax'].inverted()@(Matrix.Translation(Vector(AJUSTES['origen_interpretacion']))@Matrix.Rotation(math.radians(AJUSTES['inclinacion_laud_grados']),4,'Y'))
        matriz_carga=reposos['Torax'].inverted()@(Matrix.Translation(Vector(AJUSTES['origen_en_espalda']))@Matrix.Rotation(math.pi,4,'Z')@Matrix.Rotation(-.35,4,'Y'))
        bpy.context.view_layer.objects.active=rig;bpy.ops.object.mode_set(mode='EDIT')
        for nombre in ['ApoyoLaud','ApoyoManoDerecho','ApoyoManoIzquierdo']:
            b=rig.data.edit_bones.new(nombre);b.head=Vector((0,0,1));b.tail=b.head+Vector((0,.08,0));b.parent=rig.data.edit_bones['Torax']
        for lado in ['Derecho','Izquierdo']:
            ultimo=rig.data.edit_bones['Indice3'+lado]
            b=rig.data.edit_bones.new('PuntaIndice'+lado);b.head=ultimo.tail;b.tail=b.head+(ultimo.tail-ultimo.head).normalized()*.012;b.parent=ultimo
        bpy.ops.object.mode_set(mode='OBJECT')
        for b in pb:b.rotation_mode='QUATERNION'
        reposos={b.name:b.matrix_local.copy() for b in rig.data.bones}
    def apuntar(n,hijo,destino):
        bpy.context.view_layer.update();b=pb[n];actual=pb[hijo].head-b.head;d=destino-b.head
        if actual.length<1e-7 or d.length<1e-7:return
        m=b.matrix.copy();b.matrix=Matrix.LocRotScale(m.translation,actual.rotation_difference(d)@m.to_quaternion(),m.to_scale())
    def brazo(lado,objetivo,rotacion):
        nombres=['Brazo'+lado,'Antebrazo'+lado,'Mano'+lado]
        for n in nombres:pb[n].matrix_basis.identity()
        bpy.context.view_layer.update();a=pb[nombres[0]].head.copy()
        l1=(reposos[nombres[1]].translation-reposos[nombres[0]].translation).length;l2=(reposos[nombres[2]].translation-reposos[nombres[1]].translation).length
        d=objetivo-a;dist=max(.001,min(d.length,l1+l2-.002));u=d.normalized()
        polo=Vector((1,.05,-.5) if lado=='Izquierdo' else (-1,-.25,.25));polo=(polo-u*polo.dot(u)).normalized()
        x=(l1*l1-l2*l2+dist*dist)/(2*dist);codo=a+u*x+polo*math.sqrt(max(0,l1*l1-x*x))
        apuntar(nombres[0],nombres[1],codo);apuntar(nombres[1],nombres[2],a+u*dist);bpy.context.view_layer.update()
        pb[nombres[2]].matrix=Matrix.LocRotScale(pb[nombres[2]].head,rotacion,Vector((1,1,1)));bpy.context.view_layer.update()
        return (pb[nombres[2]].head-objetivo).length
    def orientar_mano(lado,direccion,normal):
        mano=reposos['Mano'+lado];adelante=(reposos['Medio2'+lado].translation-mano.translation).normalized()
        costado=reposos['Indice1'+lado].translation-reposos['Menique1'+lado].translation
        n=adelante.cross(costado).normalized()
        if n.x*(-1 if lado=='Izquierdo' else 1)<0:n=-n
        def marco(a,z):
            a=a.normalized();z=(z-a*z.dot(a)).normalized();return Matrix((a,z.cross(a),z)).transposed()
        return (marco(direccion,normal)@marco(adelante,n).inverted()@mano.to_3x3()).to_quaternion()
    def dedo(lado,tipo,objetivo):
        cadena=[tipo+str(i)+lado for i in range(1,5) if tipo+str(i)+lado in pb]
        for n in cadena:pb[n].matrix_basis.identity()
        for _ in range(5 if tipo in ['Pulgar','Menique'] else 3):
            for n in reversed(cadena):
                bpy.context.view_layer.update();b=pb[n];fin=pb[cadena[-1]].tail;actual=fin-b.head;d=objetivo-b.head
                if actual.length<1e-6 or d.length<1e-6:continue
                q=actual.rotation_difference(d);angulo=min(q.angle,.40);q=Quaternion(q.axis,angulo)
                m=b.matrix.copy();b.matrix=Matrix.LocRotScale(m.translation,q@m.to_quaternion(),m.to_scale())
        bpy.context.view_layer.update()
        return (pb[cadena[-1]].tail-objetivo).length
    def superficie(z,frente=True,x=0):
        # En la roseta el rayo central llega al fondo de la caja: medir también su tapa.
        muestras_x=[x,-.06,.06,-.09,.09] if frente and z<.39 else [x,x-.006,x+.006]
        alturas=[]
        for a in muestras_x:
            p,_,_,_=arbol_laud.ray_cast(Vector((a,-1 if frente else 1,z)),Vector((0,1 if frente else -1,0)))
            if p is not None:alturas.append(p.y)
        return (min(alturas) if frente else max(alturas)) if alturas else (-.025 if frente else .025)
    # Muestras de piel de los pies, evaluadas sobre las cuatro influencias exportadas.
    muestras={False:[],True:[]}
    for o in mallas:
        for todos in [False,True]:
            indices=[v.index for v in o.data.vertices if todos or v.co.z<bajos.z+.16]
            coords=np.array([list(o.data.vertices[i].co)+[1.] for i in indices]);grupos={}
            for j,i in enumerate(indices):
                gs=sorted([(o.vertex_groups[g.group].name,g.weight) for g in o.data.vertices[i].groups if o.vertex_groups[g.group].name in reposos and g.weight>0],key=lambda p:-p[1])[:4];total=sum(w for n,w in gs)
                for n,w in gs:grupos.setdefault(n,[]).append((j,w/max(total,1e-9)))
            muestras[todos].append((coords,{n:(np.array([a for a,b in pares]),np.array([b for a,b in pares])) for n,pares in grupos.items()}))
    def piso_piel(todos=False):
        z=999.
        for coords,grupos in muestras[todos]:
            deformados=np.zeros_like(coords)
            for n,(ids,pesos) in grupos.items():deformados[ids]+=(coords[ids]@np.array(pb[n].matrix@reposos[n].inverted()).T)*pesos[:,None]
            z=min(z,float(np.min(deformados[:,2])))
        return z
    def mover_pelvis(delta):pb['Pelvis'].location+=reposos['Pelvis'].to_3x3().inverted()@delta
    fuente_acciones={a.name.split('|')[1]:a for a in acciones}
    clips={'Reposo':'Idle_03','Caminar':'Walking','Correr':'Running','Saludo':'Big_Wave_Hello','TocarDePie':'Playing_lute___Standing_still','TocarSentado':'Playing_lute___Sitting','TocarCaminando':'Walking'} if id=='bardo' else {'Reposo':'Idle_3','Caminar':'Walking','Correr':'Running','Ataque':'mage_soell_cast_3','Hablar':'Laugh','Derrota':'Idle_5'}
    resumen={};generadas=[]
    for nombre,original in clips.items():
        accion=fuente_acciones[original];duracion=(accion.frame_range[1]-accion.frame_range[0])/60;pasos=round(duracion*FPS)
        if nombre=='Derrota':duracion=1.4;pasos=42
        poses=[]
        rig.animation_data.action=accion
        for f in range(pasos+1):
            fuente_f=float(accion.frame_range[0])+(float(accion.frame_range[1]-accion.frame_range[0]))*f/pasos
            bpy.context.scene.frame_set(int(fuente_f),subframe=fuente_f%1);bpy.context.view_layer.update()
            poses.append({b.name:b.matrix_basis.copy() for b in pb})
        a=bpy.data.actions.new(nombre);a.use_fake_user=True;a.use_frame_range=True;a.frame_start=0;a.frame_end=pasos;generadas.append(a)
        rig.animation_data.action=a;errores=[];errores_dedos=[];apoyos=[];por_dedo={};angulos_muneca=[]
        for f,pose in enumerate(poses):
            t=f/pasos;bpy.context.scene.frame_set(f)
            for b in pb:b.matrix_basis=pose[b.name]
            if id=='bardo' and nombre=='Reposo':
                for b in pb:b.matrix_basis.identity()
                mover_pelvis(Vector((0,0,.002*math.sin(t*math.tau))))
                for lado,signo in [('Izquierdo',1),('Derecho',-1)]:
                    eje=reposos['Brazo'+lado].to_3x3().inverted()@Vector((0,1,0))
                    pb['Brazo'+lado].rotation_quaternion=Quaternion(eje,.14*signo)
                pb['Cabeza'].rotation_quaternion=Quaternion(Vector((0,1,0)),.012*math.sin(t*math.tau))
            if nombre not in ['Saludo','Ataque','Hablar','Derrota','Reposo'] and t>.86:
                mezcla=suave((t-.86)/.14)
                for b in pb:
                    p,q,s=b.matrix_basis.decompose();p0,q0,s0=poses[0][b.name].decompose();b.matrix_basis=Matrix.LocRotScale(p.lerp(p0,mezcla),q.slerp(q0,mezcla),s.lerp(s0,mezcla))
            bpy.context.view_layer.update()
            delta=reposos['Pelvis'].translation-pb['Pelvis'].head;delta.z=0;mover_pelvis(delta);bpy.context.view_layer.update()
            if nombre=='Derrota':
                q=suave(t);pb['Pelvis'].rotation_quaternion=pb['Pelvis'].rotation_quaternion@Quaternion(Vector((0,1,0)),q*1.25)
                mover_pelvis(Vector((0,0,-q*.45)))
            bpy.context.view_layer.update();z=piso_piel(nombre=='Derrota');mover_pelvis(Vector((0,0,.004-z)));bpy.context.view_layer.update();apoyos.append(z)
            if id=='bardo':
                musical=nombre.startswith('Tocar')
                m=pb['Torax'].matrix@(matriz_reposo if musical else matriz_carga)
                if nombre=='TocarSentado':m.translation+=Vector(AJUSTES['desplazamiento_sentado'])
                if musical:
                    for lado in ['Izquierdo','Derecho']:
                        pb['Clavicula'+lado].rotation_quaternion=Quaternion()
                    bpy.context.view_layer.update()
                    eje=m.to_3x3()@Vector((0,0,1));frente=m.to_3x3()@Vector((0,-1,0))
                    ciclos=max(1,round(duracion*1.9));ritmo=math.sin(t*math.tau*ciclos)
                    z_d=.23;x_r=ritmo*.018;cara=superficie(z_d,x=x_r)
                    contacto=m@Vector((x_r,cara-.015,z_d))
                    transversal=m.to_3x3()@Vector((1,0,0))
                    giro=orientar_mano('Derecho',transversal,-frente)
                    objetivo=contacto-transversal*AJUSTES['separacion_muneca_derecha']+frente*.025
                    errores.append(brazo('Derecho',objetivo,giro))
                    frete=AJUSTES['altura_frete']+.007*math.sin(t*math.tau*2);cara_i=superficie(frete,False)
                    objetivo=m@Vector((.045,cara_i+.035,frete-.045))
                    giro=orientar_mano('Izquierdo',m.to_3x3()@Vector((-1,-.25,.1)),frente)
                    errores.append(brazo('Izquierdo',objetivo,giro))
                    for i,tipo in enumerate(['Indice','Medio','Anular','Menique']):
                        z_i=frete-i*.016;x_i=(i-1.5)*.005
                        meta=m@Vector((x_i,superficie(z_i,x=x_i)-.008,z_i))
                        e=dedo('Izquierdo',tipo,meta);errores_dedos.append(e);por_dedo.setdefault(tipo+'Izquierdo',[]).append(e)
                    e=dedo('Izquierdo','Pulgar',m@Vector((.006,superficie(frete,False)+.010,frete)));errores_dedos.append(e);por_dedo.setdefault('PulgarIzquierdo',[]).append(e)
                    for i,tipo in enumerate(['Indice','Medio','Anular','Menique','Pulgar']):
                        x=(i-1.8)*.017+x_r;z_i=z_d-.02-(i%4)*.006
                        if tipo=='Pulgar':x=-.025+x_r;z_i=z_d+.05
                        meta=m@Vector((x,superficie(z_i,x=x)-.012,z_i))
                        e=dedo('Derecho',tipo,meta);errores_dedos.append(e);por_dedo.setdefault(tipo+'Derecho',[]).append(e)
                    antebrazo=pb['ManoDerecho'].head-pb['AntebrazoDerecho'].head
                    palma=pb['Medio1Derecho'].head-pb['ManoDerecho'].head
                    angulos_muneca.append(math.degrees(antebrazo.angle(palma)))
                pb['ApoyoLaud'].matrix=m
                for lado in ['Derecho','Izquierdo']:pb['ApoyoMano'+lado].matrix=pb['Mano'+lado].matrix.copy()
                for o in laud:o.matrix_world=m
            bpy.context.view_layer.update()
            for b in pb:
                b.keyframe_insert('location',frame=f);b.keyframe_insert('rotation_quaternion',frame=f)
        for c in curvas(a):
            for k in c.keyframe_points:k.interpolation='LINEAR'
        resumen[nombre]={'fuente':'reposo anatómico sobre el rig recibido' if id=='bardo' and nombre=='Reposo' else original,'duracion':pasos/FPS,'fotogramas':pasos+1,'error_muneca_max':max(errores,default=0),'error_dedo_mediana':statistics.median(errores_dedos) if errores_dedos else 0,'error_dedo_max':max(errores_dedos,default=0),'errores_por_dedo':{n: max(v) for n,v in por_dedo.items()},'angulo_muneca_derecha_max':max(angulos_muneca,default=0)}
        print('CLIP_PERSONAJE',id,nombre,resumen[nombre],flush=True)
        if nombre in ['Reposo','TocarDePie','TocarSentado','TocarCaminando','Ataque']:
            bpy.context.scene.frame_set(pasos//2);bpy.context.view_layer.update()
            if id=='bardo':
                for o in laud:o.matrix_world=pb['ApoyoLaud'].matrix
            renderizar(id+'_'+nombre,Vector((0,0,.95)),2.35)
            if id=='bardo' and nombre.startswith('Tocar'):renderizar(id+'_'+nombre+'_manos',Vector((0,-.2,1.2 if nombre!='TocarSentado' else .9)),.90)
    rig.animation_data.action=None
    for a in acciones:bpy.data.actions.remove(a)
    for b in pb:b.matrix_basis.identity()
    texturas(mallas);bpy.context.scene.render.fps=FPS
    exportar(id,[rig]+mallas)
    rig.animation_data.action=generadas[0];bpy.context.scene.frame_set(0)
    if id=='bardo':
        bpy.context.view_layer.update()
        for o in laud:
            o.matrix_world=pb['ApoyoLaud'].matrix
            enlace=o.constraints.new('COPY_TRANSFORMS');enlace.name='SeguirApoyoLaud';enlace.target=rig;enlace.subtarget='ApoyoLaud'
    bpy.context.preferences.filepaths.save_version=0
    bpy.context.preferences.filepaths.file_preview_type='NONE'
    bpy.ops.wm.save_as_mainfile(filepath=str(trabajo/(id+'_corregido.blend')))
    informe={'id':id,'fuente':str(fuente),'huesos':len(rig.data.bones),'vertices':sum(len(o.data.vertices) for o in mallas),'piel_cabeza_corregida':corregidos,'clips':resumen,'escala_metros':True,'frente_godot':'+Z','montaje_instrumento':'ApoyoLaud','objetivo_largo_laud':.75}
    (base/(id+'.json')).write_text(json.dumps(informe,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print('PERSONAJE_PREPARADO_FINAL',id,flush=True)

if __name__=='__main__':
    if SOLO in [None,'laud']:preparar_laud()
    for id in ['bardo','profeta']:
        if SOLO in [None,id]:preparar_personaje(id)
