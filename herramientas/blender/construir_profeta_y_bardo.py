"""Dos figuras originales por sus referencias aprobadas. Blender 5.2, sin descargas."""
import bpy, math, sys, json, hashlib
from pathlib import Path
from mathutils import Vector, Matrix
sys.path.insert(0,str(Path(__file__).resolve().parent))
import taller_costero as t
R=Path(__file__).resolve().parents[2]
F=R/'arte_fuente/profeta_y_bardo'; M=R/'personajes/modelos/profeta_y_bardo'
H='Cabeza'; T='Torax'; P='Pelvis'

def reposo_bardo():
    codo=Vector((-.405,-.025,1.13))
    return Matrix.Translation(codo)@Matrix.Rotation(-.75,4,'X')@Matrix.Translation(-codo)

def mat(n,c,metal=0):
    m=t.material(n,c,metal)
    if metal==0:m.node_tree.nodes['Principled BSDF'].inputs['Specular IOR Level'].default_value=.12
    return m
def o(n,p,d,m,h=T):return t.ovalo(n,p,d,m,h)
def tubo(n,a,b,r,m,h=T,r2=None):return t.tubo(n,a,b,r,m,r2,h)
def curva(n,pts,r,m,h=T,suave=True):
    if not suave:return t.curva(n,pts,r,m,h,lados=8)
    pts=list(pts);cerrada=(Vector(pts[0])-Vector(pts[-1])).length<.000001
    if cerrada:pts=pts[:-1]
    radios=[r]*len(pts) if isinstance(r,(int,float)) else list(r)[:len(pts)]
    datos=bpy.data.curves.new(n,'CURVE');datos.dimensions='3D';datos.resolution_u=6;datos.bevel_depth=max(radios);datos.bevel_resolution=2;datos.use_fill_caps=True
    spline=datos.splines.new('BEZIER');spline.bezier_points.add(len(pts)-1);spline.use_cyclic_u=cerrada
    for p,co,radio in zip(spline.bezier_points,pts,radios):p.co=co;p.radius=radio/max(radios);p.handle_left_type='AUTO';p.handle_right_type='AUTO'
    pieza=bpy.data.objects.new(n,datos);bpy.context.collection.objects.link(pieza);pieza.data.materials.append(m);pieza['hueso']=h
    t.activar(pieza);bpy.ops.object.convert(target='MESH');return bpy.context.object
def cara(n,v,m,h=T):
    pieza=t.superficie(n,v,[tuple(range(len(v)))],m,h)
    mod=pieza.modifiers.new('Grosor de tela','SOLIDIFY');mod.thickness=.008
    t.activar(pieza);bpy.ops.object.modifier_apply(modifier=mod.name)
    return pieza
def caja(n,p,d,m,h=T):
    bpy.ops.mesh.primitive_cube_add(size=1,location=p)
    pieza=bpy.context.object;pieza.scale=d
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    mod=pieza.modifiers.new('Cantos suaves','BEVEL');mod.width=.006;mod.segments=2
    t.activar(pieza);bpy.ops.object.modifier_apply(modifier=mod.name)
    return t.acabado(pieza,n,m,h)
def anillo(n,centro,rx,rz,m,h=T,grosor=.004):
    x,y,z=centro
    return curva(n,[(x+rx*math.cos(a*math.tau/32),y,z+rz*math.sin(a*math.tau/32)) for a in range(33)],grosor,m,h)
def loft(n,filas,m,h=T,pliegues=0,partes=40):
    vertices=[]
    for z,rx,ry,cy in filas:
        for i in range(partes):
            a=math.tau*i/partes;f=1+pliegues*math.cos(a*10)
            vertices.append((rx*math.cos(a)*f,cy+ry*math.sin(a)*f,z))
    caras=[tuple(reversed(range(partes)))]
    for j in range(len(filas)-1):
        for i in range(partes):caras.append((j*partes+i,j*partes+(i+1)%partes,(j+1)*partes+(i+1)%partes,(j+1)*partes+i))
    caras.append(tuple((len(filas)-1)*partes+i for i in range(partes)))
    return t.superficie(n,vertices,caras,m,h)
def cinta(n,pts,ancho,m,h=T):
    v=[]
    for x,y,z in pts:v.extend([(x-ancho/2,y,z),(x+ancho/2,y,z)])
    pieza=t.superficie(n,v,[(2*i,2*i+1,2*i+3,2*i+2) for i in range(len(pts)-1)],m,h)
    mod=pieza.modifiers.new('Espesor de cinta','SOLIDIFY');mod.thickness=.007
    t.activar(pieza);bpy.ops.object.modifier_apply(modifier=mod.name)
    return pieza
