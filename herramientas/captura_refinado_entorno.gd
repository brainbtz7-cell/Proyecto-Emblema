extends SceneTree
## Cámaras reproducibles y huella física antes/después; utiliza progreso aislado en memoria.
var salida := "../RefinadoEntorno/Antes"
var mundo: Node3D
var jugador: CharacterBody3D
var fallos := 0
var metricas: Array[Dictionary] = []
func _initialize() -> void:call_deferred("correr")
func cuadros(n := 8) -> void:
	for i in n:await process_frame
func verificar(valor: bool,texto: String) -> void:
	print("ENTORNO: ",texto," = ",valor)
	if not valor:fallos += 1
func vector(v: Vector3) -> Array:
	return [snappedf(v.x,.0001),snappedf(v.y,.0001),snappedf(v.z,.0001)]
func huella() -> Dictionary:
	var colisiones: Array[String] = []
	for grupo: String in ["Elementos","Arboleda"]:
		var origen := mundo.get_node(grupo)
		for forma: CollisionShape3D in origen.find_children("*","CollisionShape3D",true,false):
			var datos := {"grupo":grupo,"posicion":vector(forma.global_position),"base":[vector(forma.global_basis.x),vector(forma.global_basis.y),vector(forma.global_basis.z)],"tipo":forma.shape.get_class()}
			if forma.shape is BoxShape3D:datos.tamano = vector(forma.shape.size)
			elif forma.shape is CylinderShape3D:datos.tamano = [forma.shape.radius,forma.shape.height]
			colisiones.append(JSON.stringify(datos))
	colisiones.sort()
	var arboles: Array[String] = []
	for arbol: Node3D in mundo.get_node("Arboleda").get_children():
		arboles.append(JSON.stringify({"posicion":vector(arbol.position),"giro":vector(arbol.rotation),"escala":vector(arbol.get_node("Modelo").scale)}))
	arboles.sort()
	return {"colisiones":colisiones,"arboles":arboles}
func foto(nombre: String) -> void:
	await cuadros(15)
	var muestras: Array[float] = []
	for i in 20:
		await process_frame
		muestras.append(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()))
	muestras.sort()
	metricas.append({"vista":nombre,"gpu_ms_mediana":muestras[muestras.size()/2],"resolucion":str(root.get_node("Pixelado").resolucion_interna)})
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
	print("VISTA_ENTORNO: ",nombre)
func colocar(p: Vector2,giro := 0.0,distancia := 9.0) -> void:
	jugador.teletransportar(Vector3(p.x,mundo.get_node("Terreno").altura_en(p.x,p.y)+.08,p.y))
	jugador.camara.rotation.y = giro
	jugador.camara.distancia = distancia
	jugador.camara.get_node("Brazo").rotation.x = -.40
func estudio_arboles() -> void:
	if DisplayServer.get_name()=="headless":return
	var vista := SubViewport.new()
	vista.size = Vector2i(1280,720)
	vista.own_world_3d = true
	vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vista)
	var ambiente := WorldEnvironment.new()
	ambiente.environment = Environment.new()
	ambiente.environment.background_mode = Environment.BG_COLOR
	ambiente.environment.background_color = Color("bbc9bf")
	ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color = Color("cbd7ce")
	ambiente.environment.ambient_light_energy = .65
	vista.add_child(ambiente)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-43,-25,0)
	luz.light_energy = 1.1
	luz.shadow_enabled = true
	vista.add_child(luz)
	var suelo := MeshInstance3D.new()
	var plano := BoxMesh.new()
	plano.size = Vector3(16,.10,5)
	suelo.mesh = plano
	suelo.position.y = -.16
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("a9b29a")
	material.roughness = 1
	suelo.material_override = material
	vista.add_child(suelo)
	for i in 3:
		var arbol: Node3D = load("res://mundo/arbol.tscn").instantiate()
		arbol.silueta = i
		arbol.position.x = (i-1)*4.5
		vista.add_child(arbol)
	var camara := Camera3D.new()
	vista.add_child(camara)
	camara.position = Vector3(9,6.5,16)
	camara.look_at(Vector3(0,2.1,0))
	camara.fov = 38
	camara.current = true
	await cuadros(10)
	await RenderingServer.frame_post_draw
	vista.get_texture().get_image().save_png(salida.path_join("11_variantes_arboles.png"))
	vista.queue_free()
