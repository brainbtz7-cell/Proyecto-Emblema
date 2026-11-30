"""Tres adaptaciones originales de las referencias aprobadas del archivo del creador.
Blender 5.2: geometría editable y materiales básicos, sin recursos descargados.
"""
import bpy, math, json, shutil, hashlib
from pathlib import Path
from mathutils import Vector

RAIZ = Path(__file__).resolve().parents[2]
FUENTE = RAIZ / 'arte_fuente/habitantes_junco'
MODELOS = RAIZ / 'personajes/modelos/habitantes'
REFERENCIAS = RAIZ.parent / 'RevisionJugabilidad/Referencias'
FUENTE.mkdir(parents=True, exist_ok=True)
MODELOS.mkdir(parents=True, exist_ok=True)

def material(nombre, color, metal=0):
    m = bpy.data.materials.new(nombre)
    m.diffuse_color = (*color,1)
    # Blender 5 activa nodos al crear el material; compatible con glTF.
    if m.node_tree is None:m.use_nodes = True
    n = m.node_tree.nodes.get('Principled BSDF')
    n.inputs['Base Color'].default_value = (*color,1)
    n.inputs['Roughness'].default_value = .8
    n.inputs['Metallic'].default_value = metal
    return m

def activar(o):
    bpy.ops.object.select_all(action='DESELECT')
    o.select_set(True)
    bpy.context.view_layer.objects.active = o

def terminar(o,nombre,mat):
    o.name = nombre
    o.data.materials.append(mat)
    for p in o.data.polygons:p.use_smooth = True
    return o

def ovalo(nombre,p,d,mat):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20,ring_count=12,location=p)
    o=bpy.context.object
    o.scale=tuple(v*.5 for v in d)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    return terminar(o,nombre,mat)

def tubo(nombre,a,b,r,mat,r2=None):
    a,b=Vector(a),Vector(b)
    bpy.ops.mesh.primitive_cone_add(vertices=12,radius1=r,radius2=r if r2 is None else r2,depth=(b-a).length,location=(a+b)*.5)
    o=bpy.context.object
    o.rotation_euler=(b-a).to_track_quat('Z','Y').to_euler()
    return terminar(o,nombre,mat)

def curva(nombre,puntos,r,mat):
    datos=bpy.data.curves.new(nombre,'CURVE')
    datos.dimensions='3D';datos.resolution_u=6;datos.bevel_depth=r;datos.bevel_resolution=2
    curva=datos.splines.new('BEZIER');curva.bezier_points.add(len(puntos)-1)
    for p,co in zip(curva.bezier_points,puntos):
        p.co=co;p.handle_left_type='AUTO';p.handle_right_type='AUTO'
    o=bpy.data.objects.new(nombre,datos);bpy.context.collection.objects.link(o)
    o.data.materials.append(mat)
    activar(o);bpy.ops.object.convert(target='MESH')
    return bpy.context.object

def superficie(nombre,vertices,caras,mat,grosor=.012):
    m=bpy.data.meshes.new(nombre);m.from_pydata(vertices,[],caras);m.update()
    o=bpy.data.objects.new(nombre,m);bpy.context.collection.objects.link(o)
    terminar(o,nombre,mat)
    if grosor:
        mod=o.modifiers.new('Espesor','SOLIDIFY');mod.thickness=grosor
        activar(o);bpy.ops.object.modifier_apply(modifier=mod.name)
    return o

def pluma(nombre,raiz,punta,ancho,mat):
    a,b=Vector(raiz),Vector(punta);eje=b-a
    lado=eje.cross(Vector((0,1,0))).normalized()
    if lado.length<.001:lado=Vector((1,0,0))
    normal=eje.normalized().cross(lado).normalized()
    vertices=[];caras=[];n=10;aros=7
    for i in range(aros):
        t=i/(aros-1)
        radio=max(.015,math.sin(math.pi*t)**.72)*ancho
        centro=a+eje*t+Vector((0,-math.sin(math.pi*t)*ancho*.25,0))
        for j in range(n):
            ang=math.tau*j/n
            vertices.append(centro+lado*math.cos(ang)*radio+normal*math.sin(ang)*radio*.26)
    for i in range(aros-1):
        for j in range(n):caras.append((i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j))
    caras.extend([tuple(reversed(range(n))),tuple((aros-1)*n+j for j in range(n))])
    return superficie(nombre,vertices,caras,mat,0)


def aro(nombre,p,radio,grosor,mat,escala=(1,1,1),rot=(0,0,0)):
    bpy.ops.mesh.primitive_torus_add(major_segments=24,minor_segments=6,location=p,major_radius=radio,minor_radius=grosor,rotation=rot)
    o=bpy.context.object;o.scale=escala
    return terminar(o,nombre,mat)

