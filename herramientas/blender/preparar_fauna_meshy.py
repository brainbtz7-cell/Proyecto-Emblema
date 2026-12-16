"""Conversión puntual de la fauna del creador, sin render ni cambios al archivo fuente."""
import bpy, hashlib, json, pathlib, sys, zipfile, struct
from mathutils import Vector

op = dict(a[2:].split('=', 1) for a in sys.argv if a.startswith('--') and '=' in a)
raiz = pathlib.Path(__file__).resolve().parents[2]
especie = op['especie']
fuente = pathlib.Path(op['fuente'])
trabajo = pathlib.Path(op['trabajo'])
trabajo.mkdir(parents=True, exist_ok=True)
salida = raiz / 'fauna/modelos/meshy' / (especie + '.glb')
salida.parent.mkdir(parents=True, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0

def limites(objetos):
    bpy.context.view_layer.update()
    puntos = [o.matrix_world @ Vector(c) for o in objetos if o.type == 'MESH' for c in o.bound_box]
    return {'min': [min(p[i] for p in puntos) for i in range(3)],
            'max': [max(p[i] for p in puntos) for i in range(3)]}

anterior = raiz / 'fauna/modelos/aprobados' / (especie + '.glb')
bpy.ops.import_scene.gltf(filepath=str(anterior))
limites_anteriores = limites(list(bpy.context.scene.objects))
bpy.ops.wm.read_factory_settings(use_empty=True)
if fuente.suffix.lower() == '.zip':
    original = trabajo / 'temporal_fuente'
    original.mkdir(exist_ok=True)
    with zipfile.ZipFile(fuente) as z:
        for item in z.infolist():
            nombre = pathlib.PurePosixPath(item.filename).name
            if not nombre or ('character.fbx' in nombre): continue
            if pathlib.Path(nombre).suffix.lower() not in ['.png', '.fbx']: continue
            destino = original / nombre
            with z.open(item) as entrada, destino.open('wb') as f:
                import shutil
                shutil.copyfileobj(entrada, f)
    entrada = next(original.glob('*.fbx'))
    bpy.ops.import_scene.fbx(filepath=str(entrada))
else:
    bpy.ops.import_scene.gltf(filepath=str(fuente))

rig = next(o for o in bpy.context.scene.objects if o.type == 'ARMATURE')
mallas = [o for o in bpy.context.scene.objects if o.type == 'MESH']
if rig.animation_data:
    rig.animation_data.action = None
    for pista in list(rig.animation_data.nla_tracks): rig.animation_data.nla_tracks.remove(pista)
rig.data.pose_position = 'REST'
bpy.context.view_layer.update()
informe = {'especie': especie, 'fuente': str(fuente), 'sha256_fuente': hashlib.file_digest(fuente.open('rb'), 'sha256').hexdigest(),
           'limites_anteriores_blender': limites_anteriores, 'limites_nuevos_blender': limites(mallas),
           'huesos': [{'nombre': b.name, 'padre': b.parent.name if b.parent else None,
                       'cabeza': list(b.head_local), 'punta': list(b.tail_local)} for b in rig.data.bones],
           'acciones': [{'nombre': a.name, 'rango': list(a.frame_range)} for a in bpy.data.actions],
           'fps': bpy.context.scene.render.fps, 'vertices': sum(len(o.data.vertices) for o in mallas),
           'imagenes': [{'nombre': i.name, 'tamano_fuente': list(i.size)} for i in bpy.data.images if i.type == 'IMAGE']}
(trabajo / (especie + '_inspeccion.json')).write_text(json.dumps(informe, ensure_ascii=False, indent=2), encoding='utf-8')
print('INSPECCION_FAUNA', especie, informe['acciones'], informe['limites_nuevos_blender'], flush=True)

if fuente.suffix.lower() == '.zip':
    # Reconstruye PBR desde los mapas recibidos: evita depender de rutas absolutas del FBX.
    mat = bpy.data.materials.new('Uscita_Meshy_PBR')
    mat.use_nodes = True
    principled = mat.node_tree.nodes.get('Principled BSDF')
    principled.inputs['Roughness'].default_value = .7
    for sufijo, entrada in [('', 'Base Color'), ('_roughness', 'Roughness'), ('_metallic', 'Metallic'), ('_normal', 'Normal')]:
        archivo = next(p for p in original.glob('*.png') if p.stem.endswith('All_animation' + sufijo))
        img = bpy.data.images.load(str(archivo), check_existing=True)
        if sufijo: img.colorspace_settings.name = 'Non-Color'
        nodo = mat.node_tree.nodes.new('ShaderNodeTexImage')
        nodo.image = img
        if sufijo == '_normal':
            normal = mat.node_tree.nodes.new('ShaderNodeNormalMap')
            mat.node_tree.links.new(nodo.outputs['Color'], normal.inputs['Color'])
            mat.node_tree.links.new(normal.outputs['Normal'], principled.inputs['Normal'])
        else: mat.node_tree.links.new(nodo.outputs['Color'], principled.inputs[entrada])
    for m in mallas:
        m.data.materials.clear()
        m.data.materials.append(mat)

usadas = set()
for m in mallas:
    for mat in m.data.materials:
        if mat and mat.use_nodes:
            for n in mat.node_tree.nodes:
                if n.type == 'TEX_IMAGE' and n.image: usadas.add(n.image)
for img in usadas:
    w, h = img.size
    if max(w, h) > 2048:
        factor = 2048 / max(w, h)
        img.scale(max(1, round(w * factor)), max(1, round(h * factor)))
    img.pack()

rig.data.pose_position = 'POSE'
for p in rig.pose.bones: p.matrix_basis.identity()
for a in bpy.data.actions:
    partes = a.name.split('|')
    a.name = partes[-2] if partes[-1] == 'BaseLayer' and len(partes)>1 else partes[-1]
    a.use_fake_user = True
for o in bpy.context.scene.objects: o.select_set(False)
rig.select_set(True)
for m in mallas: m.select_set(True)
bpy.context.view_layer.objects.active = rig
bpy.ops.export_scene.gltf(filepath=str(salida), export_format='GLB', use_selection=True,
    export_animations=True, export_animation_mode='ACTIONS', export_frame_range=False,
    export_skins=True, export_all_influences=True, export_morph=True,
    export_apply=False, export_cameras=False, export_lights=False)
# Nombres cortos: Godot extrae las imágenes junto al GLB y Windows limita rutas largas.
contenido = salida.read_bytes()
largo_json = struct.unpack_from('<I', contenido, 12)[0]
gltf = json.loads(contenido[20:20+largo_json])
for i, imagen in enumerate(gltf.get('images', [])): imagen['name'] = 'Mapa_%d' % i
for mat in gltf.get('materials', []):
    pbr = mat.get('pbrMetallicRoughness', {})
    for nombre, textura in [('Color', pbr.get('baseColorTexture')), ('Normal', mat.get('normalTexture')), ('PBR', pbr.get('metallicRoughnessTexture'))]:
        if textura is not None:
            indice = gltf['textures'][textura['index']]['source']
            gltf['images'][indice]['name'] = nombre
datos = json.dumps(gltf, separators=(',', ':')).encode('utf-8')
datos += b' ' * (-len(datos) % 4)
resto = contenido[20+largo_json:]
salida.write_bytes(struct.pack('<4sII', b'glTF', 2, 20+len(datos)+len(resto)) + struct.pack('<II', len(datos), 0x4E4F534A) + datos + resto)
informe['salida'] = str(salida.relative_to(raiz))
informe['sha256_salida'] = hashlib.file_digest(salida.open('rb'), 'sha256').hexdigest()
informe['bytes_salida'] = salida.stat().st_size
informe['texturas_2048'] = [{'nombre': i.name, 'tamano': list(i.size)} for i in usadas]
(trabajo / (especie + '_conversion.json')).write_text(json.dumps(informe, ensure_ascii=False, indent=2), encoding='utf-8')
print('FAUNA_EXPORTADA', especie, salida.stat().st_size, flush=True)
