extends SceneTree
## Captura los efectos de Effekseer en un combate: el golpe y la guardia.
## Uso (con ventana): godot --path . -s herramientas/captura_combate.gd -- <carpeta>

const ESCENA := "res://mundo/salbruma/salbruma.tscn"

var _salida := ""


func _initialize() -> void:
	_correr.call_deferred()


func _correr() -> void:
	var argumentos := OS.get_cmdline_user_args()
	if argumentos.is_empty() or DisplayServer.get_name() == "headless":
		print("Uso: con ventana y -- <carpeta>")
		quit(1)
		return
	_salida = argumentos[0]
	DirAccess.make_dir_recursive_absolute(_salida)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280, 720)
	# Arriba de todo para que macOS no deje de dibujarla, sin tomar foco ni ratón.
	root.always_on_top = true
	root.unfocusable = true
	root.mouse_passthrough = true
	change_scene_to_file(ESCENA)
	await scene_changed
	for i in 30:
		await physics_frame
	var interfaz: Node = root.get_node("Interfaz")
	var combate: Node = interfaz.combate
	var jugador: Node3D = current_scene.get_node("Jugador")
	var rival: Node3D = (load("res://personajes/asaltante_klaimyr.tscn") as PackedScene).instantiate()
	current_scene.add_child(rival)
	rival.global_position = jugador.global_position + jugador.get_node("Modelo").global_basis.z * -2.2
	combate.iniciar(jugador.modelo, rival.get_node("Modelo") if rival.has_node("Modelo") else rival, "Asaltante Klaimyr", 30, 4, ManiobrasDeCombate.Estilo.ASALTANTE, 15)
	await create_timer(1.2).timeout
	combate._al_atacar()
	for i in 4:
		await create_timer(0.12).timeout
		await _foto("golpe_%d" % i)
	await create_timer(2.5).timeout
	combate._al_defender()
	for i in 6:
		await create_timer(0.2).timeout
		await _foto("guardia_%d" % i)
	print("Capturas de combate en ", _salida)
	quit()


func _foto(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(_salida.path_join(nombre + ".png"))
