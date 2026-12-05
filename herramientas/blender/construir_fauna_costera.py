"""Adaptaciones originales por las láminas del creador; no agrega apariciones al mundo."""
import bpy, math, json, shutil, sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from taller_costero import *
from refinar_fauna_costera import refinar

RAIZ=Path(__file__).resolve().parents[2]
FUENTE=RAIZ/'arte_fuente/fauna_costera'
MODELOS=RAIZ/'fauna/modelos/aprobados'
REFS=FUENTE/'referencias'
manifesto=FUENTE/'procedencia.json'
if not manifesto.exists():
    REFS=RAIZ.parent/'PoblacionYFauna/Referencias'
    indice=json.loads((REFS/'indice.json').read_text(encoding='utf-8'))
else:indice=json.loads(manifesto.read_text(encoding='utf-8'))['modelos']

def iniciar():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version=0
    global huesos,arena,oscuro,crema,iris
    huesos={'Raiz':((0,0,0),(0,0,.1),None),'Cuerpo':((0,0,.5),(0,0,.8),'Raiz')}
    arena=material('Piel ocre','b17b42');oscuro=material('Contorno y garras','343337')
    crema=material('Marfil costero','e6d3a2');iris=material('Ojos ambar','b37626')

def hueso(n,a,b,p='Cuerpo'):huesos[n]=(a,b,p)

def pata(sufijo,hip,knee,ankle,toe,grosor,mat,pie_mat,casco=False):
    hueso('Muslo'+sufijo,hip,knee)
    hueso('Pierna'+sufijo,knee,ankle,'Muslo'+sufijo)
    hueso('Pie'+sufijo,ankle,toe,'Pierna'+sufijo)
    tubo('Segmento superior',hip,knee,grosor,mat,grosor*.7,'Muslo'+sufijo)
    ovalo('Articulacion',knee,(grosor*1.5,)*3,mat,'Pierna'+sufijo)
    tubo('Cana',knee,ankle,grosor*.55,pie_mat,grosor*.40,'Pierna'+sufijo)
    if casco:
        for s in [-1,1]:ovalo('Pezuna partida',(toe[0]+s*.025,toe[1],.07),(.045,.15,.13),oscuro,'Pie'+sufijo)
    else:
        ovalo('Pie',toe,(grosor*1.7,grosor*2.3,.13),pie_mat,'Pie'+sufijo)
        for s in [-1,0,1]:curva('Garra',[(toe[0]+s*grosor*.4,toe[1]-.03,.08),(toe[0]+s*grosor*.4,toe[1]-.15,.06),(toe[0]+s*grosor*.4,toe[1]-.20,.02)],[grosor*.14,grosor*.10,.002],oscuro,'Pie'+sufijo)

def uscita():
    iniciar();piel=material('Pelaje dorado','c98f45');claro=material('Franja crema','ead6ae')
    azul=material('Membrana azul gris','86b0b7');cuerno=material('Cuernos anillados','62513e')
    tronco=ovalo('Cuerpo esbelto',(0,.05,.83),(.46,1.05,.53),piel,'Cuerpo')
    tronco.data.materials.append(claro)
    for f in tronco.data.polygons:
        if f.center.z<-.09:f.material_index=1
    ovalo('Grupa',(0,.38,.85),(.48,.45,.51),piel,'Cuerpo')
    curva('Cuello ascendente',[(0,-.37,.85),(0,-.52,1.13),(0,-.60,1.42)],[.15,.11,.10],piel,'Cuerpo',14)
    ovalo('Garganta clara',(0,-.60,1.18),(.18,.12,.48),claro,'Cuerpo')
    hueso('Cabeza',(0,-.60,1.40),(0,-.88,1.52))
    ovalo('Craneo',(0,-.65,1.47),(.25,.30,.34),piel,'Cabeza')
    ovalo('Hocico afinado',(0,-.85,1.42),(.17,.28,.16),claro,'Cabeza')
    ovalo('Nariz',(0,-.98,1.43),(.12,.07,.085),oscuro,'Cabeza')
    ovalo('Lista frontal',(0,-.79,1.53),(.045,.05,.24),claro,'Cabeza')
    for s in [-1,1]:
        ojo((s*.112,-.76,1.52),.078,claro,iris,oscuro,lado=s)
        raiz=(s*.11,-.59,1.55)
        cont=[(s*.25,-.61,1.62),(s*.49,-.50,1.54),(s*.44,-.53,1.39),(s*.25,-.60,1.40)]
        aleta('Oreja de membrana',raiz,cont,azul,'Cabeza')
        for p in cont:curva('Radio de oreja',[raiz,p],[.008,.003],claro,'Cabeza',6)
        curva('Borde de oreja',cont+[cont[0]],[.008]*5,piel,'Cabeza',6)
        pts=[(s*.08,-.58,1.60),(s*.11,-.50,1.79),(s*.13,-.36,1.82),(s*.15,-.28,1.78)]
        curva('Cuerno corto curvado',pts,[.055,.047,.028,.003],cuerno,'Cabeza',12)
        for i in range(4):
            t=i/5;z=1.64+t*.13
            tubo('Anillo de cuerno',(s*(.085+t*.02),-.56+t*.10,z),(s*(.085+t*.02),-.55+t*.10,z+.014),.052-i*.004,oscuro,hueso='Cabeza')
    hueso('Cola',(0,.51,.90),(0,.82,1.0))
    curva('Cola corta',[(0,.48,.9),(0,.71,.98),(0,.85,1.00)],[.06,.04,.01],piel,'Cola')
    raiz=(0,.72,1.0);cont=[(-.15,.87,1.05),(-.18,1.01,1.0),(0,1.07,.84),(.18,1.01,1.0),(.15,.87,1.05)]
    aleta('Abanico caudal',raiz,cont,azul,'Cola')
    for p in cont:curva('Radio caudal',[raiz,p],[.009,.002],claro,'Cola',6)
    for s in [-1,1]:
        for frente,y in [(True,-.34),(False,.39)]:
            sf=('D' if frente else 'T')+('D' if s<0 else 'I')
            pata(sf,(s*.16,y,.86),(s*.17,y+(.03 if frente else .15),.46),(s*.17,y-.01,.16),(s*.17,y-.07,.055),.075,piel,oscuro,True)

