"""Monta las once piezas aprobadas en metros; conserva UV, texturas y originales."""
import bpy, json, math, pathlib, sys, hashlib
from mathutils import Vector, Matrix

RAIZ = pathlib.Path(__file__).resolve().parents[2]
FUENTE = RAIZ / 'arte_fuente/armas_meshy_20261215'
SALIDA = RAIZ / 'objetos/modelos/armas/meshy'
SALIDA.mkdir(parents=True, exist_ok=True)
AJUSTES = json.loads((FUENTE/'ajustes_montaje.json').read_text(encoding='utf8'))
CONVERSION = Matrix(((1,0,0),(0,0,1),(0,-1,0)))
registros = {}
elegidos = next((a.split('=',1)[1].split(',') for a in sys.argv if a.startswith('--solo=')), list(AJUSTES))
registro_previo = FUENTE/'medidas_y_procedencia.json'
if registro_previo.exists():registros=json.loads(registro_previo.read_text(encoding='utf8'))
for nombre,(largo, agarre, invertir) in AJUSTES.items():
    if nombre not in elegidos:continue
    bpy.ops.wm.read_factory_settings(use_empty=True)
    origen = FUENTE / 'originales' / (nombre+'.glb')
    bpy.ops.import_scene.gltf(filepath=str(origen))
    objetos = [o for o in bpy.context.scene.objects if o.type == 'MESH']
    puntos = [CONVERSION @ (o.matrix_world @ v.co) for o in objetos for v in o.data.vertices]
    centro = sum(puntos,Vector())/len(puntos)
    eje = Vector((0,1,0))
    if nombre not in ['arco','escudo']:
        # PCA de tres dimensiones para enderezar el asta, no la perspectiva de la lámina.
        matriz = Matrix(((0.,0.,0.),(0.,0.,0.),(0.,0.,0.)))
        for p in puntos:
            d = p-centro
            for i in range(3):
                for j in range(3):matriz[i][j] += d[i]*d[j]
        eje = Vector((.1,1.,.1)).normalized()
        for _ in range(48):eje = (matriz@eje).normalized()
        if eje.y < 0:eje = -eje
    if invertir:eje = -eje
    rotacion = eje.rotation_difference(Vector((0,1,0))).to_matrix()
    girados = [rotacion@p for p in puntos]
    minimo = min(p.y for p in girados);maximo = max(p.y for p in girados)
    escala = largo/(maximo-minimo)
    # Centro del asta en una banda del mango, sin desplazar hacia la hoja de un hacha.
    nivel = minimo+agarre/escala
    banda = [p for p in girados if abs(p.y-nivel)<(maximo-minimo)*.025]
    if not banda:banda=girados
    cx = (min(p.x for p in banda)+max(p.x for p in banda))*.5
    cz = (min(p.z for p in banda)+max(p.z for p in banda))*.5
    desplazamiento = Vector((cx,nivel,cz))
    for objeto in objetos:
        mundo = objeto.matrix_world.copy()
        for vertice in objeto.data.vertices:
            punto = ((rotacion@(CONVERSION@(mundo@vertice.co)))-desplazamiento)*escala
            if nombre == 'arco':
                # La pala queda en el plano Y/Z; la cuerda animada conserva sus extremos.
                punto = Vector((-punto.z,punto.y,punto.x))
            if nombre == 'escudo':punto = Vector((-punto.x,punto.y,-punto.z-.045))
            vertice.co = CONVERSION.inverted()@punto
        objeto.parent = None
        objeto.matrix_world = Matrix.Identity(4)
        objeto.name = 'Arma_'+nombre
        objeto.data.name = 'Malla_'+nombre
    if nombre == 'arco':
        for extremo,signo in [('AnclajeSuperior',1),('AnclajeInferior',-1)]:
            todos_arco=[CONVERSION@v.co for o in objetos for v in o.data.vertices]
            limite=max(p.y*signo for p in todos_arco)
            punta=[p for p in todos_arco if p.y*signo>limite-.012]
            punto=sum(punta,Vector())/len(punta)
            marcador=bpy.data.objects.new(extremo,None)
            bpy.context.collection.objects.link(marcador)
            marcador.location=CONVERSION.inverted()@punto
    destino = SALIDA/(nombre+'.glb')
    bpy.ops.export_scene.gltf(filepath=str(destino), export_format='GLB', export_animations=False,
                              export_skins=False, export_yup=True, export_cameras=False,
                              export_lights=False, export_apply=True)
    todos=[CONVERSION@(o.matrix_world@v.co) for o in objetos for v in o.data.vertices]
    medidas=[max(p[i] for p in todos)-min(p[i] for p in todos) for i in range(3)]
    registros[nombre]={'original_sha256':hashlib.sha256(origen.read_bytes()).hexdigest(),
        'modelo_sha256':hashlib.sha256(destino.read_bytes()).hexdigest(),
        'triangulos':sum(len(p.vertices)-2 for o in objetos for p in o.data.polygons),
        'vertices':len(todos),'medidas_metros':medidas,
        'minimo_y':min(p.y for p in todos),'maximo_y':max(p.y for p in todos),
        'agarre_desde_extremo':agarre,'eje_fuente':list(eje),
        'texturas':[{'nombre':i.name,'ancho':i.size[0],'alto':i.size[1]} for i in bpy.data.images if i.size[0]>0]}
    print('ARMA_PREPARADA',nombre,json.dumps(registros[nombre],ensure_ascii=False))
(FUENTE/'medidas_y_procedencia.json').write_text(json.dumps(registros,ensure_ascii=False,indent=2),encoding='utf8')
