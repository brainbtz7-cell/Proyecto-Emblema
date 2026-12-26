"""Muestra original de la cámara final. Blender sin render; geometría y materiales editables."""
import bpy,bmesh,json,math,random,hashlib
import numpy as np
from pathlib import Path
from mathutils import Vector,noise
from mathutils.geometry import tessellate_polygon
r=Path(__file__).resolve().parents[2]
fuente=r/'arte_fuente/cueva_muestra_blender'
salida=r/'mundo/kharzun/cueva/muestra_blender'
salida.mkdir(parents=True,exist_ok=True)
texturas=salida/'texturas';texturas.mkdir(exist_ok=True)
huella=json.loads((fuente/'huella.json').read_text(encoding='utf-8'))
random.seed(31983)
bpy.ops.wm.read_factory_settings(use_empty=True)
escena=bpy.context.scene
escena.unit_settings.system='METRIC'
escena.render.engine='BLENDER_EEVEE'
coleccion=bpy.data.collections.new('Camara_final_modelada');escena.collection.children.link(coleccion)
materiales={};estadisticas={}
def suave(a,b,x):
    t=max(0,min(1,(x-a)/(b-a)));return t*t*(3-2*t)
def n3(x,y,z):return noise.noise_vector(Vector((x,y,z)))[0]
def punto(x,z,h):return (x,-z,h)
def guardar_imagen(nombre,matriz,color=False):
    h,w=matriz.shape[:2]
    imagen=bpy.data.images.new(nombre,width=w,height=h,alpha=True)
    imagen.colorspace_settings.name='sRGB' if color else 'Non-Color'
    if matriz.ndim==2:rgb=np.repeat(matriz[:,:,None],3,axis=2)
    else:rgb=matriz
    rgba=np.concatenate([rgb,np.ones((h,w,1),dtype=np.float32)],axis=2).astype(np.float32)
    imagen.pixels.foreach_set(rgba.ravel())
    imagen.filepath_raw=str(texturas/(nombre+'.png'));imagen.file_format='PNG';imagen.save();imagen.pack()
    return imagen
N=1024
Y,X=np.mgrid[0:N,0:N].astype(np.float32);X/=N;Y/=N
def campo(periodo,semilla):
    rng=np.random.default_rng(semilla);m=rng.random((periodo,periodo),dtype=np.float32)
    fx=X*periodo;fy=Y*periodo;ix=np.floor(fx).astype(int)%periodo;iy=np.floor(fy).astype(int)%periodo
    u=fx-np.floor(fx);v=fy-np.floor(fy);u=u*u*(3-2*u);v=v*v*(3-2*v)
    return (m[iy,ix]*(1-u)+m[iy,(ix+1)%periodo]*u)*(1-v)+(m[(iy+1)%periodo,ix]*(1-u)+m[(iy+1)%periodo,(ix+1)%periodo]*u)*v
def fbm(semilla):
    return sum(campo(p,semilla+i)*a for i,(p,a) in enumerate([(3,.42),(8,.27),(23,.16),(59,.10),(157,.05)]))
macro=fbm(31);fino=campo(271,63);warp=campo(9,44)
estratos=np.sin(2*math.pi*(Y*13+warp*.58+np.sin(X*math.tau)*.3))
fisuras=np.maximum(0,1-np.abs(estratos)/.09)
altura=macro*.50+fino*.035+estratos*.012-fisuras*.02
roca_base=np.zeros((N,N,3),np.float32)
for canal,base in enumerate([.43,.435,.405]):roca_base[:,:,canal]=base*(.77+macro*.44)+estratos*.004-fisuras*.016
parches=campo(5,88)
roca_base[:,:,0]+=np.maximum(0,parches-.52)*.12
roca_base[:,:,2]-=np.maximum(0,parches-.52)*.06
rugosidad=np.clip(.77+macro*.16+fino*.04,.7,.98)
arenaf=fbm(405);granito=campo(399,511)
ondas=np.sin((Y*24+campo(5,77)*.25)*math.tau)
altura_arena=arenaf*.19+granito*.026+ondas*.008
arena_base=np.stack([.48*(.83+arenaf*.3),.43*(.83+arenaf*.3),.345*(.83+arenaf*.3)],axis=2)
arena_base+=(granito[:,:,None]-.5)*.036

