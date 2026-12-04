extends SceneTree
## Capturas reales de Godot: ventana fuera del escritorio, sonido desactivado y partida aparte.
var salida := "../MuestraJunco"
var escena: Node3D

func _initialize() -> void: correr.call_deferred()

func cuadros(n: int) -> void:
	for i in n:await process_frame

func foto(nombre: String) -> void:
	await cuadros(25)
	await RenderingServer.frame_post_draw
	var error := root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
	var muestras: Array[float] = []
	for i in 30:
		await process_frame
		muestras.append(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()))
	muestras.sort()
	print("CAPTURA_JUNCO: ",nombre," guardada=",error==OK," gpu_ms_mediana=",muestras[15]," resolucion=",root.size," escala=",root.scaling_3d_scale)

func correr() -> void:
	var argumentos := OS.get_cmdline_user_args()
	if not argumentos.is_empty():salida = argumentos[0]
	DirAccess.make_dir_recursive_absolute(salida)
	root.position = Vector2i(-20000,-20000)
	root.size = Vector2i(1600,900)
	root.get_node("Guardado").automatico = false
	root.get_node("Guardado").ruta = "res://.godot/captura_junco_%d.json"%OS.get_process_id()
	Sonido.silencio = true
	change_scene_to_file("res://mundo/junco_muestra/Junco_Etapa1_Muestra.tscn")
	await scene_changed
	escena = current_scene
	for i in 35:await physics_frame
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	escena.alternar_conjunto()
	if "--diagnostico" in argumentos:
		var ambiente: Environment = escena.get_node("LuzCostera").environment
		ambiente.ssao_enabled = false
		await foto("diag_sin_ao")
		root.msaa_3d = Viewport.MSAA_DISABLED
		await foto("diag_sin_msaa")
		ambiente.fog_enabled = false
		await foto("diag_sin_niebla")
		root.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		await foto("diag_bilineal")
		quit()
		return
	await foto("01_Junco_conjunto")
	escena.alternar_conjunto()
	var jugador := escena.get_node("Jugador") as CharacterBody3D
	jugador.teletransportar(Vector3(-5,.5,4))
	jugador.camara.rotation.y = 0
	jugador.camara.get_node("Brazo").rotation.x = deg_to_rad(-55)
	await foto("02_Junco_camara_juego")
	jugador.teletransportar(Vector3(0,1.1,.6))
	jugador.camara.rotation.y = .2
	jugador.camara.get_node("Brazo").rotation.x = deg_to_rad(-55)
	await foto("03_Junco_galeria")
	# Fotografía de arquitectura: cámara de inspección, diferenciada de la cámara jugable.
	jugador.teletransportar(Vector3(-10,.6,9))
	for i in 12:await physics_frame
	escena.alternar_conjunto()
	var camara := escena.get_node("VistaConjunto") as Camera3D
	camara.position = Vector3(15,12,21)
	camara.look_at(Vector3(0,2,-4))
	await foto("04_Junco_arquitectura")
	quit()
