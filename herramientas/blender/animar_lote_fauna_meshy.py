"""Prepara copias reproducibles de ocho GLB: rig, cinco clips y materiales del creador."""
import bpy, json, math, pathlib, sys, hashlib, struct
import numpy as np
from mathutils import Vector, Quaternion, Matrix

op = dict(a[2:].split('=', 1) for a in sys.argv if a.startswith('--') and '=' in a)
repo = pathlib.Path(__file__).resolve().parents[2]
fuentes = repo.parents[1]
trabajo = pathlib.Path(op['trabajo'])
trabajo.mkdir(parents=True, exist_ok=True)
destino = repo / 'fauna/modelos/lote_meshy_20261216'
destino.mkdir(parents=True, exist_ok=True)
CONFIG = {
 'uscita_especial': dict(fuente='Uscita_Especial.glb', altura=1.8, especie=0, cabeza='016', cola='015',
   patas=[['028','027','026','025','024'],['023','022','021','020','019'],['008','007','006','005'],['012','011','010','009']]),
 'uscita_anomalo': dict(fuente='Uscita_Anomalo.glb', altura=1.8, especie=0, cabeza='016', cola='013',
   patas=[['020','019','018','017'],['024','023','022','021'],['010','009','008','007'],['006','005','004','003']]),
 'escarion': dict(fuente='Escarion.glb', altura=.95, especie=1, cabeza='031', cola='013',
   patas=[['025','024','023','022'],['029','028','027','026'],['017','016','015','014'],['021','020','019','018']]),
 'escarion_especial': dict(fuente='Escarion_Especial.glb', altura=.95, especie=1, cabeza='023', cola='010',
   patas=[['022','021','020'],['019','018','017'],['013','012','011'],['016','015','014']]),
 'escarion_anomalo': dict(fuente='Escarion_Anomalo.glb', altura=.95, especie=1, cabeza='027', cola='009',
   patas=[['025','024','023','022'],['021','020','019','018'],['013','012','011','010'],['017','016','015','014']]),
 'desgarracarnes': dict(fuente='Desgarracarnes.glb', altura=1.65, especie=3, cabeza='030', cola='011',
   patas=[['027','026','025','024'],['023','022','021','020'],['015','014','013','012'],['019','018','017','016']]),
 'krabchio': dict(fuente='Krabchio.glb', altura=1.0, especie=2, cabeza='029', cola=None,
   patas=[['FrontalD','CodoFrontalD','PieFrontalD'],['FrontalI','CodoFrontalI','PieFrontalI'],['028','027','026','025','024'],['023','022','021','020','019'],['013','012','011','010','009'],['018','017','016','015','014']],
   pinzas=['004','008'], dedos=['031','033','035','037']),
 'serrabeak': dict(fuente='Serrabeak.glb', altura=4.0, especie=3, cabeza='025', cola='008',
   patas=[['DelanteraD','CodoDelanteroD','PieDelanteroD'],['DelanteraI','CodoDelanteroI','PieDelanteroI'],['012','011','010','009'],['016','015','014','013']],
   alas=['019','022']),
}

def nombre(n):
    return 'Bone_' + n if n.isdigit() else n

def xyz_gltf(x, y, z):
    return Vector((x, -z, y))

