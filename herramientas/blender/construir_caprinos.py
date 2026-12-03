"""Habitantes de Riscabruna por sus láminas aprobadas; sin descargas.
Fuentes articuladas editables y exportaciones glTF. Blender en segundo plano.
"""
import bpy, math, sys, json, hashlib, shutil
from pathlib import Path
from mathutils import Vector
sys.path.insert(0, str(Path(__file__).resolve().parent))
import construir_profeta_y_bardo as p
import taller_costero as t

R = Path(__file__).resolve().parents[2]
F = R / 'arte_fuente/caprinos'; M = R / 'personajes/modelos/caprinos'
REFERENCIAS = R.parents[1] / 'Emblema_Imagenes/04_Personajes_y_Habitantes'
PERFILES = {
    'jefe': ('Jefe cabra montés de Riscabruna.png', 'e4d8c4', '6a3845', 'eee1c5', '544e54', 'rulos'),
    'tabernera': ('Tabernera cabra de Riscabruna.png', 'bb8750', 'b4632b', '743c51', 'eadabb', 'cortos'),
    'herrero': ('Herrero cabra de Riscabruna.png', '6b6662', '514137', 'e3d2b2', '42372f', 'largos'),
    'minero': ('Minero cabra montés estilizado.png', 'a18464', '674f3a', 'ded0b1', '674e36', 'largos'),
    'mercader': ('Mercader cabra de Riscabruna.png', 'c3ad8c', '344f43', 'e3d2b2', 'b58a3f', 'largos'),
    'artesano': ('Artesano cabra de Riscabruna.png', 'c3ad8c', '3e5268', 'e3d2b2', '7d5838', 'largos'),
    'aldeana': ('Aldeana cabra de capa azul.png', 'd1ab71', 'b58b3e', 'ecdbb8', '3e617f', 'cortos'),
}
H='Cabeza'; T='Torax'; P='Pelvis'

def mechon(n, puntos, ancho, material, hueso=H):
    return p.curva(n, puntos, [ancho,ancho*.82,.001], material, hueso)

def cuerno(lado, estilo, cuerno, anillos):
    pts=[]; radios=[]
    for i in range(49):
        u=i/48
        if estilo=='rulos':
            a=math.pi-u*math.tau*.87;radio=.155*(1-.38*u)
            x=lado*(.24+math.cos(a)*radio); y=.055+.025*math.sin(a); z=2.06+math.sin(a)*radio
        elif estilo=='cortos':
            a=math.pi-u*math.tau*.72;radio=.09*(1-.3*u)
            x=lado*(.17+math.cos(a)*radio); y=.035+.025*u; z=2.065+math.sin(a)*radio
        else:
            x=lado*(.13+.20*u); y=.03+.16*u; z=2.10+.22*math.sin(math.pi*u*.85)-.17*u
        pts.append(Vector((x,y,z))); radios.append(.065*(1-u)**.74+.001)
    t.curva('Cuerno_macizo',pts,radios,cuerno,H,14)
    for i in range(3,45,4):
        eje=(pts[i+1]-pts[i-1]).normalized(); normal=eje.cross(Vector((0,1,0))).normalized(); otro=eje.cross(normal)
        puntos=[pts[i]+(normal*math.cos(a*math.tau/20)+otro*math.sin(a*math.tau/20))*(radios[i]+.0015) for a in range(21)]
        p.curva('Estrias_del_cuerno',puntos,.0017,anillos,H)

