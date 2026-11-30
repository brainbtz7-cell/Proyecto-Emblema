"""Actualiza las mallas existentes sin reconstruir anatomía, topología, colores o pesos."""
import bpy, sys, json, hashlib, struct
from array import array
from pathlib import Path
from mathutils import Vector

sys.path.insert(0,str(Path(__file__).resolve().parent))
from direccion_klaimyr import Direccion
from hocicos_klaimyr import aplicar, configuracion, PROPIEDAD

RAIZ=Path(__file__).resolve().parents[2]
SALIDA=RAIZ.parent/'HocicosKlaimyr'


def coordenadas(objeto):
    datos=array('f',[0])*(len(objeto.data.vertices)*3)
    objeto.data.vertices.foreach_get('co',datos)
    return datos


def firma_pesos(objetos):
    firma=hashlib.sha256()
    for objeto in objetos:
        for grupo in objeto.vertex_groups:firma.update(grupo.name.encode())
        for v in objeto.data.vertices:
            for grupo in v.groups:firma.update(struct.pack('<IIf',v.index,grupo.group,grupo.weight))
    return firma.hexdigest()


def firma_colores(objetos):
    firma=hashlib.sha256()
    for objeto in objetos:
        for atributo in objeto.data.color_attributes:
            datos=array('f',[0])*(len(atributo.data)*4)
            atributo.data.foreach_get('color',datos)
            firma.update(datos.tobytes())
        for material in objeto.data.materials:firma.update(material.name.encode() if material else b'vacio')
    return firma.hexdigest()


def firma_esqueleto(rigs):
    return [[(h.name,h.parent.name if h.parent else None,tuple(v for fila in h.matrix_local for v in fila)) for h in rig.data.bones] for rig in rigs]


def actualizar_medidas(ruta,piezas):
    meta=ruta.with_suffix('.json')
    if not meta.exists():return
    datos=json.loads(meta.read_text(encoding='utf-8'))
    if 'minimo' not in datos:return
    bpy.context.view_layer.update()
    puntos=[o.matrix_world@Vector(p) for o in piezas for p in o.bound_box]
    datos['minimo']=[min(p[i] for p in puntos) for i in range(3)]
    datos['maximo']=[max(p[i] for p in puntos) for i in range(3)]
    datos['altura_exportada']=datos['maximo'][2]-datos['minimo'][2]
    meta.write_text(json.dumps(datos,ensure_ascii=False,indent=2),encoding='utf-8')


def exportar(raiz,piezas,rigs,destino,articulado):
    bpy.ops.object.select_all(action='DESELECT')
    for o in [raiz]+piezas+(rigs if articulado else []):o.select_set(True)
    for o in raiz.children:
        if o.type=='EMPTY':o.select_set(True)
    bpy.context.view_layer.objects.active=raiz
    argumentos=dict(filepath=str(destino),export_format='GLB',use_selection=True,
        export_animations=False,export_cameras=False,export_lights=False,
        export_apply=not articulado,export_skins=articulado,export_materials='EXPORT')
    if 'export_all_vertex_colors' in bpy.ops.export_scene.gltf.get_rna_type().properties.keys():argumentos['export_all_vertex_colors']=True
    bpy.ops.export_scene.gltf(**argumentos)