def crear_patas(rig, mallas, tipo):
    """Agrega controles a extremidades existentes; la malla de reposo no cambia."""
    serrabeak = tipo == 'serrabeak'
    parent = 'Bone_001' if serrabeak else 'Bone_000'
    puntos = [( .38,.98,1.03),(.45,.58,1.17),(.47,.14,1.30),(.47,.04,1.45)] if serrabeak else [(.72,.60,.10),(1.20,.57,.25),(1.52,.16,.365),(1.68,.05,.41)]
    nuevos = []
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.mode_set(mode='EDIT')
    for signo, lado in [(1,'D'),(-1,'I')]:
        ns = ['Delantera'+lado,'CodoDelantero'+lado,'PieDelantero'+lado] if serrabeak else ['Frontal'+lado,'CodoFrontal'+lado,'PieFrontal'+lado]
        pts = [rig.matrix_world.inverted() @ xyz_gltf(signo*x,y,z) for x,y,z in puntos]
        for i,n in enumerate(ns):
            b=rig.data.edit_bones.new(n)
            b.head,b.tail=pts[i],pts[i+1]
            b.parent=rig.data.edit_bones[parent if i==0 else ns[i-1]]
            b.use_connect=False
        nuevos.append((signo,ns,pts))
    bpy.ops.object.mode_set(mode='OBJECT')
    cambios=[]
    for obj in mallas:
        for signo, ns, pts in nuevos:
            groups=[obj.vertex_groups.get(n) or obj.vertex_groups.new(name=n) for n in ns]
            hechos=0
            for v in obj.data.vertices:
                p=obj.matrix_world @ v.co
                # Blender es Z-arriba; las fuentes GLB miran hacia +Z de glTF (-Y aquí).
                x,z,y=p.x,-p.y,p.z
                if signo*x<=0:continue
                if serrabeak:
                    if not (.18<abs(x)<.80 and .80<z<1.65 and y<1.12):continue
                    mezcla=max(0,min(1,(1.12-y)/.30))
                    mezcla*=max(0,min(1,(z-.80)/.18))
                else:
                    if not (.80<abs(x)<2.05 and -.06<z<.78 and y<.76):continue
                    mezcla=max(0,min(1,(abs(x)-.80)/.22))*max(0,min(1,(.76-y)/.20))
                if mezcla<.001:continue
                # Proyección continua sobre la cadena: mezcla suave entre articulaciones.
                local=rig.matrix_world.inverted() @ p
                candidatos=[]
                for i in range(3):
                    a,b=pts[i],pts[i+1]
                    t=max(0,min(1,(local-a).dot(b-a)/(b-a).length_squared))
                    candidatos.append(((local-(a+(b-a)*t)).length_squared,i,t))
                _,i,t=min(candidatos)
                pesos=[0.,0.,0.]
                pesos[i]=1-t if i<2 else 1.
                if i<2:pesos[i+1]=t
                existentes=[(g.group,g.weight) for g in v.groups]
                for gi,w in existentes:obj.vertex_groups[gi].add([v.index],w*(1-mezcla),'REPLACE')
                for g,w in zip(groups,pesos):
                    if w>0:g.add([v.index],w*mezcla,'REPLACE')
                hechos+=1
            cambios.append({'lado':ns[0],'vertices':hechos})
    return cambios

def curvas(action):
    if hasattr(action,'fcurves'):return action.fcurves
    return [c for layer in action.layers for strip in layer.strips for bag in strip.channelbags for c in bag.fcurves]

