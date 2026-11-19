extends SceneTree
## Presentación del modelo con su render real, sin modificar escenas del mundo.
var salida := ""
func _initialize() -> void:
	call_deferred("_correr")
func _correr() -> void:
	var args := OS.get_cmdline_user_args()
	salida = args[0] if not args.is_empty() else OS.get_user_data_dir()
	DirAccess.make_dir_recursive_absolute(salida)
	root.size = Vector2i(1200,900)
	root.get_node("Interfaz").visible = false
	var escena := Node3D.new()
	root.add_child(escena)
	var entorno := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("253c3a")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("adc7c5")
	e.ambient_light_energy = .65
	entorno.environment = e
	escena.add_child(entorno)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-45,-35,0)
	luz.light_energy = 1.3
	luz.shadow_enabled = true
	escena.add_child(luz)
	var figura: Node3D = load("res://jugador/modelos/portavoz_klaimyr.tscn").instantiate()
	escena.add_child(figura)
	var piso := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(20,20)
	piso.mesh = plano
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("606f5c")
	piso.material_override = mat
	escena.add_child(piso)
	var camara := Camera3D.new()
	escena.add_child(camara)
	camara.current = true
	camara.fov = 35
	camara.position = Vector3(-2.5,2.1,-4.4)
	camara.look_at(Vector3(-.1,.9,.15))
	for i in 15:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join("portavoz_tres_cuartos.png"))
	camara.position = Vector3(-3.8,1.8,-1.3)
	camara.look_at(Vector3(-.1,.9,.2))
	for i in 5:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join("portavoz_perfil.png"))
	print("PORTAVOZ_VISTA_FINAL")
	quit()
