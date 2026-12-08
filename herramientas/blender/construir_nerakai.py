"""Muestra independiente de Colmillo Abisal: sin piernas, sin modificar al Portavoz.

Blender 5.2 en segundo plano. Conserva fuente editable, GLB y vistas de revisión.
La lámina aprobada se referencia desde fuera del repositorio y no se reinterpreta
como una ficha de estadísticas o como una aprobación de esta adaptación 3D.
"""
import bpy, bmesh, math, random, json, sys
from pathlib import Path
from mathutils import Vector

RAIZ = Path(__file__).resolve().parents[2]
FUENTE = RAIZ / 'arte_fuente/razas_jugables/nerakai'
MODELO = RAIZ / 'personajes/modelos/nerakai'
SALIDA = RAIZ.parent / 'RevisionNerakai20261208'
for carpeta in [FUENTE, MODELO, SALIDA]: carpeta.mkdir(parents=True, exist_ok=True)
random.seed(71)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)
PIEZAS = []
MASAS = []
HUESOS = {}

def activar(o):
    bpy.ops.object.select_all(action='DESELECT')
    o.select_set(True)
    bpy.context.view_layer.objects.active = o

def material(nombre, rgb, metal=0, rugosidad=.55, emision=0):
    m = bpy.data.materials.new(nombre)
    m.diffuse_color = (*rgb, 1)
    m.use_nodes = True
    n = m.node_tree.nodes.get('Principled BSDF')
    n.inputs['Base Color'].default_value = (*rgb, 1)
    n.inputs['Metallic'].default_value = metal
    n.inputs['Roughness'].default_value = rugosidad
    if emision:
        n.inputs['Emission Color'].default_value = (*rgb, 1)
        n.inputs['Emission Strength'].default_value = emision
    return m

PIEL = material('Piel carbon azulada', (.010,.014,.019), .10, .62)
PLACAS = [material('Placa mineral %d'%i, (.016+i*.006,.022+i*.007,.028+i*.008), .42, .38) for i in range(4)]
VIENTRE = material('Escudos ventrales grafito', (.028,.033,.036), .18, .55)
BORDE = material('Aristas gris acero', (.16,.17,.175), .42, .39)
ROJO = material('Membrana vino oscuro', (.19,.016,.027), 0, .66)
CUERO = material('Cinturon carbon', (.035,.025,.026), 0, .78)
SOMBRA = material('Cavidad de boca y orbita', (.006,.007,.008), 0, .75)
DIENTE = material('Dientes marfil gastado', (.48,.44,.36), 0, .47)
GEMA = material('Gema roja', (.32,.006,.009), .32, .24, .3)
OJO = material('Ojo rojo anaranjado', (.9,.028,.006), .05, .22, 1.2)

def registrar(o, mat, hueso=None, masa=False):
    o.data.materials.append(mat)
    for p in o.data.polygons:p.use_smooth=True
    PIEZAS.append((o,hueso))
    if masa:MASAS.append(o)
    return o

def ovalo(nombre, p, escala, mat, hueso=None, masa=False, cuadrado=False):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=16, location=p)
    o=bpy.context.object;o.name=nombre
    if cuadrado:
        for v in o.data.vertices:
            v.co=Vector([math.copysign(abs(c)**.65,c) for c in v.co])
    o.scale=escala
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    return registrar(o,mat,hueso,masa)

def tubo(nombre, puntos, radios, mat, hueso=None, masa=False, lados=16):
    puntos=[Vector(p) for p in puntos]
    vs=[];fs=[]
    for i,p in enumerate(puntos):
        t=(puntos[min(i+1,len(puntos)-1)]-puntos[max(0,i-1)]).normalized()
        a=t.cross(Vector((1,0,0)))
        if a.length<.01:a=t.cross(Vector((0,1,0)))
        a.normalize();b=t.cross(a).normalized()
        r=radios[i]
        for j in range(lados):
            ang=math.tau*j/lados
            vs.append(p+r*(a*math.cos(ang)+b*math.sin(ang)))
    for i in range(len(puntos)-1):
        for j in range(lados):
            k=i*lados+j; n=i*lados+(j+1)%lados
            fs.append((k,n,n+lados,k+lados))
    fs.extend([tuple(reversed(range(lados))),tuple((len(puntos)-1)*lados+j for j in range(lados))])
    m=bpy.data.meshes.new(nombre);m.from_pydata(vs,[],fs);m.update()
    o=bpy.data.objects.new(nombre,m);bpy.context.collection.objects.link(o)
    return registrar(o,mat,hueso,masa)