def actualizar(entrada,articulado=False):
    ruta=RAIZ/entrada['nativo'].removeprefix('res://')
    bpy.ops.wm.open_mainfile(filepath=str(ruta))
    perfil=json.loads((RAIZ/entrada['perfil'].removeprefix('res://')).read_text(encoding='utf-8')) if entrada['perfil'] else {}
    direccion=Direccion(perfil)
    anatomia=[o for o in bpy.data.collections['01_Anatomia'].objects if o.type=='MESH']
    ropa=[o for o in bpy.data.collections['02_Indumentaria'].objects if o.type=='MESH']
    raiz=anatomia[0].parent
    rigs=[o for o in raiz.children if o.type=='ARMATURE']
    piezas=anatomia+ropa
    pesos=firma_pesos(piezas)
    colores=firma_colores(piezas)
    huesos=firma_esqueleto(rigs)
    equipos={o.name:coordenadas(o).tobytes() for o in ropa}
    originales={o.name:coordenadas(o) for o in anatomia}
    cambios=aplicar(anatomia,direccion,raiz)
    desplazamiento=0.0
    error_lateral=0.0
    cuerpo_intacto=True
    for objeto in anatomia:
        antes=originales[objeto.name]
        despues=coordenadas(objeto)
        matriz=raiz.matrix_world.inverted()@objeto.matrix_world
        for i in range(len(objeto.data.vertices)):
            a=matriz@Vector(antes[i*3:i*3+3]);b=matriz@Vector(despues[i*3:i*3+3])
            error_lateral=max(error_lateral,abs(a.x-b.x),abs(a.z-b.z))
            desplazamiento=max(desplazamiento,(a-b).length)
            if a.z<direccion.alto(3.34) and (a-b).length>1e-6:cuerpo_intacto=False
    controles={
        'pesos_intactos':pesos==firma_pesos(piezas),
        'colores_materiales_intactos':colores==firma_colores(piezas),
        'esqueleto_intacto':huesos==firma_esqueleto(rigs),
        'equipo_intacto':all(equipos[o.name]==coordenadas(o).tobytes() for o in ropa),
        'ancho_altura_intactos':error_lateral<1e-6,
        'cuerpo_intacto':cuerpo_intacto,
        'ajuste_aplicado':all(json.loads(o.get(PROPIEDAD,'null'))==configuracion(direccion)
            for o in anatomia if not o.name.startswith(('Ojo_','Iris_','Pupila_'))),
    }
    if not all(controles.values()):raise RuntimeError(f"No guardar {entrada['id']}: {controles}")
    exportar(raiz,piezas,rigs,RAIZ/entrada['modelo'].removeprefix('res://'),articulado)
    if entrada['id']=='portavoz_klaimyr':
        exportar(raiz,piezas,rigs,RAIZ/'personajes/modelos/klaimyr/portavoz_jugable.glb',True)
    raiz['ajuste_hocico']='30/11/2026: hocico acortado por pedido del creador; ver ajustes_hocicos.json'
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(ruta))
    meta=ruta.with_suffix('.json')
    if meta.exists():
        datos=json.loads(meta.read_text(encoding='utf-8'))
        datos['ajuste_hocico']=configuracion(direccion)
        # Las fuentes de las copias ya se actualizaron en el recorrido del catálogo.
        if 'fuente' in datos:
            datos['sha256_fuente']=hashlib.sha256((RAIZ/datos['fuente']).read_bytes()).hexdigest()
        meta.write_text(json.dumps(datos,ensure_ascii=False,indent=2),encoding='utf-8')
    actualizar_medidas(ruta,piezas)
    resultado={'id':entrada['id'],'nativo':entrada['nativo'],'vertices_ajustados':cambios,
        'retraccion_maxima_m':desplazamiento*abs(raiz.scale.z),'controles':controles}
    print('HOCICO_ACTUALIZADO',json.dumps(resultado),flush=True)
    return resultado


def ejecutar():
    SALIDA.mkdir(exist_ok=True)
    catalogo=json.loads((RAIZ/'personajes/modelos/klaimyr/catalogo/catalogo.json').read_text(encoding='utf-8'))
    if '--solo-medidas' in sys.argv:
        for entrada in catalogo:
            ruta=RAIZ/entrada['nativo'].removeprefix('res://')
            bpy.ops.wm.open_mainfile(filepath=str(ruta))
            piezas=[o for nombre in ['01_Anatomia','02_Indumentaria'] for o in bpy.data.collections[nombre].objects if o.type=='MESH']
            actualizar_medidas(ruta,piezas)
        print('MEDIDAS_HOCICOS: 13 fichas actualizadas sin alterar mallas',flush=True)
        return
    resultados=[actualizar(entrada) for entrada in catalogo]
    for ident,perfil in [('bandido_robusto',''),('jefe_ocre','res://arte_fuente/estudios_klaimyr/perfiles/jefe_ocre.json')]:
        resultados.append(actualizar({'id':ident+'_jugable',
            'nativo':f'res://arte_fuente/estudios_klaimyr/{ident}_jugable.blend',
            'modelo':f'res://personajes/modelos/klaimyr/{ident}_jugable.glb','perfil':perfil},True))
    for dato in catalogo:
        ident=dato['id']
        nativo=RAIZ/f'arte_fuente/estudios_klaimyr/variantes_jugables/{ident}.blend'
        if not nativo.exists():continue
        resultados.append(actualizar({'id':ident+'_animado',
            'nativo':'res://'+nativo.relative_to(RAIZ).as_posix(),
            'modelo':f'res://personajes/modelos/klaimyr/variantes_jugables/{ident}.glb','perfil':dato['perfil']},True))
    (SALIDA/'auditoria.json').write_text(json.dumps(resultados,ensure_ascii=False,indent=2),encoding='utf-8')
    print('HOCICOS_KLAIMYR_FINAL',len(resultados),'nativos;',len(resultados)+1,'GLB; controles correctos',flush=True)


if __name__=='__main__':ejecutar()
