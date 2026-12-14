"""Inspección estática de FBX binario dentro de ZIP, sin importar al motor."""
import collections
import hashlib
import json
import pathlib
import struct
import sys
import zipfile
import zlib

origen = pathlib.Path(sys.argv[1])
salida = pathlib.Path(sys.argv[2])
salida.mkdir(parents=True, exist_ok=True)
with zipfile.ZipFile(origen) as paquete:
    entradas = [{"archivo": e.filename, "bytes": e.file_size} for e in paquete.infolist()]
    entrada_fbx = next(e for e in paquete.namelist() if e.lower().endswith('.fbx'))
    datos = paquete.read(entrada_fbx)
    texturas = []
    for nombre in paquete.namelist():
        if nombre.lower().endswith('.png'):
            contenido = paquete.read(nombre)
            ancho, alto = struct.unpack_from('>II', contenido, 16)
            texturas.append({"archivo": nombre, "ancho": ancho, "alto": alto})
assert datos[:23] == b'Kaydara FBX Binary  \x00\x1a\x00', 'FBX no binario'
version = struct.unpack_from('<I', datos, 23)[0]
formato = '<QQQB' if version >= 7500 else '<IIIB'
cabecera = struct.calcsize(formato)

def propiedad(pos):
    tipo = chr(datos[pos]); pos += 1
    escalares = {'Y':'h', 'C':'?', 'I':'i', 'F':'f', 'D':'d', 'L':'q'}
    if tipo in escalares:
        fmt = '<' + escalares[tipo]
        return struct.unpack_from(fmt, datos, pos)[0], pos + struct.calcsize(fmt)
    if tipo in 'SR':
        largo = struct.unpack_from('<I', datos, pos)[0]; pos += 4
        valor = datos[pos:pos+largo]
        if tipo == 'S': valor = valor.decode('utf-8', errors='replace').replace('\x00\x01', '::')
        else: valor = {'bytes_crudos': largo}
        return valor, pos+largo
    if tipo in 'fdlibc':
        cantidad, codificacion, largo = struct.unpack_from('<III', datos, pos); pos += 12
        return {'tipo': tipo, 'cantidad': cantidad, 'codificacion': codificacion, 'pos': pos, 'largo': largo}, pos+largo
    raise ValueError((tipo, pos))

def nodo(pos):
    fin, cantidad, largo_props, largo_nombre = struct.unpack_from(formato, datos, pos)
    if fin == 0: return None, pos+cabecera
    pos += cabecera
    nombre = datos[pos:pos+largo_nombre].decode(); pos += largo_nombre
    propiedades = []
    for _ in range(cantidad):
        valor, pos = propiedad(pos); propiedades.append(valor)
    hijos = []
    while pos < fin-cabecera:
        hijo, pos = nodo(pos)
        if hijo is None: break
        hijos.append(hijo)
    return {'nombre': nombre, 'p': propiedades, 'h': hijos}, fin

def arreglo(descriptor):
    bloque = datos[descriptor['pos']:descriptor['pos']+descriptor['largo']]
    if descriptor['codificacion']: bloque = zlib.decompress(bloque)
    tipo = {'f':'f','d':'d','l':'q','i':'i','b':'?','c':'b'}[descriptor['tipo']]
    return struct.unpack('<' + str(descriptor['cantidad']) + tipo, bloque)

def hijo(n, nombre): return next((h for h in n['h'] if h['nombre'] == nombre), None)
def valores(n):
    props = hijo(n, 'Properties70')
    return {p['p'][0]:p['p'][4:] for p in props['h'] if len(p['p']) >= 4} if props else {}

raiz = {}; pos = 27
while pos < len(datos)-cabecera:
    n, pos = nodo(pos)
    if n is None: break
    raiz[n['nombre']] = n