def pua(nombre, raiz, punta, radio, mat, hueso):
    a,b=Vector(raiz),Vector(punta)
    curva=min(.014,(b-a).length*.12)
    return tubo(nombre,[a,a.lerp(b,.42)+Vector((0,curva,0)),b],[radio,radio*.65,.001],mat,hueso,lados=10)

def placa(nombre,p,ancho,largo,alto,mat,hueso,rot=(0,0,0)):
    # Placa con nervio central y punta propia; se incrusta parcialmente en la piel.
    vs=[(-ancho*.50,-largo*.30,0),(0,-largo*.57,.008),(ancho*.50,-largo*.30,0),
        (ancho*.43,largo*.24,0),(0,largo*.62,0),(-ancho*.43,largo*.24,0),
        (0,-largo*.12,alto),(0,largo*.27,alto*.5)]
    fs=[(0,1,6),(1,2,6),(2,3,7,6),(3,4,7),(4,5,7),(5,0,6,7),(5,4,3,2,1,0)]
    m=bpy.data.meshes.new(nombre);m.from_pydata(vs,[],fs);m.update()
    o=bpy.data.objects.new(nombre,m);bpy.context.collection.objects.link(o)
    o.location=p;o.rotation_euler=rot
    registrar(o,mat,hueso)
    for cara in o.data.polygons:cara.use_smooth=False
    return o

def craneal(nombre, secciones, mat):
    vs=[];fs=[];lados=12
    for y,z,ancho,alto in secciones:
        for i in range(lados):
            a=math.tau*i/lados
            vs.append((math.copysign(abs(math.cos(a))**.55,math.cos(a))*ancho,y,z+math.copysign(abs(math.sin(a))**.6,math.sin(a))*alto))
    for i in range(len(secciones)-1):
        for j in range(lados):fs.append((i*lados+j,i*lados+(j+1)%lados,(i+1)*lados+(j+1)%lados,(i+1)*lados+j))
    fs.extend([tuple(reversed(range(lados))),tuple((len(secciones)-1)*lados+j for j in range(lados))])
    m=bpy.data.meshes.new(nombre);m.from_pydata(vs,[],fs);m.update()
    o=bpy.data.objects.new(nombre,m);bpy.context.collection.objects.link(o)
    registrar(o,mat,'Cabeza')
    activar(o)
    bevel=o.modifiers.new('Aristas anatomicas suavizadas','BEVEL');bevel.width=.008;bevel.segments=2
    bpy.ops.object.modifier_apply(modifier=bevel.name)
    return o

def aleta(nombre,base,puntas,hueso):
    centro=Vector(base);vs=[centro]+[Vector(p) for p in puntas]
    fs=[(0,i,i+1) for i in range(1,len(vs)-1)]
    m=bpy.data.meshes.new(nombre);m.from_pydata(vs,[],fs);m.update()
    o=bpy.data.objects.new(nombre,m);bpy.context.collection.objects.link(o)
    registrar(o,ROJO,hueso)
    activar(o);s=o.modifiers.new('Membrana con espesor','SOLIDIFY');s.thickness=.008
    bpy.ops.object.modifier_apply(modifier=s.name)
    for i,p in enumerate(puntas):
        if i%2==0:tubo(nombre+' nervio %d'%i,[centro,centro.lerp(Vector(p),.55),p],[.016,.009,.0015],BORDE,hueso,lados=8)

def hueso(nombre,a,b,padre=None):HUESOS[nombre]=(Vector(a),Vector(b),padre)

