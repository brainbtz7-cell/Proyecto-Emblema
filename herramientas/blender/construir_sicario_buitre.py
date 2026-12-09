"""Sicario solicitado: cuerpo costero existente y cabeza original de buitre.
Blender en segundo plano. La fuente del civil y los demás habitantes no se sobrescriben.
"""
import bpy, bmesh, math, sys, json, hashlib
from pathlib import Path
from mathutils import Vector, Matrix

sys.path.insert(0, str(Path(__file__).resolve().parent))
from taller_costero import material, color, activar, ovalo, tubo, curva, lamina, superficie
from preparar_habitantes_animados import componentes

R = Path(__file__).resolve().parents[2]
ORIGEN = R / 'arte_fuente/habitantes_animados/civil_gris.blend'
FUENTE = R / 'arte_fuente/sicario_buitre'
MODELOS = R / 'personajes/modelos/sicario'

# Valores artísticos de esta adaptación, separados de los atributos de combate.
PALETA = {
    'piel': 'b4a08c', 'pliegue': '917b6c', 'cuello': '998174',
    'orbita': '554737', 'ojo': 'e5d9b6', 'iris': 'b98a36', 'negro': '282820',
    'pico': 'bba26e', 'punta': '776853', 'collar': 'c7b99b', 'pluma': '756b57',
    'tela': '56616a', 'cuero': '594638', 'hierro': '909da2', 'filo': 'bac5c5',
}
ANCHO_CRANEO = 1.0
LONGITUD_PICO = 1.0
INCLINACION_CEJA = .028


def loft_craneo(mat):
    niveles = [
        (1.49,.052,.070,-.005),(1.54,.097,.100,-.010),
        (1.61,.142,.127,-.006),(1.70,.153,.131,.005),
        (1.78,.139,.122,.022),(1.83,.091,.084,.025),
        (1.85,.036,.036,.025),(1.854,.003,.003,.025),
    ]
    n=32; v=[]; f=[]
    for z,rx,ry,cy in niveles:
        for j in range(n):
            a=math.tau*j/n
            x=math.cos(a)*rx*ANCHO_CRANEO
            y=cy+math.sin(a)*ry
            # El hueso orbital nace del cráneo, en lugar de pegar el ojo sobre una esfera.
            peso=max(0,1-abs(z-1.706)/.085)*max(0,1-abs(abs(x)-.105)/.068)
            if y<-.04:y-=.025*peso
            v.append((x,y,z))
    for i in range(len(niveles)-1):
        for j in range(n):f.append((i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j))
    f.extend([tuple(reversed(range(n))),tuple((len(niveles)-1)*n+j for j in range(n))])
    return superficie('Craneo_desnudo_continuo',v,f,mat,'Cabeza')


def pico_ganchudo(m):
    # Puente ancho y profundo que termina hacia abajo, no en el pico largo de la gaviota.
    niveles=[(-.10,.066,1.648,.075),(-.18,.075,1.651,.071),
             (-.265,.062,1.638,.063),(-.325,.044,1.609,.055),
             (-.350,.026,1.562,.041),(-.345,.005,1.530,.007)]
    n=24; v=[]; f=[]
    for y,rx,z,rz in niveles:
        for j in range(n):
            a=math.tau*j/n
            v.append((rx*math.cos(a),-.10+(y+.10)*LONGITUD_PICO,z+rz*math.sin(a)))
    for i in range(len(niveles)-1):
        for j in range(n):f.append((i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j))
    f.extend([tuple(reversed(range(n))),tuple((len(niveles)-1)*n+j for j in range(n))])
    o=superficie('Pico_superior_ganchudo',v,f,m['pico'],'Cabeza')
    o.data.materials.append(m['punta'])
    for p in o.data.polygons:
        if p.center.y<-.30:p.material_index=1
    ovalo('Mandibula_inferior',(0,-.211,1.577),(.102,.175,.042),m['punta'],'Cabeza')
    for s in [-1,1]:
        curva('Comisura_del_pico',[(s*.054,-.141,1.605),(s*.066,-.220,1.596),(s*.043,-.285,1.587)],.003,m['orbita'],'Cabeza')
        ovalo('Narina',(s*.052,-.216,1.685),(.009,.032,.013),m['orbita'],'Cabeza')


