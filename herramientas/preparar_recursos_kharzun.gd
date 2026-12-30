extends SceneTree
## Conversión de una exportación preparada a escena o material nativo.
const DESTINO := "res://mundo/kharzun/recibidos/"

func _initialize() -> void:
	convertir.call_deferred()

func convertir() -> void:
	root.get_node("Guardado").automatico = false
	var args := OS.get_cmdline_user_args()
	if args.size() != 3:
		fallar("Indicar origen, id y formato.")
		return
	DirAccess.make_dir_recursive_absolute(DESTINO)
	var origen := args[0]
	var id := args[1]
	var resultado := OK
	match args[2]:
		"suelo": resultado = guardar_material(origen, id)
		"actor", "cofre": resultado = guardar_escena(origen, id)
		_: resultado = guardar_malla(origen, id)
	if resultado != OK:
		fallar("No se pudo preparar " + id + ": " + error_string(resultado))
		return
	print("RECURSO_NATIVO_FINAL ", id)
	quit()

func fallar(mensaje: String) -> void:
	push_error(mensaje)
	quit(1)

func comprimir(imagen: Image, normal := false) -> ImageTexture:
	if imagen == null or imagen.is_empty():
		return null
	if imagen.is_compressed():
		imagen.decompress()
	imagen.convert(Image.FORMAT_RGBA8 if imagen.detect_alpha() != Image.ALPHA_NONE else Image.FORMAT_RGB8)
	imagen.generate_mipmaps()
	var fuente := Image.COMPRESS_SOURCE_NORMAL if normal else Image.COMPRESS_SOURCE_SRGB
	if imagen.compress(Image.COMPRESS_S3TC, fuente) != OK:
		return null
	return ImageTexture.create_from_image(imagen)

func guardar_material(origen: String, id: String) -> Error:
	var imagen := Image.load_from_file(origen.path_join(id + "_color.png"))
	var color := comprimir(imagen)
	if color == null:
		return ERR_INVALID_DATA
	var material := StandardMaterial3D.new()
	material.albedo_texture = color
	material.roughness = .91
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_scale = Vector3.ONE * .24
	var normal := origen.path_join(id + "_normal.png")
	if FileAccess.file_exists(normal):
		material.normal_texture = comprimir(Image.load_from_file(normal), true)
		material.normal_enabled = material.normal_texture != null
		material.normal_scale = .7
	return ResourceSaver.save(material, DESTINO + id + ".res", ResourceSaver.FLAG_COMPRESS)

func guardar_malla(origen: String, id: String) -> Error:
	var documento := GLTFDocument.new()
	var datos := GLTFState.new()
	var resultado := documento.append_from_file(origen.path_join(id + ".glb"), datos)
	if resultado != OK:
		return resultado
	var nodo := documento.generate_scene(datos) as Node3D
	if nodo == null:
		return ERR_INVALID_DATA
	var piezas := nodo.find_children("*", "MeshInstance3D", true, false)
	if piezas.size() != 1:
		nodo.free()
		return ERR_INVALID_DATA
	var pieza := piezas[0] as MeshInstance3D
	var limites := pieza.get_aabb()
	# La malla queda separada de los nodos de importación innecesarios.
	_comprimir_malla(pieza, {})
	pieza.get_parent().remove_child(pieza)
	nodo.free()
	var escena := Node3D.new()
	escena.name = id.to_pascal_case()
	escena.set_meta("medidas", limites.size)
	pieza.transform = Transform3D.IDENTITY
	pieza.position = -Vector3(limites.get_center().x, limites.position.y, limites.get_center().z)
	escena.add_child(pieza)
	pieza.owner = escena
	var recurso := PackedScene.new()
	resultado = recurso.pack(escena)
	if resultado == OK:
		resultado = ResourceSaver.save(recurso, DESTINO + id + ".scn", ResourceSaver.FLAG_COMPRESS)
	escena.free()
	return resultado

func guardar_escena(origen: String, id: String) -> Error:
	var documento := GLTFDocument.new()
	var datos := GLTFState.new()
	var resultado := documento.append_from_file(origen.path_join(id + ".glb"), datos)
	if resultado != OK:
		return resultado
	var escena := documento.generate_scene(datos, 30, false, false) as Node3D
	if escena == null:
		return ERR_INVALID_DATA
	var cache := {}
	for pieza: MeshInstance3D in escena.find_children("*", "MeshInstance3D", true, false):
		_comprimir_malla(pieza, cache)
	for animador: AnimationPlayer in escena.find_children("*", "AnimationPlayer", true, false):
		for clip in animador.get_animation_list():
			if clip in ["Reposo", "Caminar", "Correr", "Guardia"]:
				animador.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	for hijo: Node in escena.find_children("*", "Node", true, false):
		hijo.owner = escena
	var recurso := PackedScene.new()
	resultado = recurso.pack(escena)
	if resultado == OK:
		resultado = ResourceSaver.save(recurso, DESTINO + id + ".scn", ResourceSaver.FLAG_COMPRESS)
	escena.free()
	return resultado

func _comprimir_malla(pieza: MeshInstance3D, cache: Dictionary) -> void:
	for superficie in pieza.mesh.get_surface_count():
		var material := pieza.get_active_material(superficie) as StandardMaterial3D
		if material == null:
			continue
		for propiedad: String in ["albedo_texture", "normal_texture", "roughness_texture", "metallic_texture"]:
			var textura := material.get(propiedad) as Texture2D
			if textura == null:
				continue
			var clave := [textura.get_instance_id(), propiedad == "normal_texture"]
			if not cache.has(clave):
				var imagen := textura.get_image()
				if maxi(imagen.get_width(), imagen.get_height()) > 2048:
					if imagen.is_compressed():
						imagen.decompress()
					var escala := 2048.0 / maxf(imagen.get_width(), imagen.get_height())
					imagen.resize(roundi(imagen.get_width()*escala), roundi(imagen.get_height()*escala), Image.INTERPOLATE_LANCZOS)
				cache[clave] = comprimir(imagen, propiedad == "normal_texture")
			material.set(propiedad, cache[clave])