objetos = {n['p'][0]:n for n in raiz['Objects']['h']}
conexiones = [n['p'] for n in raiz['Connections']['h']]
padres = collections.defaultdict(list)
for c in conexiones: padres[c[1]].append(c[2:])
segundo_fbx = 46186158000
pilas = {i:n for i,n in objetos.items() if n['nombre'] == 'AnimationStack'}
animaciones = []
for identificador, n in pilas.items():
    props = valores(n)
    inicio = props.get('LocalStart', [0])[0]
    fin = props.get('LocalStop', [0])[0]
    animaciones.append({'id': identificador, 'nombre': n['p'][1], 'inicio_segundos': inicio/segundo_fbx, 'fin_segundos': fin/segundo_fbx, 'duracion_segundos': (fin-inicio)/segundo_fbx})

def pila_de_curva(curva):
    for padre in padres[curva]:
        for capa in padres[padre[0]]:
            if objetos.get(capa[0],{}).get('nombre') == 'AnimationLayer':
                for pila in padres[capa[0]]:
                    if pila[0] in pilas: return pila[0], padre[0], padre[1:]
    return None

por_pila = collections.defaultdict(lambda: {'curvas':0, 'fps_muestreo':collections.Counter(), 'raiz_traslacion':[]})
for i,n in objetos.items():
    if n['nombre'] != 'AnimationCurve': continue
    enlace = pila_de_curva(i)
    if not enlace: continue
    pila, nodo_curva, eje = enlace
    resumen = por_pila[pila]; resumen['curvas'] += 1
    tiempo = hijo(n, 'KeyTime')
    if tiempo:
        tiempos = arreglo(tiempo['p'][0])
        if len(tiempos)>1:
            salto = tiempos[1]-tiempos[0]
            if salto: resumen['fps_muestreo'][round(segundo_fbx/salto,3)] += 1
    for destino in padres[nodo_curva]:
        modelo = objetos.get(destino[0], {})
        if modelo.get('nombre') == 'Model' and 'Hips' in modelo['p'][1] and 'Lcl Translation' in destino:
            v = hijo(n, 'KeyValueFloat')
            if v:
                vs = arreglo(v['p'][0])
                resumen['raiz_traslacion'].append({'modelo': modelo['p'][1], 'eje':eje, 'primero':vs[0], 'ultimo':vs[-1], 'min':min(vs), 'max':max(vs), 'delta':vs[-1]-vs[0]})
for a in animaciones:
    resumen = por_pila[a['id']]
    resumen['fps_muestreo'] = dict(resumen['fps_muestreo'])
    a.update(resumen)
modelos = [{'id':i,'nombre':n['p'][1],'tipo':n['p'][2], 'transformacion': valores(n)} for i,n in objetos.items() if n['nombre']=='Model']
geometrias = []
for i,n in objetos.items():
    if n['nombre'] != 'Geometry': continue
    vertices = hijo(n,'Vertices'); indices = hijo(n,'PolygonVertexIndex')
    geometrias.append({'nombre': n['p'][1], 'vertices':vertices['p'][0]['cantidad']//3 if vertices else 0, 'poligonos':sum(v<0 for v in arreglo(indices['p'][0])) if indices else 0})
informe = {'origen':str(origen),'sha256_zip':hashlib.file_digest(origen.open('rb'),'sha256').hexdigest(),'version_fbx':version,'entradas':entradas,'texturas':texturas,'globales':valores(raiz['GlobalSettings']),'animaciones':animaciones,'modelos':modelos,'geometrias':geometrias,'tipos_objetos':dict(collections.Counter(n['nombre'] for n in objetos.values()))}
(salida/'inventario_fbx.json').write_text(json.dumps(informe,ensure_ascii=False,indent=2),encoding='utf-8')
print(json.dumps({k:informe[k] for k in ['version_fbx','texturas','globales','animaciones','geometrias','tipos_objetos']}, ensure_ascii=False,indent=2))
print('HUESOS:', ', '.join(m['nombre'] for m in modelos if m['tipo']=='LimbNode'))
