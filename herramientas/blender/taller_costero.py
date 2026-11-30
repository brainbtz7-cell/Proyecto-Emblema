"""Primitivas originales compartidas por la fauna y los nuevos habitantes."""
import bpy, math
from mathutils import Vector

def color(hexadecimal):
    rgb=[int(hexadecimal[i:i+2],16)/255 for i in (0,2,4)]
    return tuple(v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4 for v in rgb)

def material(nombre,hexadecimal,metal=0):
    m=bpy.data.materials.new(nombre);m.diffuse_color=(*color(hexadecimal),1)
    if m.node_tree is None:m.use_nodes=True
    n=m.node_tree.nodes.get('Principled BSDF')
    n.inputs['Base Color'].default_value=m.diffuse_color
    n.inputs['Roughness'].default_value=.82;n.inputs['Metallic'].default_value=metal
    return m

def activar(o):
    bpy.ops.object.select_all(action='DESELECT');o.select_set(True)
    bpy.context.view_layer.objects.active=o

def acabado(o,nombre,mat,hueso=None,liso=True):
    o.name=nombre;o.data.materials.append(mat)
    for p in o.data.polygons:p.use_smooth=liso
    if hueso:o['hueso']=hueso
    return o

def ovalo(nombre,p,d,mat,hueso=None,liso=True):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20,ring_count=12,location=p)
    o=bpy.context.object;o.scale=tuple(v*.5 for v in d)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    return acabado(o,nombre,mat,hueso,liso)

def tubo(nombre,a,b,r,mat,r2=None,hueso=None):
    a,b=Vector(a),Vector(b)
    bpy.ops.mesh.primitive_cone_add(vertices=12,radius1=r,radius2=r if r2 is None else r2,depth=(b-a).length,location=(a+b)*.5)
    o=bpy.context.object;o.rotation_euler=(b-a).to_track_quat('Z','Y').to_euler()
    return acabado(o,nombre,mat,hueso)

def curva(nombre,puntos,radios,mat,hueso=None,lados=10):
    puntos=[Vector(p) for p in puntos];vertices=[];caras=[]
    if isinstance(radios,(int,float)):radios=[radios]*len(puntos)
    for i,p in enumerate(puntos):
        eje=(puntos[min(i+1,len(puntos)-1)]-puntos[max(0,i-1)]).normalized()
        x=eje.cross(Vector((0,0,1))).normalized()
        if x.length<.01:x=Vector((1,0,0))
        y=eje.cross(x).normalized()
        for j in range(lados):
            a=math.tau*j/lados;vertices.append(p+(x*math.cos(a)+y*math.sin(a))*radios[i])
    for i in range(len(puntos)-1):
        for j in range(lados):caras.append((i*lados+j,i*lados+(j+1)%lados,(i+1)*lados+(j+1)%lados,(i+1)*lados+j))
    caras.extend([tuple(reversed(range(lados))),tuple((len(puntos)-1)*lados+j for j in range(lados))])
    return superficie(nombre,vertices,caras,mat,hueso)

def superficie(nombre,vertices,caras,mat,hueso=None,liso=True):
    datos=bpy.data.meshes.new(nombre);datos.from_pydata(vertices,[],caras);datos.update()
    o=bpy.data.objects.new(nombre,datos);bpy.context.collection.objects.link(o)
    return acabado(o,nombre,mat,hueso,liso)

def lamina(nombre,a,b,ancho,mat,hueso=None,plano='vertical'):
    a,b=Vector(a),Vector(b);eje=(b-a).normalized()
    lado=eje.cross(Vector((0,1,0)) if plano=='vertical' else Vector((0,0,1))).normalized()
    if lado.length<.01:lado=Vector((1,0,0))
    normal=eje.cross(lado).normalized();v=[];n=8
    for t in [0,.20,.55,.83,1]:
        r=max(.008,math.sin(math.pi*t)**.7)*ancho
        centro=a.lerp(b,t)
        for j in range(n):
            ang=math.tau*j/n;v.append(centro+lado*math.cos(ang)*r+normal*math.sin(ang)*r*.18)
    f=[]
    for i in range(4):
        for j in range(n):f.append((i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j))
    f.extend([tuple(reversed(range(n))),tuple(4*n+j for j in range(n))])
    return superficie(nombre,v,f,mat,hueso)