def prenda_abierta(nombre,aros,mat):
    # Frente abierto, con dos solapas y espalda que se adaptan a la silueta.
    vertices=[];n=24
    for z,rx,ry in aros:
        for j in range(n+1):
            ang=.40+(math.tau-.80)*j/n
            vertices.append((math.sin(ang)*rx,-math.cos(ang)*ry,z))
    caras=[]
    for i in range(len(aros)-1):
        for j in range(n):
            k=i*(n+1)+j;caras.append((k,k+1,k+n+2,k+n+1))
    superficie(nombre,vertices,caras,mat,.018)
    for lado in [-1,1]:
        curva(nombre+'_ribete',[(lado*math.sin(.40)*rx,-math.cos(.40)*ry-.008,z) for z,rx,ry in aros],.010,crema)

def rostro(ancho,alto,femenina=False):
    z=alto-.18
    ovalo('Cabeza',(0,0,z),(.33*ancho,.29,.34),blanco)
    ovalo('Cuello',(0,.018,z-.22),(.30*ancho,.25,.37),blanco)
    ovalo('Garganta',(0,-.065,z-.23),(.28*ancho,.23,.34),blanco)
    for lado in [-1,1]:
        ovalo('Mejilla',(lado*.11*ancho,-.07,z-.065),(.13,.16,.16),blanco)
        for fila in range(3):
            for j in range(4):
                a=(lado*(.12+fila*.010)*ancho,.025+j*.035,z+.10-j*.045-fila*.062)
                b=(lado*(.195-fila*.010)*ancho,.09+j*.04,z+.04-j*.05-fila*.065)
                pluma('Pluma_cefalica',a,b,.033,gris if j>1 else blanco)
        # Ojos orientados hacia el frente, con iris castaño y borde de párpado.
        x=lado*.092*ancho
        ovalo('Parpado',(x,-.126,z+.037),(.106,.035,.10),gris)
        ovalo('Ojo',(x,-.147,z+.043),(.079,.023,.076),claro)
        ovalo('Iris',(x-lado*.008,-.160,z+.042),(.038,.012,.056),iris)
        ovalo('Pupila',(x-lado*.010,-.168,z+.044),(.022,.009,.042),oscuro)
        ovalo('Reflejo',(x-lado*.018,-.174,z+.061),(.013,.005,.016),claro)
        curva('Ceja',[(x-lado*.042,-.141,z+.105),(x,-.152,z+.116),(x+lado*.041,-.132,z+.099)],.012,gris)
        if femenina:
            curva('Pestana',[(x+lado*.031,-.163,z+.071),(x+lado*.051,-.153,z+.084)],.006,oscuro)
    # Pico afinado, con puente y punta curva en vez de una caja.
    secciones=[(-.12,.063,z-.012,.052),(-.20,.090,z-.025,.051),(-.30,.075,z-.044,.043),(-.36,.042,z-.067,.037),(-.385,.008,z-.105,.014)]
    vertices=[];n=16
    for y,rx,cz,rz in secciones:
        for j in range(n):
            a=math.tau*j/n;vertices.append((rx*math.cos(a),y,cz+rz*math.sin(a)))
    caras=[]
    for i in range(len(secciones)-1):
        for j in range(n):caras.append((i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j))
    caras += [tuple(reversed(range(n))),tuple((len(secciones)-1)*n+j for j in range(n))]
    superficie('Pico_curvo',vertices,caras,oro,0)
    ovalo('Mandibula',(0,-.228,z-.067),(.15,.23,.043),pico_sombra)
    for lado in [-1,1]:
        curva('Linea_del_pico',[(lado*.049,-.145,z-.054),(lado*.078,-.225,z-.058),(lado*.057,-.321,z-.074)],.0035,pico_sombra)
        ovalo('Nariz',(lado*.057,-.224,z+.011),(.012,.022,.008),pico_sombra)
    for fila in range(3):
        for j in range(5):
            x=(j-2)*.040
            pluma('Pluma_del_pecho',(x,-.148,z-.14-fila*.055),(x*.8,-.172,z-.245-fila*.055+abs(x)*.28),.036,blanco if j%2 else crema)

