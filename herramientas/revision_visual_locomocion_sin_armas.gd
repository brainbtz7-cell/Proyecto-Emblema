extends SceneTree
## Sólo con autorización gráfica expresa y perfil temporal. Usa el controlador real.
var mundo: Node3D
var jugador: CharacterBody3D
var camara: Camera3D
var titulo: Label
var detalle: Label
var salida := ""
var offset := Vector3(3,1.7,-4.3)
func _initialize() -> void:correr.call_deferred()
func foto(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
func _process(_delta: float) -> bool:
	if is_instance_valid(jugador) and is_instance_valid(camara):
		var foco := jugador.global_position+Vector3(0,1,0)
		camara.global_position = jugador.global_position+offset
		camara.look_at(foco)
		detalle.text = "Velocidad real %.2f m/s · %s · manos libres"%[Vector2(jugador.get_real_velocity().x,jugador.get_real_velocity().z).length(),jugador.modelo._clip]
	return false
func bloque(posicion: Vector3,tamano: Vector3,color: Color,colision := true) -> Node3D:
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Suelo.CAPA_DEL_MUNDO if colision else 0
	cuerpo.position = posicion
	var m := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = tamano
	m.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = .9
	m.material_override = mat
	cuerpo.add_child(m)
	if colision:
		var forma := BoxShape3D.new()
		forma.size = tamano
		var c := CollisionShape3D.new()
		c.shape = forma
		cuerpo.add_child(c)
	mundo.add_child(cuerpo)
	return cuerpo
func detener() -> void:
	for accion: String in ["mover_adelante","mover_atras","mover_derecha","mover_izquierda","correr"]:Input.action_release(accion)
func correr() -> void:
	if DisplayServer.get_name()=="headless":quit();return
	salida = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(salida)
	Sonido.silencio = true
	root.get_node("Guardado").automatico = false
	root.get_node("Guardado").clase_inicial = "Guerrero"
	root.get_node("Guardado").subclase_inicial = "especialista"
	var interfaz: Node = root.get_node("Interfaz")
	interfaz.establecer_en_menu_principal(false)
	interfaz._explorando = true
	interfaz.visible = false
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280,720)
	root.get_node("Pixelado").alto_interno = 10000
	root.msaa_3d = Viewport.MSAA_2X
	mundo = Node3D.new()
	root.add_child(mundo)
	current_scene = mundo
	var entorno := WorldEnvironment.new()
	entorno.environment = Environment.new()
	entorno.environment.background_mode = Environment.BG_COLOR
	entorno.environment.background_color = Color("253137")
	entorno.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	entorno.environment.ambient_light_color = Color("d5dbe1")
	entorno.environment.ambient_light_energy = .5
	mundo.add_child(entorno)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-45,-25,0)
	luz.light_energy = 1.0
	luz.shadow_enabled = true
	luz.directional_shadow_max_distance = 25
	mundo.add_child(luz)
	var piso := bloque(Vector3(0,-.1,0),Vector3(120,.2,120),Color("626b64"))
	(piso.get_child(0) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in range(-24,25,2):
		bloque(Vector3(i,.001,-24),Vector3(.025,.002,80),Color("7d887f"),false)
		bloque(Vector3(0,.001,i-24),Vector3(60,.002,.025),Color("7d887f"),false)
	jugador = load("res://jugador/jugador.tscn").instantiate()
	mundo.add_child(jugador)
	jugador.camara.set_process(false)
	jugador.camara.set_physics_process(false)
	jugador.camara.rotation.y = 0
	for id: String in jugador.equipo.catalogo:
		jugador.equipo.recibir(id)
		jugador.equipo.equipar(id,10)
	jugador.modelo.mostrar_equipo(jugador.equipo)
	camara = Camera3D.new()
	camara.fov = 35
	mundo.add_child(camara)
	camara.current = true
	var capa := CanvasLayer.new()
	root.add_child(capa)
	titulo = Label.new()
	titulo.position = Vector2(20,14)
	titulo.add_theme_font_size_override("font_size",22)
	capa.add_child(titulo)
	detalle = Label.new()
	detalle.position = Vector2(20,680)
	detalle.add_theme_font_size_override("font_size",18)
	capa.add_child(detalle)
	for vista: Dictionary in [{"nombre":"frente","offset":Vector3(3,1.7,-4.3)},{"nombre":"perfil","offset":Vector3(4.9,1.6,0)},{"nombre":"espalda","offset":Vector3(-2.8,1.7,4.4)}]:
		detener()
		jugador.teletransportar(Vector3.ZERO)
		jugador.modelo.rotation = Vector3.ZERO
		offset = vista.offset
		titulo.text = "Reposo · "+vista.nombre
		await create_timer(.8).timeout
		await foto(vista.nombre+"_reposo")
		titulo.text = "Inicio y marcha · "+vista.nombre
		Input.action_press("mover_adelante")
		await create_timer(1.4).timeout
		await foto(vista.nombre+"_marcha")
		titulo.text = "Marcha a carrera · "+vista.nombre
		Input.action_press("correr")
		await create_timer(1.8).timeout
		await foto(vista.nombre+"_carrera")
		titulo.text = "Frenado y regreso al reposo · "+vista.nombre
		detener()
		await create_timer(.8).timeout
		titulo.text = "Giro e inversion de marcha · "+vista.nombre
		Input.action_press("mover_derecha")
		await create_timer(.8).timeout
		Input.action_release("mover_derecha")
		Input.action_press("mover_izquierda")
		await create_timer(.8).timeout
		detener()
		await create_timer(.5).timeout
		print("REVISION_VISTA ",vista.nombre)
	offset = Vector3(2.5,1.6,-3.5)
	jugador.teletransportar(Vector3.ZERO)
	jugador.modelo.rotation = Vector3.ZERO
	var pared := bloque(Vector3(0,.8,-1.5),Vector3(2,1.6,.3),Color("7c827c"))
	titulo.text = "Colision: sostener avanzar contra la pared"
	Input.action_press("mover_adelante")
	await create_timer(1.6).timeout
	await foto("pared_reposo")
	detener()
	print("REVISION_VISUAL_LOCOMOCION_FINAL velocidad=",jugador.get_real_velocity()," clip=",jugador.modelo._clip)
	pared.queue_free()
	current_scene = null
	root.remove_child(mundo)
	mundo.queue_free()
	jugador = null
	camara = null
	await create_timer(.15).timeout
	quit()
