"""Copia y articula figuras costeras; conserva intactas las fuentes estáticas."""
import bpy, math, json, hashlib
from pathlib import Path
from mathutils import Vector, Matrix
R=Path(__file__).resolve().parents[2]
F=R/'arte_fuente/habitantes_animados';M=R/'personajes/modelos/habitantes/animados'
F.mkdir(parents=True,exist_ok=True);M.mkdir(parents=True,exist_ok=True)

PERFILES={
'pescador':('habitantes_junco',1.75,1.0,1.57,False),
'jefe_pesquero':('habitantes_junco',1.84,1.16,1.66,False),
'tabernera':('habitantes_junco',1.78,1.05,1.60,True),
'lider_albor':('poblacion_costera',1.87,.30,1.69,False),
'anciano':('poblacion_costera',1.81,.34,1.63,False),
'salvia':('poblacion_costera',1.84,.24,1.68,True),
'civil_gris':('poblacion_costera',1.81,.34,1.63,False),
'mostaza':('poblacion_costera',1.81,.34,1.63,False)}

def activar(o):
    bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o

def suave(a,b,t):
    t=max(0,min(1,(t-a)/(b-a)));return t*t*(3-2*t)

def componentes(m):
    vecinos=[[] for v in m.vertices]
    for arista in m.edges:
        a,b=arista.vertices;vecinos[a].append(b);vecinos[b].append(a)
    vistos=set()
    for i in range(len(vecinos)):
        if i in vistos:continue
        pila=[i];vistos.add(i);grupo=[]
        while pila:
            a=pila.pop();grupo.append(a)
            for b in vecinos[a]:
                if b not in vistos:vistos.add(b);pila.append(b)
        yield grupo