def material(nombre,base,h,rough):
    color=guardar_imagen(nombre+'_color',np.clip(base,0,1),True)
    grad_y=(np.roll(h,-1,axis=0)-np.roll(h,1,axis=0))*18
    grad_x=(np.roll(h,-1,axis=1)-np.roll(h,1,axis=1))*18
    normal=np.stack([-grad_x,-grad_y,np.ones_like(h)],axis=2);normal/=np.linalg.norm(normal,axis=2,keepdims=True)
    norm=guardar_imagen(nombre+'_normal',normal*.5+.5)
    orm=guardar_imagen(nombre+'_orm',np.stack([np.ones_like(h),rough,np.zeros_like(h)],axis=2))
    mat=bpy.data.materials.new(nombre);mat.use_nodes=True
    nodos=mat.node_tree.nodes;enlaces=mat.node_tree.links;bs=nodos.get('Principled BSDF');bs.inputs['Metallic'].default_value=0
    geo=nodos.new('ShaderNodeNewGeometry');esc=nodos.new('ShaderNodeVectorMath');esc.operation='SCALE';esc.inputs[3].default_value=.28
    enlaces.new(geo.outputs['Position'],esc.inputs[0])
    for imagen,entrada in [(color,'Base Color'),(norm,'Normal')]:
        tex=nodos.new('ShaderNodeTexImage');tex.image=imagen;tex.projection='BOX';tex.projection_blend=.25;enlaces.new(esc.outputs['Vector'],tex.inputs['Vector'])
        if entrada=='Normal':
            mapa=nodos.new('ShaderNodeNormalMap');mapa.inputs['Strength'].default_value=.42;enlaces.new(tex.outputs['Color'],mapa.inputs['Color']);enlaces.new(mapa.outputs['Normal'],bs.inputs['Normal'])
        else:enlaces.new(tex.outputs['Color'],bs.inputs[entrada])
    tex=nodos.new('ShaderNodeTexImage');tex.image=orm;tex.projection='BOX';tex.projection_blend=.25;enlaces.new(esc.outputs['Vector'],tex.inputs['Vector'])
    sep=nodos.new('ShaderNodeSeparateColor');enlaces.new(tex.outputs['Color'],sep.inputs[0]);enlaces.new(sep.outputs['Green'],bs.inputs['Roughness'])
    materiales[nombre]=mat;return mat
roca=material('Roca',roca_base,altura,rugosidad)
arena=material('Arena',arena_base,altura_arena,np.clip(.89+arenaf*.07,0,1))
alga=bpy.data.materials.new('Alga');alga.use_nodes=True;bs=alga.node_tree.nodes.get('Principled BSDF');bs.inputs['Base Color'].default_value=(.12,.18,.08,1);bs.inputs['Roughness'].default_value=.82
materiales['Alga']=alga

def objeto(nombre,vertices,caras,mat,suave_cara=True):
    m=bpy.data.meshes.new(nombre);m.from_pydata(vertices,[],caras);m.update()
    o=bpy.data.objects.new(nombre,m);coleccion.objects.link(o)
    if mat:m.materials.append(mat)
    for p in m.polygons:p.use_smooth=suave_cara
    if hasattr(m,'set_sharp_from_angle'):m.set_sharp_from_angle(angle=math.radians(50))
    return o
# Recorte exacto de la huella aprobada al sector de muestra, con paso occidental abierto.
contorno=huella['contorno'];corte=huella['inicio_muestra_x']
poligono=[]
for a,b in zip(contorno,contorno[1:]+contorno[:1]):
    ad=a[0]>=corte;bd=b[0]>=corte
    if ad:poligono.append(a)
    if ad!=bd:
        t=(corte-a[0])/(b[0]-a[0]);poligono.append([corte,a[1]+(b[1]-a[1])*t])
# Densifica el perímetro para modelar perfiles rocosos, sin cambiar el trazado del suelo.
borde=[]
for a,b in zip(poligono,poligono[1:]+poligono[:1]):
    pasos=max(1,math.ceil(math.dist(a,b)/.62))
    for j in range(pasos):t=j/pasos;borde.append((a[0]*(1-t)+b[0]*t,a[1]*(1-t)+b[1]*t))
def htecho(x,z):
    d=math.hypot(x-24,z-2)/16
    natural=10.7-d*.85+.38*n3(x*.21,z*.21,8)+.23*math.sin(x*.53+z*.27)
    return 10+(natural-10)*suave(corte,corte+3,x)
def desplazamiento(x,z,h):
    theta=math.atan2(z-2,x-24);f=suave(corte,corte+3,x)
    capa=.27*math.sin(h*3.4+theta*1.2)+.10*math.sin(h*9.1+theta*2.3)
    erosion=.33*n3(x*.34,z*.34,h*.65)+.18*math.sin(theta*7+h*.7)
    delta=(.22+capa+erosion)*f
    if h<2.5:delta=max(-.08,delta)
    return delta
