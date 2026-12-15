"""Ajusta los modelos Meshy al rig vigente, conservando sus UV, texturas y detalle."""
import bpy, bmesh, json, math, pathlib
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree

RAIZ=pathlib.Path(__file__).resolve().parents[2]
BASE=RAIZ/'arte_fuente/equipo_meshy_20261214'
CONFIG=json.loads((BASE/'ajustes_montaje.json').read_text(encoding='utf8'))
SALIDA=RAIZ/'objetos/modelos/armaduras/meshy_generado'
SALIDA.mkdir(parents=True,exist_ok=True)
TRABAJO=RAIZ.parent/'Revisiones/EquipoMeshy_20261214'
fuente=(RAIZ/CONFIG['cuerpo_blend']).resolve()
bpy.ops.wm.open_mainfile(filepath=str(fuente))
rig=bpy.data.objects['EsqueletoMeshy'];cuerpo=bpy.data.objects['KlaimyrMeshy']
rig.animation_data.action=None
for p in rig.pose.bones:p.matrix_basis.identity()
rig.data.pose_position='REST'
bpy.context.view_layer.update()
puntos=[cuerpo.matrix_world@v.co for v in cuerpo.data.vertices]
cuerpo.data.calc_loop_triangles()
triangulos=[tuple(t.vertices) for t in cuerpo.data.loop_triangles]
piel=BVHTree.FromPolygons(puntos,triangulos,all_triangles=True)
nombres={g.index:g.name for g in cuerpo.vertex_groups}
registros=[];creados=[]

def pesos(p,permitidos):
    q,n,indice,_=piel.find_nearest(p)
    ids=triangulos[indice];a,b,c=[puntos[i] for i in ids]
    u,v,w=b-a,c-a,q-a
    uu,uv,vv,wu,wv=u.dot(u),u.dot(v),v.dot(v),w.dot(u),w.dot(v)
    den=uu*vv-uv*uv
    bv=(vv*wu-uv*wv)/den if abs(den)>1e-12 else 0
    bw=(uu*wv-uv*wu)/den if abs(den)>1e-12 else 0
    valores={}
    for i,f in zip(ids,[max(0,1-bv-bw),max(0,bv),max(0,bw)]):
        for g in cuerpo.data.vertices[i].groups:
            nombre=nombres[g.group]
            if nombre in permitidos:valores[nombre]=valores.get(nombre,0)+f*g.weight
    elegidos=sorted(valores.items(),key=lambda par:-par[1])[:4];suma=sum(w for _,w in elegidos)
    if suma<1e-8:
        cercano=min(permitidos,key=lambda nombre:(rig.matrix_world@rig.data.bones[nombre].head_local-p).length)
        return [(cercano,1)]
    return [(n,w/suma) for n,w in elegidos if w>1e-8]

def limites(objetos):
    vs=[o.matrix_world@v.co for o in objetos for v in o.data.vertices]
    return Vector(tuple(min(p[i] for p in vs) for i in range(3))),Vector(tuple(max(p[i] for p in vs) for i in range(3)))

def matriz_caja(objetos, minimo, maximo):
    a,b=limites(objetos);lo,hi=Vector(minimo),Vector(maximo)
    escala=Vector(tuple((hi[i]-lo[i])/max(1e-6,b[i]-a[i]) for i in range(3)))
    return Matrix.Translation(lo)@Matrix.Diagonal((*escala,1))@Matrix.Translation(-a)

def angulo_abertura(objetos):
    lo,hi=limites(objetos);altura=hi.z-lo.z
    angulos=sorted(math.atan2(p.y,p.x) for o in objetos for v in o.data.vertices
                   if (p:=o.matrix_world@v.co).z>lo.z+altura*.65)
    pares=list(zip(angulos,angulos[1:]+[angulos[0]+2*math.pi]))
    a,b=max(pares,key=lambda par:par[1]-par[0])
    return (a+b)*.5

def curva_cola(y):
    centros=[rig.matrix_world@rig.data.bones['Cola'+str(i)].head_local for i in range(6)]
    centros.append(rig.matrix_world@rig.data.bones['Cola5'].tail_local)
    if y<=centros[0].y:return centros[0].z
    for a,b in zip(centros,centros[1:]):
        if y<=b.y:return a.z+(b.z-a.z)*max(0,min(1,(y-a.y)/max(1e-5,b.y-a.y)))
    return centros[-1].z