def construir(id,p):
    carpeta,alto,ancho,cabeza,falda=p;viejo=carpeta in ['habitantes_junco','oficios_costeros']
    origen=R/'arte_fuente'/carpeta/(id+'.blend')
    huella=hashlib.sha256(origen.read_bytes()).hexdigest()
    bpy.ops.wm.open_mainfile(filepath=str(origen))
    bpy.context.preferences.filepaths.save_version=0
    raiz=bpy.data.objects[id]
    piezas=[o for o in bpy.context.scene.objects if o.type=='MESH']
    vertices_antes=sum(len(o.data.vertices) for o in piezas)
    # Hornear solamente transformaciones de objeto; la geometría en reposo no se remodela.
    for o in piezas:
        matriz=raiz.matrix_world.inverted()@o.matrix_world
        o.data.transform(matriz);o.parent=raiz;o.matrix_parent_inverse=Matrix.Identity(4);o.matrix_basis=Matrix.Identity(4)
    hip=.14*ancho if viejo else ancho*.48
    hombro=.27*ancho if viejo else ancho*.80
    codo=.37*ancho if viejo else ancho+.045
    mano=.40*ancho if viejo else ancho+.055
    z_hombro=alto-.43 if viejo else 1.21
    z_codo=alto-.76 if viejo else .98
    z_mano=alto-1.02 if viejo else .70
    huesos={}
    def h(n,a,b,padre):huesos[n]=(a,b,padre)
    h('Raiz',(0,0,0),(0,0,.1),None)
    h('Pelvis',(0,0,.78),(0,0,.95),'Raiz')
    h('Torax',(0,0,.95),(0,0,1.27),'Pelvis')
    h('Cuello',(0,0,1.27),(0,0,cabeza-.13),'Torax')
    h('Cabeza',(0,0,cabeza-.13),(0,0,cabeza+.14),'Cuello')
    for lado,suf in [(-1,'Derecho'),(1,'Izquierdo')]:
        h('Muslo'+suf,(lado*hip,0,.78),(lado*hip,-.035,.44),'Pelvis')
        h('Pierna'+suf,(lado*hip,-.035,.44),(lado*hip,-.015,.10),'Muslo'+suf)
        h('Pie'+suf,(lado*hip,-.015,.10),(lado*hip,-.19,.045),'Pierna'+suf)
        h('Brazo'+suf,(lado*hombro,0,z_hombro),(lado*codo,-.015,z_codo),'Torax')
        h('Antebrazo'+suf,(lado*codo,-.015,z_codo),(lado*mano,-.06,z_mano),'Brazo'+suf)
        h('Mano'+suf,(lado*mano,-.06,z_mano),(lado*mano,-.10,z_mano-.12),'Antebrazo'+suf)
        h('Falda'+suf,(lado*.11,0,.78),(lado*.16,0,.34),'Pelvis')
        x=.092*ancho if viejo else .10
        h('Parpado'+suf,(lado*x,-.15,cabeza+.04),(lado*x,-.15,cabeza+.065),'Cabeza')
    datos=bpy.data.armatures.new('Esqueleto habitante')
    rig=bpy.data.objects.new('Rig_'+id,datos);bpy.context.collection.objects.link(rig);rig.parent=raiz
    activar(rig);bpy.ops.object.mode_set(mode='EDIT')
    for n,(a,b,padre) in huesos.items():
        hueso=datos.edit_bones.new(n);hueso.head=a;hueso.tail=b
        if padre:hueso.parent=datos.edit_bones[padre]
    bpy.ops.object.mode_set(mode='OBJECT');rig.show_in_front=True
    contados={};parpados=0
    for o in piezas:
        grupos={n:o.vertex_groups.new(name=n) for n in huesos}
        for ids in componentes(o.data):
            puntos=[o.data.vertices[i].co for i in ids]
            centro=sum(puntos,Vector())/len(puntos)
            minimo=Vector(tuple(min(q[e] for q in puntos) for e in range(3)))
            maximo=Vector(tuple(max(q[e] for q in puntos) for e in range(3)))
            tam=maximo-minimo;suf='Derecho' if centro.x<0 else 'Izquierdo'
            tipo='torso'
            if id=='pescador' and centro.x<-.43 and centro.y<.05:tipo='cana'
            elif id in ['mercader','herrero'] and centro.y<-.19 and .48<centro.z<1.14:tipo='accesorio'
            elif abs(centro.x)>.045 and abs(centro.x)<.16 and -.19<centro.y<-.11 and cabeza+.008<centro.z<cabeza+.082 and tam.x<.12 and tam.z<.13 and tam.y<.065:tipo='parpado';parpados+=1
            elif centro.z>cabeza-.11 or (centro.y<-.18 and centro.z>cabeza-.15):tipo='cabeza'
            elif abs(centro.x)>hombro*.75 and .50<centro.z<z_hombro+.10 and tam.x<.35:tipo='brazo'
            elif centro.z<.79 and abs(centro.x)>.045 and tam.x<.38 and maximo.z<.97:tipo='pierna'
            elif centro.z>1.28 and tam.x<.35:tipo='cuello'
            contados[tipo]=contados.get(tipo,0)+1
            for i in ids:
                q=o.data.vertices[i].co;pesos={}
                if tipo=='accesorio':pesos={'Pelvis':1}
                elif tipo=='cana':pesos={'ManoDerecho':1}
                elif tipo=='parpado':pesos={'Parpado'+suf:1}
                elif tipo=='cabeza':pesos={'Cabeza':1}
                elif tipo=='cuello':
                    t=suave(cabeza-.25,cabeza-.13,q.z);pesos={'Cuello':1-t,'Cabeza':t}
                elif tipo=='brazo':
                    if q.z>z_codo:
                        t=suave(z_codo,z_codo+.10,q.z);pesos={'Antebrazo'+suf:1-t,'Brazo'+suf:t}
                    else:
                        t=suave(z_mano+.02,z_mano+.12,q.z);pesos={'Mano'+suf:1-t,'Antebrazo'+suf:t}
                elif tipo=='pierna':
                    if q.z<.17:
                        t=suave(.10,.17,q.z);pesos={'Pie'+suf:1-t,'Pierna'+suf:t}
                    else:
                        t=suave(.36,.52,q.z);pesos={'Pierna'+suf:1-t,'Muslo'+suf:t}
                else:
                    if q.z<.76:
                        t=suave(.62,.82,q.z);pesos={'Falda'+('Derecho' if q.x<0 else 'Izquierdo'):1-t,'Pelvis':t}
                    else:
                        t=suave(.90,1.16,q.z);pesos={'Pelvis':1-t,'Torax':t}
                for n,peso in pesos.items():
                    if peso>.00001:grupos[n].add([i],peso,'REPLACE')
        mod=o.modifiers.new('Piel articulada','ARMATURE');mod.object=rig
    sin_peso=sum(1 for o in piezas for v in o.data.vertices if abs(sum(g.weight for g in v.groups)-1)>.0001)
    assert sin_peso==0,(id,sin_peso)
    assert vertices_antes==sum(len(o.data.vertices) for o in piezas)
    activar(raiz)
    for o in piezas:o.select_set(True)
    rig.select_set(True)
    destino=F/(id+'.blend')
    bpy.ops.wm.save_as_mainfile(filepath=str(destino))
    bpy.ops.export_scene.gltf(filepath=str(M/(id+'.glb')),export_format='GLB',use_selection=True,export_skins=True,export_animations=False,export_apply=False,export_cameras=False,export_lights=False)
    assert hashlib.sha256(origen.read_bytes()).hexdigest()==huella
    return {'id':id,'origen':str(origen.relative_to(R)),'sha256_fuente':huella,'huesos':len(huesos),'vertices':vertices_antes,'sin_peso':sin_peso,'componentes':contados,'componentes_parpado':parpados,'falda':falda}

def guardar_registros(nuevos):
    archivo=F/'procedencia.json'
    existentes=json.loads(archivo.read_text(encoding='utf-8'))['modelos'] if archivo.exists() else []
    por_id={r['id']:r for r in existentes}
    por_id.update({r['id']:r for r in nuevos})
    archivo.write_text(json.dumps({'estado':'Copias articuladas revisables; fuentes estáticas intactas','modelos':list(por_id.values())},ensure_ascii=False,indent=2),encoding='utf-8')

if __name__=='__main__':
    registros=[construir(id,p) for id,p in PERFILES.items()]
    guardar_registros(registros)
    print('HABITANTES_ARTICULADOS',json.dumps(registros,ensure_ascii=False),flush=True)