hueso('Raiz',(0,0,0),(0,0,.2))
hueso('Pelvis',(0,0,.92),(0,0,1.14),'Raiz')
hueso('Columna',(0,0,1.14),(0,0,1.43),'Pelvis')
hueso('Torax',(0,0,1.43),(0,0,1.72),'Columna')
hueso('Cuello',(0,0,1.72),(0,-.025,1.92),'Torax')
hueso('Cabeza',(0,-.025,1.92),(0,-.1,2.19),'Cuello')
for n,p,e in [('Pelvis',(0,.02,1.03),(.26,.205,.29)),('Abdomen',(0,-.025,1.27),(.245,.18,.31)),
              ('Torax',(0,0,1.55),(.365,.225,.30)),('Espalda',(0,.08,1.59),(.32,.20,.23)),
              ('Cuello',(0,.015,1.84),(.155,.145,.235)),('Craneo',(0,-.035,2.02),(.166,.215,.155))]:
    ovalo(n,p,e,PIEL,masa=True)

COLA=[(0,.03,1.04),(0,.08,.79),(.01,.12,.54),(.02,.25,.31),(.08,.46,.17),
      (.24,.72,.13),(.46,.90,.13),(.66,1.11,.16),(.73,1.36,.23),(.65,1.59,.33),(.43,1.79,.44),(.22,1.92,.51)]
RADIOS=[.255,.245,.22,.175,.145,.125,.11,.09,.072,.055,.034,.014]
for i in range(len(COLA)-1):hueso('Cola%d'%i,COLA[i],COLA[i+1],'Pelvis' if i==0 else 'Cola%d'%(i-1))
tubo('Cola muscular continua',COLA,RADIOS,PIEL,masa=True,lados=28)

for signo,sufijo in [(-1,'Derecho'),(1,'Izquierdo')]:
    hombro=(signo*.36,0,1.65);codo=(signo*.49,-.045,1.32);muneca=(signo*.50,-.11,1.02)
    hueso('Brazo'+sufijo,hombro,codo,'Torax');hueso('Antebrazo'+sufijo,codo,muneca,'Brazo'+sufijo)
    hueso('Mano'+sufijo,muneca,(signo*.50,-.13,.84),'Antebrazo'+sufijo)
    ovalo('Deltoides'+sufijo,hombro,(.15,.16,.18),PIEL,masa=True)
    tubo('Brazo'+sufijo,[hombro,(signo*.45,-.01,1.47),codo],[.12,.115,.09],PIEL,masa=True)
    tubo('Antebrazo'+sufijo,[codo,(signo*.51,-.075,1.17),muneca],[.09,.105,.055],PIEL,masa=True)
    ovalo('Palma'+sufijo,(signo*.50,-.12,.94),(.073,.052,.105),PIEL,masa=True)
    for dedo in range(4):
        x=signo*(.452+dedo*.031);z=.90-(.014 if dedo in [0,3] else 0)
        largo=.103-(.02 if dedo==3 else .008 if dedo==0 else 0)
        tubo('Dedo %s %d'%(sufijo,dedo),[(x,-.13,z),(x,-.14,z-largo*.55),(x,-.17,z-largo)],[.018,.016,.012],PIEL,'Mano'+sufijo)
        pua('Garra %s %d'%(sufijo,dedo),(x,-.17,z-largo),(x,-.205,z-largo-.024),.013,BORDE,'Mano'+sufijo)
    tubo('Pulgar'+sufijo,[(signo*.446,-.11,.965),(signo*.411,-.15,.93),(signo*.414,-.18,.88)],[.025,.020,.014],PIEL,'Mano'+sufijo)
    pua('Garra pulgar'+sufijo,(signo*.414,-.18,.88),(signo*.422,-.21,.86),.014,BORDE,'Mano'+sufijo)
    # Aletas retráctiles detrás del antebrazo: no invaden la palma ni su futuro agarre.
    aleta('Aleta de antebrazo'+sufijo,(signo*.52,.005,1.15),
          [(signo*.53,.05,1.32),(signo*.72,.11,1.40),(signo*.63,.10,1.24),(signo*.72,.13,1.19),(signo*.60,.08,1.11),(signo*.61,.09,.99),(signo*.51,.02,1.03)],'Antebrazo'+sufijo)