func correr() -> void:
	Sonido.silencio = true
	seed(24112026)
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():salida = args[0]
	DirAccess.make_dir_recursive_absolute(salida)
	if args.size()>1 and args[1]=="estudio":
		await estudio_arboles()
		quit()
		return
	var guardado := root.get_node("Guardado")
	guardado.automatico = false
	guardado.reiniciar_progreso()
	var registros: Array[Dictionary] = []
	for id: StringName in preload("res://encargos/cadenas/puerto_junco.tres").encargos:
		var encargo := load("res://encargos/%s.tres"%id) as Encargo
		registros.append({"id":String(id),"estado":3,"avance":encargo.cantidad,"elementos":[]})
	root.get_node("Encargos").desde_diccionario({"encargos":registros})
	root.get_node("Encargos").aceptar(preload("res://encargos/la_voz_desenmascara_al_impostor.tres"))
	root.size = Vector2i(1280,720)
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	mundo = current_scene
	jugador = mundo.get_node("Jugador")
	for i in 40:await physics_frame
	var estado := huella()
	var archivo := FileAccess.open(salida.path_join("huella_fisica.json"),FileAccess.WRITE)
	archivo.store_string(JSON.stringify(estado,"\t"))
	archivo.close()
	if args.size()>1:
		var anterior: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(args[1].path_join("huella_fisica.json")))
		verificar(estado.colisiones==anterior.colisiones,"colisiones de árboles y construcciones idénticas al punto anterior")
		verificar(estado.arboles==anterior.arboles,"misma cantidad, posiciones, giros y escalas de árboles")
	verificar(mundo.get_node("AccesoAlbor").abierto,"progreso de prueba permite revisar Albor")
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	colocar(Vector2(70,30),0,11)
	await foto("01_junco_calle")
	colocar(Vector2(67,28.5),.12,7.5)
	await foto("02_junco_fachada")
	colocar(Vector2(89,28),-.65,10)
	await foto("03_junco_muelle")
	colocar(Vector2(79,-160),0,11)
	await foto("04_albor_calle")
	colocar(Vector2(78.5,-165),PI,8)
	await foto("05_albor_fachada")
	var arbol: Node3D = mundo.get_node("Arboleda").get_child(0)
	colocar(Vector2(arbol.global_position.x,arbol.global_position.z+2.5),0,8)
	await foto("06_arbol")
	colocar(Vector2(16,25),-.7,12)
	await foto("07_arboleda")
	# Inspección sin el brazo de cámara: permite comparar tejados completos y siluetas.
	root.get_node("Interfaz").establecer_en_menu_principal(true)
	var camara := Camera3D.new()
	mundo.add_child(camara)
	camara.current = true
	camara.fov = 48
	camara.global_position = Vector3(90,17,55)
	camara.look_at(Vector3(73,3,30))
	await foto("08_junco_conjunto")
	camara.global_position = Vector3(101,17,-132)
	camara.look_at(Vector3(80,3,-160))
	await foto("09_albor_conjunto")
	camara.global_position = arbol.global_position+Vector3(6,4,-8)
	camara.look_at(arbol.global_position+Vector3(0,2.1,0))
	await foto("10_arbol_silueta")
	await estudio_arboles()
	verificar(not root.get_node("Interfaz").combate.visible,"recorrido visual libre de encuentros forzados")
	archivo = FileAccess.open(salida.path_join("render.json"),FileAccess.WRITE)
	archivo.store_string(JSON.stringify(metricas,"\t"))
	archivo.close()
	print("REFINADO_ENTORNO_FINAL: ",fallos," fallos")
	mundo.queue_free()
	await cuadros()
	Sonido._cache.clear()
	quit(0 if fallos==0 else 1)