def escarion():
    iniciar();piel=material('Piel terrosa','a17b4f');claro=material('Vientre del escarion','c6ad77')
    placas=[material('Placa '+str(i),h) for i,h in enumerate(['af7b43','c79b59','8d6b47','b78b51','d0a55d'])]
    ovalo('Caparazon organico',(0,.03,.64),(.98,1.43,.82),piel,'Cuerpo')
    ovalo('Vientre',(0,-.08,.42),(.79,1.22,.40),claro,'Cuerpo')
    hueso('Cabeza',(0,-.60,.65),(0,-1.0,.68))
    ovalo('Cabeza ancha',(0,-.84,.62),(.46,.53,.35),piel,'Cabeza')
    ovalo('Quijada',(0,-.98,.52),(.38,.32,.15),claro,'Cabeza')
    ovalo('Hocico',(0,-1.06,.64),(.34,.24,.20),claro,'Cabeza')
    for s in [-1,1]:
        ojo((s*.18,-.96,.72),.08,piel,iris,oscuro,lado=s)
        ovalo('Narina',(s*.09,-1.17,.67),(.035,.012,.022),oscuro,'Cabeza')
        for frente,y in [(True,-.40),(False,.43)]:
            sf=('D' if frente else 'T')+('D' if s<0 else 'I')
            pata(sf,(s*.31,y,.65),(s*.48,y-.02,.35),(s*.45,y-.12,.13),(s*.47,y-.21,.07),.17,piel,claro)
    for fila in range(7):
        y=-.56+fila*.205
        for col in range(-2,3):
            a=col*.51;x=math.sin(a)*.48;z=.64+math.cos(a)*.39
            p=placa('Escama solapada',(x,y+(fila%2)*.04,z),.34,.37,.10,placas[(fila+col)%5])
            p.rotation_euler.y=a
    for y in [-.85,-.68]:
        placa('Placa cefalica',(0,y,.82),.29,.30,.06,placas[1],'Cabeza')
    cola=[(0,.58,.59),(.07,.97,.39),(.20,1.37,.26),(.37,1.75,.24),(.43,1.99,.33)]
    hueso('Cola',cola[0],cola[2]);hueso('ColaPunta',cola[2],cola[-1],'Cola')
    curva('Cola fuerte',cola,[.22,.17,.12,.065,.003],piel,'Cola',14)
    for i in range(10):
        t=i/10;y=.69+t*1.25;x=.43*t*t;z=.52-.24*math.sin(t*math.pi*.8)
        placa('Anillo de cola',(x,y,z+.05),.39*(1-t)+.06,.26*(1-t)+.08,.065,placas[i%5],'Cola' if t<.55 else 'ColaPunta')

