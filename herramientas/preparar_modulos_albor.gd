extends SceneTree
## Convierte los cuatro GLB de trabajo a escenas nativas sin importar todo el proyecto.
func _initialize() -> void:correr.call_deferred()
func propietario(nodo: Node,raiz: Node) -> void:
	for hijo in nodo.get_children():hijo.owner=raiz;propietario(hijo,raiz)
func correr() -> void:
	root.get_node("Guardado").automatico=false
	var carpeta:="res://mundo/albor/modelos/preparados/"
	DirAccess.make_dir_recursive_absolute(carpeta)
	for id: String in ["fachada_civica","vivienda_pescadores","cobertizo_trabajo","roca_talud"]:
		var documento:=GLTFDocument.new()
		var estado:=GLTFState.new()
		var error:=documento.append_from_file("res://arte_fuente/albor_meshy_20261217/adaptados/"+id+".glb",estado)
		if error!=OK:push_error("No se pudo leer "+id);quit(1);return
		var escena:=documento.generate_scene(estado)
		if escena==null:push_error("Escena vacía "+id);quit(1);return
		escena.name=id.to_pascal_case()
		propietario(escena,escena)
		var recurso:=PackedScene.new()
		error=recurso.pack(escena)
		if error==OK:error=ResourceSaver.save(recurso,carpeta+id+".scn",ResourceSaver.FLAG_COMPRESS)
		escena.free()
		if error!=OK:push_error("No se pudo preparar "+id);quit(1);return
		print("ALBOR_ESCENA_PREPARADA ",id)
	print("ALBOR_PREPARADOS_FINAL 4")
	quit()
