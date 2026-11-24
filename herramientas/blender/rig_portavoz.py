"""Rig inicial del Portavoz: pesos editables y exportación independiente del estudio estático."""
import bpy,math
from mathutils import Vector

def construir(ctx,raiz,argumentos_exportacion):
    if not ctx['PERFIL'].get('rig_jugable'):return
    d=ctx['DIRECCION'];p=ctx['PERFIL'];huesos={}
    def punto(x,y,z):return d.punto(Vector((x,y,z)),True)
    def hueso(nombre,a,b,padre):huesos[nombre]=(Vector(a),Vector(b),padre)
    hueso('Raiz',(0,0,0),(0,0,.20),None)
    for nombre,a,b,padre in [('Pelvis',1.65,1.94,'Raiz'),('Columna',1.94,2.62,'Pelvis'),('Torax',2.62,3.28,'Columna'),('Cuello',3.28,3.62,'Torax'),('Cabeza',3.62,4.26,'Cuello')]:
        hueso(nombre,punto(0,0,a),punto(0,0,b),padre)
    for lado,sufijo in [(-1,'Derecho'),(1,'Izquierdo')]:
        a=punto(lado*.81*p['brazos_pos'],0,3.03);b=punto(lado*1.06*p['brazos_pos'],-.025,2.44);c=punto(lado*1.18*p['brazos_pos'],-.18,1.70)
        hueso('Brazo'+sufijo,a,b,'Torax');hueso('Antebrazo'+sufijo,b,c,'Brazo'+sufijo);hueso('Mano'+sufijo,c,punto(lado*1.18*p['brazos_pos'],-.24,1.46),'Antebrazo'+sufijo)
        a=punto(lado*.56*p['piernas_sep'],.025,1.57);b=punto(lado*.65*p['piernas_sep'],-.16,1.01);c=punto(lado*.68*p['piernas_sep'],-.055,.33)
        hueso('Muslo'+sufijo,a,b,'Pelvis');hueso('Pierna'+sufijo,b,c,'Muslo'+sufijo);hueso('Pie'+sufijo,c,punto(lado*.71*p['piernas_sep'],-.69,.14),'Pierna'+sufijo)
    cola=[d.punto(d.cola(Vector(v)),True) for v in ctx['puntos_cola']]
    for i in range(len(cola)-1):hueso('Cola'+str(i),cola[i],cola[i+1],'Pelvis' if i==0 else 'Cola'+str(i-1))
    datos=bpy.data.armatures.new('Esqueleto Portavoz');rig=bpy.data.objects.new('RigPortavoz',datos);bpy.context.scene.collection.objects.link(rig);rig.parent=raiz
    ctx['activar'](rig);bpy.ops.object.mode_set(mode='EDIT')
    for nombre,(a,b,padre) in huesos.items():
        h=datos.edit_bones.new(nombre);h.head=a;h.tail=b
        if padre:h.parent=datos.edit_bones[padre]
    bpy.ops.object.mode_set(mode='OBJECT');rig.show_in_front=True;datos.display_type='STICK'
    torso=['Pelvis','Columna','Torax','Cuello','Cabeza'];colas=['Cola'+str(i) for i in range(len(cola)-1)]
    def distancia(v,nombre):
        a,b,_=huesos[nombre];eje=b-a;t=max(0,min(1,(v-a).dot(eje)/eje.length_squared))
        return (v-a-eje*t).length
    total=0
    for objeto in ctx['ANATOMIA']+ctx['ROPA']:
        matriz=raiz.matrix_world.inverted()@objeto.matrix_world
        for nombre in huesos:objeto.vertex_groups.new(name=nombre)
        nombre_objeto=objeto.name
        cabeza=nombre_objeto.startswith(('Cresta','Corona','Nervadura cefalica','Borde dentado','Ojo_','Iris_','Pupila_'))
        prenda=nombre_objeto.startswith(('Equipo_Pano','Equipo_Cinturon','Equipo_Faja','Equipo_Hebilla circular cintura'))
        sufijo_objeto='Derecho' if sum((matriz@v.co).x for v in objeto.data.vertices)/max(1,len(objeto.data.vertices))<0 else 'Izquierdo'
        rigido=None
        if nombre_objeto.startswith('Aleta de antebrazo'):rigido='Antebrazo'+sufijo_objeto
        if nombre_objeto.startswith(('Garra de mano','Garra de pulgar')):rigido='Mano'+sufijo_objeto
        if nombre_objeto.startswith('Garra del pie'):rigido='Pie'+sufijo_objeto
        for v in objeto.data.vertices:
            q=matriz@v.co
            if cabeza:pesos=[('Cabeza',1)]
            elif prenda:pesos=[('Pelvis',1)]
            elif rigido:pesos=[(rigido,1)]
            else:
                sufijo='Derecho' if q.x<0 else 'Izquierdo'
                if q.y>.48 and q.z<d.alto(2.12):candidatos=colas
                elif abs(q.x)>1.65:candidatos=colas
                elif q.z>d.alto(3.50):candidatos=['Cuello','Cabeza']
                elif (abs(q.x)>.90*p['brazos_pos'] and q.z>d.alto(1.20)) or (abs(q.x)>.58*p['brazos_pos'] and q.z>d.alto(1.95)):candidatos=['Brazo'+sufijo,'Antebrazo'+sufijo,'Mano'+sufijo,'Torax']
                elif q.z<d.alto(1.83):candidatos=['Muslo'+sufijo,'Pierna'+sufijo,'Pie'+sufijo,'Pelvis']
                else:candidatos=torso
                cercanos=sorted([(distancia(q,n),n) for n in candidatos])[:3]
                minimo=cercanos[0][0]
                valores=[(n,math.exp(-((dist-minimo)/.16)**2)/(dist+.09)**2) for dist,n in cercanos]
                suma=sum(w for _,w in valores);pesos=[(n,w/suma) for n,w in valores]
            for nombre,peso in pesos:objeto.vertex_groups[nombre].add([v.index],peso,'REPLACE')
            total+=1
        modificador=objeto.modifiers.new('Deformacion Portavoz','ARMATURE');modificador.object=rig;modificador.use_deform_preserve_volume=True
    ctx['activar'](raiz)
    for o in ctx['ANATOMIA']+ctx['ROPA']+[rig]:o.select_set(True)
    ruta=ctx['RAIZ']/'personajes/modelos/klaimyr/portavoz_jugable.glb'
    argumentos=dict(argumentos_exportacion);argumentos.update(filepath=str(ruta),export_apply=False,export_skins=True)
    bpy.ops.export_scene.gltf(**argumentos)
    raiz['estado']='Portavoz jugable: rig inicial y animacion procedural; retopologia final pendiente'
    print('RIG_PORTAVOZ',len(huesos),'huesos;',total,'vertices con pesos; exportacion',ruta,flush=True)