def desgarracarnes():
    iniciar();piel=material('Piel de rapaz','876444');marfil=material('Plumas crema','d9c79c')
    tonos=[material('Pluma '+str(i),h) for i,h in enumerate(['443b33','70503a','a46e3c','c19b65','ddd0ac'])]
    pico=material('Pico y garras','34383a');ovalo('Tronco rapaz',(0,.15,.93),(.68,1.24,.72),piel,'Cuerpo')
    ovalo('Pecho fuerte',(0,-.42,1.04),(.63,.58,.91),marfil,'Cuerpo')
    ovalo('Cuello plumoso',(0,-.61,1.38),(.40,.44,.73),piel,'Cuerpo')
    hueso('Cabeza',(0,-.63,1.50),(0,-.90,1.67))
    ovalo('Craneo de rapaz',(0,-.71,1.65),(.36,.45,.39),marfil,'Cabeza')
    curva('Pico ganchudo',[(0,-.91,1.67),(0,-1.10,1.62),(0,-1.18,1.48)],[.11,.09,.002],pico,'Cabeza',14)
    for s in [-1,1]:
        ojo((s*.15,-.88,1.71),.10,marfil,iris,pico,lado=s)
        curva('Ceja de rapaz',[(s*.08,-.91,1.78),(s*.16,-.89,1.79),(s*.22,-.79,1.78)],[.02,.035,.003],tonos[0],'Cabeza')
        for frente,y in [(True,-.39),(False,.54)]:
            sf=('D' if frente else 'T')+('D' if s<0 else 'I')
            pata(sf,(s*.25,y,.94),(s*.30,y+.04,.47),(s*.30,y-.02,.15),(s*.30,y-.17,.06),.12,piel,piel)
    for fila in range(7):
        y=-.67+fila*.22;z=1.55-max(0,fila-1)*.10
        for col in range(-2,3):
            x=col*.13;caida=abs(col)*.12
            lamina('Pluma del manto',(x,y,z-caida),(x*1.15,y+.35,z+.03-caida),.11,tonos[(fila+col)%4],'Cuerpo')
    for s in [-1,1]:
        for i in range(6):
            y=-.35+i*.16
            lamina('Pluma lateral',(s*.27,y,1.2),(s*.42,y+.28,.82),.11,tonos[(i+2)%5],'Cuerpo')
        for i in range(6):
            lamina('Collar frontal',(s*.12,-.71,1.43-i*.09),(s*.19,-.71,1.23-i*.09),.09,marfil,'Cuerpo')
    for i in range(5):lamina('Cresta de nuca',((i-2)*.065,-.66,1.80),((i-2)*.10,-.37,1.96-abs(i-2)*.04),.08,tonos[i%4],'Cabeza')
    hueso('Cola',(0,.68,.97),(0,1.36,1.01))
    curva('Base de cola',[(0,.62,.96),(0,1.15,1.0)],[.16,.04],piel,'Cola')
    for i in range(9):
        x=(i-4)*.045
        lamina('Pluma caudal',(x,.78,.98),(x*2.6,1.69+(.22 if i%2 else 0),1.09+(4-abs(i-4))*.045),.10,tonos[i%5],'Cola')

