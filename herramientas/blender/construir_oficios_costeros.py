"""Oficios costeros por sus láminas específicas; reutiliza anatomía y rig de habitantes."""
import bpy, math, sys, json, shutil
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
import construir_habitantes_junco as base
import preparar_habitantes_animados as rig
from taller_costero import color
R=Path(__file__).resolve().parents[2]
F=R/'arte_fuente/oficios_costeros';M=R/'personajes/modelos/habitantes/oficios'
REF=F/'referencias'
if not (REF/'indice.json').exists():
    REF.mkdir(parents=True,exist_ok=True)
    recibidos=R.parent/'OficiosCosteros'
    for id in ['mercader','herrero']:shutil.copy2(recibidos/(id+'.png'),REF/(id+'.png'))
    shutil.copy2(recibidos/'referencias.json',REF/'indice.json')
base.FUENTE=F;base.MODELOS=M;base.REFERENCIAS=REF
F.mkdir(parents=True,exist_ok=True);M.mkdir(parents=True,exist_ok=True)


def recolor(m,hex):
    m.diffuse_color=(*color(hex),1)
    m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=m.diffuse_color

def mat(n,hex,metal=0):return base.material(n,color(hex),metal)

def banda(n,puntos,ancho,material):
    v=[]
    for x,y,z in puntos:v.extend([(x-ancho/2,y,z),(x+ancho/2,y,z)])
    return base.superficie(n,v,[(i*2,i*2+1,i*2+3,i*2+2) for i in range(len(puntos)-1)],material,.015)

def cinturon(ancho,cuero,laton):
    base.aro('Cinturon_de_oficio',(0,0,.92),.25,.032,cuero,(ancho,.88,1))
    base.curva('Hebilla',[(.025,-.237,.89),(.11,-.237,.89),(.11,-.237,.96),(.025,-.237,.96),(.025,-.237,.89)],.010,laton)
    base.tubo('Pasador',(.04,-.25,.927),(.10,-.25,.927),.006,laton)

def camisa():
    for z in [1.20,1.26,1.32]:
        for x in [-.055,.055]:base.aro('Ojal',(x,-.184,z),.017,.005,base.laton,rot=(math.pi/2,0,0))
        base.tubo('Lazada',(-.055,-.205,z),(.055,-.205,z),.009,base.cuero)

def mercader(ancho,alto):
    oliva=mat('Abrigo oliva','555b3d');ribete=mat('Ribete del abrigo','ad8b4f');ocre=mat('Faja mostaza','c29a49');papel=mat('Mapas enrollados','dfcaa1')
    recolor(base.azul_oscuro,'64503d');recolor(base.gris_oscuro,'594936')
    for o in bpy.context.scene.objects:
        if o.type=='MESH' and o.name.startswith('Manga') and not o.name.startswith('Manga_remangada'):
            o.data.materials.clear();o.data.materials.append(oliva)
    anterior=base.crema;base.crema=ribete
    base.prenda_abierta('Abrigo_mercader',[(.48,.33*ancho,.235),(.88,.30*ancho,.22),(1.20,.285*ancho,.20),(alto-.44,.26*ancho,.17)],oliva)
    base.crema=anterior
    for lado in [-1,1]:
        banda('Solapa',[(lado*.07,-.18,alto-.40),(lado*.16,-.219,1.29),(lado*.12,-.23,1.18)],.11,oliva)
        base.curva('Costura_solapa',[(lado*.04,-.201,alto-.40),(lado*.20,-.235,1.29),(lado*.14,-.24,1.18)],.006,ribete)
        for z in [.70,.86,1.02,1.18]:base.ovalo('Boton_de_abrigo',(lado*.19,-.222,z),(.038,.02,.038),base.laton)
        banda('Bolsillo_de_abrigo',[(lado*.27,-.192,.78),(lado*.29,-.208,.70)],.12,oliva)
        base.curva('Costura_bolsillo',[(lado*.21,-.215,.76),(lado*.33,-.215,.76)],.005,ribete)
    for z in [.885,.92,.95]:base.aro('Faja',(0,0,z),.255,.025,ocre,(ancho,.86,1))
    banda('Caida_de_faja',[(.19,-.24,.93),(.25,-.255,.80),(.24,-.27,.62)],.16,ocre)
    for i in range(8):base.tubo('Fleco',(.17+i*.02,-.278,.64),(.17+i*.02,-.278,.575+(i%2)*.015),.005,ocre)
    cinturon(ancho,base.cuero,base.laton);camisa()
    base.ovalo('Bolsa_del_mercader',(-.24,-.22,.81),(.17,.12,.24),base.cuero)
    base.ovalo('Solapa_de_bolsa',(-.24,-.282,.85),(.16,.035,.13),base.cuero)
    base.ovalo('Broche_concha',(-.24,-.306,.85),(.048,.017,.052),base.laton)
    for x,z in [(.29,.99),(.33,.82)]:
        base.tubo('Mapa_enrollado',(x,-.21,z-.14),(x,-.21,z+.14),.035,papel)
        for dz in [-.07,.07]:base.aro('Cinta_de_mapa',(x,-.21,z+dz),.037,.007,base.cuero)
        base.aro('Borde_del_rollo',(x,-.21,z+.145),.029,.004,base.crema)

