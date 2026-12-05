"""Refinado exclusivo de Uscita y Escarión por sus láminas; conserva el contrato de huesos."""
import bpy, math
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
import taller_costero as t


def suave(a,b,v):
    f=max(0,min(1,(v-a)/(b-a)))
    return f*f*(3-2*f)


def mezclar(a,b,p):return tuple(x*(1-p)+y*p for x,y in zip(a,b))


def pintar(objeto,funcion,nombre):
    m=t.material(nombre,'ffffff')
    nodo=m.node_tree.nodes.new('ShaderNodeVertexColor');nodo.layer_name='Color'
    m.node_tree.links.new(nodo.outputs['Color'],m.node_tree.nodes.get('Principled BSDF').inputs['Base Color'])
    objeto.data.materials.clear();objeto.data.materials.append(m)
    colores=objeto.data.color_attributes.new(name='Color',type='FLOAT_COLOR',domain='POINT')
    objeto.data.update()
    for v,c in zip(objeto.data.vertices,colores.data):c.color=(*funcion(objeto.matrix_world@v.co),1)
    for p in objeto.data.polygons:p.material_index=0;p.use_smooth=True


def fusionar(objetos,nombre,hueso,voxel,pigmento):
    objetos=[o for o in objetos if o and o.type=='MESH']
    if not objetos:return None
    t.activar(objetos[0])
    for o in objetos:o.select_set(True)
    bpy.ops.object.join();o=bpy.context.object
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    o.name=nombre;o['hueso']=hueso
    mod=o.modifiers.new('Superficie continua','REMESH');mod.mode='VOXEL';mod.voxel_size=voxel
    bpy.ops.object.modifier_apply(modifier=mod.name)
    mod=o.modifiers.new('Transicion de masas','SMOOTH');mod.factor=.42;mod.iterations=3
    bpy.ops.object.modifier_apply(modifier=mod.name)
    pintar(o,pigmento,'Pigmento '+nombre)
    return o


def borrar(prefijos):
    for o in list(bpy.context.scene.objects):
        if o.type=='MESH' and o.name.startswith(tuple(prefijos)):bpy.data.objects.remove(o,do_unlink=True)


def catmull(puntos,t):
    u=min(t,.999999)*(len(puntos)-1);i=int(u);f=u-i
    a,b,c,d=[Vector(puntos[max(0,min(len(puntos)-1,k))]) for k in [i-1,i,i+1,i+2]]
    return .5*((2*b)+(-a+c)*f+(2*a-5*b+4*c-d)*f*f+(-a+3*b-3*c+d)*f*f*f)


def ojos(centros,tamano):
    borrar(['Orbita','Iris','Pupila'])
    borde=t.material('Cuenca ocular','59432d');iris=t.material('Iris dorado definido','c5903b')
    pupila=t.material('Pupila oscura','242421');brillo=t.material('Reflejo ocular','fff2d0')
    for m in [iris,pupila]:m.node_tree.nodes.get('Principled BSDF').inputs['Roughness'].default_value=.34
    cabeza=next(o for o in bpy.context.scene.objects if o.name.startswith('Cabeza definida'))
    bvh=BVHTree.FromObject(cabeza,bpy.context.evaluated_depsgraph_get())
    for lado,centro in centros:
        c,n,_,_=bvh.find_nearest(Vector(centro))
        rot=Vector((0,-1,0)).rotation_difference(n).to_euler()
        for nombre,p,d,m in [('Orbita definida',c-n*.008,(.085,.025,.080),borde),('Iris definido',c+n*.001,(.062,.015,.060),iris),('Pupila definida',c+n*.008,(.032,.009,.047),pupila),('Punto de luz',c+n*.013+Vector((-lado*.009,0,.012)),(.008,.006,.011),brillo)]:
            o=t.ovalo(nombre,p,tuple(x*tamano for x in d),m,'Cabeza');o.rotation_euler=rot


def membrana(nombre,contorno,material,hueso):
    contorno=[Vector(p) for p in contorno];centro=sum(contorno,Vector())/len(contorno)
    caras=[(i,(i+1)%len(contorno),len(contorno)) for i in range(len(contorno))]
    o=t.superficie(nombre,contorno+[centro],caras,material,hueso,False)
    t.activar(o);bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.normals_make_consistent(inside=False);bpy.ops.object.mode_set(mode='OBJECT')
    mod=o.modifiers.new('Doble cara con espesor','SOLIDIFY');mod.thickness=.008;mod.use_even_offset=True
    bpy.ops.object.modifier_apply(modifier=mod.name)
    return o


