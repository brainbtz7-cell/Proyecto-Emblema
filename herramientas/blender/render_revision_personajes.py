"""Comparación de fuentes en segundo plano, sin abrir el juego ni guardar el estudio."""
import bpy, sys, math
from pathlib import Path
from mathutils import Vector


def mirar(objeto, destino):
    objeto.rotation_euler=(Vector(destino)-objeto.location).to_track_quat('-Z','Y').to_euler()


def renderizar(archivo,salida,especie,vistas):
    bpy.ops.wm.open_mainfile(filepath=str(archivo))
    escena=bpy.context.scene
    raiz=bpy.data.objects.get('portavoz_klaimyr') if especie=='portavoz' else next(o for o in escena.objects if o.type=='EMPTY' and o.name==especie)
    objetos=[o for o in raiz.children_recursive if o.type=='MESH']
    for o in list(escena.objects):
        if o not in objetos and o!=raiz and o.type not in ['ARMATURE','EMPTY']:bpy.data.objects.remove(o,do_unlink=True)
    if especie!='portavoz':raiz.rotation_euler.z=0
    bpy.context.view_layer.update()
    puntos=[o.matrix_world@Vector(p) for o in objetos for p in o.bound_box]
    bajo=Vector(tuple(min(p[i] for p in puntos) for i in range(3)));alto=Vector(tuple(max(p[i] for p in puntos) for i in range(3)))
    centro=(bajo+alto)*.5;altura=alto.z-bajo.z
    bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,bajo.z-.012));piso=bpy.context.object
    m=bpy.data.materials.new('Fondo de revisión');m.diffuse_color=(.10,.12,.13,1);piso.data.materials.append(m)
    escena.world=bpy.data.worlds.new('Luz de revisión');escena.world.use_nodes=True;escena.world.node_tree.nodes.get('Background').inputs[0].default_value=(.32,.36,.40,1);escena.world.node_tree.nodes.get('Background').inputs[1].default_value=.5
    for nombre,p,potencia,tamano,color in [('Principal',(-3,-4,6),650,4,(1,.86,.67)),('Relleno',(4,-2,3),350,3,(.71,.83,1)),('Recorte',(1,4,5),700,3,(1,.92,.80))]:
        d=bpy.data.lights.new(nombre,'AREA');d.energy=potencia;d.shape='DISK';d.size=tamano;d.color=color;o=bpy.data.objects.new(nombre,d);escena.collection.objects.link(o);o.location=p;mirar(o,centro)
    d=bpy.data.cameras.new('Camara de revisión');cam=bpy.data.objects.new('Camara de revisión',d);escena.collection.objects.link(cam);escena.camera=cam;d.type='ORTHO';d.lens=55
    escena.render.engine='CYCLES';escena.cycles.device='CPU';escena.cycles.samples=20;escena.cycles.use_denoising=True
    escena.render.threads_mode='FIXED';escena.render.threads=4
    escena.render.resolution_x=960;escena.render.resolution_y=960;escena.render.resolution_percentage=100;escena.render.image_settings.file_format='PNG';escena.view_settings.view_transform='AgX'
    salida.mkdir(parents=True,exist_ok=True)
    for vista in vistas:
        foco=centro.copy();escala=max(altura,(alto.x-bajo.x),(alto.y-bajo.y)) *1.20
        if vista=='rostro':
            if especie=='portavoz':foco=Vector((0,-.25,altura*.84));escala=altura*.39
            elif especie=='uscita':foco=Vector((0,-.70,1.48));escala=.76
            else:foco=Vector((0,-.85,.65));escala=.90
        direccion={'frente':(0,-5,1.2),'tres_cuartos':(3,-5,2.1),'perfil':(5,0,1.2),'espalda':(2,5,1.8),'rostro':(1.6,-5,1)}[vista]
        cam.location=foco+Vector(direccion);mirar(cam,foco);d.ortho_scale=escala
        escena.render.filepath=str(salida/(especie+'_'+vista+'.png'));bpy.ops.render.render(write_still=True)


if __name__=='__main__':
    a=sys.argv[sys.argv.index('--')+1:]
    renderizar(Path(a[0]),Path(a[1]),a[2],a[3:] or ['tres_cuartos','rostro'])
