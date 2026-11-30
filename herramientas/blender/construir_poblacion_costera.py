"""Adaptaciones originales de cinco láminas costeras; asignación de oficios provisional."""
import bpy, math, json, shutil, sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from taller_costero import *
R=Path(__file__).resolve().parents[2]
F=R/'arte_fuente/poblacion_costera';M=R/'personajes/modelos/habitantes/costeros'
REF=F/'referencias'
manifesto=F/'procedencia.json'
if not manifesto.exists():
    REF=R.parent/'PoblacionYFauna/Referencias'
    indice=json.loads((REF/'indice.json').read_text(encoding='utf-8'))
else:indice=json.loads(manifesto.read_text(encoding='utf-8'))['modelos']

def prenda(nombre,aros,mat,abierta=False):
    n=24;v=[]
    for z,rx,ry in aros:
        for j in range(n+1):
            a=(.36+(math.tau-.72)*j/n) if abierta else math.tau*j/n
            v.append((rx*math.sin(a),-ry*math.cos(a),z))
    f=[]
    for i in range(len(aros)-1):
        for j in range(n):f.append((i*(n+1)+j,i*(n+1)+j+1,(i+1)*(n+1)+j+1,(i+1)*(n+1)+j))
    o=superficie(nombre,v,f,mat)
    mod=o.modifiers.new('Tela con espesor','SOLIDIFY');mod.thickness=.014
    activar(o);bpy.ops.object.modifier_apply(modifier=mod.name)
    return o