def pigmento_uscita(p):
    x,y,z=p;oro=t.color('b67b31');luz=t.color('d4a258');crema=t.color('ead9b5')
    tono=mezclar(oro,luz,.18+.12*math.sin(z*6+y*2))
    vientre=(1-suave(.67,.84,z))*(1-suave(.18,.28,abs(x)))
    garganta=suave(.86,1.01,z)*(1-suave(1.43,1.50,z))*(1-suave(-.66,-.53,y))
    crema_peso=max(vientre,garganta*.95)
    if z>1.34:
        hocico=(1-suave(1.43,1.49,z))*(1-suave(-.75,-.66,y))
        lista=(1-suave(.022,.039,abs(x)))*suave(1.44,1.53,z)
        mejilla=suave(.045,.10,abs(x))*(1-suave(1.48,1.53,z))*(1-suave(-.74,-.67,y))
        crema_peso=max(crema_peso,hocico,lista,mejilla)
    if -.14<y<.38 and .65<z<1.04:
        linea=.78+(y+.1)*.27
        franja=(1-suave(.012,.029,abs(z-linea)))*suave(.15,.20,abs(x))
        crema_peso=max(crema_peso,franja)
    if y>.36 and .60<z<.99:
        franja=(1-suave(.013,.032,abs(y-(.51-(z-.70)*.23))))*suave(.14,.20,abs(x))
        crema_peso=max(crema_peso,franja)
    tono=mezclar(tono,crema,min(1,crema_peso))
    if z<.52:tono=mezclar(t.color('55616a'),tono,suave(.43,.54,z))
    return tono


def pigmento_escarion(p):
    x,y,z=p;ocre=t.color('b18a57');crema=t.color('d4be90')
    tono=mezclar(ocre,t.color('c49c66'),.22+.12*math.sin(y*6+z*4))
    claro=(1-suave(.39,.60,z))*(1-suave(.25,.43,abs(x)))
    if y<-.72:claro=max(claro,(1-suave(.59,.68,z))*.85)
    return mezclar(tono,crema,claro)


def piernas(especie,pigmento):
    huesos={o.get('hueso') for o in bpy.context.scene.objects if o.type=='MESH'}
    for hueso in sorted(h for h in huesos if h and h.startswith(('Muslo','Pierna'))):
        objetos=[o for o in bpy.context.scene.objects if o.type=='MESH' and o.get('hueso')==hueso]
        fusionar(objetos,'Anatomia '+hueso,hueso,.010 if especie=='uscita' else .014,pigmento)
    # Puente anatómico entre caña y pie; conserva los mismos pivotes del rig.
    for lado in [-1,1]:
        for frente,y in [(True,-.34 if especie=='uscita' else -.40),(False,.39 if especie=='uscita' else .43)]:
            sf=('D' if frente else 'T')+('D' if lado<0 else 'I')
            if especie=='uscita':
                ankle=Vector((lado*.17,y-.01,.16));toe=Vector((lado*.17,y-.07,.055))
                t.curva('Cuartilla continua',[ankle,ankle.lerp(toe,.5),toe],[.036,.034,.035],t.material('Cuartilla gris','59646b'),'Pie'+sf,12)
            else:
                ankle=Vector((lado*.45,y-.12,.13));toe=Vector((lado*.47,y-.21,.07))
                t.curva('Tobillo continuo',[ankle,toe],[.10,.09],t.material('Tobillo ocre','b28b56'),'Pie'+sf,14)


