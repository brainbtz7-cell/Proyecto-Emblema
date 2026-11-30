"""Preparación compartida de copias jugables; nunca escribe sobre el estudio fuente."""
import bpy, math, json, hashlib
from pathlib import Path
from mathutils import Vector, Matrix
from direccion_klaimyr import Direccion

RAIZ = Path(__file__).resolve().parents[2]

def preparar(fuente, destino, exportacion, nombre_raiz, identidad, perfil=None):
    bpy.ops.wm.open_mainfile(filepath=str(fuente))
    raiz = bpy.data.objects[nombre_raiz]
    direccion = Direccion(perfil) if perfil else None
    anatomia = list(bpy.data.collections['01_Anatomia'].objects)
    ropa = list(bpy.data.collections['02_Indumentaria'].objects)
    piezas = [o for o in anatomia + ropa if o.type == 'MESH']

    def activar(objeto):
        bpy.ops.object.select_all(action='DESELECT')
        objeto.select_set(True)
        bpy.context.view_layer.objects.active = objeto

    # Solo la copia jugable reduce densidad; el rostro aprobado permanece en la fuente.
    antes = sum(len(o.data.polygons) for o in piezas)
    for objeto in piezas:
        activar(objeto)
        if objeto.name == 'Cuerpo_organico' or len(objeto.data.polygons) > 1800:
            mod = objeto.modifiers.new('Densidad de juego', 'DECIMATE')
            mod.ratio = .28 if objeto.name == 'Cuerpo_organico' else .65
            bpy.ops.object.modifier_apply(modifier=mod.name)

    huesos = {}
    def hueso(nombre,a,b,padre):
        def adaptar(p):
            v = Vector(p)
            if direccion:
                if nombre.startswith(('Brazo','Antebrazo','Mano')):v.x *= perfil['brazos_pos']
                elif nombre.startswith(('Muslo','Pierna','Pie')):v.x *= perfil['piernas_sep']
                elif nombre.startswith('Cola'):v=direccion.cola(v)
                v = direccion.punto(v, True)
            return v
        huesos[nombre] = (adaptar(a),adaptar(b),padre)
    hueso('Raiz',(0,0,0),(0,0,.2),None)
    for nombre,a,b,padre in [('Pelvis',1.65,1.94,'Raiz'),('Columna',1.94,2.62,'Pelvis'),('Torax',2.62,3.28,'Columna'),('Cuello',3.28,3.62,'Torax'),('Cabeza',3.62,4.14,'Cuello')]:
        hueso(nombre,(0,0,a),(0,0,b),padre)
    for lado,sufijo in [(-1,'Derecho'),(1,'Izquierdo')]:
        a=(lado*.81,0,3.03);b=(lado*1.06,-.025,2.44);c=(lado*1.18,-.18,1.70)
        hueso('Brazo'+sufijo,a,b,'Torax')
        hueso('Antebrazo'+sufijo,b,c,'Brazo'+sufijo)
        hueso('Mano'+sufijo,c,(lado*1.18,-.24,1.46),'Antebrazo'+sufijo)
        a=(lado*.56,.025,1.57);b=(lado*.65,-.16,1.01);c=(lado*.68,-.055,.33)
        hueso('Muslo'+sufijo,a,b,'Pelvis')
        hueso('Pierna'+sufijo,b,c,'Muslo'+sufijo)
        hueso('Pie'+sufijo,c,(lado*.71,-.69,.14),'Pierna'+sufijo)
    cola = [(0,.30,1.68),(0,.77,1.38),(.22,1.25,1.09),(.63,1.63,.91),(1.11,1.80,.89),(1.55,1.81,1.01),(1.94,1.78,1.17)]
    for i in range(len(cola)-1):hueso('Cola'+str(i),cola[i],cola[i+1],'Pelvis' if i==0 else 'Cola'+str(i-1))
    if perfil and perfil.get('arma') in ['tridente','espada']:
        # Agarre en el asta a la altura de la mano derecha del estudio.
        a = direccion.punto(Vector((-1.18*perfil['brazos_pos'],-.29,1.70)))
        huesos['Arma'] = (a, a+Vector((0,0,.25)), 'Raiz')
    datos=bpy.data.armatures.new('Esqueleto '+identidad)
    rig=bpy.data.objects.new('Rig'+identidad.replace(' ',''),datos)
    bpy.context.scene.collection.objects.link(rig)
    rig.parent=raiz
    activar(rig)
    bpy.ops.object.mode_set(mode='EDIT')
    for nombre,(a,b,padre) in huesos.items():
        h=datos.edit_bones.new(nombre);h.head=a;h.tail=b
        if padre:h.parent=datos.edit_bones[padre]
    bpy.ops.object.mode_set(mode='OBJECT')
    rig.show_in_front=True
    datos.display_type='STICK'
    if 'Arma' in datos.bones:datos.bones['Arma'].use_deform=False

    def distancia(q,nombre):
        a,b,_=huesos[nombre];eje=b-a
        t=max(0,min(1,(q-a).dot(eje)/eje.length_squared))
        return (q-a-eje*t).length

    def alto(z):return direccion.alto(z) if direccion else z

    sin_peso=0
    metodo_piel='difusion'
    for objeto in piezas:
        if objeto.name == 'Cuerpo_organico':
            # Difusión de pesos sobre la piel conectada: evita arrastrar el vientre con el antebrazo.
            transformacion_original=objeto.matrix_world.copy()
            activar(objeto)
            rig.select_set(True)
            bpy.context.view_layer.objects.active=rig
            bpy.ops.object.parent_set(type='ARMATURE_AUTO')
            # La exportación usa la misma raíz para piel y ropa, sin heredar dos veces el rig.
            objeto.parent=raiz
            objeto.matrix_parent_inverse=Matrix.Identity(4)
            objeto.matrix_world=transformacion_original
            bpy.context.view_layer.update()
            vacios=sum(1 for v in objeto.data.vertices if not v.groups or sum(g.weight for g in v.groups)<.001)
            if not vacios:continue
            # Algunas siluetas estrechas no admiten difusión. Se asignan regiones anatómicas,
            # sin dejar vértices libres ni acercar el vientre a los huesos de los brazos.
            metodo_piel='regional'
            objeto.vertex_groups.clear()
            for modificador in list(objeto.modifiers):
                if modificador.type=='ARMATURE':objeto.modifiers.remove(modificador)
        matriz=raiz.matrix_world.inverted()@objeto.matrix_world
        for nombre in huesos:objeto.vertex_groups.new(name=nombre)
        nombre=objeto.name
        centro=sum(((matriz@v.co).x for v in objeto.data.vertices))/max(1,len(objeto.data.vertices))
        sufijo_objeto='Derecho' if centro<0 else 'Izquierdo'
        rigido=None
        if nombre.startswith(('Cresta','Corona','Ojo_','Iris_','Pupila_')):rigido='Cabeza'
        elif nombre.startswith('Aleta de antebrazo'):rigido='Antebrazo'+sufijo_objeto
        elif nombre.startswith(('Garra de mano','Garra de pulgar')):rigido='Mano'+sufijo_objeto
        elif nombre.startswith('Garra del pie'):rigido='Pie'+sufijo_objeto
        elif ('tridente' in nombre or 'espada' in nombre) and 'Arma' in huesos:rigido='Arma'
        elif nombre.startswith('Equipo_Chaleco') or (perfil and nombre.startswith('Equipo_Broche del chaleco')):rigido='Torax'
        elif perfil and nombre.startswith(('Equipo_Tahal','Equipo_Hebilla tahal','Equipo_Banda pectoral','Equipo_Tirante pectoral','Equipo_Pañuelo')):rigido='Torax'
        elif perfil and nombre.startswith('Equipo_Hombrera'):rigido='Brazo'+sufijo_objeto
        elif nombre.startswith('Equipo_') and not (perfil and nombre.startswith('Equipo_Pantalon')):rigido='Pelvis'
        for v in objeto.data.vertices:
            q=matriz@v.co
            if rigido:pesos=[(rigido,1.0)]
            else:
                sufijo='Derecho' if q.x<0 else 'Izquierdo'
                if perfil and nombre.startswith('Equipo_Pantalon'):candidatos=['Muslo'+sufijo_objeto,'Pierna'+sufijo_objeto,'Pelvis']
                elif (q.y>.48 and q.z<alto(2.12)) or abs(q.x)>1.65:candidatos=['Cola'+str(i) for i in range(6)]
                elif q.z>alto(3.50):candidatos=['Cuello','Cabeza']
                elif ((abs(q.x)>.90*(perfil['brazos_pos'] if perfil else 1) and q.z>alto(1.20)) or (abs(q.x)>.58*(perfil['brazos_pos'] if perfil else 1) and q.z>alto(2.72 if nombre=='Cuerpo_organico' else 1.95))) and not (nombre=='Cuerpo_organico' and q.y<-.45 and q.z<alto(2.72)):candidatos=['Brazo'+sufijo,'Antebrazo'+sufijo,'Mano'+sufijo,'Torax']
                elif q.z<alto(1.83):candidatos=['Muslo'+sufijo,'Pierna'+sufijo,'Pie'+sufijo,'Pelvis']
                else:candidatos=['Pelvis','Columna','Torax','Cuello','Cabeza']
                cercanos=sorted((distancia(q,n),n) for n in candidatos)[:3]
                minimo=cercanos[0][0]
                valores=[(n,math.exp(-((d-minimo)/.16)**2)/(d+.09)**2) for d,n in cercanos]
                suma=sum(w for _,w in valores)
                pesos=[(n,w/suma) for n,w in valores]
            for n,w in pesos:objeto.vertex_groups[n].add([v.index],w,'REPLACE')
            sin_peso += int(not pesos)
        mod=objeto.modifiers.new('Deformacion Klaimyr','ARMATURE')
        mod.object=rig
        mod.use_deform_preserve_volume=True

    if 'Arma' in datos.bones:datos.bones['Arma'].use_deform=True
    raiz['estado']=identidad+': copia jugable del estudio por referencia, rig y pesos iniciales'
    raiz['fuente_intacta']=str(fuente.relative_to(RAIZ))
    activar(raiz)
    for objeto in piezas+[rig]:objeto.select_set(True)
    argumentos=dict(filepath=str(exportacion),export_format='GLB',use_selection=True,export_animations=False,export_cameras=False,export_lights=False,export_apply=False,export_skins=True,export_materials='EXPORT')
    if 'export_all_vertex_colors' in bpy.ops.export_scene.gltf.get_rna_type().properties.keys():argumentos['export_all_vertex_colors']=True
    bpy.ops.export_scene.gltf(**argumentos)
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(destino))
    resumen={'fuente':str(fuente.relative_to(RAIZ)),'sha256_fuente':hashlib.sha256(fuente.read_bytes()).hexdigest(),'huesos':len(huesos),'caras_antes':antes,'caras_juego':sum(len(o.data.polygons) for o in piezas),'vertices_sin_peso':sin_peso,'metodo_piel':metodo_piel,'perfil':perfil.get('id') if perfil else 'bandido_robusto', 'animaciones':'Procedurales en Godot; no son clips horneados','estado':'Integracion de prueba; retopologia y pulido de pesos pendientes'}
    destino.with_suffix('.json').write_text(json.dumps(resumen,ensure_ascii=False,indent=2),encoding='utf-8')
    print('KLAIMYR_JUGABLE',json.dumps(resumen,ensure_ascii=False),flush=True)