def pies_y_pantalon(ancho,falda=False):
    for lado in [-1,1]:
        x=lado*.14*ancho
        tubo('Pierna_amarilla',(x,0,.09),(x,0,.43),.037,oro,.053)
        for z in [.14,.19,.24,.29,.34]:
            curva('Escama_tibia',[(x-.028,-.022,z),(x,-.039,z-.005),(x+.028,-.022,z)],.003,pico_sombra)
        ovalo('Tobillo',(x,-.015,.09),(.10,.12,.10),oro)
        dedos=[]
        for j in [-1,0,1]:
            b=(x+j*.099,-.19-(.04 if j==0 else 0),.032)
            tubo('Dedo',(x,-.025,.065),b,.026,oro,.018)
            ovalo('Garra',(b[0],b[1]-.013,.027),(.028,.048,.033),oscuro)
            dedos.append(b)
        superficie('Membrana_del_pie',[(x-.04,0,.05),dedos[0],dedos[1],dedos[2],(x+.04,0,.05)],[(0,1,2,3,4)],oro,.012)
        if not falda:
            ovalo('Pantalon',(x,.018,.61),(.28*ancho,.32,.57),azul_oscuro)
            tubo('Dobladillo',(x,0,.38),(x,0,.44),.125,gris_oscuro)

def brazos(ancho,alto,femenina=False):
    for lado in [-1,1]:
        a=(lado*.27*ancho,0,alto-.43);b=(lado*.37*ancho,-.018,alto-.76);c=(lado*.40*ancho,-.08,alto-1.02)
        ovalo('Manga',((a[0]+b[0])*.5,0,(a[2]+b[2])*.5),(.25,.27,.40),crema)
        aro('Manga_remangada',(b[0],b[1],b[2]+.02),.108,.023,crema)
        tubo('Antebrazo',b,c,.076,blanco,.050)
        for j in range(4):
            pluma('Pluma_del_antebrazo',(b[0]+lado*.05,-.015,b[2]-j*.048),(c[0]+lado*.06,-.05,c[2]+.04-j*.025),.045,gris if j==3 else blanco)
        ovalo('Mano',c,(.12,.095,.18),gris)
        for j in range(3):
            x=c[0]+(j-1)*.034
            curva('Dedo_de_mano',[(x,-.09,c[2]-.025),(x,-.105,c[2]-.10),(x-lado*.012,-.13,c[2]-.116)],.017,gris)
            ovalo('Una',(x-lado*.012,-.137,c[2]-.114),(.024,.026,.037),oscuro)

def cinturon(z,ancho):
    aro('Cinturon',(0,0,z),.225,.027,cuero,(ancho,.83,1))
    curva('Hebilla',[(-.04,-.213,z-.034),(.035,-.213,z-.034),(.035,-.213,z+.034),(-.04,-.213,z+.034),(-.04,-.213,z-.034)],.009,laton)
    ovalo('Bolsa',(.235*ancho,-.075,z-.10),(.13,.13,.20),cuero)
    ovalo('Cierre_bolsa',(.235*ancho,-.143,z-.07),(.025,.009,.025),laton)

def red(p):
    x,y,z=p
    aro('Aro_de_red',(x,y,z),.08,.009,cuerda,(1,.55,1),rot=(math.pi/2,0,0))
    for i in range(7):
        ang=math.tau*i/7
        curva('Malla_de_red',[(x+.07*math.cos(ang),y+.035*math.sin(ang),z),(x+.06*math.cos(ang+.6),y+.035*math.sin(ang+.6),z-.12),(x+.025*math.cos(ang+1.2),y+.025*math.sin(ang+1.2),z-.21),(x,y,z-.24)],.003,cuerda)
    for dz in [.08,.15,.20]:aro('Trama_red',(x,y,z-dz),.075*(1-dz*2.8),.003,cuerda,(1,.6,1))

