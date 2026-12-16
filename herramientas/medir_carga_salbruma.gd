extends SceneTree
## Medición acotada sin ventanas; no lee la partida del usuario.
var tiempos: Array[Dictionary]=[]
var terrenos: Array[Terreno]=[]
var salida: String
func _initialize() -> void:correr.call_deferred()
func agregado(nodo: Node) -> void:
	var guion: Script=nodo.get_script()
	var ruta: String=guion.resource_path if guion else ""
	if nodo is Terreno:terrenos.append(nodo)
	if nodo is Terreno or (nodo.get_parent()!=null and nodo.get_parent().name=="Salbruma") or ruta.ends_with("/distrito_urbano.gd"):
		nodo.ready.connect(preparado.bind(nodo,Time.get_ticks_usec(),ruta),CONNECT_ONE_SHOT)
func preparado(nodo: Node,inicio: int,guion: String) -> void:
	tiempos.append({"nodo":str(nodo.get_path()),"ms":(Time.get_ticks_usec()-inicio)/1000.0,"guion":guion})
func huella(datos: PackedByteArray) -> String:
	if datos.is_empty():return "".sha256_text()
	var h:=HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(datos)
	return h.finish().hex_encode()
func correr() -> void:
	salida=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(salida)
	root.get_node("Guardado").automatico=false
	root.get_node("Interfaz").establecer_en_menu_principal(false)
	root.get_node("Interfaz")._explorando=true
	Sonido.silencio=true
	node_added.connect(agregado)
	var inicio:=Time.get_ticks_usec()
	var recurso: PackedScene=load("res://mundo/salbruma/salbruma.tscn")
	if recurso==null:quit(1);return
	var carga:=(Time.get_ticks_usec()-inicio)/1000.0
	inicio=Time.get_ticks_usec()
	change_scene_to_packed(recurso)
	await scene_changed
	var escena: Node3D=current_scene
	for i in 16:await physics_frame
	var construccion:=(Time.get_ticks_usec()-inicio)/1000.0
	var datos_terrenos:={}
	for t: Terreno in terrenos:
		if not is_instance_valid(t) or t._malla==null or t._malla.mesh==null:continue
		var a:=t._malla.mesh.surface_get_arrays(0)
		var registro:={"alturas":huella(t._alturas.to_byte_array()),"vertices":huella((a[Mesh.ARRAY_VERTEX] as PackedVector3Array).to_byte_array()),"normales":huella((a[Mesh.ARRAY_NORMAL] as PackedVector3Array).to_byte_array()),"caras":huella((t._colision.shape as ConcavePolygonShape3D).get_faces().to_byte_array()),"celdas":t.celdas,"tamano":t.tamano}
		if t is TerrenoSalbruma:registro["camino"]=huella(t._mascara)
		registro["preparado"]=t.preparado_en_uso
		datos_terrenos[str(escena.get_path_to(t))]=registro
	tiempos.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:return a.ms>b.ms)
	for i in mini(12,tiempos.size()):print("CARGA_NODO ",JSON.stringify(tiempos[i]))
	var informe:={"carga_recursos_ms":carga,"construccion_y_preparacion_ms":construccion,"nodos":Performance.get_monitor(Performance.OBJECT_NODE_COUNT),"fauna":get_nodes_in_group("criaturas_de_caza").size(),"tiempos":tiempos,"geometria":datos_terrenos}
	var archivo:=FileAccess.open(salida.path_join("informe.json"),FileAccess.WRITE)
	archivo.store_string(JSON.stringify(informe,"\t"))
	if OS.get_cmdline_user_args().has("preparar") or OS.get_cmdline_user_args().has("preparar_urbano"):
		preload("res://herramientas/preparar_geometria_de_carga.gd").new().generar(escena,OS.get_cmdline_user_args().has("preparar_urbano"))
	print("CARGA_TOTAL recursos_ms=",carga," construccion_ms=",construccion," fauna=",informe.fauna)
	current_scene=null
	escena.queue_free()
	await process_frame
	quit()