verts=[];caras=[];collv=[];collf=[];niveles=28
for x,z in borde:
    dx=x-24;dz=z-2;d=max(.1,math.hypot(dx,dz));ux=dx/d;uz=dz/d
    for j in range(niveles+1):
        h=htecho(x,z)*j/niveles;des=desplazamiento(x,z,h)
        verts.append(punto(x+ux*des,z+uz*des,h))
for i in range(len(borde)):
    k=(i+1)%len(borde);a=borde[i];b=borde[k]
    if a[0]<corte+.001 and b[0]<corte+.001:continue
    for j in range(niveles):
        caras.append((i*(niveles+1)+j,k*(niveles+1)+j,k*(niveles+1)+j+1,i*(niveles+1)+j+1))
pared=objeto('Roca_ParedEstratificada',verts,caras,roca)
# Copia simplificada para colisión de cámara y roca; no modifica el piso jugable.
for i in range(0,len(borde),2):
    x,z=borde[i];dx=x-24;dz=z-2;d=max(.1,math.hypot(dx,dz))
    for j in range(7):
        h=htecho(x,z)*j/6;des=desplazamiento(x,z,h);collv.append(punto(x+dx/d*des,z+dz/d*des,h))
nb=len(range(0,len(borde),2))
for i in range(nb):
    k=(i+1)%nb;a=borde[(i*2)%len(borde)];b=borde[(k*2)%len(borde)]
    if a[0]<corte+.001 and b[0]<corte+.001:continue
    for j in range(6):collf.append((i*7+j,k*7+j,k*7+j+1,i*7+j+1))
# Techo subdividido para relieve real y falda de unión con las paredes.
polivert=[Vector(punto(x,z,0)) for x,z in poligono]
tri=[[polivert[p] if isinstance(p,int) else p for p in cara] for cara in tessellate_polygon([polivert])]
v=[];f=[]
for t in tri:
    inicio=len(v);v.extend(tuple(p) for p in t);f.append((inicio,inicio+2,inicio+1))
techo=objeto('Roca_Boveda',v,f,roca)
bm=bmesh.new();bm.from_mesh(techo.data);bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=.0001);bmesh.ops.subdivide_edges(bm,edges=list(bm.edges),cuts=5,use_grid_fill=True)
for vert in bm.verts:vert.co.z=htecho(vert.co.x,-vert.co.y)
bm.to_mesh(techo.data);bm.free()
skirtv=[];skirtf=[]
for i,(x,z) in enumerate(borde):
    skirtv.extend([punto(x,z,htecho(x,z)),verts[i*(niveles+1)+niveles]])
for i in range(len(borde)):
    k=(i+1)%len(borde)
    if borde[i][0]<corte+.001 and borde[k][0]<corte+.001:continue
    skirtf.append((2*i,2*k,2*k+1,2*i+1))
falda=objeto('Roca_UnionBoveda',skirtv,skirtf,roca)
# Suelo visual plano, apenas por encima del suelo físico. Todo el tránsito se conserva.
pisov=[];pisof=[]
for t in tri:
    inicio=len(pisov);pisov.extend((p.x,p.y,.009) for p in t);pisof.append((inicio,inicio+1,inicio+2))
piso=objeto('Arena_Lecho',pisov,pisof,arena)
# Masas de roca originales en los bordes. Centro y acceso permanecen despejados.
rocas=[pared,techo,falda];colisiones=[]
def bloque_roca(x,z,sx,sy,sz,semilla,con_colision=True):
    rng=random.Random(semilla)
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=1)
    o=bpy.context.object;o.name='Roca_Masa';o.location=(0,0,0)
    for col in list(o.users_collection):col.objects.unlink(o)
    coleccion.objects.link(o);o.data.materials.append(roca)
    for vert in o.data.vertices:
        p=vert.co.copy();factor=1+.19*n3(p.x*2+semilla,p.y*2,p.z*2)
        vert.co=(x+p.x*sx*factor,-z+p.y*sy*factor,sz*.58+p.z*sz*factor)
    for pol in o.data.polygons:pol.use_smooth=False
    rocas.append(o)
    if con_colision:
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1,radius=1)
        c=bpy.context.object;c.name='ColisionRoca_Masa'
        for co in list(c.users_collection):co.objects.unlink(c)
        coleccion.objects.link(c)
        for vert in c.data.vertices:p=vert.co.copy();vert.co=(x+p.x*sx*.94,-z+p.y*sy*.94,sz*.58+p.z*sz*.94)
        colisiones.append(c)
