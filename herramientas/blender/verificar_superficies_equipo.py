"""Blender --background --python este_archivo: contactos reales del conjunto en reposo."""
from pathlib import Path
import bpy
from mathutils.bvhtree import BVHTree

RAIZ = Path(__file__).resolve().parents[2]
bpy.ops.wm.open_mainfile(filepath=str(RAIZ / 'arte_fuente/equipo_portavoz/primer_conjunto.blend'))


def superficie(objeto, material=None):
    evaluado = objeto.evaluated_get(bpy.context.evaluated_depsgraph_get())
    malla = evaluado.to_mesh()
    malla.calc_loop_triangles()
    vertices = [evaluado.matrix_world @ v.co for v in malla.vertices]
    caras = [tuple(t.vertices) for t in malla.loop_triangles
             if material is None or malla.materials[malla.polygons[t.polygon_index].material_index].name == material]
    arbol = BVHTree.FromPolygons(vertices, caras, all_triangles=True, epsilon=0.000001) if caras else None
    coordenadas = [tuple(round(x, 6) for x in v) for v in vertices]
    evaluado.to_mesh_clear()
    return arbol, caras, coordenadas


base = {o.name: superficie(o)[0] for o in bpy.context.scene.objects
        if o.type == 'MESH' and not o.hide_render
        and not o.name.startswith('Armadura_') and o.name != 'Piso_del_estudio'}
fallos = []
comprobaciones = 0
for objeto in bpy.context.scene.objects:
    if objeto.type != 'MESH' or not objeto.name.startswith('Armadura_'):
        continue
    arbol, _, _ = superficie(objeto)
    for nombre, cuerpo in base.items():
        comprobaciones += 1
        contactos = arbol.overlap(cuerpo)
        if contactos:
            fallos.append((objeto.name, nombre, len(contactos)))
    materiales = [m.name for m in objeto.data.materials]
    for a, material_a in enumerate(materiales):
        for material_b in materiales[a + 1:]:
            comprobaciones += 1
            arbol_a, caras_a, vertices_a = superficie(objeto, material_a)
            arbol_b, caras_b, vertices_b = superficie(objeto, material_b)
            if not arbol_a or not arbol_b:
                continue
            # Los bordes compartidos entre materiales de la misma superficie son correctos.
            contactos = sum(not {vertices_a[i] for i in caras_a[x]}.intersection(
                vertices_b[j] for j in caras_b[y]) for x, y in arbol_a.overlap(arbol_b))
            if contactos:
                fallos.append((objeto.name, material_a, material_b, contactos))
print('SUPERFICIES_EQUIPO:', comprobaciones, 'pares comprobados,', len(fallos), 'cruces', flush=True)
peto=bpy.data.objects['Armadura_tutorial_piece']
centro=[v for v in peto.data.vertices if abs(v.co.x)<.5]
assert centro and all(peto.vertex_groups[g.group].name=='Columna' or g.weight<1e-6 for v in centro for g in v.groups),'El pecho se deforma con brazos o manos'
brazales=bpy.data.objects['Armadura_brazales_sencillos']
assert all(brazales.vertex_groups[g.group].name.startswith('Antebrazo') or g.weight<1e-6 for v in brazales.data.vertices for g in v.groups),'Los brazales deben dejar libres las manos'
assert all(any(peto.vertex_groups[g.group].name=='Brazo'+sufijo and g.weight>0 for v in peto.data.vertices for g in v.groups) for sufijo in ['Derecho','Izquierdo']),'Faltan las hombreras articuladas'
cabeza=bpy.data.objects['Armadura_casco_sencillo']
assert all(cabeza.vertex_groups[g.group].name in ['Cabeza','Cuello'] or g.weight<1e-6 for v in cabeza.data.vertices for g in v.groups),'El arnés debe seguir cabeza y nuca, sin influencia de los brazos'
print('PESOS_EQUIPO: 4 comprobaciones anatómicas correctas',flush=True)
for fallo in fallos:
    print('CRUCE:', fallo, flush=True)
if fallos:
    raise RuntimeError('Hay superficies superpuestas en el conjunto de reposo')