# Boca contenida con una separación real entre hocico y mandíbula; nunca una sonrisa pintada.
craneal('Hocico superior',[(-.59,2.033,.095,.037),(-.49,2.041,.112,.046),(-.30,2.053,.125,.058),(-.12,2.073,.139,.087),(.035,2.09,.12,.10)],PIEL)
craneal('Mandibula inferior',[(-.57,1.969,.087,.020),(-.43,1.961,.107,.029),(-.22,1.95,.127,.037),(-.04,1.97,.124,.050)],PLACAS[0])
craneal('Comisura de boca',[(-.575,1.994,.092,.008),(-.43,1.992,.116,.009),(-.23,1.995,.135,.011),(-.10,2.008,.13,.012)],SOMBRA)
for signo in [-1,1]:
    ovalo('Pomulo %d'%signo,(signo*.128,-.09,2.004),(.042,.13,.046),PLACAS[1],'Cabeza',cuadrado=True)
    ovalo('Orbita %d'%signo,(signo*.143,-.152,2.115),(.014,.055,.020),SOMBRA,'Cabeza')
    ojo=ovalo('Ojo_%d'%signo,(signo*.153,-.16,2.117),(.006,.027,.008),OJO,'Cabeza')
    ojo.rotation_euler.z=signo*.22
    ceja=ovalo('Ceja %d'%signo,(signo*.133,-.155,2.139),(.029,.079,.016),PLACAS[2],'Cabeza',cuadrado=True)
    ceja.rotation_euler.y=-signo*.15
    ovalo('Fosa nasal %d'%signo,(signo*.073,-.553,2.075),(.015,.020,.005),SOMBRA,'Cabeza')
    for i in range(7):
        y=-.18-i*.055;x=signo*(.141-.006*i)
        pua('Colmillo superior %d %d'%(signo,i),(x,y,2.013),(x,y-.005,1.975-(.013 if i==2 else 0)),.007 if i!=2 else .011,DIENTE,'Cabeza')
    for i in range(4):
        y=-.23-i*.074;x=signo*(.123-.010*i)
        pua('Colmillo inferior %d %d'%(signo,i),(x,y,1.956),(x,y,1.983),.007,DIENTE,'Cabeza')

# Fusión de piel del tronco y brazos. Las escamas y la boca siguen siendo piezas editables.
for o,_ in PIEZAS:o.select_set(False)
for o in MASAS:o.select_set(True)
bpy.context.view_layer.objects.active=MASAS[0]
bpy.ops.object.join();cuerpo=bpy.context.object;cuerpo.name='Piel continua sin piernas'
PIEZAS=[(o,h) for o,h in PIEZAS if o not in MASAS]+[(cuerpo,None)]
rem=cuerpo.modifiers.new('Continuidad de anatomia','REMESH');rem.mode='VOXEL';rem.voxel_size=.012
bpy.ops.object.modifier_apply(modifier=rem.name)
suave=cuerpo.modifiers.new('Transiciones organicas','SMOOTH');suave.factor=.65;suave.iterations=4
bpy.ops.object.modifier_apply(modifier=suave.name)
for p in cuerpo.data.polygons:p.use_smooth=True