for i,theta in enumerate(np.linspace(-math.pi,math.pi,26,endpoint=False)):
    x=24+15.0*math.cos(theta);z=2+15.0*math.sin(theta)
    if x<11:continue
    bloque_roca(x,z,random.uniform(.8,1.6),random.uniform(.65,1.25),random.uniform(.45,1.5),100+i)
for i in range(85):
    theta=random.uniform(-math.pi,math.pi);rad=random.uniform(11.8,14.7);x=24+rad*math.cos(theta);z=2+rad*math.sin(theta)
    if x<11:continue
    bloque_roca(x,z,random.uniform(.08,.28),random.uniform(.06,.22),random.uniform(.035,.11),300+i,False)
# Algas en cintas, sin árboles o fauna que alteren el escenario.
alv=[];alf=[]
for i in range(12):
    theta=-2.7+i*.48;x=24+13.8*math.cos(theta);z=2+13.8*math.sin(theta)
    if x<12:continue
    for hoja in range(4):
        h=random.uniform(.6,1.25);ancho=random.uniform(.04,.095);fase=random.random()*6.28;inicio=len(alv)
        for j in range(9):
            t=j/8;des=math.sin(t*2+fase)*.17*t;esp=ancho*(1-t*.85)
            for lado in [-1,1]:alv.append(punto(x+hoja*.10+des+lado*esp,z+math.cos(t*2+fase)*.13*t,h*t))
        for j in range(8):a=inicio+j*2;alf.append((a,a+1,a+3,a+2))
al=objeto('Alga_CintasMarinas',alv,alf,alga)
# Agrupa las superficies rocosas para evitar un nodo por piedra.
bpy.ops.object.select_all(action='DESELECT')
for o in rocas:o.select_set(True)
bpy.context.view_layer.objects.active=pared;bpy.ops.object.join();pared.name='Roca_EstratosYBloques'
col=objeto('ColisionRoca_Pared',collv,collf,None)
bpy.ops.object.select_all(action='DESELECT')
for o in colisiones+[col]:o.select_set(True)
bpy.context.view_layer.objects.active=col;bpy.ops.object.join();col.name='ColisionRoca'
# Referencia del espacio de combate; no se exporta como cámara de juego.
bpy.ops.object.camera_add(location=punto(22,15,7.25))
cam=bpy.context.object;cam.name='Referencia_CamaraDelJuego';cam.rotation_euler=(Vector(punto(22,3,-.10))-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.lens=38;escena.camera=cam
for o in [pared,piso,al]:
    bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(o.data);bm.free()
# Solo geometría y constantes en glTF: Godot reutiliza los PNG PBR sin importación global.
exportables=[pared,piso,al,col]
for o in exportables:
    if o.type=='MESH':estadisticas[o.name]={'vertices':len(o.data.vertices),'triangulos':sum(len(p.vertices)-2 for p in o.data.polygons)}
# Se conserva la fuente con materiales y texturas editables antes de preparar un material de intercambio.
col.hide_render=True;col.hide_set(True)
bpy.ops.wm.save_as_mainfile(filepath=str(fuente/'Camara_Final_Cueva.blend'),compress=True)
for o in exportables:o.hide_set(False);o.hide_render=False
bpy.ops.object.select_all(action='DESELECT')
for o in exportables:
    o.select_set(True)
    o.data.materials.clear()
    mat=bpy.data.materials.get('Intercambio_'+o.name.split('_')[0])
    if mat is None:
        mat=bpy.data.materials.new('Intercambio_'+o.name.split('_')[0]);mat.diffuse_color=(.45,.43,.37,1);mat.use_nodes=True;mat.node_tree.nodes.get('Principled BSDF').inputs['Base Color'].default_value=mat.diffuse_color
    o.data.materials.append(mat)
bpy.context.view_layer.objects.active=pared
bpy.ops.export_scene.gltf(filepath=str(salida/'camara_final.glb'),export_format='GLB',use_selection=True,export_cameras=False,export_lights=False,export_animations=False,export_normals=True,export_texcoords=True,export_materials='EXPORT')
resultado={'blender':bpy.app.version_string,'fuente':'Camara_Final_Cueva.blend','semilla':31983,'inicio_muestra_x':corte,'contorno_conservado':True,'piso_visual':.009,'mallas':estadisticas,'texturas':{},'referencia':'Huella aprobada exportada desde Godot; material y geometría originales.'}
for p in texturas.glob('*.png'):resultado['texturas'][p.name]={'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'resolucion':[1024,1024]}
(fuente/'construccion.json').write_text(json.dumps(resultado,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print('MUESTRA_BLENDER_FINAL '+json.dumps(estadisticas))