def cabeza_y_collar(m):
    loft_craneo(m['piel'])
    ovalo('Cuello_desnudo',(0,.012,1.432),(.158,.154,.325),m['cuello'],'Cuello')
    for z in [1.395,1.445,1.49]:
        curva('Pliegue_suave_del_cuello',[(-.058,-.042,z),(0,-.068,z-.009),(.058,-.042,z)],.003,m['pliegue'],'Cuello')
    for j in range(20):
        a=math.tau*j/20
        raiz=(math.sin(a)*.11,-math.cos(a)*.10,1.405)
        punta=(math.sin(a)*.24,-math.cos(a)*.19,1.285+(j%3)*.012)
        lamina('Collar_de_plumas',raiz,punta,.047,m['collar'] if j%3 else m['pluma'],'Torax')
    for s in [-1,1]:
        for j in range(4):
            lamina('Plumas_de_nuca',(s*.092,.07,1.65-j*.04),(s*.142,.135,1.58-j*.048),.029,m['pluma'],'Cabeza')
        x=s*.105
        ojo=ovalo('Cuenca_hundida',(x,-.111,1.708),(.108,.059,.078),m['orbita'],'Cabeza')
        ojo.rotation_euler.y=s*.10
        suf='Derecho' if s<0 else 'Izquierdo'
        ovalo('Ojo_estrecho',(x,-.143,1.709),(.080,.027,.046),m['ojo'],'Parpado'+suf)
        ovalo('Iris_ambar',(x-s*.008,-.158,1.708),(.036,.014,.037),m['iris'],'Parpado'+suf)
        ovalo('Pupila',(x-s*.009,-.165,1.708),(.020,.008,.029),m['negro'],'Parpado'+suf)
        ovalo('Reflejo',(x-s*.015,-.171,1.718),(.009,.004,.010),m['ojo'],'Parpado'+suf)
        curva('Arco_oseo_frontal',[(s*.057,-.127,1.717),(s*.099,-.151,1.725),(s*.151,-.107,1.717+INCLINACION_CEJA)],
              [.013,.022,.010],m['pliegue'],'Cabeza',lados=12)
        curva('Parpado_inferior',[(s*.063,-.141,1.696),(s*.106,-.150,1.682),(s*.147,-.105,1.704)],
              [.005,.009,.005],m['piel'],'Cabeza')
        curva('Pliegue_de_mejilla',[(s*.106,-.104,1.665),(s*.127,-.079,1.635),(s*.116,-.055,1.609)],
              [.003,.004,.002],m['pliegue'],'Cabeza')
    pico_ganchudo(m)


def daga(m):
    x,y,z=-.395,-.075,.66
    for dz in [.035,.005,-.025]:
        curva('Dedos_que_envuelven_la_daga',[(x-.044,-.038,z+dz),(x-.022,-.096,z+dz-.004),
              (x+.013,-.104,z+dz-.009),(x+.028,-.084,z+dz-.013)],.014,m['pluma'],'ManoDerecho',lados=12)
    curva('Pulgar_opuesto',[(x+.045,-.034,z+.045),(x+.030,-.075,z+.028),
          (x+.010,-.104,z+.015)], [.019,.017,.013],m['pluma'],'ManoDerecho',lados=12)
    tubo('Empunadura_de_daga',(x,y,z-.045),(x,y,z+.055),.018,m['cuero'],hueso='ManoDerecho')
    for dz in [-.03,-.005,.02,.045]:
        curva('Vuelta_de_la_empunadura',[(x-.016,y-.005,z+dz),(x,y-.020,z+dz-.004),(x+.016,y-.005,z+dz)],.003,m['negro'],'ManoDerecho')
    tubo('Guarda_de_daga',(x-.065,y,z-.068),(x+.065,y,z-.068),.012,m['hierro'],hueso='ManoDerecho')
    ovalo('Pomo_de_daga',(x,y,z+.065),(.047,.039,.025),m['hierro'],'ManoDerecho')
    v=[(x-.038,y,z-.08),(x,y-.011,z-.08),(x+.038,y,z-.08),(x,y+.011,z-.08),
       (x-.029,y,z-.25),(x,y-.008,z-.25),(x+.029,y,z-.25),(x,y+.008,z-.25),(x,y,z-.38)]
    f=[(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7),(4,5,8),(5,6,8),(6,7,8),(7,4,8),(3,2,1,0)]
    superficie('Hoja_de_la_daga',v,f,m['filo'],'ManoDerecho',False)