def krabchio():
    iniciar();azul=material('Caparazon gris azulado','7f9eaa');marfil=material('Mineral arena','ddc79c')
    naranja=material('Bordes de placas','be8b46');gris=material('Sombra de articulaciones','72634c')
    rosa=material('Cristal rosado','d9909f');celeste=material('Cristal celeste','95bfd6');blanco=material('Cristal blanco mineral','eee4c7')
    ovalo('Abdomen bajo',(0,.02,.40),(1.25,.93,.49),marfil,'Cuerpo',False)
    ovalo('Caparazon ancho',(0,.03,.57),(1.36,1.07,.35),azul,'Cuerpo',False)
    for i in range(22):
        a=math.tau*i/22
        placa('Borde lobulado',(.65*math.sin(a),.51*math.cos(a),.56),.18,.18,.035,naranja,giro=-a)
    hueso('Cabeza',(0,-.40,.54),(0,-.64,.75))
    for s in [-1,1]:
        tubo('Pedunculo ocular',(s*.13,-.43,.57),(s*.15,-.66,.82),.035,naranja,hueso='Cabeza')
        ovalo('Ojo negro',(s*.15,-.67,.84),(.10,.09,.13),oscuro,'Cabeza')
        ovalo('Brillo ocular',(s*.14,-.707,.866),(.024,.012,.032),blanco,'Cabeza')
        for i in range(3):
            sf=('D' if s<0 else 'I')+str(i)
            hip=(s*.48,-.28+i*.31,.46);knee=(s*.81,-.29+i*.36,.63);ankle=(s*1.03,-.31+i*.43,.20);toe=(s*1.13,-.40+i*.46,.04)
            pata(sf,hip,knee,ankle,toe,.13,naranja,gris)
            for a,b,n in [(hip,knee,'Muslo'),(knee,ankle,'Pierna')]:
                mid=Vector(a).lerp(Vector(b),.48)
                ovalo('Armadura segmentada',mid,(.22,.29,.27),azul,n+sf,False)
        h='PinzaDerecha' if s<0 else 'PinzaIzquierda'
        a=(s*.45,-.34,.45);b=(s*.67,-.78,.47);c=(s*.71,-1.02,.36)
        hueso(h,a,b);tubo('Brazo de pinza',a,b,.13,naranja,hueso=h)
        grande=s<0;ancho=.47 if grande else .29
        ovalo('Palma trituradora' if grande else 'Palma excavadora',c,(ancho,.45,.39 if grande else .25),azul,h,False)
        for rama in [-1,1]:
            inicio=(c[0]+rama*ancho*.26,c[1]-.08,c[2])
            fin=(c[0]+rama*.04,c[1]-.60,c[2]-.03)
            curva('Dedo de pinza',[inicio,(c[0]+rama*ancho*.48,c[1]-.30,c[2]-.03),fin],[ancho*.23,ancho*.19,.003],marfil,h,12)
            for k in range(4):ovalo('Diente de pinza',(c[0]+rama*(ancho*.22-k*.008),c[1]-.23-k*.065,c[2]),(.047,.047,.06),naranja,h)
    # Lado anatómico izquierdo: grandes prismas de terminación recta. Nunca se espeja.
    for i,(x,y,z,r,h,mat) in enumerate([(.30,.24,.64,.16,.77,rosa),(.49,.12,.65,.14,.58,celeste),(.14,.27,.68,.13,.51,celeste),(.47,.42,.61,.14,.40,blanco),(.58,.37,.59,.10,.31,rosa),(-.30,.25,.67,.065,.13,rosa),(-.48,.13,.61,.055,.09,celeste)]):
        verts=[];n=6
        for altura,factor in [(0,1),(.87*h,1),(h,.75)]:
            for j in range(n):
                a=math.tau*j/n;verts.append((x+math.cos(a)*r*factor,y+math.sin(a)*r*factor,z+altura))
        faces=[]
        for fila in range(2):
            for j in range(n):faces.append((fila*n+j,fila*n+(j+1)%n,(fila+1)*n+(j+1)%n,(fila+1)*n+j))
        faces.append(tuple(2*n+j for j in range(n)))
        superficie('Prisma mineral',verts,faces,mat,'Cuerpo',False)
        for j in range(6):
            a=math.tau*j/6;ovalo('Deposito mineral',(x+math.cos(a)*r,y+math.sin(a)*r,z),(.085,.075,.065),marfil,'Cuerpo',False)

argumentos=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
seleccion=set(argumentos[argumentos.index('--solo')+1].split(',')) if '--solo' in argumentos else None
anteriores={r['id']:r for r in indice}
registros=[]
for id,crear in [('uscita',uscita),('escarion',escarion),('krabchio',krabchio),('desgarracarnes',desgarracarnes)]:
    if seleccion is not None and id not in seleccion:
        registros.append(anteriores[id]);continue
    crear()
    refinar(id)
    registro=rig_y_exportar(id,FUENTE,MODELOS,huesos,REFS/(id+'.png'))
    origen=next(r for r in indice if r['id']==id)
    carpeta=FUENTE/'referencias';carpeta.mkdir(parents=True,exist_ok=True)
    if (REFS/(id+'.png')).resolve()!=(carpeta/(id+'.png')).resolve():shutil.copyfile(REFS/(id+'.png'),carpeta/(id+'.png'))
    registro.update({k:origen[k] for k in ['original','sha256']});registro['estado']='Primera adaptacion 3D para revision; referencia aprobada, malla nueva revisable'
    if id in ['uscita','escarion']:
        registro['revision_visual']=2;registro['estado']='Refinado por referencia: anatomia continua, pigmentacion y detalle; rig y comportamiento conservados'
    registros.append(registro)
(FUENTE/'procedencia.json').write_text(json.dumps({'archivo_del_creador':'Emblema_Imagenes_Desde_2026-10-05_Completo.zip','modelos':registros},ensure_ascii=False,indent=2),encoding='utf-8')
print('FAUNA_COSTERA',json.dumps(registros,ensure_ascii=False),flush=True)