def desplazar_fuera_de_piel(objeto):
    # Vecinos cercanos comparten desplazamiento: preserva el espesor y los remaches.
    vs=[v.co.copy() for v in objeto.data.vertices]
    arbol=KDTree(len(vs))
    for i,p in enumerate(vs):arbol.insert(p,i)
    arbol.balance();datos=[]
    for p in vs:
        q,n,_,_=piel.find_nearest(p)
        profundidad=max(0,CONFIG['separacion_piel']-(p-q).dot(n))
        datos.append((n,min(CONFIG['correccion_maxima'],profundidad)))
    for i,v in enumerate(objeto.data.vertices):
        n,prof=datos[i]
        vecinos=arbol.find_range(vs[i],CONFIG['radio_continuidad'])
        for _,j,_ in vecinos:
            if datos[j][0].dot(n)>.65:prof=max(prof,datos[j][1])
        v.co=vs[i]+n*prof
    objeto.data.update()

def preparar_objeto(objeto,matriz,clave,sufijo=''):
    objeto.data.transform(matriz@objeto.matrix_world)
    objeto.parent=rig;objeto.matrix_parent_inverse=Matrix.Identity(4);objeto.matrix_basis=Matrix.Identity(4)
    objeto.name='Equipo_'+clave+sufijo
    if clave=='cola' and CONFIG['cola']['seguir_curva']:
        for v in objeto.data.vertices:v.co.z+=curva_cola(v.co.y)-CONFIG['cola']['centro'][2]
    desplazar_fuera_de_piel(objeto)
    if clave=='torso' and CONFIG['torso']['canal_dorsal_ancho']>0:
        # Canal abierto en la prenda, sin ocultar ni modificar la cresta del cuerpo.
        bm=bmesh.new();bm.from_mesh(objeto.data)
        caras=[]
        for cara in bm.faces:
            centro=cara.calc_center_median()
            if centro.y>.04 and centro.z>CONFIG['torso']['canal_dorsal_desde_z'] and abs(centro.x)<CONFIG['torso']['canal_dorsal_ancho']*.5:
                caras.append(cara)
        bmesh.ops.delete(bm,geom=caras,context='FACES')
        bm.to_mesh(objeto.data);bm.free();objeto.data.update()
    for g in list(objeto.vertex_groups):objeto.vertex_groups.remove(g)
    for b in rig.data.bones:objeto.vertex_groups.new(name=b.name)
    for v in objeto.data.vertices:
        if clave=='arnes':lista=[('Cabeza',1)]
        elif clave=='brazal':lista=[('Antebrazo'+sufijo,1)]
        else:
            if clave=='cola':permitidos=['Cola'+str(i) for i in range(6)]
            elif abs(v.co.x)>CONFIG['torso']['hombros_desde_x'] and v.co.z>CONFIG['torso']['hombros_desde_z']:
                lado='Derecho' if v.co.x<0 else 'Izquierdo'
                permitidos=['Torax','Clavicula'+lado,'Brazo'+lado]
            else:permitidos=['Pelvis','Columna','ColumnaAlta','Torax']
            lista=pesos(v.co,permitidos)
        for nombre,peso in lista:objeto.vertex_groups[nombre].add([v.index],peso,'REPLACE')
    for m in objeto.modifiers:
        if m.type=='ARMATURE':objeto.modifiers.remove(m)
    objeto.modifiers.new('Seguir el rig del protagonista','ARMATURE').object=rig
    for material in objeto.data.materials:
        if material and material.use_nodes:
            nodo=next((n for n in material.node_tree.nodes if n.type=='BSDF_PRINCIPLED'),None)
            if nodo:
                nodo.inputs['Roughness'].default_value=CONFIG['aspereza']
                nodo.inputs['Metallic'].default_value=CONFIG['metalico']
    creados.append(objeto)

