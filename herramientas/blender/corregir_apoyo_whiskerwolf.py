"""Corrige apoyos en las acciones recibidas, conservando caminar y la figura original."""
import bpy, pathlib, json, sys, math, hashlib, struct, shutil
from mathutils import Vector, Matrix
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent))
from apoyos_piel_lineal import MuestreadorApoyos

RAIZ = pathlib.Path(__file__).resolve().parents[2]
opciones = dict(a[2:].split('=',1) for a in sys.argv if a.startswith('--') and '=' in a)
trabajo = pathlib.Path(opciones['trabajo'])
salida = pathlib.Path(opciones['salida'])
salida.mkdir(parents=True, exist_ok=True)
ajustes = json.loads((RAIZ/'arte_fuente/companero_whiskerwolf_20261215/correccion.json').read_text(encoding='utf8'))
bpy.ops.wm.open_mainfile(filepath=str(trabajo/'fuente_importada.blend'))
bpy.context.preferences.filepaths.save_version = 0
bpy.context.preferences.filepaths.file_preview_type = 'NONE'
rig = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
malla = next(o for o in bpy.data.objects if o.type == 'MESH')
rig.data.pose_position = 'POSE'
rig.animation_data_create()
fuentes = list(bpy.data.actions)
cadenas = {
    'delantera_derecha':['frontLeg.R_02','frontLeg.R_03','frontLeg.R_04'],
    'delantera_izquierda':['frontLeg.L_02','frontLeg.L_03','frontLeg.L_04'],
    'trasera_derecha':['rearLeg.R_01','rearLeg.R_02','rearLeg.R_03','rearFoot.R_01'],
    'trasera_izquierda':['rearLeg.L_01','rearLeg.L_02','rearLeg.L_03','rearFoot.L_01'],
}
dedos = {'delantera_derecha':'other.R_01','delantera_izquierda':'other.L_01'}
regiones = {}
for nombre,cadena in cadenas.items():
    grupos = [cadena[-1]] + ([dedos[nombre]] if nombre in dedos else [])
    ids = {malla.vertex_groups[n].index for n in grupos}
    regiones[nombre] = [v.index for v in malla.data.vertices
        if (malla.matrix_world@v.co).z < ajustes['altura_region_pata_metros']
        and sum(g.weight for g in v.groups if g.group in ids) > ajustes['fraccion_peso_para_suela']]
    assert regiones[nombre], 'Falta una región de apoyo: '+nombre
muestreador = MuestreadorApoyos(rig,malla,regiones)
# Se evalúan sólo las suelas: evita deformar cien mil vértices en cada ensayo de IK.
for modificador in malla.modifiers:modificador.show_viewport = False

def curvas(accion):
    return [f for capa in accion.layers for franja in capa.strips for canal in franja.channelbags for f in canal.fcurves]

def huella(accion):
    h = hashlib.sha256()
    for f in curvas(accion):
        h.update((f.data_path+str(f.array_index)).encode())
        for p in f.keyframe_points:
            h.update(struct.pack('<ff',*p.co))
            h.update(p.interpolation.encode())
    return h.hexdigest()

def activar(accion, fotograma):
    rig.animation_data.action = accion
    rig.animation_data.action_slot = accion.slots[0]
    bpy.context.scene.frame_set(int(fotograma),subframe=fotograma-int(fotograma))
    bpy.context.view_layer.update()

def alturas():
    return muestreador.alturas()

def global_hueso(nombre):
    return rig.matrix_world@rig.pose.bones[nombre].matrix

def fijar_global(nombre, matriz):
    rig.pose.bones[nombre].matrix = rig.matrix_world.inverted()@matriz