def cabeza(id, perfil, piel, claro, oscuro, pelo, oro):
    femenina=id in ['tabernera','aldeana']; ancho=.128 if femenina else .14
    # Cráneo afinado hacia el mentón; hocico corto y puente continuo, no una esfera frontal.
    p.loft('Cranio_caprino',[(1.70,.072,.076,-.012),(1.76,.107,.102,-.008),(1.86,ancho,.11,0),(1.96,ancho*.91,.104,.009),(2.05,.095,.079,.019),(2.09,.03,.03,.02)],piel,H,partes=40)
    for lado in [-1,1]:
        suf='Derecho' if lado<0 else 'Izquierdo'
        oreja=p.o('Oreja_lateral',(lado*.195,.003,1.91),(.24,.065,.105),piel,H)
        oreja.rotation_euler.y=lado*.24
        o=p.o('Interior_de_oreja',(lado*.205,-.032,1.912),(.178,.014,.064),p.mat('Interior cálido','a97566'),H)
        o.rotation_euler.y=lado*.24
        for j in range(3):
            mechon('Patilla',[(lado*.10,.04,1.97-j*.07),(lado*.152,-.004,1.91-j*.07),(lado*.12,-.026,1.87-j*.07)],.028,pelo)
        # Esclerótica cálida, párpado grueso y pupila horizontal de cabra.
        x=lado*.067
        p.o('Orbita',(x,-.092,1.921),(.080,.053,.069),piel,H)
        p.o('Ojo',(x,-.119,1.922),(.059,.018,.049),claro,'Parpado'+suf)
        p.o('Iris_ambar',(x,-.131,1.921),(.036,.009,.039),oro,'Parpado'+suf)
        p.o('Pupila_horizontal',(x,-.136,1.921),(.032,.005,.014),oscuro,'Parpado'+suf)
        p.o('Reflejo',(x-.009,-.140,1.933),(.010,.003,.011),claro,'Parpado'+suf)
        p.curva('Parpado_superior',[(x-lado*.032,-.129,1.936),(x,-.134,1.952),(x+lado*.033,-.116,1.943)],.006,oscuro,H)
        p.curva('Ceja',[(x-lado*.034,-.101,1.977),(x,-.122,1.992),(x+lado*.04,-.092,1.978)],[.013,.016,.005],pelo,H)
        p.o('Mejilla',(lado*.064,-.089,1.818),(.115,.10,.111),claro,H)
    p.loft('Puente_y_hocico',[(1.765,.042,.027,-.104),(1.80,.072,.046,-.113),(1.85,.057,.050,-.105),(1.91,.039,.028,-.083),(1.965,.029,.020,-.075)],claro,H,partes=32)
    p.cara('Nariz',[(0,-.163,1.817),(-.036,-.155,1.843),(-.024,-.168,1.856),(.024,-.168,1.856),(.036,-.155,1.843)],oscuro,H)
    for lado in [-1,1]:
        p.curva('Sonrisa',[(0,-.158,1.817),(lado*.012,-.159,1.790),(lado*.043,-.148,1.793),(lado*.062,-.131,1.808)],.0025,oscuro,H)
        cuerno(lado,perfil[-1],p.mat('Cuerno de queratina','6c513b'),p.mat('Anillos','987652'))
    if femenina:
        for lado in [-1,1]:
            for j in range(5):
                z=2.06-j*.074
                mechon('Rizo_lateral',[(lado*.10,.005,z+.045),(lado*.17,.05,z),(lado*.12,.025,z-.067)],.037,pelo)
        for j in range(7):
            x=(j-3)*.027
            mechon('Flequillo',[(x,.0,2.082),(x+.023,-.075,2.052),(x-.014,-.107,2.0)],.026,pelo)
    else:
        largo=.18 if id=='jefe' else .095
        for j in range(7):
            x=(j-3)*.016
            mechon('Barba',[(x,-.083,1.774),(x*.8,-.106,1.72),(x*.3,-.083,1.71-largo*(1-abs(j-3)/7))],.023,claro)
        for j in range(6):
            x=(j-2.5)*.035
            mechon('Mechon_frontal',[(x,.025,2.07),(x+.02,-.014,2.10),(x-.012,-.079,2.055)],.027,pelo)

def bolsillo(x,z,cuero,oro,alto=.19):
    p.caja('Bolsa_de_cuero',(x,-.14,z),(.15,.10,alto),cuero,P)
    p.caja('Solapa',(x,-.197,z+.037),(.154,.016,.10),cuero,P)
    p.o('Broche',(x,-.209,z+.02),(.022,.008,.023),oro,P)