for clave,id in [('torso','tutorial_piece'),('arnes','casco_sencillo'),('brazal','brazales_sencillos'),('cola','protector_cola')]:
    previos=set(bpy.context.scene.objects)
    archivo=next((BASE/'originales'/clave).glob('*.glb'))
    bpy.ops.import_scene.gltf(filepath=str(archivo))
    nuevos=set(bpy.context.scene.objects)-previos
    objetos=[o for o in nuevos if o.type=='MESH']
    if clave in ['torso','arnes']:
        matriz=matriz_caja(objetos,CONFIG[clave]['minimo'],CONFIG[clave]['maximo'])
        for o in objetos:preparar_objeto(o,matriz,clave)
    elif clave=='brazal':
        lo,hi=limites(objetos);centro=(lo+hi)*.5
        abertura=angulo_abertura(objetos)
        originales=list(objetos)
        for sufijo in ['Derecho','Izquierdo']:
            o_fuente=originales[0]
            copia=o_fuente.copy();copia.data=o_fuente.data.copy();bpy.context.scene.collection.objects.link(copia)
            hueso=rig.data.bones['Antebrazo'+sufijo]
            a=rig.matrix_world@hueso.head_local;b=rig.matrix_world@hueso.tail_local
            eje=(b-a).normalized();frente=Vector((0,1,0));frente=(frente-eje*frente.dot(eje)).normalized()
            lateral=frente.cross(eje).normalized();base=Matrix((lateral,frente,eje)).transposed()
            giro=math.radians(CONFIG['brazal']['giro_extra_grados'])
            if CONFIG['brazal']['alinear_abertura_con_cresta']:
                cercanos=[]
                for p in puntos:
                    t=(p-a).dot(eje)/(b-a).length
                    if .35<t<.85:
                        radial=p-(a+(b-a)*t)
                        cercanos.append(radial)
                extremos=sorted(cercanos,key=lambda p:-p.length)[:max(3,len(cercanos)//12)]
                cresta=sum(extremos,Vector()).normalized()
                giro+=math.atan2(cresta.dot(frente),cresta.dot(lateral))-abertura
            escala=Vector((CONFIG['brazal']['radio']*2/(hi.x-lo.x),CONFIG['brazal']['radio']*2/(hi.y-lo.y),CONFIG['brazal']['largo']/(hi.z-lo.z)))
            lugar=a.lerp(b,CONFIG['brazal']['centro_antebrazo'])
            matriz=Matrix.Translation(lugar)@(base@Matrix.Rotation(giro,3,'Z')).to_4x4()@Matrix.Diagonal((*escala,1))@Matrix.Translation(-centro)
            preparar_objeto(copia,matriz,clave,sufijo)
            objetos.append(copia)
        for o in originales:
            objetos.remove(o);bpy.data.objects.remove(o,do_unlink=True)
    else:
        lo,hi=limites(objetos);centro=(lo+hi)*.5
        matriz=Matrix.Translation(Vector(CONFIG['cola']['centro']))@Matrix.Rotation(math.radians(CONFIG['cola']['giro_z_grados']),4,'Z')@Matrix.Diagonal((*CONFIG['cola']['escala'],1))@Matrix.Translation(-centro)
        for o in objetos:preparar_objeto(o,matriz,clave)
    bpy.ops.object.select_all(action='DESELECT');rig.select_set(True)
    for o in objetos:o.select_set(True)
    bpy.context.view_layer.objects.active=rig
    destino=SALIDA/(id+'.glb')
    bpy.ops.export_scene.gltf(filepath=str(destino),export_format='GLB',use_selection=True,
        export_skins=True,export_animations=False,export_apply=False,export_cameras=False,export_lights=False)
    for o in objetos:o.data.calc_loop_triangles()
    lo,hi=limites(objetos)
    registro={'pieza':clave,'id_juego':id,'archivo':str(destino),'fuente':str(archivo),
        'vertices':sum(len(o.data.vertices) for o in objetos),'triangulos':sum(len(o.data.loop_triangles) for o in objetos),
        'minimo':list(lo),'maximo':list(hi),'dimensiones':list(hi-lo)}
    registros.append(registro)
    for o in objetos:o.hide_set(True);o.hide_render=True

rig.data.pose_position='POSE'
for o in creados:o.hide_set(False);o.hide_render=False
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(TRABAJO/'equipo_adaptado.blend'))
(BASE/'montaje_medidas.json').write_text(json.dumps(registros,ensure_ascii=False,indent=2),encoding='utf8')
print('EQUIPO_ADAPTADO',json.dumps(registros,ensure_ascii=False),flush=True)
