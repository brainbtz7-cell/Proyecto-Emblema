"""Ajusta proporciones, pivote y materiales de las piezas autorizadas; conserva los originales."""
import bpy, bmesh, sys, json, math, statistics
from collections import deque
from pathlib import Path
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

repo=Path(sys.argv[sys.argv.index('--')+1]).resolve()
base=repo/'arte_fuente/albor_meshy_20261217'
salida=base/'adaptados';salida.mkdir(parents=True,exist_ok=True)
dimensiones={'fachada_civica':(14,10,5.4),'vivienda_pescadores':(9,6,4.7),'cobertizo_trabajo':(6,4,3.4),'roca_talud':(8,3,3)}
informes=[]
def vaciar_caja(mallas,bajo,alto):
    for o in mallas:
        bm=bmesh.new();bm.from_mesh(o.data)
        for eje in range(3):
            normal=Vector((0,0,0));normal[eje]=1
            for limite in [bajo[eje],alto[eje]]:
                punto=Vector((0,0,0));punto[eje]=limite
                bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),dist=.00001,plane_co=punto,plane_no=normal)
        dentro=[f for f in bm.faces if all(bajo[i]-.00001<f.calc_center_median()[i]<alto[i]+.00001 for i in range(3))]
        bmesh.ops.delete(bm,geom=dentro,context='FACES');bmesh.ops.triangulate(bm,faces=list(bm.faces));bm.to_mesh(o.data);bm.free();o.data.update()

def respaldo_de_paja(mallas,objetivo):
    # Una capa inferior sigue la cubierta existente: tapa huecos sin cambiar su silueta.
    puntos=[];caras=[]
    for o in mallas:
        inicio=len(puntos);puntos.extend(v.co.copy() for v in o.data.vertices)
        caras.extend(tuple(inicio+i for i in p.vertices) for p in o.data.polygons)
    arbol=BVHTree.FromPolygons(puntos,caras)
    nx=max(8,round(objetivo.x/.24));ny=max(8,round(objetivo.y/.24))
    muestras={}
    for j in range(ny+1):
        for i in range(nx+1):
            x=(i/nx-.5)*objetivo.x*.93;y=(j/ny-.5)*objetivo.y*.90
            golpe,_,_,_=arbol.ray_cast(Vector((x,y,objetivo.z+2)),Vector((0,0,-1)))
            if golpe is not None and golpe.z>objetivo.z*.53:muestras[i,j]=golpe.z-.13
    originales=dict(muestras)
    # Los huecos interiores se cierran; el espacio exterior del alero no se rellena.
    exterior=set();cola=deque()
    for j in range(ny+1):
        for i in range(nx+1):
            if (i in (0,nx) or j in (0,ny)) and (i,j) not in originales:exterior.add((i,j));cola.append((i,j))
    while cola:
        i,j=cola.popleft()
        for a,b in [(i-1,j),(i+1,j),(i,j-1),(i,j+1)]:
            if 0<=a<=nx and 0<=b<=ny and (a,b) not in originales and (a,b) not in exterior:exterior.add((a,b));cola.append((a,b))
    for j in range(ny+1):
        for i in range(nx+1):
            if (i,j) in originales:
                vecinos=[z for (a,b),z in originales.items() if (a-i)**2+(b-j)**2<=2]
                muestras[i,j]=min(originales[i,j],statistics.median(vecinos))-.12
            elif (i,j) not in exterior:
                vecinos=sorted(originales,key=lambda p:(p[0]-i)**2+(p[1]-j)**2)[:6]
                muestras[i,j]=statistics.median(originales[v] for v in vecinos)-.12
    vertices=[];indices={}
    for (i,j),z in muestras.items():
        indices[i,j]=len(vertices);vertices.append(((i/nx-.5)*objetivo.x*.93,(j/ny-.5)*objetivo.y*.9,z))
    caras=[]
    for j in range(ny):
        for i in range(nx):
            for t in [((i,j),(i+1,j),(i+1,j+1)),((i,j),(i+1,j+1),(i,j+1))]:
                if all(v in indices for v in t):caras.append(tuple(indices[v] for v in t))
    malla=bpy.data.meshes.new('RespaldoDePaja');malla.from_pydata(vertices,[],caras);malla.update()
    o=bpy.data.objects.new('RespaldoDePaja',malla);bpy.context.scene.collection.objects.link(o)
    mat=bpy.data.materials.new('PajaInteriorOriginal');mat.diffuse_color=(.06,.027,.008,1);mat.use_nodes=True
    bsdf=mat.node_tree.nodes.get('Principled BSDF');bsdf.inputs['Base Color'].default_value=mat.diffuse_color;bsdf.inputs['Roughness'].default_value=.96
    o.data.materials.append(mat);mallas.append(o)