def aleta(nombre,raiz,contorno,mat,hueso=None):
    centro=Vector(raiz);v=[centro]+[Vector(p) for p in contorno]
    f=[(0,i+1,(i+1)%len(contorno)+1) for i in range(len(contorno))]
    o=superficie(nombre,v,f,mat,hueso)
    mod=o.modifiers.new('Membrana con espesor','SOLIDIFY');mod.thickness=.015
    activar(o);bpy.ops.object.modifier_apply(modifier=mod.name)
    return o

def placa(nombre,p,ancho,largo,alto,mat,hueso='Cuerpo',giro=0):
    v=[(-ancho*.5,-largo*.4,0),(0,-largo*.55,alto*.35),(ancho*.5,-largo*.4,0),
       (ancho*.52,largo*.18,-alto*.1),(0,largo*.55,-alto*.05),(-ancho*.52,largo*.18,-alto*.1),
       (0,0,alto)]
    f=[(i,(i+1)%6,6) for i in range(6)]+[(5,4,3,2,1,0)]
    o=superficie(nombre,v,f,mat,hueso,False);o.location=p;o.rotation_euler.z=giro
    return o

def ojo(p,tamano,piel,iris,negro,hueso='Cabeza',lado=1):
    ovalo('Orbita',p,(tamano*.7,tamano*.95,tamano),piel,hueso)
    q=Vector(p)+Vector((lado*tamano*.25,-tamano*.16,0))
    ovalo('Iris',q,(tamano*.38,tamano*.72,tamano*.70),iris,hueso)
    ovalo('Pupila',q+Vector((lado*.008,-.01,0)),(tamano*.30,tamano*.40,tamano*.53),negro,hueso)

def rig_y_exportar(id,carpeta,modelos,huesos,referencia=None):
    piezas=[o for o in bpy.context.scene.objects if o.type=='MESH']
    raiz=bpy.data.objects.new(id,None);bpy.context.collection.objects.link(raiz)
    for o in piezas:o.parent=raiz
    if huesos:
        datos=bpy.data.armatures.new('Esqueleto '+id)
        rig=bpy.data.objects.new('Rig_'+id,datos);bpy.context.collection.objects.link(rig);rig.parent=raiz
        activar(rig);bpy.ops.object.mode_set(mode='EDIT')
        for nombre,(a,b,padre) in huesos.items():
            h=datos.edit_bones.new(nombre);h.head=a;h.tail=b
            if padre:h.parent=datos.edit_bones[padre]
        bpy.ops.object.mode_set(mode='OBJECT');rig.show_in_front=True
        for o in piezas:
            g=o.vertex_groups.new(name=o.get('hueso','Cuerpo'));g.add(list(range(len(o.data.vertices))),1,'REPLACE')
            mod=o.modifiers.new('Articulacion','ARMATURE');mod.object=rig
    # La dirección frontal pasa de Blender -Y a Godot -Z.
    raiz.rotation_euler.z=math.pi
    if referencia:
        imagen=bpy.data.images.load(str(referencia));imagen.pack()
        ref=bpy.data.objects.new('Referencia aprobada',None);bpy.context.collection.objects.link(ref)
        ref.empty_display_type='IMAGE';ref.data=imagen;ref.empty_display_size=2
        ref.location=(-2,0,1);ref.rotation_euler=(math.pi*.5,0,0);ref.hide_render=True
    carpeta.mkdir(parents=True,exist_ok=True);modelos.mkdir(parents=True,exist_ok=True)
    activar(raiz)
    for o in piezas:o.select_set(True)
    if huesos:rig.select_set(True)
    bpy.ops.wm.save_as_mainfile(filepath=str(carpeta/(id+'.blend')))
    bpy.ops.export_scene.gltf(filepath=str(modelos/(id+'.glb')),export_format='GLB',use_selection=True,export_apply=False,export_skins=bool(huesos),export_animations=False,export_cameras=False,export_lights=False)
    return {'id':id,'huesos':len(huesos),'mallas':len(piezas),'vertices':sum(len(o.data.vertices) for o in piezas)}