def herrero(ancho,alto):
    cuero=mat('Cuero oscuro de trabajo','493d32');costura=mat('Costura ocre','aa8553');hierro=mat('Hierro mate','65656a',.45);madera=mat('Mangos de herramienta','997044');trapo=mat('Trapo crudo','c4b69b')
    recolor(base.azul_oscuro,'414147');recolor(base.gris_oscuro,'4a4949')
    camisa()
    base.prenda_abierta('Delantal_inferior',[(.49,.34*ancho,.24),(.72,.30*ancho,.23),(.95,.27*ancho,.22)],cuero)
    banda('Peto_delantal',[(0,-.225,.90),(0,-.205,1.14),(0,-.185,1.29)],.38*ancho,cuero)
    for lado in [-1,1]:
        banda('Tirante_de_cuero',[(lado*.18*ancho,-.196,1.22),(lado*.22*ancho,-.14,alto-.39),(lado*.23*ancho,.12,alto-.42)],.068,cuero)
        for z in [1.24,1.34]:base.ovalo('Remache_tirante',(lado*.19*ancho,-.215,z),(.025,.016,.026),base.laton)
        base.curva('Costura_delantal',[(lado*.21*ancho,-.23,1.27),(lado*.23*ancho,-.254,.95),(lado*.32*ancho,-.263,.51)],.004,costura)
    banda('Bolsillo_del_peto',[(0,-.23,1.05),(0,-.217,1.17)],.25,cuero)
    banda('Bolsillo_inferior',[(.05,-.25,.56),(.05,-.25,.77)],.25,cuero)
    for x in [-.075,.175]:
        for z in [.575,.76]:base.ovalo('Remache_bolsillo',(x,-.267,z),(.021,.012,.021),base.laton)
    cinturon(ancho,base.cuero,base.laton)
    for x,z in [(-.18,1.00),(-.235,.98),(-.285,.95)]:
        base.tubo('Cincel',(x,-.27,z-.15),(x,-.27,z+.075),.016,hierro)
        base.ovalo('Cabeza_de_cincel',(x,-.27,z+.08),(.05,.045,.025),hierro)
    banda('Portaherramientas',[(-.23,-.28,.78),(-.23,-.27,.88)],.19,base.cuero)
    base.tubo('Mango_de_martillo',(.32,-.235,.65),(.32,-.235,.95),.025,madera)
    base.ovalo('Cabeza_de_martillo',(.32,-.235,.98),(.14,.075,.075),hierro)
    for z in [.76,.87]:base.aro('Presilla_de_martillo',(.32,-.235,z),.031,.008,base.cuero)
    for i in range(3):
        banda('Trapo_colgante',[(-.33+i*.035,-.23,.94),(-.35+i*.035,-.27,.82),(-.37+i*.035,-.29,.66+(i%2)*.04)],.055,trapo)

bpy.context.preferences.filepaths.save_version=0
registros=[]
for id,ancho,alto,vestir in [('mercader',1.06,1.85,mercader),('herrero',1.18,1.88,herrero)]:
    registro=base.crear(id,ancho,alto,id,vestir)
    registro['estado']='Adaptación original por referencia específica; presencia ambiental, servicios pendientes'
    registros.append(registro)
(F/'procedencia.json').write_text(json.dumps({'archivo_del_creador':'Emblema_Imagenes_Desde_2026-10-05_Completo.zip','modelos':registros},ensure_ascii=False,indent=2),encoding='utf-8')
rig.guardar_registros([rig.construir(id,('oficios_costeros',alto,ancho,alto-.18,False)) for id,ancho,alto in [('mercader',1.06,1.85),('herrero',1.18,1.88)]])
print('OFICIOS_COSTEROS_OK',flush=True)