for ficha in json.loads((base/'resultados_meshy.json').read_text(encoding='utf-8'))['modelos']:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(repo/Path(ficha['archivo_relativo'])))
    mallas=[o for o in bpy.context.scene.objects if o.type=='MESH']
    for o in mallas:o.data.transform(o.matrix_world);o.matrix_world=Matrix.Identity(4)
    puntos=[v.co.copy() for o in mallas for v in o.data.vertices]
    minimo=Vector(tuple(min(p[i] for p in puntos) for i in range(3)))
    maximo=Vector(tuple(max(p[i] for p in puntos) for i in range(3)))
    medida=maximo-minimo;objetivo=Vector(dimensiones[ficha['id']])
    centro=(minimo+maximo)*.5;centro.z=minimo.z
    for o in mallas:
        o.name=ficha['id']
        for v in o.data.vertices:
            v.co=Vector(tuple((v.co[i]-centro[i])*objetivo[i]/medida[i] for i in range(3)))
        o.data.update()
    # Un hueco real permite acercarse al portón sin ver una lámina de pared en la entrada.
    if ficha['id']=='fachada_civica':
        bajo=Vector((-1.125,-objetivo.y*.57,.58));alto=Vector((1.125,objetivo.y*.11,3.38))
        vaciar_caja(mallas,bajo,alto)
    elif ficha['id']=='cobertizo_trabajo':
        vaciar_caja(mallas,Vector((-2.3,-1.9,.40)),Vector((2.3,1.2,2.35)))
    if ficha['id']!='roca_talud':respaldo_de_paja(mallas,objetivo)
    pisos={};frentes={};fondos={};triangulos=0
    for o in mallas:
        o.data.calc_loop_triangles();triangulos+=len(o.data.loop_triangles)
        for p in o.data.polygons:
            if p.normal.z>.9 and .05<p.center.z<objetivo.z*.3:
                clave=round(p.center.z/.025)*.025;pisos[clave]=pisos.get(clave,0)+p.area
            if objetivo.z*.25<p.center.z<objetivo.z*.65:
                if p.normal.y<-.85:
                    clave=round(-p.center.y/.1)*.1;frentes[clave]=frentes.get(clave,0)+p.area
                if p.normal.y>.85:
                    clave=round(-p.center.y/.1)*.1;fondos[clave]=fondos.get(clave,0)+p.area
        for mat in o.data.materials:
            if not mat or not mat.use_nodes:continue
            mat.name=ficha['id']+'_PBR'
            bsdf=next((n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED'),None)
            if bsdf:
                for enlace in list(bsdf.inputs['Metallic'].links):mat.node_tree.links.remove(enlace)
                bsdf.inputs['Metallic'].default_value=0
                if bsdf.inputs['Base Color'].links:mat.node_tree.nodes.active=bsdf.inputs['Base Color'].links[0].from_node
    piso=max(pisos,key=pisos.get) if pisos and ficha['id']!='roca_talud' else 0.
    assert 1000<triangulos<35000,(ficha['id'],triangulos)
    for o in bpy.context.selected_objects:o.select_set(False)
    for o in mallas:o.select_set(True);o['modulo_de_albor']=ficha['id'];o['altura_de_plataforma']=piso
    ruta=salida/(ficha['id']+'.glb')
    bpy.ops.export_scene.gltf(filepath=str(ruta),export_format='GLB',use_selection=True,export_animations=False,export_extras=True,export_yup=True,export_materials='EXPORT')
    # Vista del archivo adaptado; no es una captura de la aventura ni del debugger.
    escena=bpy.context.scene;escena.render.engine='BLENDER_WORKBENCH'
    escena.render.resolution_x=900;escena.render.resolution_y=650;escena.render.resolution_percentage=100
    escena.display.shading.light='STUDIO';escena.display.shading.color_type='TEXTURE';escena.display.shading.show_shadows=True
    escena.display.shading.background_type='WORLD';escena.world=bpy.data.worlds.new('Fondo');escena.world.color=(.16,.18,.18)
    cam=bpy.data.objects.new('CamaraDeRevision',bpy.data.cameras.new('Camara'));escena.collection.objects.link(cam)
    centro_vista=Vector((0,0,objetivo.z*.48));cam.location=centro_vista+Vector((.85,-1.3,.75)).normalized()*max(objetivo)*1.8
    cam.rotation_euler=(centro_vista-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=max(objetivo)*1.30;escena.camera=cam
    carpeta=base/'revision';carpeta.mkdir(exist_ok=True);escena.render.filepath=str(carpeta/(ficha['id']+'_adaptado.png'));bpy.ops.render.render(write_still=True)
    informes.append({'id':ficha['id'],'archivo_fuente_adaptada':ruta.relative_to(repo).as_posix(),'archivo_juego':'mundo/albor/modelos/preparados/'+ficha['id']+'.scn','dimensiones_godot':[objetivo.x,objetivo.z,objetivo.y],'plataforma_y':piso,'pared_frontal_z':max(frentes,key=frentes.get) if frentes else objetivo.y*.25,'pared_trasera_z':max(fondos,key=fondos.get) if fondos else -objetivo.y*.4,'triangulos':triangulos,'texturas':[list(i.size) for i in bpy.data.images if i.type=='IMAGE'],'frente_godot':'+Z','origen':'centro inferior','corte_acceso':ficha['id']=='fachada_civica'})
(base/'adaptacion.json').write_text(json.dumps(informes,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print('ALBOR_ADAPTADO_FINAL',json.dumps(informes),flush=True)
