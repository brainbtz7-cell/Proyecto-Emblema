"""Prendas originales de prueba ajustadas a la piel/rig del nuevo Klaimyr."""
import bpy
import math
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

def construir(rig, cuerpo, destino):
    rig.animation_data.action = None
    for hueso in rig.pose.bones:hueso.matrix_basis.identity()
    rig.data.pose_position = 'REST'
    bpy.context.view_layer.update()
    matriz = cuerpo.matrix_world.copy()
    puntos = [matriz @ v.co for v in cuerpo.data.vertices]
    cuerpo.data.calc_loop_triangles()
    triangulos = [tuple(t.vertices) for t in cuerpo.data.loop_triangles]
    piel = BVHTree.FromPolygons(puntos, triangulos, all_triangles=True)
    nombres = {g.index:g.name for g in cuerpo.vertex_groups}
    grupos = {id:[] for id in ['tutorial_piece','casco_sencillo','brazales_sencillos','protector_cola']}
    def material(nombre, color, metal=0.):
        m = bpy.data.materials.new(nombre);m.use_nodes=True
        p = m.node_tree.nodes.get('Principled BSDF')
        p.inputs['Base Color'].default_value=(*color,1)
        p.inputs['Roughness'].default_value=.78;p.inputs['Metallic'].default_value=metal
        return m
    cuero = material('Cuero costero Meshy',(.105,.064,.038))
    acolchado = material('Cuero de las sienes',(.075,.047,.030))
    borde = material('Cuero reforzado',(.16,.092,.048))
    metal = material('Placas mates de cola',(.12,.16,.17),.4)
    def proyectar(origen, direccion, separacion=.018):
        p,n,_,_ = piel.ray_cast(Vector(origen),Vector(direccion).normalized(),5.)
        return (p+n*separacion,n) if p is not None else None
    def pesos(p):
        q,n,indice,_ = piel.find_nearest(p)
        ids = triangulos[indice];a,b,c = [puntos[i] for i in ids]
        u,v,w = b-a,c-a,q-a
        uu,uv,vv,wu,wv=u.dot(u),u.dot(v),v.dot(v),w.dot(u),w.dot(v)
        den=uu*vv-uv*uv
        bv=(vv*wu-uv*wv)/den if abs(den)>1e-12 else 0.
        bw=(uu*wv-uv*wu)/den if abs(den)>1e-12 else 0.
        valores={}
        for i,f in zip(ids,[max(0,1-bv-bw),max(0,bv),max(0,bw)]):
            for g in cuerpo.data.vertices[i].groups:
                nombre=nombres[g.group];valores[nombre]=valores.get(nombre,0)+g.weight*f
        elegidos=sorted(valores.items(),key=lambda par:-par[1])[:4]
        suma=sum(peso for _,peso in elegidos)
        return [(nombre,peso/suma) for nombre,peso in elegidos if peso>1e-8]
    def rejilla(nombre, id, filas, columnas, funcion, mat):
        muestras=[];indices={};caras=[]
        for i in range(filas):
            for j in range(columnas):
                muestra=funcion(i/(filas-1),j/(columnas-1))
                if muestra is not None:indices[i,j]=len(muestras);muestras.append(muestra)
        for i in range(filas-1):
            for j in range(columnas-1):
                cuad=[(i,j),(i,j+1),(i+1,j+1),(i+1,j)]
                if not all(k in indices for k in cuad):continue
                a,b,c,d=[indices[k] for k in cuad]
                for cara in [(a,b,c),(a,c,d)]:
                    va,vb,vc=[muestras[k][0] for k in cara]
                    n=sum((muestras[k][1] for k in cara),Vector()).normalized()
                    caras.append(tuple(reversed(cara)) if (vb-va).cross(vc-va).dot(n)<0 else cara)
        if not caras:return
        cantidad=len(muestras)
        vs=[p for p,n in muestras]+[p-n*.008 for p,n in muestras]
        exteriores=list(caras);aristas={}
        for cara in exteriores:
            caras.append(tuple(k+cantidad for k in reversed(cara)))
            for a,b in zip(cara,cara[1:]+cara[:1]):aristas.setdefault(tuple(sorted((a,b))),[]).append((a,b))
        for lista in aristas.values():
            if len(lista)==1:
                a,b=lista[0];caras.extend([(a,a+cantidad,b+cantidad),(a,b+cantidad,b)])
        datos=bpy.data.meshes.new(nombre);datos.from_pydata(vs,[],caras);datos.update()
        o=bpy.data.objects.new(nombre,datos);bpy.context.scene.collection.objects.link(o)
        o.parent=rig;o.matrix_parent_inverse=Matrix.Identity(4);datos.materials.append(mat)
        for hueso in rig.data.bones:o.vertex_groups.new(name=hueso.name)
        for i,(p,n) in enumerate(muestras):
            for nombre_hueso,peso in pesos(p):o.vertex_groups[nombre_hueso].add([i,i+cantidad],peso,'REPLACE')
        o.modifiers.new('Seguir el cuerpo Meshy','ARMATURE').object=rig
        grupos[id].append(o)
    # Dos paneles de torso dejan libre la cresta dorsal superior.
    rejilla('Peto delantero Meshy','tutorial_piece',13,19,
        lambda t,u:proyectar(((u-.5)*.48,-2,1.05+t*.41),(0,1,0)),cuero)
    rejilla('Peto posterior Meshy','tutorial_piece',9,17,
        lambda t,u:proyectar(((u-.5)*.43,2,1.06+t*.25),(0,-1,0)),cuero)
    for sufijo in ['Derecho','Izquierdo']:
        hueso=rig.data.bones['Brazo'+sufijo]
        a=rig.matrix_world@hueso.head_local;b=rig.matrix_world@hueso.tail_local
        eje=(b-a).normalized();arriba=Vector((0,0,1));arriba=(arriba-eje*arriba.dot(eje)).normalized();lado=eje.cross(arriba).normalized()
        def hombro(t,u,a=a,eje=eje,arriba=arriba,lado=lado):
            centro=a+eje*(.012+t*.12)
            angulo=(u-.5)*math.radians(210)
            normal=arriba*math.cos(angulo)+lado*math.sin(angulo)
            return proyectar(centro+normal*.55,-normal,.022)
        rejilla('Hombrera '+sufijo,'tutorial_piece',7,17,hombro,borde)
        hueso=rig.data.bones['Antebrazo'+sufijo]
        a=rig.matrix_world@hueso.head_local;b=rig.matrix_world@hueso.tail_local
        eje=(b-a).normalized();arriba=Vector((0,0,1));arriba=(arriba-eje*arriba.dot(eje)).normalized();lado=eje.cross(arriba).normalized()
        def brazal(t,u,a=a,b=b,eje=eje,arriba=arriba,lado=lado):
            centro=a.lerp(b,.56+t*.25)
            angulo=u*2*math.pi
            normal=arriba*math.cos(angulo)+lado*math.sin(angulo)
            return proyectar(centro+normal*.45,-normal,.018)
        rejilla('Brazal '+sufijo,'brazales_sencillos',5,25,brazal,cuero)
    # Arnés, no casco humanoide: guardas pequeñas detrás de los ojos y correa baja.
    for lado in [-1,1]:
        rejilla('Guarda de sien '+str(lado),'casco_sencillo',7,7,
            lambda t,u,lado=lado:proyectar((lado*2,-.07+u*.075,1.71+t*.09),(-lado,0,0),.016),acolchado)
    def correa(t,u):
        angulo=u*2*math.pi
        normal=Vector((math.sin(angulo),-math.cos(angulo),0))
        centro=Vector((0,-.07,1.625+t*.024))
        return proyectar(centro+normal*.7,-normal,.014)
    rejilla('Correa de arnes','casco_sencillo',3,37,correa,cuero)
    for lado in [-1,1]:
        rejilla('Guarda de cola '+str(lado),'protector_cola',6,7,
            lambda t,u,lado=lado:proyectar((lado*2,.21+t*.065,.70+u*.105),(-lado,0,0),.016),metal)
    destino.mkdir(parents=True,exist_ok=True)
    registros=[]
    for id, objetos in grupos.items():
        assert objetos, 'No se genero la pieza '+id
        bpy.ops.object.select_all(action='DESELECT')
        for o in objetos:o.select_set(True)
        bpy.context.view_layer.objects.active=objetos[0]
        bpy.ops.object.join();o=bpy.context.object;o.name='Armadura_'+id
        bpy.ops.object.select_all(action='DESELECT');rig.select_set(True);o.select_set(True)
        bpy.ops.export_scene.gltf(filepath=str(destino/(id+'.glb')),export_format='GLB',use_selection=True,
            export_animations=False,export_skins=True,export_apply=False,export_cameras=False,export_lights=False)
        registros.append({'pieza':id,'vertices':len(o.data.vertices),'bounds':[[min(v.co[i] for v in o.data.vertices),max(v.co[i] for v in o.data.vertices)] for i in range(3)]})
        bpy.data.objects.remove(o,do_unlink=True)
    rig.data.pose_position='POSE'
    return registros

if __name__=='__main__':
    import pathlib,sys,json
    opciones=dict(a[2:].split('=',1) for a in sys.argv if a.startswith('--') and '=' in a)
    fuente=pathlib.Path(opciones['fuente']);raiz=pathlib.Path(__file__).resolve().parents[2]
    bpy.ops.wm.open_mainfile(filepath=str(fuente))
    registros=construir(bpy.data.objects['EsqueletoMeshy'],bpy.data.objects['KlaimyrMeshy'],raiz/'objetos/modelos/armaduras/meshy')
    (fuente.parent/'equipo_meshy.json').write_text(json.dumps(registros,ensure_ascii=False,indent=2),encoding='utf8')
    print('EQUIPO_MESHY',registros,flush=True)
