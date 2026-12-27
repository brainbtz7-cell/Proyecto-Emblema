extends SceneTree
func _initialize() -> void: correr.call_deferred()
func vertices_de(escena: Node3D) -> PackedVector3Array:
 var caras:=PackedVector3Array()
 for m: MeshInstance3D in escena.find_children("*","MeshInstance3D",true,false):
  var matriz:=m.transform;var p:=m.get_parent()
  while p!=escena and p is Node3D:matriz=p.transform*matriz;p=p.get_parent()
  var datos:=m.mesh.get_faces()
  for v: Vector3 in datos:caras.append(matriz*v)
 return caras
func campo(caras: PackedVector3Array,caja: AABB,lado: int) -> PackedFloat32Array:
 var alturas:=PackedFloat32Array();alturas.resize(lado*lado);alturas.fill(caja.position.y)
 var k:=Vector2(lado-1,lado-1)/Vector2(caja.size.x,caja.size.z)
 for i in range(0,caras.size(),3):
  var a:=caras[i];var b:=caras[i+1];var c:=caras[i+2]
  var pa:=(Vector2(a.x,a.z)-Vector2(caja.position.x,caja.position.z))*k
  var pb:=(Vector2(b.x,b.z)-Vector2(caja.position.x,caja.position.z))*k
  var pc:=(Vector2(c.x,c.z)-Vector2(caja.position.x,caja.position.z))*k
  var denominador:=(pb.y-pc.y)*(pa.x-pc.x)+(pc.x-pb.x)*(pa.y-pc.y)
  if absf(denominador)<.00000001:continue
  var minimo:=pa.min(pb).min(pc).floor().max(Vector2.ZERO)
  var maximo:=pa.max(pb).max(pc).ceil().min(Vector2.ONE*(lado-1))
  for z in range(int(minimo.y),int(maximo.y)+1):
   for x in range(int(minimo.x),int(maximo.x)+1):
    var u:=((pb.y-pc.y)*(x-pc.x)+(pc.x-pb.x)*(z-pc.y))/denominador
    var v:=((pc.y-pa.y)*(x-pc.x)+(pa.x-pc.x)*(z-pc.y))/denominador
    var w:=1-u-v
    if u>=-.00001 and v>=-.00001 and w>=-.00001:alturas[z*lado+x]=maxf(alturas[z*lado+x],a.y*u+b.y*v+c.y*w)
 return alturas
func correr() -> void:
 root.get_node("Guardado").automatico=false
 var reporte: Dictionary={}
 for id: String in ["puente_1","dunas"]:
  var escena: Node3D=load("res://mundo/costa/recibidos/"+id+".scn").instantiate()
  var caja: AABB=escena.get_meta("limites_recibidos")
  var alturas:=campo(vertices_de(escena),caja,129)
  reporte[id]={"min":[caja.position.x,caja.position.y,caja.position.z],"size":[caja.size.x,caja.size.y,caja.size.z],"lado":129,"alturas":Array(alturas)}
  if id=="puente_1":
   var perfil: Array[float]=[]
   for i in 129:perfil.append(alturas[64*129+i])
   print("PERFIL_PUENTE ",perfil)
  escena.free()
 var f:=FileAccess.open("C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/CostaReducida_20261227/superficies.json",FileAccess.WRITE)
 f.store_string(JSON.stringify(reporte));f.close()
 print("SUPERFICIES_COSTA_FINAL");quit()