def construir(id,perfil):
    _,c_piel,c_ropa,c_blusa,c_acento,estilo=perfil
    piel=p.mat('Pelaje',c_piel); claro=p.mat('Hocico y lino claro','e9d7b8' if id not in ['jefe','herrero'] else 'e8e0d1')
    oscuro=p.mat('Nariz y pezuñas','322b27'); pelo=p.mat('Cabello','82592e' if id=='tabernera' else c_piel)
    ropa=p.mat('Prenda principal',c_ropa); blusa=p.mat('Camisa',c_blusa); acento=p.mat('Contraste',c_acento)
    cuero=p.mat('Cuero trabajado','694a33'); oro=p.mat('Latón','b18c4e',.55)
    femenina=id in ['tabernera','aldeana']; ancho=.27 if femenina else (.31 if id=='herrero' else .285)
    # Piernas y pies hendidos; se conserva la anatomía caprina de las referencias.
    for lado in [-1,1]:
        suf='Derecho' if lado<0 else 'Izquierdo'; x=lado*.135
        p.curva('Pantorrilla',[(x,0,.51),(x,-.004,.28),(x,-.005,.125)],[.07,.046,.055],piel,'Pierna'+suf)
        for j in range(4):
            mechon('Fleco_de_pierna',[(x+(j-1.5)*.022,-.045,.39),(x+(j-1.5)*.026,-.05,.29),(x+(j-1.5)*.029,-.052,.22)],.018,piel,'Pierna'+suf)
        for mitad in [-1,1]:
            p.loft('Pezuna_hendida',[(.008,.031,.091,-.053),(.045,.037,.092,-.052),(.11,.026,.064,-.033),(.16,.013,.026,-.007)],oscuro,'Pie'+suf,partes=20).location.x=x+mitad*.035
        if not femenina:
            p.curva('Bombacho',[(x,0,.93),(x,.012,.71),(x,-.025,.46)],[.13,.14,.083],p.mat('Pantalón','574638'), 'Muslo'+suf)
            p.tubo('Dobladillo',(x,-.02,.43),(x,-.02,.49),.092,cuero,'Muslo'+suf)
    p.loft('Camisa',[(.94,.18,.12,0),(1.06,.22,.13,0),(1.28,ancho,.14,0),(1.43,ancho,.12,0),(1.50,.19,.10,0)],blusa,T,pliegues=.018)
    p.tubo('Cuello',(0,0,1.47),(0,0,1.70),.092,piel,'Cuello',r2=.087)
    for lado in [-1,1]:
        suf='Derecho' if lado<0 else 'Izquierdo'
        p.curva('Manga_abullonada',[(lado*ancho,0,1.44),(lado*.37,-.014,1.28),(lado*.405,-.025,1.115)],[.105,.098,.068],blusa,'Brazo'+suf)
        p.tubo('Puno_de_manga',(lado*.402,-.025,1.12),(lado*.41,-.03,1.08),.073,blusa,'Brazo'+suf)
        p.curva('Antebrazo',[(lado*.41,-.03,1.09),(lado*.438,-.045,.96),(lado*.455,-.06,.85)],[.063,.051,.035],piel,'Antebrazo'+suf)
        for j in range(3):
            mechon('Pelaje_del_brazo',[(lado*(.42+j*.012),.001,1.08),(lado*(.46+j*.008),-.01,1.02),(lado*(.46+j*.012),-.03,.96)],.018,piel,'Antebrazo'+suf)
        p.mano(lado,piel,oscuro)
        # Dos solapas del cuello de lino, a cada lado del pecho.
        p.cara('Cuello_de_camisa',[(lado*.08,-.09,1.53),(lado*.17,-.105,1.48),(lado*.115,-.154,1.355),(lado*.048,-.133,1.44)],blusa,T)
    if femenina:
        p.loft('Falda_con_pliegues',[(.33,.31,.19,.02),(.36,.32,.195,.02),(.60,.29,.18,0),(.91,.20,.135,0),(1.04,.19,.13,0)],ropa,P,pliegues=.035)
        p.loft('Corpino',[(1.01,.211,.16,0),(1.12,.237,.166,0),(1.31,.285,.17,0),(1.38,.267,.16,0)],ropa,T)
    else:
        for lado in [-1,1]:
            p.cara('Chaleco',[(lado*.035,-.15,1.02),(lado*.205,-.12,1.04),(lado*ancho,-.09,1.43),(lado*.13,-.108,1.50),(lado*.045,-.158,1.30)],ropa,T)
            p.curva('Ribete_del_chaleco',[(lado*.045,-.164,1.30),(lado*.035,-.158,1.03),(lado*.20,-.13,1.04)],.0045,oro,T)
        p.loft('Espalda_del_chaleco',[(1.03,.218,.13,.005),(1.29,ancho,.14,.005),(1.44,ancho,.13,.005)],ropa,T)
    p.loft('Cinturon',[(.975,.207,.145,0),(1.035,.207,.145,0)],cuero,P)
    p.caja('Hebilla',(.012,-.154,1.005),(.086,.025,.067),oro,P)
    p.caja('Interior_hebilla',(.012,-.172,1.005),(.057,.008,.041),cuero,P)
    bolsillo(-.23,.88,cuero,oro)
    if id=='jefe':
        # Sobretúnica larga y esclavina gris, emblema de montaña y cuerda.
        for lado in [-1,1]:
            p.cara('Faldon_granate',[(lado*.028,-.139,.98),(lado*.21,-.13,.98),(lado*.245,-.15,.53),(lado*.034,-.17,.50)],ropa,'Falda'+('Derecho' if lado<0 else 'Izquierdo'))
            p.curva('Bordado',[(lado*.15,-.157,.94),(lado*.185,-.16,.56)],.005,oro,P)
            p.cara('Esclavina',[(0,.035,1.68),(lado*.31,.06,1.53),(lado*.36,-.075,1.40),(lado*.18,-.21,1.43),(0,-.15,1.56)],acento,T)
        p.o('Medallon',(0,-.166,1.557),(.083,.018,.083),oro,T)
        p.curva('Montana_del_medallon',[(-.025,-.178,1.55),(-.005,-.178,1.575),(.006,-.178,1.56),(.02,-.178,1.57),(.033,-.178,1.546)],.004,claro,T)
        for i in range(3):p.anillo('Cuerda_enrollada',(.245,-.11,.85),.04+i*.007,.10+i*.008,cuero,P,.009)
    if id in ['tabernera','herrero','minero','artesano']:
        delantal=acento if id in ['tabernera','artesano'] else ropa
        top=1.01 if id=='tabernera' else 1.38
        p.cara('Delantal', [(-.17,-.159,top),(.17,-.159,top),(.24,-.20,.49),(-.24,-.20,.49)],delantal,P if id=='tabernera' else T)
        p.caja('Bolsillo_del_delantal',(0,-.207,.77),(.225,.018,.145),delantal,P)
        p.curva('Costura_bolsillo',[(-.106,-.221,.83),(-.106,-.221,.70),(.106,-.221,.70),(.106,-.221,.83)],.002,oro,P)
        if id!='tabernera':
            for lado in [-1,1]:p.cinta('Tirante',[(lado*.14,-.17,1.31),(lado*.185,-.14,1.49),(lado*.20,.09,1.46)],.036,cuero,T)
        if id=='tabernera':
            for j in range(3):
                x=-.25+j*.025
                p.anillo('Llave', (x,-.19,.91-j*.024),.009,.011,oro,P,.0025)
                p.tubo('Vastago_llave',(x,-.19,.90-j*.024),(x,-.19,.85-j*.024),.003,oro,P)
    if id in ['herrero','minero','artesano']:
        p.tubo('Mango_de_herramienta',(-.27,-.13,.63),(-.27,-.13,.96),.017,cuero,P)
        if id=='minero':
            p.curva('Pico',[(-.44,-.13,.89),(-.35,-.13,.96),(-.25,-.13,.97),(-.10,-.13,.91)],[.003,.025,.030,.003],p.mat('Hierro','575655',.5),P)
            p.loft('Casco_minero',[(2.02,.17,.14,.01),(2.06,.175,.14,.01),(2.14,.13,.12,.015),(2.19,.01,.015,.02)],p.mat('Casco de cobre','a57842',.45),H)
            p.o('Aro_del_fanal',(0,-.15,2.105),(.104,.025,.10),oro,H)
            p.o('Cristal_del_fanal',(0,-.168,2.105),(.079,.015,.076),p.mat('Vidrio cálido','f2d995'),H)
        else:p.caja('Martillo',(-.27,-.13,.94),(.17,.065,.070),p.mat('Acero','77736c',.5),P)
    if id=='mercader':
        for j in range(4):p.o('Boton',(.044,-.157,1.10+j*.068),(.018,.012,.018),oro,T)
        p.curva('Panuelo',[(-.09,-.135,1.50),(0,-.18,1.43),(.10,-.125,1.51)],.033,acento,T)
        p.cara('Cola_de_panuelo',[(0,-.18,1.45),(.07,-.176,1.39),(.05,-.19,1.26),(-.018,-.185,1.33)],acento,T)
        p.caja('Libro',(.24,-.09,.87),(.11,.1,.23),ropa,P)
        p.caja('Canto_de_hojas',(.24,-.145,.87),(.08,.012,.20),claro,P)
    if id=='aldeana':
        for lado in [-1,1]:
            p.cara('Capa_azul',[(0,.04,1.65),(lado*.25,.06,1.51),(lado*.35,-.09,1.32),(lado*.18,-.20,1.39),(0,-.12,1.54)],acento,T)
        p.cara('Capa_por_la_espalda',[(-.24,.07,1.53),(.24,.07,1.53),(.30,.18,.95),(-.30,.18,.95)],acento,T)
    cabeza(id,perfil,piel,claro,oscuro,pelo,oro)
    # Menor separación cabeza-hombros, como en las láminas; la pose neutra también se adapta.
    for pieza in bpy.context.scene.objects:
        if pieza.type=='MESH' and pieza.get('hueso','') in [H,'ParpadoDerecho','ParpadoIzquierdo']:
            pieza.location.z-=.10