def construir(id):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version=0
    lider=id=='lider_albor';fem=id=='salvia';anciano=id=='anciano';gris=id=='civil_gris'
    ancho=.24 if fem else .30 if lider else .34
    blanco=material('Plumaje marfil','e4e0d4');grispl=material('Plumas grises','666974' if gris else '999da2')
    negro=material('Contornos suaves','3d3a3c');ojo_m=material('Iris castaño','805c36')
    pico=material('Pico y patas','ce9f43');claro=material('Camisa y ribetes','ded2b4')
    teja=material('Tela principal','56826f' if fem else '24666a' if lider else 'a1613e' if gris or anciano else 'b78b38')
    pantalon=material('Pantalon','355957' if fem else '41434a' if lider or gris else '845345' if id=='mostaza' else 'b4a892')
    cuero=material('Cinturon','624336');oro=material('Hebillas y botones','b99b54',.25)
    azul=material('Chaleco azul','354451');gema=material('Broche aguamarina','4b9e9f',.15)
    # Las proporciones y prendas cambian por lámina; no son recolores del mismo aldeano.
    ovalo('Torso',(0,0,1.02),(ancho*1.75,.33,.61),claro if lider or id=='mostaza' else teja)
    for s in [-1,1]:
        x=s*ancho*.48
        tubo('Pantalon',(x,0,.75),(x,-.005,.29),.075 if fem else .095,pantalon,.065)
        tubo('Bota emplumada',(x,0,.29),(x,-.015,.115),.039,pico,.035)
        ovalo('Pie palmado',(x,-.075,.075),(.17,.29,.085),pico)
        for j in [-1,0,1]:
            curva('Dedo palmado',[(x,-.03,.075),(x+j*.053,-.17,.055),(x+j*.066,-.23,.045)],[.026,.020,.008],pico)
            ovalo('Uña',(x+j*.066,-.228,.047),(.025,.045,.017),cuero)
        if not fem:tubo('Dobladillo',(x,0,.30),(x,0,.35),.080,claro,.083)
        hombro=(s*ancho*.80,0,1.21);codo=(s*(ancho+.045),-.005,.98);mano=(s*(ancho+.055),-.025,.70)
        tubo('Brazo',hombro,codo,.090,claro if lider or id=='mostaza' else grispl,.065)
        tubo('Antebrazo',codo,mano,.065,grispl,.048)
        if lider or id=='mostaza':tubo('Manga doblada',codo,(codo[0],codo[1],codo[2]+.07),.077,claro)
        for j in range(5):
            z=.99-j*.052
            lamina('Pluma de ala',(s*(ancho+.06),-.04,z),(s*(ancho+.11),-.06,z-.16),.04,grispl)
        ovalo('Palma',mano,(.12,.085,.17),grispl)
        for j in range(3):
            a=(mano[0]+s*(j-1)*.028,-.05,.69);b=(a[0]+s*.008,-.065,.60+abs(j-1)*.02)
            tubo('Dedo',a,b,.015,grispl,.010)
        tubo('Pulgar',(mano[0]-s*.05,-.04,.72),(mano[0]-s*.075,-.085,.66),.020,grispl,.013)
    cuello=1.41 if fem else 1.40
    ovalo('Cuello',(0,0,cuello),(.20 if fem else .26,.23,.45),blanco if not gris else grispl)
    alto=1.68 if fem else 1.69 if lider else 1.63
    ovalo('Cabeza',(0,-.015,alto),(.25 if fem else .285,.29,.31),blanco if not gris else grispl)
    ovalo('Mascara facial',(0,-.09,alto-.015),(.24,.24,.22),blanco)
    curva('Pico superior',[(0,-.15,alto-.04),(0,-.26,alto-.035),(0,-.35,alto-.06),(0,-.38,alto-.10)],[.073,.066,.051,.025],pico, lados=14)
    ovalo('Mandibula',(0,-.265,alto-.10),(.11,.22,.045),pico)
    curva('Linea del pico',[(-.055,-.19,alto-.09),(0,-.36,alto-.098),(.055,-.19,alto-.09)],.004,cuero)
    for s in [-1,1]:
        ovalo('Parpado',(s*.097,-.118,alto+.035),(.091,.046,.096),grispl)
        ovalo('Esclerotica',(s*.100,-.139,alto+.035),(.071,.032,.074),blanco)
        ovalo('Iris',(s*.100,-.153,alto+.035),(.041,.020,.055),ojo_m)
        ovalo('Pupila',(s*.100,-.163,alto+.035),(.022,.009,.038),negro)
        ovalo('Reflejo',(s*.095,-.168,alto+.047),(.010,.006,.013),blanco)
        curva('Ceja',[(s*.064,-.134,alto+.10),(s*.10,-.139,alto+.112),(s*.135,-.117,alto+.10)],[.012,.016,.010],grispl if not anciano else blanco)
        ovalo('Narina',(s*.041,-.245,alto-.012),(.009,.025,.010),cuero)
        for j in range(5):
            lamina('Pluma de mejilla',(s*.10,-.01,alto+.04-j*.035),(s*(.16+j*.007),.025,alto-.05-j*.035),.030,blanco if not gris else grispl)
    for j in range(4):
        for s in [-1,1]:lamina('Garganta',(s*.04,-.111,1.46-j*.04),(s*.07,-.14,1.37-j*.04),.038,blanco)
    if fem:
        prenda('Vestido salvia',[(.35,.25,.18),(.63,.21,.17),(.94,.18,.17),(1.19,.20,.17)],teja)
        prenda('Banda del bajo',[(.35,.254,.185),(.38,.253,.184)],claro)
        prenda('Faja',[(.90,.19,.18),(.94,.19,.18)],claro)
        curva('Cruce del vestido',[(-.16,-.153,1.18),(.04,-.183,1.01),(.14,-.18,.96)],.009,claro)
        lamina('Colgante',(0,-.15,1.30),(0,-.19,1.24),.028,gema)
    elif lider:
        prenda('Abrigo largo abierto',[(.53,.26,.21),(.82,.25,.21),(1.13,.275,.20),(1.28,.26,.18)],teja,True)
        for s in [-1,1]:
            curva('Ribete dorado',[(s*.09,-.19,.53),(s*.09,-.19,.88),(s*.10,-.18,1.15),(s*.095,-.16,1.28)],.010,oro)
        prenda('Manto corto',[(1.09,.34,.25),(1.28,.32,.21),(1.37,.17,.16)],claro,True)
        for s in [-1,1]:
            for j in range(4):lamina('Bordado del manto',(s*(.14+j*.037),-.19,1.26),(s*(.15+j*.04),-.224,1.16),.013,teja)
        ovalo('Broche de plata',(0,-.18,1.34),(.087,.025,.096),oro)
        ovalo('Gema del broche',(0,-.198,1.34),(.052,.018,.069),gema)
        curva('Cadena',[(-.09,-.17,1.31),(0,-.22,1.28),(.09,-.17,1.31)],.006,oro)
    else:
        prenda('Túnica' if gris else 'Chaleco abierto',[(.78,ancho*.95,.205),(1.02,ancho,.205),(1.26,ancho*.88,.18)],teja if not anciano else azul,not gris)
        prenda('Faja de cintura',[(.76,ancho,.215),(.84,ancho,.215)],cuero)
        if gris:ovalo('Hebilla',(0,-.225,.805),(.075,.025,.060),oro, liso=False)
        else:
            for z in [.91,1.02,1.13]:ovalo('Botón',(-.11,-.199,z),(.026,.018,.026),oro)
            for s in [-1,1]:ovalo('Bolsillo',(s*.19,-.183,.89),(.11,.032,.047),teja if not anciano else azul)
        if anciano:
            for s in [-1,1]:
                for j in range(3):lamina('Barba de plumas',(s*.10,-.10,1.54-j*.025),(s*.09,-.16,1.45-j*.025),.033,blanco)
    # Unir por material mantiene cada prenda editable sin cientos de dibujados por vecino.
    grupos={}
    for o in list(bpy.context.scene.objects):
        if o.type=='MESH':grupos.setdefault(o.data.materials[0].name,[]).append(o)
    for nombre,objetos in grupos.items():
        activar(objetos[0])
        for o in objetos:o.select_set(True)
        bpy.ops.object.join();bpy.context.object.name=nombre
    return rig_y_exportar(id,F,M,{},REF/(id+'.png'))

resultados=[]
(F/'referencias').mkdir(parents=True,exist_ok=True)
for id in ['lider_albor','anciano','salvia','civil_gris','mostaza']:
    datos=construir(id)
    if (REF/(id+'.png')).resolve()!=(F/'referencias'/(id+'.png')).resolve():shutil.copy2(REF/(id+'.png'),F/'referencias'/(id+'.png'))
    origen=next(r for r in indice if r['id']==id)
    datos.update({k:origen[k] for k in ['original','sha256']});datos['estado']='Adaptación 3D nueva para revisión; oficios civiles provisionales, sin nombres nuevos'
    resultados.append(datos)
(F/'procedencia.json').write_text(json.dumps({'archivo_del_creador':'Emblema_Imagenes_Desde_2026-10-05_Completo.zip','modelos':resultados},ensure_ascii=False,indent=2),encoding='utf-8')
