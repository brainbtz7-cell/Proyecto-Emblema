extends SceneTree
## Convierte materiales a recursos nativos compartibles; conserva todos los triángulos y UV.
const BASE := "C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/CostaReducida_20261227/preparados/"
func _initialize() -> void: correr.call_deferred()
func propietarios(n: Node,raiz: Node) -> void:
 for h in n.get_children():h.owner=raiz;propietarios(h,raiz)
func correr() -> void:
 root.get_node("Guardado").automatico=false
 var id:=""
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--id="):id=arg.trim_prefix("--id=")
 if id not in ["puente_1","puente_2","puente_3","pasto_1","pasto_2","arena_1","arena_2","dunas","piedras_1"]:quit(1);return
 var doc:=GLTFDocument.new();var estado:=GLTFState.new()
 if doc.append_from_file(BASE+id+".glb",estado)!=OK:quit(1);return
 var escena:=doc.generate_scene(estado)
 var limites:=AABB();var primero:=true;var triangulos:=0
 var texturas: Dictionary={}
 for pieza: MeshInstance3D in escena.find_children("*","MeshInstance3D",true,false):
  var matriz:=pieza.transform;var padre:=pieza.get_parent()
  while padre!=escena and padre is Node3D:matriz=padre.transform*matriz;padre=padre.get_parent()
  var caja: AABB=matriz*pieza.mesh.get_aabb();limites=caja if primero else limites.merge(caja);primero=false
  for i in pieza.mesh.get_surface_count():
   triangulos+=int(pieza.mesh.surface_get_array_index_len(i)/3)
   var m:=pieza.mesh.surface_get_material(i) as StandardMaterial3D
   if m==null:continue
   m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
   for propiedad: String in ["albedo_texture","normal_texture","roughness_texture","metallic_texture"]:
    var t: Texture2D=m.get(propiedad)
    if t==null:continue
    var clave:=str(t.get_instance_id())+propiedad
    if texturas.has(clave):m.set(propiedad,texturas[clave]);continue
    var imagen:=t.get_image()
    if imagen.is_compressed():imagen.decompress()
    imagen.generate_mipmaps()
    var tipo:=Image.COMPRESS_SOURCE_NORMAL if propiedad=="normal_texture" else Image.COMPRESS_SOURCE_SRGB if propiedad=="albedo_texture" else Image.COMPRESS_SOURCE_GENERIC
    if imagen.compress(Image.COMPRESS_S3TC,tipo)!=OK:quit(1);return
    var nativa:=ImageTexture.create_from_image(imagen);texturas[clave]=nativa;m.set(propiedad,nativa)
 escena.set_meta("asset_recibido",id);escena.set_meta("limites_recibidos",limites);escena.set_meta("triangulos_recibidos",triangulos)
 propietarios(escena,escena)
 var recurso:=PackedScene.new();var error:=recurso.pack(escena)
 DirAccess.make_dir_recursive_absolute("res://mundo/costa/recibidos")
 if error==OK:error=ResourceSaver.save(recurso,"res://mundo/costa/recibidos/"+id+".scn",ResourceSaver.FLAG_COMPRESS)
 escena.free();await process_frame
 if error!=OK:quit(1);return
 print("COSTA_NATIVA_FINAL ",id," triangulos=",triangulos," limites=",limites);quit()