if __name__=='__main__':
    F.mkdir(parents=True,exist_ok=True);M.mkdir(parents=True,exist_ok=True);(F/'referencias').mkdir(exist_ok=True)
    p.F=F;p.M=M;registros=[]
    huesos_originales=p.huesos
    def huesos_caprinos(id=None):
        datos=huesos_originales(id)
        for n in ['Cabeza','ParpadoDerecho','ParpadoIzquierdo']:
            a,b,padre=datos[n];datos[n]=(Vector(a)-Vector((0,0,.10)),Vector(b)-Vector((0,0,.10)),padre)
        a,b,padre=datos['Cuello'];datos['Cuello']=(a,Vector(b)-Vector((0,0,.10)),padre)
        return datos
    p.huesos=huesos_caprinos
    bpy.context.preferences.filepaths.save_version=0
    for id,perfil in PERFILES.items():
        bpy.ops.wm.read_factory_settings(use_empty=True)
        shutil.copyfile(REFERENCIAS/perfil[0],F/'referencias'/(id+'.png'))
        construir(id,perfil);registro=p.exportar(id);registro['referencia']=perfil[0];registros.append(registro)
        (M/(id+'.tscn')).write_text('[gd_scene format=3]\n[ext_resource type="Script" path="res://personajes/figura_habitante.gd" id="figura"]\n[ext_resource type="PackedScene" path="res://personajes/modelos/caprinos/'+id+'.glb" id="visual"]\n[node name="Figura" type="Node3D"]\nscript = ExtResource("figura")\n[node name="Visual" parent="." instance=ExtResource("visual")]\n',encoding='utf-8')
    (F/'procedencia.json').write_text(json.dumps({'origen':'Láminas locales aprobadas por el creador; geometría original editable','modelos':registros},ensure_ascii=False,indent=2),encoding='utf-8')
    print('CAPRINOS_LISTOS',json.dumps(registros,ensure_ascii=False),flush=True)
