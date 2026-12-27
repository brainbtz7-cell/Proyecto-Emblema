extends SceneTree
## Convierte GLB preparados a escenas nativas; no reduce polígonos.
const BASE="C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/ArmasYAssets/preparados/"
func _initialize() -> void:correr.call_deferred()
func propietarios(n: Node,raiz: Node) -> void:
 for h in n.get_children():h.owner=raiz;propietarios(h,raiz)
func adaptar_golpe(escena: Node,animador: AnimationPlayer) -> void:
 var origen: Node=load("res://personajes/modelos/klaimyr/meshy/guardian.glb").instantiate()
 var fuente: AnimationPlayer=origen.find_children("*","AnimationPlayer",true,false)[0]
 var s: Skeleton3D=origen.find_children("*","Skeleton3D",true,false)[0]
 var d: Skeleton3D=escena.find_children("*","Skeleton3D",true,false)[0]
 var a:=fuente.get_animation(&"Charged_Slash").duplicate(true) as Animation
 var reposo:=animador.get_animation(&"Reposo")
 var ruta:=animador.get_node(animador.root_node).get_path_to(d)
 for pista in range(a.get_track_count()-1,-1,-1):
  var camino:=a.track_get_path(pista)
  if camino.get_subname_count()==0:a.remove_track(pista);continue
  var hueso:=str(camino.get_subname(0));var si:=s.find_bone(hueso);var di:=d.find_bone(hueso)
  if si<0 or di<0:a.remove_track(pista);continue
  a.track_set_path(pista,NodePath(str(ruta)+":"+hueso))
  for llave in a.track_get_key_count(pista):
   var fijo:=hueso=="Pelvis" or hueso.begins_with("Muslo") or hueso.begins_with("Pierna") or hueso.begins_with("Pie") or hueso in ["Cuello","Cabeza"]
   if fijo:
    for rp in reposo.get_track_count():
     if reposo.track_get_path(rp).get_subname_count()==0:continue
     if str(reposo.track_get_path(rp).get_subname(0))!=hueso or reposo.track_get_type(rp)!=a.track_get_type(pista):continue
     var valor: Variant=reposo.position_track_interpolate(rp,.5) if a.track_get_type(pista)==Animation.TYPE_POSITION_3D else reposo.rotation_track_interpolate(rp,.5) if a.track_get_type(pista)==Animation.TYPE_ROTATION_3D else reposo.scale_track_interpolate(rp,.5)
     a.track_set_key_value(pista,llave,valor);break
    continue
   if a.track_get_type(pista)==Animation.TYPE_ROTATION_3D:
    var delta: Quaternion=s.get_bone_rest(si).basis.get_rotation_quaternion().inverse()*a.track_get_key_value(pista,llave)
    var rotacion: Quaternion=(d.get_bone_rest(di).basis.get_rotation_quaternion()*delta).normalized()
    if hueso in ["Columna","ColumnaAlta","Torax"]:rotacion=d.get_bone_rest(di).basis.get_rotation_quaternion().slerp(rotacion,.4).normalized()
    a.track_set_key_value(pista,llave,rotacion)
   elif a.track_get_type(pista)==Animation.TYPE_POSITION_3D:
    a.track_set_key_value(pista,llave,d.get_bone_rest(di).origin)
 animador.get_animation_library(&"").add_animation(&"Ataque",a)
 origen.free()
func correr() -> void:
 root.get_node("Guardado").automatico=false
 var id:=""
 var salida_elegida:=""
 for argumento in OS.get_cmdline_user_args():
  if argumento.begins_with("--id="):id=argumento.trim_prefix("--id=")
  elif argumento.begins_with("--salida="):salida_elegida=argumento.trim_prefix("--salida=")
 if id not in ["veterano","forjador"]:push_error("Elegí --id=veterano o --id=forjador");quit(1);return
 var actor:=true
 var carpeta:="res://personajes/modelos/kharzun_recibidos/"
 if not salida_elegida.is_empty():carpeta=salida_elegida.trim_suffix("/")+"/"
 DirAccess.make_dir_recursive_absolute(carpeta)
 var doc:=GLTFDocument.new();var estado:=GLTFState.new()
 if doc.append_from_file(BASE+id+".glb",estado)!=OK:quit(1);return
 var escena:=doc.generate_scene(estado,30,false,false)
 if escena==null:quit(1);return
 var texturas: Dictionary={};var triangulos:=0;var limites:=AABB();var primero:=true
 for pieza: MeshInstance3D in escena.find_children("*","MeshInstance3D",true,false):
  var matriz:=pieza.transform;var padre:=pieza.get_parent()
  while padre!=escena and padre is Node3D:matriz=padre.transform*matriz;padre=padre.get_parent()
  var caja: AABB=matriz*pieza.mesh.get_aabb();limites=caja if primero else limites.merge(caja);primero=false
  for i in pieza.mesh.get_surface_count():
   triangulos+=piece_triangles(pieza.mesh,i)
   var m:=pieza.mesh.surface_get_material(i) as StandardMaterial3D
   if m==null:continue
   m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
   for propiedad: String in ["albedo_texture","normal_texture","roughness_texture","metallic_texture","emission_texture"]:
    var t: Texture2D=m.get(propiedad)
    if t==null:continue
    var clave:=str(t.get_instance_id())+propiedad
    if texturas.has(clave):m.set(propiedad,texturas[clave]);continue
    var imagen:=t.get_image()
    if imagen.is_compressed():imagen.decompress()
    imagen.convert(Image.FORMAT_RGBA8);imagen.generate_mipmaps()
    var tipo:=Image.COMPRESS_SOURCE_NORMAL if propiedad=="normal_texture" else Image.COMPRESS_SOURCE_SRGB if propiedad in ["albedo_texture","emission_texture"] else Image.COMPRESS_SOURCE_GENERIC
    if imagen.compress(Image.COMPRESS_S3TC,tipo)!=OK:push_error("Textura sin compresión "+id);quit(1);return
    var nativa:=ImageTexture.create_from_image(imagen);texturas[clave]=nativa;m.set(propiedad,nativa)
 if actor:
  var animador: AnimationPlayer=escena.find_children("*","AnimationPlayer",true,false)[0]
  if id=="veterano":
   var biblioteca:=animador.get_animation_library(&"")
   if biblioteca.has_animation(&"Idle_11"):
    var a:=biblioteca.get_animation(&"Idle_11");biblioteca.remove_animation(&"Idle_11");biblioteca.add_animation(&"Reposo",a)
   adaptar_golpe(escena,animador)
  for nombre: StringName in animador.get_animation_list():animador.get_animation(nombre).loop_mode=Animation.LOOP_LINEAR if nombre in [&"Reposo",&"Caminar",&"Correr"] else Animation.LOOP_NONE
 escena.set_meta("asset_recibido",id);escena.set_meta("limites_recibidos",limites);escena.set_meta("triangulos_recibidos",triangulos)
 propietarios(escena,escena);var recurso:=PackedScene.new();var error:=recurso.pack(escena)
 if error==OK:error=ResourceSaver.save(recurso,carpeta+id+("_rig" if actor else "")+".scn",ResourceSaver.FLAG_COMPRESS)
 escena.free();await process_frame
 if error!=OK:push_error("No se guardó "+id);quit(1);return
 print("ASSET_NATIVO_FINAL ",id," triangulos=",triangulos," limites=",limites);quit()
func piece_triangles(malla: Mesh,i: int) -> int:
 var indices: int=malla.surface_get_array_index_len(i)
 return indices/3 if indices>0 else malla.surface_get_array_len(i)/3