def crear(id,ancho,alto,ref,vestir=None):
    global blanco,claro,gris,crema,oro,pico_sombra,azul,azul_oscuro,gris_oscuro,cuero,laton,cuerda,oscuro,iris,teal,oxido
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    blanco=material('Pluma_marfil',(.86,.85,.79));claro=material('Ojo_marfil',(.97,.95,.84));gris=material('Pluma_gris',(.45,.45,.46));crema=material('Lino_crudo',(.73,.67,.52))
    oro=material('Pico_y_patas',(.91,.50,.095));pico_sombra=material('Pico_sombra',(.41,.22,.065));azul=material('Azul_de_mar',(.105,.235,.32));azul_oscuro=material('Pantalon_azul',(.095,.12,.18));gris_oscuro=material('Dobladillos',(.16,.17,.18));cuero=material('Cuero',(.28,.14,.065));laton=material('Laton',(.61,.37,.12),.3);cuerda=material('Cuerda',(.61,.45,.24));oscuro=material('Oscuro',(.075,.066,.058));iris=material('Iris_castano',(.30,.13,.035));teal=material('Corse_petroleo',(.07,.23,.26));oxido=material('Falda_terracota',(.58,.19,.075))
    femenina=id=='tabernera'
    pies_y_pantalon(ancho,femenina)
    ovalo('Camisa',(0,0,alto-.64),(.49*ancho,.34,.52),crema)
    brazos(ancho,alto,femenina)
    rostro(ancho,alto,femenina)
    for lado in [-1,1]:
        superficie('Cuello_de_camisa',[(lado*.055,-.14,alto-.37),(lado*.185,-.12,alto-.39),(lado*.13,-.212,alto-.54)],[(0,1,2)],crema,.015)
    if not femenina:
        for z in [1.03,1.10,1.17]:ovalo('Boton_camisa',(0,-.175,z),(.022,.013,.025),cuero)
    if vestir is not None:
        vestir(ancho,alto)
    elif id=='jefe_pesquero':
        prenda_abierta('Abrigo_azul',[(.52,.31*ancho,.23),(.81,.27*ancho,.20),(1.12,.28*ancho,.20),(alto-.46,.25*ancho,.17)],azul)
        for lado in [-1,1]:
            for z in [.69,.85,1.01,1.17]:tubo('Alamar',(lado*.14*ancho,-.207,z),(lado*.22*ancho,-.18,z),.012,cuerda)
        curva('Cuerda_cruzada',[(-.29*ancho,-.10,alto-.45),(-.22,-.22,1.23),(.12,-.23,1.01),(.26,-.14,.94)],.015,cuerda)
        ovalo('Broche_concha',(-.25*ancho,-.15,alto-.49),(.12,.045,.13),claro)
        for j in range(7):curva('Relieve_concha',[(-.25*ancho,-.18,alto-.55),(-.25*ancho+(j-3)*.014,-.182,alto-.48),(-.25*ancho+(j-3)*.012,-.17,alto-.44)],.0025,cuerda)
        cinturon(.91,ancho);red((-.235,-.20,.85))
    elif id=='pescador':
        prenda_abierta('Chaleco_corto',[(.92,.26*ancho,.205),(1.16,.265*ancho,.20),(alto-.44,.245*ancho,.16)],azul)
        for lado in [-1,1]:ovalo('Bolsillo_chaleco',(lado*.17,-.19,1.10),(.12,.035,.105),azul)
        for z in [.88,.90,.92]:aro('Faja_ocre',(0,0,z),.225,.018,oro,(ancho,.85,1))
        cinturon(.87,ancho);red((-.235,-.19,.84))
        # Ala ancha ondulada y copa trenzada de paja.
        z=alto-.015
        tubo('Copa_sombrero',(0,.005,z-.015),(0,.005,z+.12),.19,cuerda,.15)
        tubo('Cinta_sombrero',(0,.005,z-.004),(0,.005,z+.028),.194,cuero,.184)
        vertices=[];caras=[];n=64
        for r in [.17,.25,.36]:
            for j in range(n):
                a=math.tau*j/n;vertices.append((math.cos(a)*r,math.sin(a)*r*.90,z-.03+math.sin(a*3)*.015*(r/.36)))
        for i in range(2):
            for j in range(n):caras.append((i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j))
        superficie('Ala_sombrero',vertices,caras,cuerda,.018)
        for r in [.21,.25,.29,.33,.36]:aro('Trenzado_del_ala',(0,0,z-.025),r,.004,oro,(1,.90,1))
        for j in range(24):
            a=math.tau*j/24
            curva('Trenzado_copa',[(.19*math.cos(a),.19*math.sin(a),z+.02),(.165*math.cos(a+.12),.165*math.sin(a+.12),z+.11)],.0035,oro)
        curva('Cana_de_pesca',[(-.43,-.13,.10),(-.46,-.13,.95),(-.53,-.12,1.85),(-.61,-.10,2.24)],.012,cuero)
        for h in [.4,.85,1.3,1.8]:aro('Aro_cana',(-.43-h*.075,-.13,h),.021,.005,gris_oscuro,rot=(math.pi/2,0,0))
        curva('Hilo',[(-.61,-.10,2.24),(-.68,-.13,1.96),(-.69,-.14,1.48)],.0015,cuerda)
        ovalo('Boya_roja',(-.69,-.14,1.48),(.045,.045,.065),oxido)
        ovalo('Boya_clara',(-.69,-.14,1.50),(.044,.044,.025),claro)
        aro('Carrete',(-.48,-.16,.62),.055,.015,cuerda,rot=(math.pi/2,0,0))
    else:
        # Falda con pliegues radiales y delantal frontal curvo, silueta propia.
        vertices=[];caras=[];n=64
        for z,r in [(.26,.42),(.43,.39),(.75,.29),(.91,.235)]:
            for j in range(n):
                a=math.tau*j/n;rr=r*(1+.038*math.cos(a*16));vertices.append((rr*math.sin(a),rr*.85*math.cos(a),z))
        for i in range(3):
            for j in range(n):caras.append((i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j))
        superficie('Falda_plisada',vertices,caras,oxido,.015)
        for z,r in [(.31,.435),(.35,.428)]:aro('Borde_falda',(0,0,z),r,.006,crema,(1,.85,1))
        prenda_abierta('Corse',[(.90,.245,.21),(1.11,.26,.21),(1.29,.245,.17)],teal)
        for z in [.96,1.02,1.08,1.14]:
            for lado in [-1,1]:ovalo('Ojete',(lado*.09,-.205,z),(.018,.009,.018),laton)
            curva('Lazada',[(-.09,-.218,z),(.09,-.218,z+.055)],.007,cuero)
        vertices=[];caras=[];n=18
        for z,rx,ry in [(.37,.40,.39),(.59,.345,.34),(.83,.255,.267),(.89,.245,.242)]:
            for j in range(n+1):
                a=-.67+1.34*j/n;vertices.append((rx*math.sin(a),-ry*math.cos(a)-.01,z))
        for i in range(3):
            for j in range(n):
                k=i*(n+1)+j;caras.append((k,k+1,k+n+2,k+n+1))
        superficie('Delantal',vertices,caras,crema,.013)
        curva('Bolsillo_delantal',[(-.12,-.335,.68),(-.11,-.355,.54),(0,-.37,.52),(.11,-.355,.54),(.12,-.335,.68)],.005,cuerda)
        for x in [-.18,0,.18]:
            pluma('Bordado_hoja',(x,-.403,.405),(x-.020,-.401,.445),.009,teal)
            pluma('Bordado_hoja',(x,-.403,.405),(x+.020,-.401,.452),.009,teal)
        cinturon(.91,1)
        aro('Llavero',(-.22,-.23,.83),.037,.007,laton,rot=(math.pi/2,0,0))
        for x in [-.24,-.21]:
            tubo('Llave',(x,-.24,.82),(x,-.24,.70),.006,laton)
            tubo('Diente_llave',(x,-.24,.71),(x+.025,-.24,.71),.006,laton)
    # Agrupar por material reduce llamadas de dibujo sin hornear texturas ni perder edición.
    for m in list(bpy.data.materials):
        objetos=[o for o in bpy.context.scene.objects if o.type=='MESH' and o.data.materials and o.data.materials[0]==m]
        if not objetos:continue
        bpy.ops.object.select_all(action='DESELECT')
        for o in objetos:o.select_set(True)
        bpy.context.view_layer.objects.active=objetos[0]
        bpy.ops.object.join()
        objetos[0].name=m.name
    # Blender +Y equivale a Godot -Z. La fuente mira hacia -Y para modelar.
    raiz=bpy.data.objects.new(id,None);bpy.context.collection.objects.link(raiz)
    for o in list(bpy.context.scene.objects):
        if o!=raiz:o.parent=raiz
    raiz.rotation_euler.z=math.pi
    bpy.ops.wm.save_as_mainfile(filepath=str(FUENTE/(id+'.blend')))
    bpy.ops.export_scene.gltf(filepath=str(MODELOS/(id+'.glb')),export_format='GLB',export_animations=False,export_cameras=False,export_lights=False)
    origen=REFERENCIAS/(ref+'.png')
    shutil.copyfile(origen,FUENTE/(id+'_referencia.png'))
    indice=json.loads((REFERENCIAS/'indice.json').read_text(encoding='utf-8-sig'))
    original=next(r['original'] for r in indice if r['id']==ref)
    return {'id':id,'referencia':original,'sha256':hashlib.sha256(origen.read_bytes()).hexdigest()}

if __name__=='__main__':
    registros=[crear('pescador',1,1.75,'pescador_toon'),crear('jefe_pesquero',1.16,1.84,'jefe_pesquero'),crear('tabernera',1.05,1.78,'tabernera')]
    (FUENTE/'procedencia.json').write_text(json.dumps({'archivo_del_creador':'Emblema_Imagenes_Desde_2026-10-05_Completo.zip','modelos_originales':registros},ensure_ascii=False,indent=2),encoding='utf-8')
    print('HABITANTES_JUNCO: tres fuentes y tres GLB exportados')
