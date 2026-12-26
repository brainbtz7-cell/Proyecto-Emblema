"""Preparación autorizada, secuencial y sin render de módulos recibidos. Originales externos intactos."""
import bpy,json,sys,time
from pathlib import Path
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
opciones=dict(a[2:].split("=",1) for a in sys.argv if a.startswith("--") and "=" in a)
trabajo=Path(opciones["trabajo"]).resolve()
clave=opciones["id"]
ficha=next(x for x in json.loads((trabajo/"plan.json").read_text(encoding="utf-8")) if x["id"]==clave)
carpeta=Path(ficha["carpeta"])
limites={"pared_cueva":16000,"boveda_cueva":20000,"fachada_capital":24000,"portico_coliseo":24000,"gradas_coliseo":18000}
inicio=time.monotonic();bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.scene.render.threads_mode="FIXED";bpy.context.scene.render.threads=2
entrada=next(carpeta.glob("*.fbx"));bpy.ops.import_scene.fbx(filepath=str(entrada))
objetos=[o for o in bpy.context.scene.objects if o.type=="MESH"]
assert objetos,"No hay mallas"
puntos={o.name:[o.matrix_world@v.co for v in o.data.vertices] for o in objetos}
todos=[v for valores in puntos.values() for v in valores]
minimo=Vector(tuple(min(v[i] for v in todos) for i in range(3)));maximo=Vector(tuple(max(v[i] for v in todos) for i in range(3)))
tamano=maximo-minimo;factor=10/max(tamano);origen=Vector(((minimo.x+maximo.x)/2,(minimo.y+maximo.y)/2,minimo.z))
triangulos_fuente=sum(len(c.vertices)-2 for o in objetos for c in o.data.polygons)
print("MODULO_IMPORTADO",clave,"triangulos",triangulos_fuente,"tamano",list(tamano),flush=True)
for o in objetos:
 o.parent=None
 for v,global_co in zip(o.data.vertices,puntos[o.name]):v.co=(global_co-origen)*factor
 o.matrix_world=Matrix.Identity(4)
for o in list(bpy.context.scene.objects):
 if o not in objetos:bpy.data.objects.remove(o,do_unlink=True)
bpy.ops.object.select_all(action="SELECT");bpy.context.view_layer.objects.active=objetos[0]
if len(objetos)>1:bpy.ops.object.join()
objeto=bpy.context.view_layer.objects.active;objeto.name=clave
reductor=objeto.modifiers.new("PresupuestoDelModulo","DECIMATE");reductor.ratio=min(1,limites[clave]/max(1,triangulos_fuente));reductor.use_collapse_triangulate=True
bpy.ops.object.modifier_apply(modifier=reductor.name)
for cara in objeto.data.polygons:cara.use_smooth=True
material=bpy.data.materials.new("Piedra_"+clave);material.use_nodes=True
nodos=material.node_tree.nodes;enlaces=material.node_tree.links;bsdf=nodos.get("Principled BSDF")
bsdf.inputs["Metallic"].default_value=0;bsdf.inputs["Roughness"].default_value=.88
base=next(x for x in carpeta.glob("*.png") if not x.stem.endswith(("_normal","_roughness","_metallic")))
texturas=[]
for tipo,sufijo,entrada_bsdf in [("color","","Base Color"),("rugosidad","_roughness","Roughness"),("normal","_normal","Normal")]:
 archivo=base.with_name(base.stem+sufijo+".png")
 if not archivo.exists():continue
 imagen=bpy.data.images.load(str(archivo),check_existing=True)
 original=list(imagen.size)
 if tipo!="color":imagen.colorspace_settings.name="Non-Color"
 if max(imagen.size)>2048:
  escala=2048/max(imagen.size);imagen.scale(round(imagen.size[0]*escala),round(imagen.size[1]*escala))
 nodo=nodos.new("ShaderNodeTexImage");nodo.image=imagen;nodo.label=tipo
 if tipo=="normal":
  normal=nodos.new("ShaderNodeNormalMap");normal.inputs["Strength"].default_value=.75;enlaces.new(nodo.outputs["Color"],normal.inputs["Color"]);enlaces.new(normal.outputs["Normal"],bsdf.inputs[entrada_bsdf])
 else:enlaces.new(nodo.outputs["Color"],bsdf.inputs[entrada_bsdf])
 texturas.append({"tipo":tipo,"fuente":original,"salida":list(imagen.size)})
objeto.data.materials.clear();objeto.data.materials.append(material)
for pol in objeto.data.polygons:pol.material_index=0
bpy.context.scene.render.fps=30
salidas=trabajo/"optimizados";salidas.mkdir(exist_ok=True)
destino=salidas/(clave+".glb")
bpy.ops.export_scene.gltf(filepath=str(destino),export_format="GLB",export_animations=False,export_cameras=False,export_lights=False,export_tangents=True,export_image_format="AUTO")
vertices=[v.co.copy() for v in objeto.data.vertices]
mi=Vector(tuple(min(v[i] for v in vertices) for i in range(3)));ma=Vector(tuple(max(v[i] for v in vertices) for i in range(3)))
# Cortes geométricos para encontrar vanos y caras, sin abrir visor ni hacer render.
bvh=BVHTree.FromPolygons(vertices,[list(p.vertices) for p in objeto.data.polygons],all_triangles=False)
filas=[]
for fraccion in [.1,.25,.45,.65]:
 z=mi.z+(ma.z-mi.z)*fraccion;linea=""
 for i in range(61):
  x=mi.x+(ma.x-mi.x)*i/60
  toque=bvh.ray_cast(Vector((x,mi.y-1,z)),Vector((0,1,0)),ma.y-mi.y+2)
  linea+="#" if toque[0] is not None else "."
 filas.append({"altura_fraccion":fraccion,"ocupacion_frontal":linea})
informe={"id":clave,"fuente":ficha["fuente"],"sha256_zip":ficha["sha256"],"triangulos_fuente":triangulos_fuente,"triangulos_finales":sum(len(c.vertices)-2 for c in objeto.data.polygons),"triangulos_objetivo":limites[clave],"tamano_fuente_blender":list(tamano),"tamano_normalizado_godot":[ma.x-mi.x,ma.z-mi.z,ma.y-mi.y],"minimo_godot":[mi.x,mi.z,-ma.y],"texturas":texturas,"metalico":0,"archivo":str(destino),"bytes":destino.stat().st_size,"cortes":filas,"segundos":time.monotonic()-inicio}
(salidas/(clave+".json")).write_text(json.dumps(informe,ensure_ascii=False,indent=2),encoding="utf-8")
print("MODULO_KHARZUN_PREPARADO",json.dumps(informe,ensure_ascii=False),flush=True)