def construir():
    huella=hashlib.sha256(ORIGEN.read_bytes()).hexdigest()
    bpy.ops.wm.open_mainfile(filepath=str(ORIGEN))
    bpy.context.preferences.filepaths.save_version=0
    for o in bpy.context.scene.objects:
        if o.type=='EMPTY' and o.empty_display_type=='IMAGE':o.name='Referencia_corporal_del_civil_no_del_sicario'
    raiz=bpy.data.objects['civil_gris'];raiz.name='SicarioBuitre'
    rig=next(o for o in bpy.context.scene.objects if o.type=='ARMATURE')
    rig.name='EsqueletoSicario'
    cabeza={'Cabeza','Cuello','ParpadoDerecho','ParpadoIzquierdo'}
    retirados=0
    for o in list(bpy.context.scene.objects):
        if o.type!='MESH':continue
        quitar=[]
        nombres={g.index:g.name for g in o.vertex_groups}
        for ids in componentes(o.data):
            peso=sum(sum(g.weight for g in o.data.vertices[i].groups if nombres.get(g.group) in cabeza) for i in ids)/len(ids)
            puntos=[o.data.vertices[i].co for i in ids]
            centro=sum(puntos,Vector())/len(puntos)
            mano=sum(sum(g.weight for g in o.data.vertices[i].groups if nombres.get(g.group)=='ManoDerecho') for i in ids)/len(ids)
            dedos=mano>.6 and max(q.z for q in puntos)<.76 and abs(centro.x+.395)<.095
            if peso>.65 or dedos:quitar.extend(ids)
        bm=bmesh.new();bm.from_mesh(o.data);bm.verts.ensure_lookup_table()
        bmesh.ops.delete(bm,geom=[bm.verts[i] for i in quitar],context='VERTS')
        bm.to_mesh(o.data);bm.free();retirados+=len(quitar)
        if not len(o.data.polygons):bpy.data.objects.remove(o,do_unlink=True)
    cambios={'Tela principal':PALETA['tela'],'Plumas grises':PALETA['pluma'],
             'Plumaje marfil':PALETA['collar'],'Cinturon':PALETA['cuero']}
    for mat in bpy.data.materials:
        for prefijo,hexadecimal in cambios.items():
            if mat.name.startswith(prefijo):
                mat.diffuse_color=(*color(hexadecimal),1)
                mat.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=mat.diffuse_color
    activar(rig);bpy.ops.object.mode_set(mode='EDIT')
    for s,suf in [(-1,'Derecho'),(1,'Izquierdo')]:
        h=rig.data.edit_bones['Parpado'+suf]
        h.head=(s*.105,-.15,1.708);h.tail=(s*.105,-.15,1.734)
    bpy.ops.object.mode_set(mode='OBJECT')
    existentes=set(bpy.context.scene.objects)
    m={k:material('Sicario_'+k,v,.45 if k in ['hierro','filo'] else 0) for k,v in PALETA.items()}
    cabeza_y_collar(m);daga(m)
    for o in bpy.context.scene.objects:
        if o in existentes or o.type!='MESH':continue
        hueso=o.get('hueso','Cabeza')
        o.parent=raiz;o.matrix_parent_inverse=Matrix.Identity(4)
        g=o.vertex_groups.new(name=hueso);g.add(list(range(len(o.data.vertices))),1,'REPLACE')
        mod=o.modifiers.new('Piel del sicario','ARMATURE');mod.object=rig
    # Agrupar por material mantiene el mismo presupuesto visual que los habitantes.
    grupos={}
    for o in bpy.context.scene.objects:
        if o.type=='MESH':grupos.setdefault(tuple(mat.name for mat in o.data.materials),[]).append(o)
    for mats,objetos in grupos.items():
        activar(objetos[0])
        for o in objetos:o.select_set(True)
        bpy.ops.object.join();bpy.context.object.name='Sicario_'+mats[0]
    piezas=[o for o in bpy.context.scene.objects if o.type=='MESH']
    sin_peso=sum(1 for o in piezas for v in o.data.vertices if abs(sum(g.weight for g in v.groups)-1)>.0001)
    assert sin_peso==0 and len(rig.data.bones)==21
    FUENTE.mkdir(parents=True,exist_ok=True);MODELOS.mkdir(parents=True,exist_ok=True)
    activar(raiz)
    for o in piezas:o.select_set(True)
    rig.select_set(True)
    bpy.ops.wm.save_as_mainfile(filepath=str(FUENTE/'Sicario_Buitre.blend'))
    bpy.ops.export_scene.gltf(filepath=str(MODELOS/'sicario_buitre.glb'),export_format='GLB',use_selection=True,
                             export_skins=True,export_animations=False,export_apply=False,export_cameras=False,export_lights=False)
    assert hashlib.sha256(ORIGEN.read_bytes()).hexdigest()==huella
    registro={'pedido':'Sicario con cara de buitre y mirada amenazante, mismo estilo costero',
              'fuente_corporal':str(ORIGEN.relative_to(R)),'sha256_fuente':huella,
              'geometria_nueva':'craneo, cuello, ojos, pico ganchudo, collar y daga',
              'estado':'Adaptación original solicitada, pendiente de revisión artística del creador',
              'paleta':PALETA,'huesos':len(rig.data.bones),'mallas':len(piezas),
              'vertices':sum(len(o.data.vertices) for o in piezas),'vertices_retirados':retirados,'sin_peso':sin_peso}
    (FUENTE/'procedencia.json').write_text(json.dumps(registro,ensure_ascii=False,indent=2),encoding='utf-8')
    print('SICARIO_BUITRE:',json.dumps(registro,ensure_ascii=False),flush=True)


if __name__=='__main__':construir()
