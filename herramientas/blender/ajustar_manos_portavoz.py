"""Agarre cerrado y pesos de escamas coherentes con la piel subyacente."""
import bpy
import json
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from math import sin, cos
from hocicos_klaimyr import altura_original


def aplicar(raiz, rig, direccion):
    cuerpo = bpy.data.objects['Cuerpo_organico']
    matriz = raiz.matrix_world.inverted() @ cuerpo.matrix_world
    inversa = matriz.inverted()
    pesos_base = json.loads(cuerpo.get('Pesos_base_manos', '{}'))
    for sufijo in ['Derecho', 'Izquierdo']:
        mano = rig.data.bones['Mano' + sufijo]
        local = mano.matrix_local.inverted()
        for vertice in cuerpo.data.vertices:
            q = matriz @ vertice.co
            p = local @ q
            if abs(p.x) > .26 or abs(p.z) > .27 or not .03 < p.y < .70:
                continue
            if p.y > .12:
                angulo = min(2.6, (p.y - .12) / .115)
                p.y = .12 + sin(angulo) * .115
                p.z += .115 * (cos(angulo) - 1)
                vertice.co = inversa @ (mano.matrix_local @ p)
            influencia = min(1, max(0, (p.y - .03) / .08))
            clave = str(vertice.index)
            if clave not in pesos_base:
                pesos_base[clave] = [[g.group,g.weight] for g in vertice.groups]
            pesos = {int(indice):peso * (1-influencia) for indice,peso in pesos_base[clave]}
            indice = cuerpo.vertex_groups['Mano' + sufijo].index
            pesos[indice] = pesos.get(indice,0) + influencia
            for grupo in cuerpo.vertex_groups:
                grupo.remove([vertice.index])
            for indice, peso in pesos.items():
                if peso > .00001:cuerpo.vertex_groups[indice].add([vertice.index],peso,'REPLACE')
    cuerpo['Pesos_base_manos'] = json.dumps(pesos_base)
    cuerpo.data.update()
    vertices = [matriz @ v.co for v in cuerpo.data.vertices]
    caras = [tuple(p.vertices) for p in cuerpo.data.polygons]
    bvh = BVHTree.FromPolygons(vertices, caras)
    escamas = bpy.data.objects['Escamas superpuestas']
    m = raiz.matrix_world.inverted() @ escamas.matrix_world
    # El punto de apoyo comparte la deformación de la piel, evitando placas estiradas.
    for v in escamas.data.vertices:
        p, normal, cara, distancia = bvh.find_nearest(m @ v.co)
        if cara is None:continue
        q = m @ v.co
        if 3.45 < altura_original(q.z,direccion) < 4.27 and q.y < -.28:
            v.co = m.inverted() @ (p + normal * .002)
        cercanos = sorted(caras[cara], key=lambda i:(vertices[i]-p).length_squared)[:3]
        factores = [1/max((vertices[i]-p).length,.00001) for i in cercanos]
        total = sum(factores)
        pesos = {}
        for i, factor in zip(cercanos, factores):
            for g in cuerpo.data.vertices[i].groups:
                nombre = cuerpo.vertex_groups[g.group].name
                pesos[nombre] = pesos.get(nombre,0) + g.weight * factor / total
        for grupo in escamas.vertex_groups:grupo.remove([v.index])
        for nombre,peso in pesos.items():
            escamas.vertex_groups[nombre].add([v.index],peso,'REPLACE')
    for objeto in raiz.children_recursive:
        if objeto.type == 'MESH' and objeto.name.startswith(('Garra de mano','Garra de pulgar')):
            original = objeto.data.attributes.get('Garra_original')
            if original is None:
                original = objeto.data.attributes.new('Garra_original','FLOAT_VECTOR','POINT')
                for v,a in zip(objeto.data.vertices,original.data):a.vector=v.co
            transformacion = raiz.matrix_world.inverted() @ objeto.matrix_world
            centro = sum((transformacion @ a.vector for a in original.data),Vector()) / len(original.data)
            lado = 'Derecho' if centro.x < 0 else 'Izquierdo'
            mano = rig.data.bones['Mano'+lado].matrix_local
            for v,a in zip(objeto.data.vertices,original.data):
                p = mano.inverted() @ (transformacion @ a.vector)
                if p.y > .12:
                    angulo = min(2.6,(p.y-.12)/.115)
                    p.y = .12+sin(angulo)*.115
                    p.z += .115*(cos(angulo)-1)
                v.co = transformacion.inverted() @ (mano @ p)
        if objeto.type == 'MESH' and objeto.name.startswith('Aleta de antebrazo'):
            # Membranas cortas apoyadas en el antebrazo.
            original = objeto.data.attributes.get('Membrana_original')
            if original is None:
                original = objeto.data.attributes.new('Membrana_original','FLOAT_VECTOR','POINT')
                for v,a in zip(objeto.data.vertices,original.data):a.vector=v.co
            for v,a in zip(objeto.data.vertices,original.data):
                v.co = a.vector
                v.co.y *= .55
    escamas.data.update()