# Placas organizadas según las masas, sin ruido ni textura adherida.
for signo in [-1,1]:
    for fila in range(3):
        z=1.51+fila*.08
        for col in range(3):
            x=signo*(.054+col*.09+(fila%2)*.014)
            y=-math.sqrt(max(0,1-(x/.38)**2))*.231
            placa('Pectoral %d %d %d'%(signo,fila,col),(x,y,z),.13,.16,.016,PLACAS[(fila+col)%4],'Torax',(math.pi/2,signo*.10,signo*.10))
    for fila in range(4):
        z=1.16+fila*.075
        placa('Ventral %d %d'%(signo,fila),(signo*.059,-.193,z),.12,.12,.012,VIENTRE,'Columna',(math.pi/2,0,signo*.12))
    for fila in range(3):
        x=signo*(.35+fila*.05)
        placa('Hombro %d %d'%(signo,fila),(x,.005,1.77-fila*.027),.18,.22,.048,PLACAS[fila],'Brazo'+('Izquierdo' if signo>0 else 'Derecho'),(0,signo*.35,0))
        pua('Espina hombro %d %d'%(signo,fila),(x,.06,1.77-fila*.027),(x+signo*.10,.17,1.89-fila*.05),.036,PLACAS[2],'Brazo'+('Izquierdo' if signo>0 else 'Derecho'))
    for i in range(4):
        placa('Placa brazo %d %d'%(signo,i),(signo*.51,-.07,1.15+i*.052),.105,.13,.023,PLACAS[i%4],'Antebrazo'+('Izquierdo' if signo>0 else 'Derecho'),(0,signo*math.pi/2,0))
    for fila in range(4):
        for col in range(5):
            ang=-math.pi*.65+col*math.pi/4
            pos=(signo*(.36+.14*math.cos(ang)),.145*math.sin(ang),1.65+(fila-1.5)*.060)
            o=placa('Escudo hombro %d %d %d'%(signo,fila,col),pos,.135,.14,.017,PLACAS[(fila+col)%4],'Brazo'+('Izquierdo' if signo>0 else 'Derecho'))
            o.rotation_euler=Vector((signo*math.cos(ang),math.sin(ang),.16)).to_track_quat('Z','Y').to_euler()
    for fila in range(3):
        for col in range(4):
            ang=-math.pi*.75+col*math.pi/3
            pos=(signo*(.50+.091*math.cos(ang)),-.07+.091*math.sin(ang),1.15+fila*.065)
            o=placa('Escudo antebrazo %d %d %d'%(signo,fila,col),pos,.10,.16,.013,PLACAS[(fila+col)%4],'Antebrazo'+('Izquierdo' if signo>0 else 'Derecho'))
            o.rotation_euler=Vector((signo*math.cos(ang),math.sin(ang),.05)).to_track_quat('Z','Y').to_euler()

for i in range(8):
    z=1.05+i*.12
    pua('Espina dorsal %02d'%i,(0,.17,z),(0,.36+(.08 if i>5 else 0),z+.12),.038,PLACAS[1],'Torax' if i>3 else 'Columna')
for signo in [-1,1]:
    for i in range(5):
        a=(signo*(.12+i*.012),.005+i*.025,2.15-i*.048)
        b=(signo*(.22+i*.017),.21+i*.036,2.29-i*.073)
        pua('Corona %d %d'%(signo,i),a,b,.032,PLACAS[2],'Cabeza')
        if i<4:aleta('Membrana cefalica %d %d'%(signo,i),a,[b,(signo*(.23+(i+1)*.017),.21+(i+1)*.036,2.29-(i+1)*.073),a],'Cabeza')
for fila in range(8):
    z=1.91+fila*.035
    placa('Frontal %d'%fila,(0,-.18+fila*.021,z+.04),.13,.074,.012,PLACAS[fila%3],'Cabeza',(math.pi/2,0,0))
for fila in range(4):
    y=-.29+fila*.095
    for col in range(3):
        x=(col-1)*.073
        z=2.10+.058*math.sin((fila+1)*math.pi/5)-abs(x)*.16
        placa('Escudo craneal %d %d'%(fila,col),(x,y,z),.087,.14,.012,PLACAS[(fila+col)%3],'Cabeza',(0,col*.10,0))
for signo in [-1,1]:
    for fila in range(3):
        for col in range(3):
            pos=(signo*(.15-col*.005),-.12+col*.07,1.988+fila*.045)
            placa('Escudo temporal %d %d %d'%(signo,fila,col),pos,.09,.11,.009,PLACAS[(fila+col)%3],'Cabeza',(math.pi/2,0,signo*math.pi/2))

for i in range(1,len(COLA)-1):
    centro=Vector(COLA[i]);t=(Vector(COLA[i+1])-Vector(COLA[i-1])).normalized()
    b=t.cross(Vector((1,0,0))).normalized();a=b.cross(t).normalized()
    for fila in range(3):
        paso=fila/3
        c=centro.lerp(Vector(COLA[i+1]),paso)
        r=RADIOS[i]*(1-paso)+RADIOS[i+1]*paso
        for j in range(12):
            ang=math.tau*(j+(fila%2)*.5)/12
            radial=(a*math.cos(ang)+b*math.sin(ang)).normalized()
            pos=c+radial*(r-.004)
            o=placa('Escama cola %02d %02d %02d'%(i,fila,j),pos,r*.58,.11 if i<5 else .09,.007,PLACAS[(i+j+fila)%4],'Cola%d'%i)
            o.rotation_euler=radial.to_track_quat('Z','Y').to_euler()
    if i>3:
        pua('Espina cola %d'%i,centro+Vector((0,0,RADIOS[i]*.8)),centro+Vector((0,.09,RADIOS[i]+.11)),.020,PLACAS[1],'Cola%d'%i)