def resolver_cadena(nombre, elevacion):
    cadena = cadenas[nombre]
    matrices = [global_hueso(n).copy() for n in cadena]
    originales = [m.translation.copy() for m in matrices]
    puntos = [p.copy() for p in originales]
    largos = [(puntos[i+1]-puntos[i]).length for i in range(len(puntos)-1)]
    destino = puntos[-1]+Vector((0,0,elevacion))
    inicio = puntos[0].copy()
    distancia = (destino-inicio).length
    if distancia >= sum(largos)-.000001:
        destino = inicio+(destino-inicio).normalized()*(sum(largos)-.000001)
    # FABRIK conserva longitudes y parte de la flexión del clip, sin cambiar el enlace.
    for _ in range(ajustes['iteraciones_cadena']):
        puntos[-1] = destino.copy()
        for i in range(len(puntos)-2,-1,-1):
            puntos[i] = puntos[i+1]+(puntos[i]-puntos[i+1]).normalized()*largos[i]
        puntos[0] = inicio.copy()
        for i in range(len(puntos)-1):
            puntos[i+1] = puntos[i]+(puntos[i+1]-puntos[i]).normalized()*largos[i]
        if (puntos[-1]-destino).length < .000005:break
    desplazamiento = puntos[-1]-originales[-1]
    matriz_dedos = global_hueso(dedos[nombre]).copy() if nombre in dedos else None
    for i,n in enumerate(cadena[:-1]):
        anterior = (originales[i+1]-originales[i]).normalized()
        nuevo = (puntos[i+1]-puntos[i]).normalized()
        giro = anterior.rotation_difference(nuevo).to_matrix()
        matriz = (giro@matrices[i].to_3x3()).to_4x4()
        matriz.translation = puntos[i]
        fijar_global(n,matriz)
        bpy.context.view_layer.update()
    matriz = matrices[-1].copy()
    matriz.translation = puntos[-1]
    fijar_global(cadena[-1],matriz)
    if matriz_dedos is not None:
        matriz_dedos.translation += desplazamiento
        fijar_global(dedos[nombre],matriz_dedos)
    bpy.context.view_layer.update()

afectados = set(n for c in cadenas.values() for n in c)|set(dedos.values())
informe = {'configuracion':ajustes,'clips':{},'huesos':len(rig.data.bones),'vertices':len(malla.data.vertices),'caras':len(malla.data.polygons)}
salidas = []
for fuente in fuentes:
    corto = fuente.name.split('|')[-1]
    frames = range(int(fuente.frame_range[0]),int(fuente.frame_range[1])+1)
    datos = {'antes':{},'despues':{},'fotogramas':len(frames),'huella_fuente':huella(fuente),'elevacion_maxima':0.0}
    minimos = {n:math.inf for n in cadenas}
    por_frame = {}
    for f in frames:
        activar(fuente,f)
        por_frame[f] = alturas()
        for n,z in por_frame[f].items():minimos[n] = min(minimos[n],z)
    datos['antes'] = minimos
    if corto in [ajustes['clip_referencia_sin_modificar'],ajustes['clip_nado']]:
        corregida = fuente.copy()
        datos['despues'] = minimos.copy()
        datos['sin_modificar'] = huella(corregida) == datos['huella_fuente']
    else:
        resultados = {}
        finales = {n:math.inf for n in cadenas}
        for f in frames:
            activar(fuente,f)
            inicio_patas = {n:global_hueso(c[-1]).translation.copy() for n,c in cadenas.items()}
            for intento in range(ajustes['iteraciones_apoyo']):
                apoyos = alturas()
                pendientes = {n:ajustes['margen_apoyo_metros']-z for n,z in apoyos.items() if z<ajustes['margen_apoyo_metros']-.0001}
                if not pendientes:break
                for nombre,elevacion in pendientes.items():
                    assert elevacion<ajustes['limite_correccion_metros'], (corto,f,nombre,elevacion)
                    resolver_cadena(nombre,elevacion+.0005)
            resultado = alturas()
            for n,z in resultado.items():
                finales[n] = min(finales[n],z)
                datos['elevacion_maxima'] = max(datos['elevacion_maxima'],(global_hueso(cadenas[n][-1]).translation-inicio_patas[n]).length)
            resultados[f] = {n:rig.pose.bones[n].matrix_basis.copy() for n in afectados}
        corregida = fuente.copy()
        bolsa = corregida.layers[0].strips[0].channelbag(corregida.slots[0])
        for curva in list(bolsa.fcurves):
            if any(curva.data_path.startswith('pose.bones["'+n+'"]') for n in afectados):bolsa.fcurves.remove(curva)
        for nombre in afectados:
            canales = {t:[bolsa.fcurves.new('pose.bones["'+nombre+'"].'+t,index=i) for i in range(c)]
                       for t,c in [('location',3),('rotation_quaternion',4),('scale',3)]}
            anterior = None
            for f in frames:
                posicion,giro,escala = resultados[f][nombre].decompose()
                if anterior is not None and anterior.dot(giro)<0:giro.negate()
                anterior = giro.copy()
                for tipo,valores in [('location',posicion),('rotation_quaternion',giro),('scale',escala)]:
                    for curva,valor in zip(canales[tipo],valores):
                        k=curva.keyframe_points.insert(f,valor,options={'FAST'});k.interpolation='LINEAR'
            for curvas_tipo in canales.values():
                for curva in curvas_tipo:curva.update()
        datos['despues'] = finales
    corregida.name = corto
    corregida.use_fake_user = True
    salidas.append(corregida)
    informe['clips'][corto] = datos
    print('CORRECCION',corto,json.dumps(datos),flush=True)