def refinar_uscita():
    cuerpo=[o for o in bpy.context.scene.objects if o.type=='MESH' and o.name.startswith(('Cuerpo esbelto','Grupa','Cuello ascendente','Garganta clara'))]
    fusionar(cuerpo,'Anatomia continua Uscita','Cuerpo',.012,pigmento_uscita)
    cabeza=[o for o in bpy.context.scene.objects if o.type=='MESH' and o.name.startswith(('Craneo','Hocico afinado','Lista frontal'))]
    fusionar(cabeza,'Cabeza definida Uscita','Cabeza',.007,pigmento_uscita)
    piernas('uscita',pigmento_uscita)
    ojos([(s,(s*.112,-.76,1.52)) for s in [-1,1]],.95)
    borrar(['Cuerno corto curvado','Anillo de cuerno','Oreja de membrana','Radio de oreja','Borde de oreja','Pezuna partida'])
    cuerno=t.material('Cuerno estriado','796347');anillo=t.material('Surcos del cuerno','4e4437')
    piel=t.material('Borde de oreja ocre','b7823e');azul=t.material('Membrana costera','91abb5')
    for lado in [-1,1]:
        controles=[(lado*.08,-.58,1.60),(lado*.11,-.50,1.76),(lado*.13,-.38,1.82),(lado*.15,-.28,1.78)]
        puntos=[catmull(controles,i/16) for i in range(17)]
        radios=[.054*(1-i/17)**.65+.002 for i in range(17)]
        t.curva('Cuerno curvado definido',puntos,radios,cuerno,'Cabeza',16)
        for i in range(1,9):
            u=i/11;c=catmull(controles,u);e=(catmull(controles,u+.01)-catmull(controles,u-.01)).normalized()
            a=e.cross(Vector((1,0,0))).normalized();b=e.cross(a).normalized();r=.054*(1-u)**.65+.003
            aro=[c+(a*math.cos(j*math.tau/20)+b*math.sin(j*math.tau/20))*r for j in range(21)]
            t.curva('Estria del cuerno',aro,.0035,anillo,'Cabeza',6)
        raiz=(lado*.11,-.59,1.55)
        cont=[(lado*.25,-.61,1.62),(lado*.49,-.50,1.57),(lado*.43,-.54,1.46),(lado*.29,-.61,1.40),(lado*.18,-.61,1.44)]
        oreja=membrana('Oreja laminada',[raiz]+cont,azul,'Cabeza')
        pintar(oreja,lambda p:mezclar(t.color('8faab6'),t.color('e0d0a7'),suave(.31,.48,abs(p.x))),'Gradiente oreja costera')
        for p in cont:t.curva('Nervio fino de oreja',[raiz,p],[.005,.002],piel,'Cabeza',6)
        t.curva('Borde fino de oreja',cont+[cont[0]],.004,piel,'Cabeza',6)
        for frente,y in [(True,-.34),(False,.39)]:
            sf=('D' if frente else 'T')+('D' if lado<0 else 'I');toe=(lado*.17,y-.07,.055)
            for mitad in [-1,1]:
                x=toe[0]+mitad*.031;y0=toe[1]
                v=[(x-.027,y0-.10,.012),(x+.027,y0-.10,.012),(x+.026,y0+.065,.012),(x-.026,y0+.065,.012),(x-.022,y0-.065,.13),(x+.022,y0-.065,.13),(x+.020,y0+.055,.13),(x-.020,y0+.055,.13)]
                o=t.superficie('Pezuna hendida',v,[(0,3,2,1),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7),(4,5,6,7)],t.material('Pezuna grafito','394249'),'Pie'+sf,False)
                mod=o.modifiers.new('Borde de pezuna','BEVEL');mod.width=.005;mod.segments=2;t.activar(o);bpy.ops.object.modifier_apply(modifier=mod.name)
    borrar(['Abanico caudal','Radio caudal'])
    raiz=Vector((0,.78,1.0));cont=[raiz]
    for i in range(17):
        a=-1.23+i*2.46/16;r=.29*(1-.05*math.sin(math.pi*(i%4)/4))
        cont.append(raiz+Vector((math.sin(a)*r,math.cos(a)*r*.70,-math.cos(a)*r*.56)))
    membrana('Abanico caudal definido',cont,azul,'Cola')
    t.curva('Borde caudal',cont+[raiz],.004,piel,'Cola',6)
    for i in range(1,18,2):t.curva('Nervadura caudal',[raiz,cont[i]],[.005,.002],piel,'Cola',6)