fin=Vector(COLA[-1]);ultimo='Cola%d'%(len(COLA)-2)
aleta('Aleta caudal bifurcada',fin,[fin+Vector((-.30,.21,.22)),fin+Vector((-.20,.18,.04)),fin+Vector((0,.12,-.04)),fin+Vector((.16,.12,-.16)),fin+Vector((.34,.25,-.11)),fin+Vector((.15,.10,.07)),fin+Vector((0,0,0))],ultimo)
ovalo('Cinturon',(0,0,1.075),(.279,.221,.052),CUERO,'Pelvis')
for i in range(9):
    ang=math.tau*i/9
    ovalo('Remache gris %d'%i,(.278*math.sin(ang),.224*math.cos(ang),1.075),(.016,.014,.018),BORDE,'Pelvis')
ovalo('Engaste central',(0,-.229,1.078),(.065,.018,.076),BORDE,'Pelvis',cuadrado=True)
ovalo('Gema central',(0,-.248,1.078),(.040,.013,.054),GEMA,'Pelvis',cuadrado=True)
ovalo('Gema pectoral',(0,-.225,1.71),(.023,.015,.032),GEMA,'Torax')

# Rig propio. No existen huesos de muslos, piernas ni pies ocultos.
datos=bpy.data.armatures.new('Esqueleto Nerakai');rig=bpy.data.objects.new('RigNerakai',datos);bpy.context.collection.objects.link(rig)
activar(rig);bpy.ops.object.mode_set(mode='EDIT')
for nombre,(a,b,padre) in HUESOS.items():
    h=datos.edit_bones.new(nombre);h.head=a;h.tail=b
    if padre:h.parent=datos.edit_bones[padre]
bpy.ops.object.mode_set(mode='OBJECT')

def distancia(p,n):
    a,b,_=HUESOS[n];e=b-a
    return (p-a-e*max(0,min(1,(p-a).dot(e)/e.length_squared))).length

for o,asignado in PIEZAS:
    o.parent=rig
    if asignado:
        grupo=o.vertex_groups.new(name=asignado);grupo.add(list(range(len(o.data.vertices))),1,'REPLACE')
    else:
        for nombre in HUESOS:o.vertex_groups.new(name=nombre)
        for v in o.data.vertices:
            p=o.matrix_world@v.co
            if p.z<1.02 or p.y>.25:candidatos=[n for n in HUESOS if n.startswith('Cola')]+['Pelvis']
            elif abs(p.x)>.34:
                s='Derecho' if p.x<0 else 'Izquierdo'
                candidatos=['Brazo'+s,'Antebrazo'+s,'Mano'+s,'Torax']
            else:candidatos=['Pelvis','Columna','Torax','Cuello','Cabeza']
            cerca=sorted((distancia(p,n),n) for n in candidatos)[:2]
            pesos=[(n,math.exp(-((d-cerca[0][0])/.045)**2)) for d,n in cerca];total=sum(w for _,w in pesos)
            for n,w in pesos:
                if w/total>.001:o.vertex_groups[n].add([v.index],w/total,'REPLACE')
    mod=o.modifiers.new('Deformacion Nerakai','ARMATURE');mod.object=rig

# Clips propios para comprobar el cuerpo serpentiforme, sin tocar las mecánicas.
for clip,amplitud in [('Reposo',.015),('Deslizamiento',.075),('Nado',.115)]:
    rig.animation_data_create();rig.animation_data.action=None
    for f in range(1,50,4):
        fase=math.tau*(f-1)/48
        for i in range(len(COLA)-1):
            p=rig.pose.bones['Cola%d'%i];p.rotation_mode='XYZ'
            p.rotation_euler=(0,math.sin(fase-i*.52)*amplitud,math.sin(fase-i*.52)*amplitud*.22)
            p.keyframe_insert('rotation_euler',frame=f,group=p.name)
        p=rig.pose.bones['Torax'];p.rotation_mode='XYZ';p.rotation_euler=(0,math.sin(fase)*amplitud*.18,0);p.keyframe_insert('rotation_euler',frame=f)
    accion=rig.animation_data.action;accion.name=clip
    pista=rig.animation_data.nla_tracks.new();pista.name=clip;pista.strips.new(clip,1,accion);pista.mute=True
