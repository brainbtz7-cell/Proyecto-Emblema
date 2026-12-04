extends SceneTree
## Capturas reales, ventana fuera del escritorio y guardado independiente.
var salida := "../JuncoTresEtapas"
func _initialize() -> void:correr.call_deferred()
func cuadros(n := 25) -> void:
	for i in n:await process_frame
func foto(nombre: String) -> void:
	await cuadros(30)
	await RenderingServer.frame_post_draw
	var error := root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
	var muestras: Array[float] = []
	for i in 30:
		await process_frame
		muestras.append(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()))
	muestras.sort()
	print("JUNCO_CAPTURA: ",nombre," guardada=",error==OK," gpu_ms=",muestras[15])
func correr() -> void:
	var argumentos := OS.get_cmdline_user_args()
	if not argumentos.is_empty():salida = argumentos[0]
	DirAccess.make_dir_recursive_absolute(salida)
	root.position = Vector2i(-20000,-20000)
	root.size = Vector2i(1600,900)
	root.get_node("Guardado").automatico = false
	root.get_node("Guardado").ruta = "res://.godot/foto_junco_tres_%d.json"%OS.get_process_id()
	Sonido.silencio = true
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	var junco := current_scene.get_node("Junco")
	var jugador := current_scene.get_node("Jugador") as CharacterBody3D
	for i in 40:await physics_frame
	var camara := Camera3D.new()
	camara.environment = preload("res://mundo/junco/ambiente_junco.tres")
	camara.fov = 42
	current_scene.add_child(camara)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	for i in 3:
		var etapa: Node3D = junco.etapas[i]
		jugador.teletransportar(etapa.to_global(Vector3(-12,1.5,8 if i==0 else 0)))
		for j in 30:await physics_frame
		camara.global_position = etapa.to_global(Vector3(34,31,42))
		camara.look_at(etapa.to_global(Vector3(0,1,-3)))
		camara.make_current()
		await foto("%02d_Junco_etapa_%d_conjunto"%[i*2+1,i+1])
		jugador.camara.rotation.y = -.25 if i==2 else 0.0
		jugador.camara.distancia = 13
		jugador.camara.get_node("Brazo").rotation.x = deg_to_rad(-55)
		jugador.camara.get_node("Brazo/Lente").make_current()
		await foto("%02d_Junco_etapa_%d_juego"%[i*2+2,i+1])
	jugador.teletransportar(junco.etapas[1].to_global(Vector3(-24,1.5,2)))
	for i in 25:await physics_frame
	camara.global_position = junco.etapas[1].to_global(Vector3(-27,12,9))
	camara.look_at(junco.etapas[1].to_global(Vector3(-14,2,-12)))
	camara.make_current()
	await foto("07_Junco_taberna_detalle")
	jugador.teletransportar(junco.etapas[2].to_global(Vector3(14,1.5,0)))
	root.get_node("Encargos").desde_diccionario({"encargos":[{"id":"puerto_junco_jefe_defensas","estado":1,"avance":0}]})
	for i in 20:await physics_frame
	current_scene.get_node("InterfazDelMapa/Mapa")._abrir()
	await foto("08_Junco_plano_defensas")
	quit()