def placa_hoja(nombre,p,ancho,largo,alto,material,borde,hueso='Cuerpo'):
    v=[(-ancho*.45,-largo*.40,0),(0,-largo*.56,.012),(ancho*.45,-largo*.40,0),(ancho*.52,largo*.1,-.01),(ancho*.25,largo*.43,-.025),(0,largo*.66,-.04),(-ancho*.25,largo*.43,-.025),(-ancho*.52,largo*.1,-.01),(0,0,alto)]
    caras=[(i,(i+1)%8,8) for i in range(8)]+[tuple(reversed(range(8)))]
    o=t.superficie(nombre,v,caras,material,hueso,False);o.location=p;o.data.materials.append(borde)
    mod=o.modifiers.new('Borde superpuesto','BEVEL');mod.width=.006;mod.segments=1;mod.limit_method='ANGLE';mod.angle_limit=.7;mod.material=1
    t.activar(o);bpy.ops.object.modifier_apply(modifier=mod.name)
    return o


def refinar_escarion():
    cuerpo=[o for o in bpy.context.scene.objects if o.type=='MESH' and o.name.startswith(('Caparazon organico','Vientre'))]
    fusionar(cuerpo,'Cuerpo continuo Escarion','Cuerpo',.016,pigmento_escarion)
    cabeza=[o for o in bpy.context.scene.objects if o.type=='MESH' and o.name.startswith(('Cabeza ancha','Quijada','Hocico'))]
    fusionar(cabeza,'Cabeza definida Escarion','Cabeza',.009,pigmento_escarion)
    piernas('escarion',pigmento_escarion)
    ojos([(s,(s*.18,-.96,.72)) for s in [-1,1]],.82)
    borrar(['Escama solapada','Placa cefalica','Anillo de cola'])
    placas=[t.material('Lamina terrosa '+str(i),h) for i,h in enumerate(['b47a36','9b703e','775b3d','a47e4c','bb8c45'])]
    borde=t.material('Canto de armadura','665a48')
    for fila in range(8):
        for col in range(-4,5):
            a=col*.40;y=-.40+fila*.155+(col%2)*.025
            factor=math.sqrt(max(.12,1-((y-.03)/.79)**2))
            o=placa_hoja('Placa envolvente',(math.sin(a)*.49*factor,y,.64+math.cos(a)*.41*factor),.28*factor+.035,.31,.045,placas[(fila*2+abs(col)*3+fila//2)%5],borde)
            o.rotation_euler.y=a
    for lado in [-1,1]:
        for i in range(3):
            o=placa_hoja('Collar de placas',(lado*(.13+i*.065),-.65+i*.045,.76-i*.065),.20,.27,.045,placas[(i+1)%5],borde,'Cabeza')
            o.rotation_euler.y=lado*(.45+i*.30)
    for y,z,ancho in [(-.91,.81,.24),(-.75,.86,.29)]:placa_hoja('Placa frontal',(0,y,z),ancho,.25,.04,placas[1],borde,'Cabeza')
    cola=[(0,.58,.59),(.07,.97,.39),(.20,1.37,.26),(.37,1.75,.24),(.43,1.99,.33)]
    for fila in range(12):
        u=.07+fila*.075;c=catmull(cola,u);e=(catmull(cola,u+.01)-catmull(cola,max(0,u-.01))).normalized()
        derecha=e.cross(Vector((0,0,1))).normalized();arriba=derecha.cross(e).normalized();r=.21*(1-u)+.025
        for j,a in enumerate([-1.1,0,1.1]):
            n=arriba*math.cos(a)+derecha*math.sin(a);lateral=e.cross(n).normalized()
            o=placa_hoja('Anillo envolvente de cola',c+n*r*.85,r*1.9,.25*(1-u)+.07,.035,placas[(fila+j)%5],borde,'Cola' if u<.55 else 'ColaPunta')
            o.rotation_euler=Matrix((lateral,e,n)).transposed().to_euler()


def refinar(especie):
    if especie=='uscita':refinar_uscita()
    elif especie=='escarion':refinar_escarion()
    if especie not in ['uscita','escarion']:return
    # Una malla por articulación conserva el rig y reduce envíos de dibujo en las manadas.
    huesos=sorted({o.get('hueso','Cuerpo') for o in bpy.context.scene.objects if o.type=='MESH'})
    for hueso in huesos:
        objetos=[o for o in bpy.context.scene.objects if o.type=='MESH' and o.get('hueso','Cuerpo')==hueso]
        t.activar(objetos[0])
        for o in objetos:o.select_set(True)
        bpy.ops.object.join();bpy.context.object.name='Superficie '+hueso;bpy.context.object['hueso']=hueso