rig.animation_data.action=None
for p in rig.pose.bones:p.rotation_euler=(0,0,0)
rig['referencia']='Depredador masculino.png / Colmillo Abisal'
rig['estado']='Adaptacion 3D provisional pendiente de revision artistica'
rig['anatomia']='Cola acuática sin piernas; decision del creador 08/12/2026'

# Agrupar por material reduce llamadas de dibujo y conserva pesos y asignaciones.
por_material={}
for o,_ in PIEZAS:por_material.setdefault(o.data.materials[0].name,[]).append(o)
for nombre,grupo in por_material.items():
    activar(grupo[0])
    for o in grupo:o.select_set(True)
    bpy.ops.object.join();bpy.context.object.name=nombre

for o in rig.children:
    bm=bmesh.new();bm.from_mesh(o.data)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(o.data);bm.free()

escena=bpy.context.scene;escena.render.engine='CYCLES';escena.cycles.samples=24
escena.world.color=(.15,.15,.15)
escena.render.resolution_x=1050;escena.render.resolution_y=1050;escena.render.resolution_percentage=100
escena.view_settings.view_transform='AgX'
def luz(nombre,pos,energia,tamano,color):
    d=bpy.data.lights.new(nombre,'AREA');d.energy=energia;d.shape='DISK';d.size=tamano;d.color=color
    o=bpy.data.objects.new(nombre,d);bpy.context.collection.objects.link(o);o.location=pos;o.rotation_euler=(Vector((0,0,1.2))-o.location).to_track_quat('-Z','Y').to_euler()
luz('Principal',(3,-4,5),650,4,(1,.90,.80));luz('Relleno',(-3,-1,3),420,3,(.66,.78,1));luz('Contorno',(1,4,4),900,3,(.65,.80,1))
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.025));suelo=bpy.context.object;suelo.name='Suelo de estudio'
suelo.data.materials.append(material('Fondo gris neutro',(.17,.19,.20),0,.95))
d=bpy.data.cameras.new('Camara');cam=bpy.data.objects.new('Camara',d);bpy.context.collection.objects.link(cam);escena.camera=cam;d.type='ORTHO'
cam.location=(3,-4,2.8);cam.rotation_euler=(Vector((0,.5,1.18))-cam.location).to_track_quat('-Z','Y').to_euler();d.ortho_scale=3.15
bpy.context.preferences.filepaths.save_version=0

# Exportar exclusivamente el rig y sus mallas; las luces y el suelo son del estudio.
activar(rig)
for o in rig.children:o.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(MODELO/'colmillo_abisal.glb'),use_selection=True,export_format='GLB',export_animations=True,export_animation_mode='NLA_TRACKS',export_skins=True,export_apply=False)
bpy.ops.wm.save_as_mainfile(filepath=str(FUENTE/'colmillo_abisal.blend'))

def foto(nombre,pos,centro,escala):
    cam.location=pos;cam.rotation_euler=(Vector(centro)-cam.location).to_track_quat('-Z','Y').to_euler();d.ortho_scale=escala
    escena.render.filepath=str(SALIDA/(nombre+'.png'));bpy.ops.render.render(write_still=True)
foto('01_tres_cuartos',(3,-4,2.8),(0,.5,1.18),3.15)
foto('02_perfil',(-4,-.2,2.0),(0,.55,1.16),3.15)
foto('03_rostro',(1.8,-3,2.55),(0,-.12,2.02),.90)
informe={'referencia':'Depredador masculino.png / Colmillo Abisal','huesos':list(HUESOS),'piernas':False,'mallas':len(rig.children),'triangulos':sum(sum(len(p.vertices)-2 for p in o.data.polygons) for o in rig.children),'estado':'muestra pendiente de aprobacion; no sustituye protagonista'}
(SALIDA/'verificacion.json').write_text(json.dumps(informe,ensure_ascii=False,indent=2),encoding='utf-8')
print('NERAKAI_CONSTRUIDO',json.dumps(informe,ensure_ascii=False),flush=True)