def mano(lado,material,laton,guante=False,agarre=False):
    suf='Derecho' if lado<0 else 'Izquierdo';h='Mano'+suf;x=lado*.455
    o('Palma',(x,-.075,.79),(.087,.065,.14),material,h)
    for i in range(4):
        px=x+(i-1.5)*.020
        pts=[(px,-.088,.75),(px+lado*.005,-.10,.706-abs(i-1.4)*.007),(px+lado*.006,-.125,.675-abs(i-1.4)*.006)]
        if agarre:pts=[(px,-.088,.75),(px+lado*.005,-.125,.717-abs(i-1.4)*.005),(px+lado*.005,-.143,.745-abs(i-1.4)*.005)]
        curva('Dedo_articulado',pts,[.010,.009,.006],material,h)
        if guante:o('Nudillo',(px,-.115,.735),(.018,.013,.025),laton,h)
    curva('Pulgar',[(x-lado*.035,-.08,.81),(x-lado*.067,-.12,.765),(x-lado*.06,-.13,.737)],[.015,.013,.009],material,h)
def piernas(m,cuero,oro):
    for lado in [-1,1]:
        suf='Derecho' if lado<0 else 'Izquierdo';x=lado*.13
        tubo('Pantalon_superior',(x,0,1.02),(x,-.02,.58),.105,m,'Muslo'+suf,.074)
        tubo('Bota_alta',(x,-.02,.59),(x,0,.10),.086,cuero,'Pierna'+suf,.060)
        o('Empeine',(x,-.085,.065),(.14,.32,.10),cuero,'Pie'+suf)
        contorno=[(x-.05,.055),(x+.05,.055),(x+.07,-.10),(x+.05,-.235),(x,-.26),(x-.05,-.235),(x-.07,-.10)]
        v=[(a,b,z) for z in [.003,.026] for a,b in contorno];n=len(contorno)
        f=[tuple(reversed(range(n))),tuple(n+i for i in range(n))]+[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
        t.superficie('Suela_con_silueta_de_bota',v,f,cuero,'Pie'+suf)
        for z in [.56,.51]:
            curva('Costura_de_bota',[(x-.077,-.075,z),(x,-.105,z-.035),(x+.077,-.075,z)],.006,oro,'Pierna'+suf)
        curva('Costura_del_empeine',[(x-.055,-.19,.085),(x,-.24,.088),(x+.055,-.19,.085)],.003,oro,'Pie'+suf)
def sigilo(n,x,y,z,r,oro,h=T):
    anillo(n,(x,y,z),r,r,oro,h,.004)
    for dx,dz in [(0,1),(1,0),(0,-1),(-1,0)]:
        cara(n+'_punta',[(x+dx*r*.55-dz*r*.2,y,z+dz*r*.55+dx*r*.2),(x+dx*r*1.8,y,z+dz*r*1.8),(x+dx*r*.55+dz*r*.2,y,z+dz*r*.55-dx*r*.2)],oro,h)
def mangas(m,crema,oro,profeta=False):
    for lado in [-1,1]:
        suf='Derecho' if lado<0 else 'Izquierdo'
        hombro=(lado*.29,0,1.49);codo=(lado*.405,-.025,1.13);puno=(lado*.455,-.06,.86)
        if profeta:
            tubo('Manga_superior',hombro,codo,.115,m,'Brazo'+suf,.13)
            a,b=Vector(codo),Vector(puno);eje=(b-a).normalized();u=eje.cross(Vector((0,1,0))).normalized();w=eje.cross(u).normalized();v=[];n=32
            for centro,radio in [(a,.115),(b,.17),(b-eje*.035,.15)]:
                v.extend([centro+(u*math.cos(i*math.tau/n)+w*math.sin(i*math.tau/n))*radio for i in range(n)])
            f=[]
            for fila in range(2):
                for i in range(n):f.append((fila*n+i,fila*n+(i+1)%n,(fila+1)*n+(i+1)%n,(fila+1)*n+i))
            t.superficie('Manga_acampanada_hueca',v,f,m,'Antebrazo'+suf)
            cara('Interior_oscuro_del_puno',v[2*n:3*n],bpy.data.materials['Sotana interior'],'Antebrazo'+suf)
            curva('Ribete_de_puno',v[n:2*n]+[v[n]],.005,oro,'Antebrazo'+suf)
        else:
            o('Manga_superior_recogida',(lado*.335,0,1.385),(.255,.255,.34),crema,'Brazo'+suf)
            o('Manga_abullonada',(lado*.412,-.02,1.09),(.24,.25,.50),crema,'Antebrazo'+suf)
            for i in range(6):
                a=math.tau*i/6
                curva('Pliegue_de_lino',[(lado*.40+.09*math.cos(a),-.02+.09*math.sin(a),1.30),(lado*.43+.10*math.cos(a),-.02+.10*math.sin(a),1.08),(lado*.45+.045*math.cos(a),-.06+.045*math.sin(a),.87)],.004,m,'Antebrazo'+suf)
            tubo('Puno_de_camisa',(lado*.45,-.06,.90),(lado*.455,-.06,.84),.06,crema,'Antebrazo'+suf,.07)

def profeta():
    rojo=mat('Brocado carmesi','701722');oscuro=mat('Pliegues vino','40121c');vivo=mat('Ribetes de terciopelo','8a242e')
    forro=mat('Sotana interior','302b29');cuero=mat('Cuero del guante','332c29');oro=mat('Laton envejecido','b18a51',.55);negro=mat('Rostro en sombra','030505')
    piernas(forro,cuero,oro)
    negro.node_tree.nodes['Principled BSDF'].inputs['Specular IOR Level'].default_value=0
    loft('Cuello_envuelto_en_tela',[(1.49,.14,.12,.02),(1.61,.15,.13,.02),(1.74,.13,.12,.03)],oscuro,'Cuello')
    loft('Sotana_hasta_los_tobillos',[(.12,.37,.25,.01),(.30,.36,.24,.01),(.65,.30,.22,0),(1.02,.23,.17,0),(1.37,.29,.18,0),(1.55,.29,.17,0)],forro,P,.035)
    for lado in [-1,1]:
        suf='Derecho' if lado<0 else 'Izquierdo'
        pts=[(lado*.20,-.15,1.49),(lado*.13,-.19,1.22),(lado*.12,-.205,1.0),(lado*.18,-.245,.58),(lado*.24,-.28,.15)]
        cinta('Estola_carmesi',pts,.20,rojo,P)
        for dx in [-.092,.092]:curva('Galon_de_estola',[(x+dx,y-.008,z) for x,y,z in pts],.004,oro,P)
        for z in [.26,.42,.58,.74]:sigilo('Bordado_de_la_referencia',lado*(.24-(z-.15)*.12),-.29+(z-.15)*.10,z,.018,oro,P)
        v=[(lado*.07,-.12,1.67),(lado*.29,-.05,1.64),(lado*.45,.01,1.49),(lado*.53,-.10,1.34),(lado*.30,-.26,1.32),(lado*.10,-.23,1.48)]
        cara('Sobrecapa_de_hombro',v,rojo,T);curva('Borde_de_sobrecapa',v+[v[0]],.005,oro,T,suave=False)
        cara('Capa_exterior',[(lado*.12,.15,1.64),(lado*.37,.17,1.53),(lado*.42,.25,.91),(lado*.34,.30,.26),(lado*.04,.29,.18)],oscuro,P)
    mangas(rojo,forro,oro,True)
    for lado in [-1,1]:mano(lado,cuero,oro,True)
    loft('Faja_de_cuero',[(.99,.247,.19,0),(1.055,.25,.19,0),(1.10,.245,.19,0)],cuero,P)
    for z in [1.01,1.05,1.085]:curva('Pliegue_de_faja',[(.24*math.cos(a*math.tau/48),.194*math.sin(a*math.tau/48),z+.005*math.cos(a)) for a in range(49)],.004,forro,P)
    filas=[(1.62,.15,.13,.025),(1.77,.25,.21,.025),(1.95,.255,.22,.025),(2.12,.18,.17,.04),(2.28,.035,.04,.055),(2.31,.005,.006,.05)]
    v=[];n=40
    for z,rx,ry,cy in filas:
        for i in range(n):
            a=-math.pi/2+.83+(math.tau-1.66)*i/(n-1)
            v.append((rx*math.cos(a),cy+ry*math.sin(a),z))
    f=[]
    for j in range(len(filas)-1):
        for i in range(n-1):f.append((j*n+i,j*n+i+1,(j+1)*n+i+1,(j+1)*n+i))
    capucha=t.superficie('Capucha_abierta_con_volumen',v,f,rojo,H)
    mod=capucha.modifiers.new('Forro con grosor','SOLIDIFY');mod.thickness=.025
    t.activar(capucha);bpy.ops.object.modifier_apply(modifier=mod.name)
    for extremo in [0,n-1]:curva('Galon_de_la_capucha',[v[j*n+extremo] for j in range(len(filas))],.006,oro,H)
    cara('Vacio_del_rostro',[(-.18,-.121,1.79),(-.15,-.135,2.06),(0,-.09,2.21),(.15,-.135,2.06),(.18,-.121,1.79),(0,-.14,1.66)],negro,H)
    ojos=mat('Ojos rojos encendidos','f52120')
    nodo=ojos.node_tree.nodes['Principled BSDF'];nodo.inputs['Emission Color'].default_value=(*t.color('ff1712'),1);nodo.inputs['Emission Strength'].default_value=.8;nodo.inputs['Specular IOR Level'].default_value=0
    for lado in [-1,1]:
        cara('Ojo_de_ascua',[(lado*.045,-.156,1.985),(lado*.13,-.158,2.02),(lado*.105,-.162,1.986),(lado*.066,-.16,1.978)],ojos,H)
        anillo('Broche_de_hombro',(lado*.20,-.19,1.52),.022,.026,oro,T)
        curva('Cadena_del_pectoral',[(lado*.20,-.20,1.50),(lado*.17,-.255,1.42),(lado*.10,-.27,1.39),(0,-.28,1.43)],.004,oro,T)
    for z,r,h in [(1.48,.06,T),(1.26,.033,T),(1.05,.043,P),(.80,.025,P)]:sigilo('Medallon',0,-.285,z,r,oro,h)
    curva('Cadena_vertical',[(0,-.281,1.42),(0,-.282,.68)],.004,oro,P)
    reducir=Matrix.Translation((0,0,1.64))@Matrix.Diagonal((1,1,.86,1))@Matrix.Translation((0,0,-1.64))
    for pieza in bpy.context.scene.objects:
        if pieza.type=='MESH' and pieza.get('hueso')==H:pieza.matrix_world=reducir@pieza.matrix_world

def rostro_bardo(piel,clara,pelo):
    # Una superficie continua modela nariz, pómulos y mandíbula: evita bolitas superpuestas.
    perfil=[(1.645,.025,.035,-.017),(1.67,.057,.065,-.012),(1.70,.087,.088,-.018),(1.74,.103,.095,-.013),(1.78,.118,.105,-.004),(1.82,.128,.109,.012),(1.86,.125,.108,.012),(1.90,.122,.108,.016),(1.95,.12,.10,.02),(2.00,.095,.08,.02),(2.025,.006,.014,.02)]
    nariz=[(1.765,0,.017),(1.78,.018,.023),(1.795,.048,.034),(1.808,.062,.027),(1.825,.060,.022),(1.85,.046,.017),(1.88,.024,.014),(1.91,0,.014)]
    def interpolar(filas,z):
        for a,b in zip(filas,filas[1:]):
            if a[0]<=z<=b[0]:
                q=(z-a[0])/(b[0]-a[0]);return [a[i]*(1-q)+b[i]*q for i in range(1,len(a))]
        return list((filas[0] if z<filas[0][0] else filas[-1])[1:])
    def g(x,c,r):return math.exp(-((x-c)/r)**2)
    def relieve(x,z):
        salida,ancho=interpolar(nariz,z)
        return (.003*g(abs(x),.055,.026)*g(z,1.867,.018)+.011*g(abs(x),.084,.029)*g(z,1.758,.023)-.017*g(abs(x),.078,.034)*g(z,1.814,.025)-.012*g(x,0,.047)*g(z,1.738,.023)-salida*math.exp(-(x/max(ancho,.001))**2))
    def frontal(x,z):
        rx,ry,cy=interpolar(perfil,z);f=math.sqrt(max(0,1-(x/rx)**2))
        return cy-ry*f+f**6*relieve(x,z)
    vertices=[];n=96;zs=sorted(set([p[0] for p in perfil]+[1.765+i*.0075 for i in range(21)]))
    for z in zs:
        rx,ry,cy=interpolar(perfil,z);salida,ancho=interpolar(nariz,z)
        for j in range(n):
            a=math.tau*j/n;x=rx*math.cos(a);y=cy+ry*math.sin(a)
            frente=max(0,-math.sin(a))**6
            y+=frente*relieve(x,z)
            vertices.append((x,y,z))
    caras=[tuple(reversed(range(n)))]+[(k*n+j,k*n+(j+1)%n,(k+1)*n+(j+1)%n,(k+1)*n+j) for k in range(len(zs)-1) for j in range(n)]+[tuple((len(zs)-1)*n+j for j in range(n))]
    rostro=t.superficie('Rostro_esculpido',vertices,caras,piel,H)
    mod=rostro.modifiers.new('Planos faciales continuos','SUBSURF');mod.levels=1;t.activar(rostro);bpy.ops.object.modifier_apply(modifier=mod.name)
    for lado in [-1,1]:
        suf='Derecho' if lado<0 else 'Izquierdo';x=lado*.058
        o('Oreja',(lado*.13,.005,1.825),(.049,.061,.091),piel,H)
        o('Concha_de_oreja',(lado*.148,-.015,1.825),(.014,.025,.053),clara,H)
        blanco=mat('Marfil del ojo '+suf,'e8d9b8');iris=mat('Iris avellana '+suf,'554026');negro=mat('Pupila '+suf,'1b1716')
        o('Ojo_'+suf,(x,-.091,1.865),(.054,.025,.019),blanco,'Parpado'+suf)
        o('Iris_'+suf,(x,-.106,1.866),(.018,.007,.018),iris,'Parpado'+suf)
        o('Pupila_'+suf,(x,-.11,1.867),(.008,.004,.013),negro,'Parpado'+suf)
        curva('Parpado_superior',[(x-.029,-.096,1.865),(x-.012,-.107,1.875),(x+.015,-.103,1.877),(x+.029,-.091,1.871)],.0025,piel,H)
        curva('Ceja_expresiva',[(x-.037,-.098,1.906),(x-.01,-.109,1.919),(x+.02,-.103,1.912),(x+.035,-.091,1.902)],[.002,.004,.004,.001],pelo,H)
        curva('Bigote_retorcido',[(lado*.005,-.121,1.761),(lado*.035,-.119,1.750),(lado*.065,-.104,1.762),(lado*.071,-.09,1.78)],[.003,.004,.0025,.0006],pelo,H)
        curva('Patilla',[(lado*.114,-.009,1.93),(lado*.128,-.025,1.88),(lado*.118,-.025,1.81)],[.024,.018,.008],pelo,H)
    sombra_nasal=mat('Sombra nasal calida','704530')
    for lado in [-1,1]:o('Fosa_nasal',(lado*.019,frontal(lado*.019,1.794)-.001,1.794),(.011,.004,.005),sombra_nasal,H)
    labios=mat('Labios calidos','9e604f')
    curva('Sonrisa', [(-.044,-.108,1.739),(0,-.126,1.732),(.044,-.107,1.747)],.004,labios,H)
    curva('Labio_inferior',[(-.026,-.114,1.724),(0,-.119,1.721),(.032,-.110,1.735)],.0028,piel,H)
    cara('Perilla_afilada',[(-.032,-.095,1.702),(-.018,-.111,1.71),(0,-.111,1.692),(.025,-.105,1.71),(.035,-.086,1.699),(0,-.08,1.652)],pelo,H)
    # Mechones distintos conservan el volumen de la melena sin tapar la expresión.
    for i in range(21):
        a=.15+(math.tau-.30)*i/20;x=.115*math.cos(a);y=.095*math.sin(a)+.022
        if y<-.055:continue
        z=1.97+.02*math.sin(i*2)
        pts=[(x*.7,y*.7,z+.045),(x*1.12,y*1.12,z-.02),(x*1.25+.014*math.sin(i),y*1.3,z-.13),(x*1.20-.02*math.sin(i),y*1.4,z-.25),(x*1.27,y*1.4,z-.28)]
        curva('Rizo_castano',pts,[.026,.033,.028,.021,.004],pelo,H)
    for lado in [-1,1]:curva('Mechon_frontal',[(lado*.025,-.063,2.01),(lado*.09,-.093,1.98),(lado*.098,-.105,1.925),(lado*.064,-.109,1.91)],[.027,.026,.017,.002],pelo,H)

def laud(madera,oscuro,oro):
    h='ManoDerecho';cx=-.455
    perfil=[(.20,.015),(.24,.10),(.35,.15),(.47,.15),(.59,.10),(.67,.041),(.70,.025)]
    v=[];n=36
    for z,rx in perfil:
        for i in range(n):
            a=math.tau*i/n;v.append((cx+rx*math.cos(a),-.23+.095*math.sin(a),z))
    f=[]
    for j in range(len(perfil)-1):
        for i in range(n):f.append((j*n+i,j*n+(i+1)%n,(j+1)*n+(i+1)%n,(j+1)*n+i))
    t.superficie('Caja_abombada_del_laud',v,f,oscuro,h)
    contorno=[(cx+rx*lado,-.325,z) for lado,serie in [(1,perfil),(-1,list(reversed(perfil)))] for z,rx in serie]
    cara('Tapa_armonica',contorno,madera,h);curva('Filete_del_laud',contorno+[contorno[0]],.004,oro,h)
    boca=mat('Oscuridad de la boca','241912');anillo('Roseta_de_laud',(cx,-.337,.49),.037,.038,oro,h,.004)
    o('Boca_de_laud',(cx,-.329,.49),(.066,.009,.068),boca,h)
    for i in range(8):
        a=math.tau*i/8;anillo('Calado_de_roseta',(cx+.022*math.cos(a),-.34,.49+.022*math.sin(a)),.012,.012,oro,h,.0018)
    caja('Mastil',(cx,-.286,.82),(.045,.04,.28),oscuro,h)
    caja('Puente',(cx,-.336,.30),(.11,.02,.018),oscuro,h)
    curva('Clavijero_curvado',[(cx,-.28,.95),(cx,-.26,1.02),(cx,-.21,1.025),(cx,-.19,.993)],[.025,.025,.021,.012],madera,h)
    for i in range(6):
        x=cx+(i-2.5)*.004
        tubo('Cuerda',(x,-.347,.305),(x,-.311,.96),.001,oro,h)
    for z in [.71,.75,.79,.83,.87,.91]:caja('Traste',(cx,-.309,z),(.048,.004,.003),oro,h)
    for lado in [-1,1]:
        for z in [.965,.995]:tubo('Clavija',(cx,-.26,z),(cx+lado*.055,-.26,z),.008,oro,h)

def bardo():
    magenta=mat('Jubon granate','7b2451');purpura=mat('Terciopelo purpura','432058');teal=mat('Capa azul petroleo','254e58');crema=mat('Lino marfil','e4cfaa');sombra=mat('Pliegue de lino','c4ad87')
    oscuro=mat('Pantalon carbon','353031');cuero=mat('Cuero de viaje','5c3b2c');oro=mat('Galones de oro mate','b58a41',.4);piel=mat('Piel calida','c48b65');clara=mat('Sombra de piel','925d49');pelo=mat('Cabello castano','39271e')
    piernas(oscuro,cuero,oro)
    loft('Jubon_entallado',[(.96,.205,.135,0),(1.08,.185,.13,0),(1.25,.217,.145,0),(1.47,.25,.15,0),(1.55,.20,.13,0)],magenta,T,.008)
    tubo('Cuello',(0,0,1.49),(0,0,1.73),.065,piel,'Cuello',.07)
    for lado in [-1,1]:
        cara('Solapa_de_lino',[(lado*.035,-.07,1.66),(lado*.10,-.025,1.65),(lado*.145,-.09,1.575),(lado*.07,-.15,1.53)],crema,'Cuello')
        cara('Faldon_del_jubon',[(lado*.015,-.155,1.0),(lado*.20,-.12,1.04),(lado*.23,-.18,.82),(lado*.16,-.20,.73)],magenta,P)
        curva('Galon_de_jubon',[(lado*.023,-.148,1.48),(lado*.04,-.155,1.25),(lado*.05,-.152,1.05)],.004,oro,T)
        pts=[(lado*.09,.07,1.61),(lado*.29,.08,1.58),(lado*.38,.04,1.44),(lado*.39,.15,1.28),(lado*.21,.22,1.15),(lado*.03,.20,1.19)]
        cara('Capa_corta_de_viajero',pts,teal,T);curva('Ribete_de_capa',pts+[pts[0]],.005,oro,T,suave=False)
        o('Hombrera_de_tela',(lado*.27,.01,1.50),(.22,.26,.16),teal,'Brazo'+('Derecho' if lado<0 else 'Izquierdo'))
        sigilo('Broche_de_capa',lado*.21,-.15,1.52,.027,oro,T)
    mangas(sombra,crema,oro)
    for lado in [-1,1]:mano(lado,piel,oro,agarre=lado<0)
    for z in [1.11,1.19,1.27]:
        for x in [-.04,.04]:o('Boton_del_jubon',(x,-.158,z),(.021,.016,.021),oro,T)
        tubo('Presilla',(-.04,-.17,z),(.04,-.17,z),.005,oro,T)
    loft('Cinturon_ancho',[(.98,.215,.154,0),(1.045,.212,.15,0)],cuero,P)
    anillo('Hebilla_de_viaje',(.015,-.166,1.01),.043,.031,oro,P,.006)
    fajin=[(.20,-.13,1.01),(.26,-.14,.92),(.235,-.15,.78),(.28,-.145,.64),(.24,-.155,.55)]
    cinta('Fajin_colgante',fajin,.14,magenta,P)
    for dx in [-.066,.066]:curva('Ribete_del_fajin',[(x+dx,y-.008,z) for x,y,z in fajin],.004,oro,P)
    for i in range(7):tubo('Fleco_de_fajin',(.19+i*.017,-.137,.55),(.19+i*.017,-.14,.50+(i%2)*.014),.004,oro,P)
    caja('Bolso_del_viajero',(-.18,-.18,.91),(.15,.075,.19),cuero,P)
    cara('Solapa_del_bolso',[(-.26,-.225,1.0),(-.10,-.225,1.0),(-.11,-.23,.92),(-.18,-.236,.89),(-.25,-.23,.92)],cuero,P)
    anillo('Broche_de_bolso',(-.18,-.245,.93),.022,.022,oro,P)
    cinta('Bandolera',[(.20,.04,1.59),(.18,-.15,1.46),(0,-.18,1.24),(-.20,-.19,1.03)],.035,cuero,T)
    rostro_bardo(piel,clara,pelo)
    # Ala asimétrica y copa inclinada, no un cono genérico.
    n=64;v=[]
    for r in [.14,.23,.34,.43]:
        for i in range(n):
            a=math.tau*i/n;v.append((math.cos(a)*r,math.sin(a)*r*.82,2.03+.055*math.cos(a)+.045*math.cos(a*2)*(r/.43)**2))
    f=[(j*n+i,j*n+(i+1)%n,(j+1)*n+(i+1)%n,(j+1)*n+i) for j in range(3) for i in range(n)]
    ala=t.superficie('Ala_amplia_y_curvada',v,f,purpura,H);mod=ala.modifiers.new('Ala con espesor','SOLIDIFY');mod.thickness=.014;t.activar(ala);bpy.ops.object.modifier_apply(modifier=mod.name)
    curva('Filete_del_sombrero',[v[3*n+i] for i in range(n)]+[v[3*n]],.005,oro,H)
    loft('Copa_del_sombrero',[(2.015,.151,.133,0),(2.12,.154,.13,.008),(2.23,.115,.10,.015),(2.25,.06,.065,.015)],purpura,H)
    curva('Cordon_del_sombrero',[(.155*math.cos(i*math.tau/48),.137*math.sin(i*math.tau/48),2.08+.014*math.cos(i*math.tau/48)) for i in range(49)],.006,oro,H)
    sigilo('Broche_del_sombrero',-.11,-.119,2.12,.028,oro,H)
    v=[];eje=[]
    for i in range(41):
        q=i/40;p=Vector((-.10-.52*math.sin(math.pi*q/2),.01,2.13+.30*math.sin(math.pi*q)-.12*q));eje.append(p)
        tangente=Vector((-.52*math.pi/2*math.cos(math.pi*q/2),0,.30*math.pi*math.cos(math.pi*q)-.12)).normalized()
        normal=Vector((-tangente.z,0,tangente.x));ancho=max(.001,math.sin(math.pi*q)**.6*.075)*(1-.08*(i%2))
        v.extend([p+normal*ancho,p+Vector((0,-.012,0)),p-normal*ancho])
    f=[]
    for i in range(40):f.extend([(3*i,3*(i+1),3*(i+1)+1,3*i+1),(3*i+1,3*(i+1)+1,3*(i+1)+2,3*i+2)])
    t.superficie('Pluma_de_superficie_continua',v,f,crema,H)
    curva('Raquis_de_pluma',eje,.0025,oro,H)
    for i in range(2,39,2):
        for lado in [0,2]:curva('Barbas_finas',[v[3*i+1],v[3*(i+1)+lado]],.001,sombra,H)
    anteriores=set(bpy.context.scene.objects)
    laud(mat('Tapa de abeto','bc8c4d'),mat('Costillas de nogal','69452d'),oro)
    instrumento=set(bpy.context.scene.objects)-anteriores
    transformacion=reposo_bardo();palma=Vector((-.455,-.075,.79));desplazamiento=transformacion@palma-palma
    for pieza in instrumento:pieza.location+=Vector((0,.20,0))+desplazamiento
    for pieza in anteriores:
        if pieza.type=='MESH' and pieza.get('hueso') in ['AntebrazoDerecho','ManoDerecho']:pieza.matrix_world=transformacion@pieza.matrix_world

def huesos(id=None):
    d={'Raiz':((0,0,0),(0,0,.1),None),'Pelvis':((0,0,.94),(0,0,1.10),'Raiz'),'Torax':((0,0,1.10),(0,0,1.51),'Pelvis'),'Cuello':((0,0,1.51),(0,0,1.71),'Torax'),'Cabeza':((0,0,1.71),(0,0,2.05),'Cuello')}
    for lado,suf in [(-1,'Derecho'),(1,'Izquierdo')]:
        for n,a,b,p in [('Muslo',(lado*.13,0,.94),(lado*.13,-.02,.55),'Pelvis'),('Pierna',(lado*.13,-.02,.55),(lado*.13,0,.10),'Muslo'+suf),('Pie',(lado*.13,0,.10),(lado*.13,-.20,.06),'Pierna'+suf),('Brazo',(lado*.29,0,1.49),(lado*.405,-.025,1.13),'Torax'),('Antebrazo',(lado*.405,-.025,1.13),(lado*.455,-.06,.86),'Brazo'+suf),('Mano',(lado*.455,-.06,.86),(lado*.455,-.09,.73),'Antebrazo'+suf),('Falda',(lado*.10,0,.94),(lado*.17,0,.40),'Pelvis'),('Parpado',(lado*.058,-.09,1.865),(lado*.058,-.09,1.90),'Cabeza')]:d[n+suf]=(a,b,p)
    if id=='bardo':
        cambio=reposo_bardo()
        for nombre in ['AntebrazoDerecho','ManoDerecho']:
            a,b,p=d[nombre]
            d[nombre]=(cambio@Vector(a),cambio@Vector(b),p)
    return d

def exportar(id):
    piezas=[p for p in bpy.context.scene.objects if p.type=='MESH']
    raiz=bpy.data.objects.new(id,None);bpy.context.collection.objects.link(raiz)
    rigdata=bpy.data.armatures.new('Esqueleto_'+id);rig=bpy.data.objects.new('Rig_'+id,rigdata);bpy.context.collection.objects.link(rig);rig.parent=raiz
    t.activar(rig);bpy.ops.object.mode_set(mode='EDIT')
    for n,(a,b,p) in huesos(id).items():
        h=rigdata.edit_bones.new(n);h.head=a;h.tail=b
        if p:h.parent=rigdata.edit_bones[p]
    bpy.ops.object.mode_set(mode='OBJECT')
    for pieza in piezas:
        pieza.data.transform(pieza.matrix_world);pieza.matrix_world=Matrix.Identity(4);pieza.parent=raiz
        hueso=pieza.get('hueso',T)
        grupo=pieza.vertex_groups.new(name=hueso);grupo.add(list(range(len(pieza.data.vertices))),1,'REPLACE')
        mod=pieza.modifiers.new('Piel articulada','ARMATURE');mod.object=rig
    raiz.rotation_euler.z=math.pi
    # La fuente conserva cada prenda/adorno separado para edición manual.
    ref=F/'referencias'/(id+'.png');imagen=bpy.data.images.load(str(ref));imagen.pack()
    objeto=bpy.data.objects.new('Referencia aprobada',None);bpy.context.collection.objects.link(objeto);objeto.empty_display_type='IMAGE';objeto.data=imagen;objeto.empty_display_size=2;objeto.location=(-2,0,1);objeto.rotation_euler.x=math.pi/2;objeto.hide_render=True
    F.mkdir(parents=True,exist_ok=True);M.mkdir(parents=True,exist_ok=True)
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(F/(id+'.blend')))
    vertices=sum(len(p.data.vertices) for p in piezas)
    t.activar(piezas[0])
    for pieza in piezas:pieza.select_set(True)
    bpy.ops.object.join();unida=bpy.context.object;unida.name='Vestuario_y_anatomia'
    matriz=unida.matrix_world.copy();unida.parent=rig;unida.matrix_world=matriz
    bpy.ops.object.select_all(action='DESELECT');unida.select_set(True);rig.select_set(True);raiz.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(M/(id+'.glb')),export_format='GLB',use_selection=True,export_skins=True,export_animations=False,export_apply=False,export_cameras=False,export_lights=False)
    return {'id':id,'vertices':vertices,'piezas_editables':len(piezas),'huesos':len(huesos(id)),'sha256_referencia':hashlib.sha256(ref.read_bytes()).hexdigest(),'estado':'Adaptación 3D para revisión; imagen aprobada, modelo pendiente de revisión del creador'}

if __name__=='__main__':
    registros=[]
    for id,construir in [('profeta',profeta),('bardo',bardo)]:
        bpy.ops.wm.read_factory_settings(use_empty=True);construir();registros.append(exportar(id))
    (F/'procedencia.json').write_text(json.dumps({'referencias':'Dos imágenes aprobadas explícitamente por el creador el 01/12/2026','modelos':registros},ensure_ascii=False,indent=2),encoding='utf-8')
    print('PROFETA_BARDO',json.dumps(registros,ensure_ascii=False),flush=True)