for accion in salidas:
    if accion.name in [ajustes['clip_referencia_sin_modificar'],ajustes['clip_nado']]:continue
    bolsa=accion.layers[0].strips[0].channelbag(accion.slots[0])
    canales={(f.data_path,f.array_index):f for f in bolsa.fcurves}
    adicionales=0
    for division in ajustes['subdivisiones_revision']:
        inicio,fin=map(int,accion.frame_range)
        for paso in range((fin-inicio)*division+1):
            t=inicio+paso/division
            activar(accion,t)
            if min(alturas().values())>=ajustes['margen_apoyo_metros']*.5:continue
            for intento in range(ajustes['iteraciones_apoyo']):
                apoyos=alturas()
                pendientes={n:ajustes['margen_apoyo_metros']-z for n,z in apoyos.items() if z<ajustes['margen_apoyo_metros']-.0001}
                if not pendientes:break
                for nombre,elevacion in pendientes.items():resolver_cadena(nombre,elevacion+.0005)
            for nombre in afectados:
                posicion,giro,escala=rig.pose.bones[nombre].matrix_basis.decompose()
                ruta='pose.bones["'+nombre+'"].'
                anterior=Vector([canales[(ruta+'rotation_quaternion',i)].evaluate(t) for i in range(4)])
                if sum(anterior[i]*giro[i] for i in range(4))<0:giro.negate()
                for tipo,valores in [('location',posicion),('rotation_quaternion',giro),('scale',escala)]:
                    for i,valor in enumerate(valores):
                        curva=canales[(ruta+tipo,i)]
                        llave=curva.keyframe_points.insert(t,valor,options={'FAST'});llave.interpolation='LINEAR'
                        curva.update()
            adicionales+=1
    informe['clips'][accion.name]['fotogramas_intermedios_corregidos']=adicionales
    print('INTERPOLACION',accion.name,'correcciones',adicionales,flush=True)

rig.animation_data.action = None
for fuente in fuentes:bpy.data.actions.remove(fuente)
from exportar_whiskerwolf import exportar
exportar(trabajo,salida,ajustes)
(salida/'informe_correccion.json').write_text(json.dumps(informe,ensure_ascii=False,indent=2),encoding='utf8')
print('WHISKERWOLF_EXPORTADO',str(salida),flush=True)
