extends SceneTree
## Presentación de las tres adaptaciones tal como las importa Godot.
var salida := "../RevisionJugabilidad/Habitantes"
func _initialize() -> void:call_deferred("correr")
func cuadros(n := 5) -> void:
	for i in n:await process_frame
func correr() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():salida = args[0]
	DirAccess.make_dir_recursive_absolute(salida)
	root.size = Vector2i(1000,1000)
	root.get_node("Interfaz").establecer_en_menu_principal(true)
	root.get_node("Pixelado").alto_interno = 1000
	var mundo := Node3D.new()
	root.add_child(mundo)
	current_scene = mundo
	var entorno := WorldEnvironment.new()
	entorno.environment = Environment.new()
	entorno.environment.background_mode = Environment.BG_COLOR
	entorno.environment.background_color = Color("a1b5b6")
	entorno.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	entorno.environment.ambient_light_color = Color("ebeddc")
	entorno.environment.ambient_light_energy = .65
	mundo.add_child(entorno)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-45,-40,0)
	luz.light_energy = 1.2
	mundo.add_child(luz)
	var camara := Camera3D.new()
	mundo.add_child(camara)
	camara.position = Vector3(2.4,1.7,-4.4)
	camara.look_at(Vector3(0,1.05,0))
	camara.fov = 29
	camara.current = true
	for id: String in ["pescador","jefe_pesquero","tabernera"]:
		var figura: Node3D = load("res://personajes/modelos/habitantes/%s.glb" % id).instantiate()
		mundo.add_child(figura)
		await cuadros(12)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(salida.path_join(id+".png"))
		figura.free()
	mundo.free()
	quit()