def preparar(modelo):
    cfg=CONFIG[modelo]
    referencia=json.loads(pathlib.Path(__file__).with_name('serrabeak_referencia.json').read_text(encoding='utf-8')) if modelo=='serrabeak' else None
    fuente=fuentes/cfg['fuente']
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.import_scene.gltf(filepath=str(fuente))
    rig=next(o for o in bpy.context.scene.objects if o.type=='ARMATURE')
    # Blender agrega una Icosphere oculta como forma de hueso: no es parte del animal.
    mallas=[o for o in bpy.context.scene.objects if o.type=='MESH' and any(m.type=='ARMATURE' and m.object==rig for m in o.modifiers)]
    # Mantener los ejes y el tamaño recibidos, documentando la escala de juego aparte.
    originales=[(o.name,np.array([v.co[:] for v in o.data.vertices],dtype=np.float32)) for o in mallas]
    reparacion=crear_patas(rig,mallas,modelo) if modelo in ['serrabeak','krabchio'] else []
    for o,(_,p) in zip(mallas,originales):
        assert np.array_equal(p,np.array([v.co[:] for v in o.data.vertices],dtype=np.float32))
    if rig.animation_data:
        rig.animation_data_clear()
    for a in list(bpy.data.actions):bpy.data.actions.remove(a)
    rig.data.pose_position='POSE'
    bpy.context.view_layer.update()
    cuerpos=[rig.matrix_world @ Vector(c) for o in mallas for c in o.bound_box]
    # Las mallas recibidas tienen transformaciones identidad; medir las del objeto para el informe.
    cuerpos=[o.matrix_world @ Vector(c) for o in mallas for c in o.bound_box]
    minimo=Vector(tuple(min(p[j] for p in cuerpos) for j in range(3)))
    maximo=Vector(tuple(max(p[j] for p in cuerpos) for j in range(3)))
    h=maximo.z-minimo.z
    escala=cfg['altura']/h
    patas=[[nombre(n) for n in p] for p in cfg['patas']]
    # No animar la conexión lateral inicial si la cadena tiene cuatro o más huesos.
    cadenas=[p if cfg.get('usar_cadena_completa',False) else p[1:] if len(p)>3 else p for p in patas]
    rests={b.name:b.matrix_local.copy() for b in rig.data.bones}
    pb=rig.pose.bones
    for p in pb:p.rotation_mode='QUATERNION'
    for p in cadenas:
        assert all(n in pb for n in p),p
    root=pb['Bone_000']
    cabeza=nombre(cfg['cabeza'])
    cola=nombre(cfg['cola']) if cfg['cola'] else None
    extremos=[p[-1] for p in cadenas]
    origenes={n:rests[n].translation.copy() for n in extremos}
    ejes={'lateral':Vector((1,0,0)),'frente':Vector((0,-1,0)),'arriba':Vector((0,0,1))}
    def mover_raiz(delta):
        root.location+=rests[root.name].to_3x3().inverted() @ delta
    def girar(n,eje,angulo):
        bpy.context.view_layer.update()
        b=pb[n]
        q=b.matrix.to_quaternion().inverted() @ eje
        b.rotation_quaternion=b.rotation_quaternion @ Quaternion(q,angulo)
    def apuntar(n,hijo,destino):
        bpy.context.view_layer.update()
        b=pb[n];origen=b.head.copy();actual=pb[hijo].head-origen;d=destino-origen
        if actual.length<1e-7 or d.length<1e-7:return
        m=b.matrix.copy()
        q=actual.rotation_difference(d) @ m.to_quaternion()
        b.matrix=Matrix.LocRotScale(m.translation,q,m.to_scale())
    def ik(cadena,objetivo,exacto=False):
        bpy.context.view_layer.update()
        puntos=[pb[n].head.copy() for n in cadena]
        fijo=puntos[0].copy()
        largos=[(rests[b].translation-rests[a].translation).length for a,b in zip(cadena,cadena[1:])]
        total=sum(largos)
        delantera=referencia is not None and cadena[0] in ['DelanteraD','DelanteraI']
        if delantera:
            exacto=True
            distancia=(objetivo-fijo).length
            minimo_d=math.sqrt(largos[0]**2+largos[1]**2+2*largos[0]*largos[1]*math.cos(referencia['flexion_max_delantera_radianes']))
            maximo_d=math.sqrt(largos[0]**2+largos[1]**2+2*largos[0]*largos[1]*math.cos(referencia['flexion_min_delantera_radianes']))
            objetivo=fijo+(objetivo-fijo).normalized()*max(minimo_d,min(maximo_d,distancia))
        if (objetivo-fijo).length>total-.0002:objetivo=fijo+(objetivo-fijo).normalized()*(total-.0002)
        if exacto and len(puntos)==3:
            # Dos segmentos: resolver el triángulo evita deriva cerca de la extensión.
            distancia=max(.0001,(objetivo-fijo).length)
            direccion=(objetivo-fijo).normalized()
            plano=puntos[1]-fijo
            if delantera:
                # El codo mantiene su lado anatómico aun cerca de la extensión completa.
                plano=Vector(referencia['polo_codo_delantero'])
                plano.x*=1 if rests[cadena[0]].translation.x>0 else -1
                plano=(pb['Bone_001'].matrix.to_3x3() @ rests['Bone_001'].to_3x3().inverted()) @ plano
            plano-=direccion*plano.dot(direccion)
            if plano.length<1e-6:
                plano=ejes['frente']-direccion*ejes['frente'].dot(direccion)
            proyeccion=(largos[0]**2+distancia**2-largos[1]**2)/(2*distancia)
            altura=math.sqrt(max(0,largos[0]**2-proyeccion**2))
            puntos[1]=fijo+direccion*proyeccion+plano.normalized()*altura
            puntos[2]=objetivo.copy()
        else:
            for _ in range(10):
                puntos[-1]=objetivo.copy()
                for i in range(len(puntos)-2,-1,-1):
                    d=puntos[i]-puntos[i+1]
                    puntos[i]=puntos[i+1]+d.normalized()*largos[i]
                puntos[0]=fijo
                for i in range(1,len(puntos)):
                    d=puntos[i]-puntos[i-1]
                    puntos[i]=puntos[i-1]+d.normalized()*largos[i-1]
        for i in range(len(cadena)-1):apuntar(cadena[i],cadena[i+1],puntos[i+1])
        bpy.context.view_layer.update()
        pie=pb[cadena[-1]]
        pie.matrix=Matrix.LocRotScale(pie.matrix.translation,rests[pie.name].to_quaternion(),Vector((1,1,1)))
    # Muestras de piel, vectorizadas fuera del motor, para mantener los apoyos sobre el plano.
    muestras={False:[],True:[],'exportadas':[]}
    for obj in mallas:
        pos=np.array([v.co[:] for v in obj.data.vertices],dtype=np.float64)
        for todos in [False,True,'exportadas']:
            ids=np.arange(len(pos)) if todos is True else np.flatnonzero(pos[:,2]<minimo.z+h*.12)
            coords=np.concatenate([pos[ids],np.ones((len(ids),1))],axis=1)
            grupos={}
            for j,idx in enumerate(ids):
                influencias=[(obj.vertex_groups[g.group].name,g.weight) for g in obj.data.vertices[int(idx)].groups if obj.vertex_groups[g.group].name in rests and g.weight>0]
                if todos=='exportadas':
                    # Medir la misma piel de cuatro influencias que recibe Godot.
                    influencias=sorted(influencias,key=lambda p:-p[1])[:4]
                    total=sum(p[1] for p in influencias)
                    influencias=[(n,p/total) for n,p in influencias] if total>0 else []
                for n,peso in influencias:grupos.setdefault(n,[]).append((j,peso))
            grupos={n:(np.array([v[0] for v in valores]),np.array([v[1] for v in valores])) for n,valores in grupos.items()}
            muestras[todos].append((coords,grupos))
    def puntos_de_piel(todos=False,exportadas=False):
        bpy.context.view_layer.update()
        minimo_z=1e6
        matrices={n:np.array(pb[n].matrix @ rests[n].inverted(),dtype=np.float64) for n in rests}
        for coords,grupos in muestras['exportadas' if exportadas else todos]:
            transformados=np.zeros((len(coords),4),dtype=np.float64)
            for n,(ix,ws) in grupos.items():
                transformados[ix]+=(coords[ix] @ matrices[n].T)*ws[:,None]
            buenos=transformados[:,3]>.001
            if np.any(buenos):minimo_z=min(minimo_z,float(np.min(transformados[buenos,2]/transformados[buenos,3])))
        return minimo_z
    alas_muestras=[]
    if referencia:
        ramas=[]
        for n in ['Bone_019','Bone_022']:
            ramas.append({n}|{b.name for b in rig.data.bones if n in [p.name for p in b.parent_recursive]})
        for obj in mallas:
            coords=[];lados=[];grupos={}
            for v in obj.data.vertices:
                if abs(v.co.x)<.35:continue
                lado=0 if v.co.x<0 else 1
                inf=[(obj.vertex_groups[g.group].name,g.weight) for g in v.groups if g.weight>0]
                if sum(w for n,w in inf if n in ramas[lado])<.75:continue
                indice=len(coords);coords.append((*v.co,1));lados.append(lado)
                inf=sorted(inf,key=lambda p:-p[1])[:4];peso_total=sum(w for n,w in inf)
                for n,w in inf:grupos.setdefault(n,[]).append((indice,w/peso_total))
            alas_muestras.append((np.array(coords),np.array(lados),{n:(np.array([i for i,w in vs]),np.array([w for i,w in vs])) for n,vs in grupos.items()}))
    def separacion_alas():
        bpy.context.view_layer.update()
        regreso=np.array((pb['Bone_001'].matrix @ rests['Bone_001'].inverted()).inverted())
        izquierda=-1e3;derecha=1e3
        for coords,lados,grupos in alas_muestras:
            deformados=np.zeros_like(coords)
            for n,(ix,w) in grupos.items():deformados[ix]+=(coords[ix] @ np.array(pb[n].matrix @ rests[n].inverted()).T)*w[:,None]
            cuerpo=deformados @ regreso.T
            x=cuerpo[:,0]/cuerpo[:,3]
            izquierda=max(izquierda,float(x[lados==0].max()))
            derecha=min(derecha,float(x[lados==1].min()))
        return izquierda,derecha
    def suave(valor):
        valor=max(0,min(1,valor))
        return valor*valor*valor*(valor*(valor*6-15)+10)
    def pulso(t,inicio,subida,sosten,fin):
        if t<subida:return suave((t-inicio)/max(.0001,subida-inicio))
        if t<sosten:return 1.
        return 1-suave((t-sosten)/max(.0001,fin-sosten))
    def animar_referencia(clip,t):
        r=referencia
        if clip=='Reposo':
            respiracion=math.sin(t*math.tau*r['respiracion_ciclos'])
            mover_raiz(ejes['arriba']*(h*r['respiracion_altura_relativa']*respiracion))
            mover_raiz(ejes['lateral']*(h*r['balanceo_relativo']*math.sin(t*math.tau)))
            girar('Bone_001',ejes['lateral'],r['respiracion_pecho_radianes']*respiracion)
            girar(cabeza,ejes['lateral'],r['respiracion_cuello_radianes']*respiracion)
            mirada=sum(pulso(t,m['inicio'],m['subida'],m['sosten'],m['fin'])*m['giro_radianes'] for m in r['miradas'])
            girar(cabeza,ejes['arriba'],mirada)
            if cola:girar(cola,ejes['arriba'],-.018*math.sin(t*math.tau))
            for lado,(hombro,codo,plumas) in enumerate([('019','018','026'),('022','021','028')]):
                signo=-1 if lado==0 else 1
                tiempos=r['ajustes_alas'][lado]
                gesto=pulso(t,*tiempos)*r['ajuste_ala_radianes']
                secundario=pulso(t-r['retardo_codo_fase'],*tiempos)*r['ajuste_ala_radianes']
                final=pulso(t-r['retardo_plumas_fase'],*tiempos)*r['ajuste_ala_radianes']
                girar(nombre(hombro),ejes['arriba'],-signo*gesto)
                girar(nombre(codo),ejes['lateral'],r['codo_ala_reposo_radianes']+secundario*.5)
                girar(nombre(plumas),ejes['arriba'],signo*final*.35)
        else:
            preparacion=r['ataque_preparacion_fin'];contacto=r['ataque_contacto']
            carga=pulso(t,0,preparacion,preparacion,contacto)
            golpe=pulso(t,preparacion,contacto,contacto,1)
            mover_raiz(ejes['arriba']*(-h*(r['ataque_bajada_relativa']*carga+r['ataque_bajada_golpe_relativa']*golpe)))
            mover_raiz(ejes['frente']*(h*r['ataque_avance_relativo']*golpe))
            girar('Bone_001',ejes['lateral'],r['ataque_inclinacion_pecho_radianes']*carga-.035*golpe)
            girar(cabeza,ejes['lateral'],r['ataque_inclinacion_cuello_radianes']*carga+r['ataque_golpe_cuello_radianes']*golpe)
            for lado,(hombro,codo,plumas) in enumerate([('019','018','026'),('022','021','028')]):
                signo=-1 if lado==0 else 1
                apertura=pulso(t,0,preparacion,preparacion,.95)*r['ataque_apertura_ala_radianes']
                rezago=pulso(t-.025,0,preparacion,preparacion,.95)*r['ataque_apertura_ala_radianes']
                girar(nombre(hombro),ejes['arriba'],-signo*apertura)
                girar(nombre(codo),ejes['lateral'],r['codo_ala_reposo_radianes']+rezago*.6)
                girar(nombre(plumas),ejes['arriba'],signo*rezago*.3)
        # Pecho y cuello pueden inclinarse sin arrastrar las cuatro plantas.
        for c in cadenas:ik(c,origenes[c[-1]],True)
    duraciones={'Reposo':2.4,'Caminar':1.2 if cfg['especie']!=2 else 1.4,'Correr':.72 if cfg['especie']!=2 else .85,'Ataque':.95,'Derrota':1.25}
    if referencia:duraciones['Reposo']=referencia['reposo_segundos']
    fps=30
    bpy.context.scene.render.fps=fps
    apoyos={}
    for clip,duracion in duraciones.items():
        a=bpy.data.actions.new(clip)
        rig.animation_data_create();rig.animation_data.action=a
        a.use_fake_user=True
        pasos=round(duracion*fps)
        inicio=0 if referencia else 1
        a.use_frame_range=True;a.frame_start=inicio;a.frame_end=inicio+pasos
        minimos=[]
        separaciones=[]
        for f in range(pasos+1):
            bpy.context.scene.frame_set(f+inicio)
            for b in pb:b.matrix_basis.identity()
            t=f/pasos
            bpy.context.view_layer.update()
            # Las alas descansan plegadas hacia atrás, también al caminar y caer.
            for lado,n in enumerate(cfg.get('alas',[])):
                signo=-1 if lado==0 else 1
                girar(nombre(n),ejes['arriba'],signo*(referencia['plegado_ala_hombro_radianes'] if referencia else .95))
                if referencia:
                    girar(nombre('018' if lado==0 else '021'),ejes['arriba'],signo*referencia['contrapliegue_ala_codo_radianes'])
                    girar(nombre('026' if lado==0 else '028'),ejes['arriba'],signo*referencia['contrapliegue_ala_plumas_radianes'])
            if referencia:mover_raiz(ejes['arriba']*(-h*referencia['bajada_base_relativa'].get(clip,0)))
            if referencia and clip in ['Reposo','Ataque']:
                animar_referencia(clip,t)
            elif clip=='Derrota':
                q=t*t*(3-2*t)
                inclinacion=0 if cfg['especie']==2 else .10 if modelo=='serrabeak' else 1.45
                girar('Bone_000',ejes['frente'],q*inclinacion)
                girar(cabeza,ejes['lateral'],q*(.48 if modelo=='serrabeak' else .18))
                for i,c in enumerate(cadenas):
                    if modelo=='serrabeak':
                        # Con alas grandes cae sobre el pecho; las patas se recogen bajo el cuerpo.
                        destino_pie=origenes[c[-1]]+ejes['arriba']*(q*h*.36)
                        destino_pie+=ejes['frente']*(q*h*(-.10 if i<2 else .10))
                        ik(c,destino_pie)
                        continue
                    if cfg['especie']==2:
                        signo=1 if rests[c[0]].translation.x>0 else -1
                        eje=ejes['frente'];giro=signo
                    else:
                        eje=Quaternion(ejes['frente'],q*inclinacion) @ ejes['lateral']
                        giro=1 if i<2 else -1
                    girar(c[0],eje,q*(.70 if cfg['especie']==2 else .35)*giro)
                    if len(c)>2:girar(c[1],eje,q*(1.0 if cfg['especie']==2 else -.65)*giro)
                for n in cfg.get('pinzas',[]):girar(nombre(n),ejes['lateral'],-q*.75)
            else:
                mover_raiz(ejes['arriba']*(h*.0025*math.sin(t*math.tau if clip=='Reposo' else t*math.tau*2)))
                girar(cabeza,ejes['lateral'],.018*math.sin(t*math.tau))
                if cola:girar(cola,ejes['arriba'],.025*math.sin(t*math.tau-.3))
                for n in cfg.get('alas',[]):girar(nombre(n),ejes['frente'],.009*math.sin(t*math.tau))
                if clip in ['Caminar','Correr']:
                    carrera=clip=='Correr'
                    duty=.48 if carrera else .64
                    paso=h*cfg.get('paso_carrera_relativo' if carrera else 'paso_marcha_relativo',.28 if carrera else .18)
                    levantar=h*(.07 if carrera else .035)
                    for i,c in enumerate(cadenas):
                        fase=(t+(.0 if i in [0,3] else .5))%1
                        if len(cadenas)==6:fase=(t+(i%2)*.5+(i//2)*.08)%1
                        if fase<duty:avance=.5-fase/duty;arriba=0.
                        else:
                            s=(fase-duty)/(1-duty)
                            avance=-.5+s;arriba=math.sin(math.pi*s)*levantar
                            if referencia:
                                # La recuperación conserva la velocidad al despegar y aterrizar.
                                tangente=-(1-duty)/duty
                                avance=-.5+(3*s*s-2*s*s*s)+tangente*(2*s*s*s-3*s*s+s)
                                arriba=math.sin(math.pi*s)**2*levantar
                        objetivo=origenes[c[-1]]+ejes['frente']*(avance*paso)+ejes['arriba']*arriba
                        if referencia:
                            centros=referencia['centro_paso_delantero_relativo'] if i<2 else referencia['centro_paso_trasero_relativo']
                            objetivo+=ejes['frente']*(h*centros[clip])
                        ik(c,objetivo,referencia is not None)
                        if referencia and i<2 and fase>=duty:
                            girar(c[-1],ejes['lateral'],referencia['flexion_pie_delantero_radianes']*math.sin(math.pi*s)**2)
                elif clip=='Ataque':
                    preparar=min(t/.36,1)
                    golpe=max(0,math.sin(math.pi*max(0,min(1,(t-.36)/.64))))
                    girar(cabeza,ejes['lateral'],(-.12*preparar+.55*golpe) if cfg['especie']==0 else (-.06*preparar+.22*golpe))
                    girar('Bone_000',ejes['lateral'],.04*preparar-.08*golpe)
                    mover_raiz(ejes['frente']*(h*.06*golpe))
                    for n in cfg.get('pinzas',[]):girar(nombre(n),ejes['lateral'],.30*golpe)
                    for i,n in enumerate(cfg.get('dedos',[])):girar(nombre(n),ejes['lateral'],(-1 if i%2 else 1)*.24*golpe)
                else:
                    # El reposo respira en el tronco; las cuatro plantas permanecen en su lugar.
                    for c in cadenas:ik(c,origenes[c[-1]])
            bpy.context.view_layer.update()
            z=puntos_de_piel(clip=='Derrota',referencia is not None and clip in ['Reposo','Ataque'])
            ajuste=minimo.z+.004-z
            # En carrera no bajar al animal cuando existe una pequeña fase aérea.
            if clip=='Correr':ajuste=max(0,ajuste)
            mover_raiz(ejes['arriba']*ajuste)
            bpy.context.view_layer.update()
            if referencia:separaciones.append(separacion_alas())
            minimos.append(z+ajuste)
            for b in pb:
                b.keyframe_insert('location',frame=f+inicio)
                b.keyframe_insert('rotation_quaternion',frame=f+inicio)
        for c in curvas(a):
            for k in c.keyframe_points:k.interpolation='LINEAR'
        apoyos[clip]={'frames':pasos+1,'duracion':pasos/fps,'minimo_apoyo':min(minimos),'maximo_apoyo':max(minimos)}
        if referencia:
            izquierda=max(p[0] for p in separaciones);derecha=min(p[1] for p in separaciones)
            apoyos[clip]['alas']={'izquierda_max':izquierda,'derecha_min':derecha,'separacion_minima_juego':min(d-i for i,d in separaciones)*escala,'vertices_muestreados':sum(len(c) for c,l,g in alas_muestras)}
            assert izquierda<-referencia['margen_ala_lado_fuente'] and derecha>referencia['margen_ala_lado_fuente'],(clip,'alas cruzan el centro',izquierda,derecha)
        print('CLIP_PREPARADO',modelo,clip,flush=True)
    rig.animation_data.action=None
    for p in pb:p.matrix_basis.identity()
    usadas=set()
    for obj in mallas:
        for mat in obj.data.materials:
            if mat and mat.use_nodes:
                for n in mat.node_tree.nodes:
                    if n.type=='TEX_IMAGE' and n.image:usadas.add(n.image)
    for img in usadas:
        w,h_img=img.size
        if max(w,h_img)>2048:
            s=2048/max(w,h_img);img.scale(round(w*s),round(h_img*s))
        img.pack()
    for o in bpy.context.scene.objects:o.select_set(False)
    rig.select_set(True)
    for obj in mallas:obj.select_set(True)
    bpy.context.view_layer.objects.active=rig
    salida=destino/(modelo+'.glb')
    bpy.ops.export_scene.gltf(filepath=str(salida),export_format='GLB',use_selection=True,export_animations=True,export_animation_mode='ACTIONS',export_frame_range=False,export_skins=True,export_all_influences=False,export_morph=False,export_apply=False,export_cameras=False,export_lights=False)
    # Nombres cortos de imágenes: evita rutas extraídas excesivamente largas en Windows.
    contenido=salida.read_bytes();largo_json=struct.unpack_from('<I',contenido,12)[0]
    gltf=json.loads(contenido[20:20+largo_json])
    for i,img in enumerate(gltf.get('images',[])):img['name']='Mapa_%d'%i
    for mat in gltf.get('materials',[]):
        pbr=mat.get('pbrMetallicRoughness',{})
        for n,tex in [('Color',pbr.get('baseColorTexture')),('Normal',mat.get('normalTexture')),('PBR',pbr.get('metallicRoughnessTexture'))]:
            if tex is not None:gltf['images'][gltf['textures'][tex['index']]['source']]['name']=n
    datos=json.dumps(gltf,separators=(',',':')).encode();datos+=b' '*(-len(datos)%4)
    resto=contenido[20+largo_json:]
    salida.write_bytes(struct.pack('<4sII',b'glTF',2,20+len(datos)+len(resto))+struct.pack('<II',len(datos),0x4e4f534a)+datos+resto)
    informe={'modelo':modelo,'fuente':str(fuente),'sha256_fuente':hashlib.file_digest(fuente.open('rb'),'sha256').hexdigest(),'salida':str(salida.relative_to(repo)),'sha256_salida':hashlib.file_digest(salida.open('rb'),'sha256').hexdigest(),'vertices':sum(len(o.data.vertices) for o in mallas),'huesos':len(rig.data.bones),'reparacion':reparacion,'minimo_blender':list(minimo),'maximo_blender':list(maximo),'escala_juego':escala,'altura_juego':cfg['altura'],'especie':cfg['especie'],'articulaciones':{'Cuerpo':'Bone_000','Cabeza':cabeza,'RasgoCabeza':cabeza,'Cola':cola or 'Bone_000'},'plantas':extremos,'clips':apoyos,'huesos_reposo':[{'nombre':b.name,'padre':b.parent.name if b.parent else None,'cabeza':list(b.head_local),'punta':list(b.tail_local)} for b in rig.data.bones]}
    if referencia:informe['referencia_visual']=referencia
    (trabajo/(modelo+'.json')).write_text(json.dumps(informe,ensure_ascii=False,indent=2),encoding='utf-8')
    if modelo=='serrabeak':
        if hasattr(bpy.context.preferences.filepaths,'file_preview_type'):bpy.context.preferences.filepaths.file_preview_type='NONE'
        bpy.ops.wm.save_as_mainfile(filepath=str(trabajo/'serrabeak_rig_corregido.blend'))
    print('MODELO_PREPARADO',modelo,len(rig.data.bones),salida.stat().st_size,flush=True)

if __name__=='__main__':
    for modelo in op.get('modelos',','.join(CONFIG)).split(','):preparar(modelo)
