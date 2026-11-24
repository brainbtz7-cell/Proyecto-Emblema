extends SceneTree
## Mismas cámaras y puntos para comparar presentación, sin cargar ni guardar la partida personal.
var salida := ""
var jugador: CharacterBody3D
var informe: Array[Dictionary] = []

func _initialize() -> void:
	call_deferred("_correr")

func _correr() -> void:
	seed(1907)
	var argumentos := OS.get_cmdline_user_args()
	salida = argumentos[0] if not argumentos.is_empty() else "res://.godot/capturas_visuales"
	DirAccess.make_dir_recursive_absolute(salida)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280,720)
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	for i in 45:
		await physics_frame
	jugador = current_scene.get_node("Jugador")
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	var puntos := [
		["01_bajios",Vector3(-124,0,25)],
		["02_puerto_junco",Vector3(64,0,33)],
		["03_marismas",Vector3(-55,0,-73)],
		["04_puerto_albor",Vector3(79,0,-159)],
		["05_cayo",Vector3(112,0,-187)],
	]
	for punto in puntos:
		var sitio: Vector3 = punto[1]
		sitio.y = current_scene.get_node("Terreno").altura_en(sitio.x,sitio.z) + .1
		jugador.teletransportar(sitio)
		jugador.camara.rotation.y = 0
		jugador.camara.get_node("Brazo").rotation.x = -.40
		jugador.modelo.rotation.y = PI
		for i in 25:
			await physics_frame
		await _capturar(punto[0])
	# Vista de combate con el mismo sistema de arena del juego.
	var animal: CharacterBody3D = current_scene.get_node("ManadaOeste").get_child(0)
	animal.set_physics_process(false)
	jugador.teletransportar(animal.global_position + Vector3(1.5,.15,0))
	for i in 12:
		await physics_frame
	animal.entrar_en_combate(jugador)
	for i in 75:
		await process_frame
	await _capturar("06_combate")
	var archivo := FileAccess.open(salida.path_join("render.json"),FileAccess.WRITE)
	archivo.store_string(JSON.stringify(informe,"\t"))
	archivo.close()
	print("VISUAL_FINAL: ",informe.size()," vistas; guardado personal intacto")
	quit()

func _capturar(nombre: String) -> void:
	for i in 20:
		await process_frame
	var tiempos: Array[float] = []
	for i in 25:
		await process_frame
		tiempos.append(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()))
	tiempos.sort()
	var centro := tiempos[tiempos.size()/2]
	informe.append({"vista":nombre,"gpu_ms_mediana":centro,"resolucion_3d":str(root.get_node("Pixelado").resolucion_interna),"camara_fov":jugador.camara.get_node("Brazo/Lente").fov})
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
	print("VISTA: ",nombre," GPU orientativa: ",centro," ms")
