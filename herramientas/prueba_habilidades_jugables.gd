extends SceneTree
var fallos := 0
var panel: Control
var jugador: CharacterBody3D
var instructor: Node3D
var salida := ""

func _initialize() -> void:
	call_deferred("_correr")

func verificar(valor: bool, texto: String) -> void:
	print("HABILIDADES: ", texto, " = ", valor)
	if not valor:
		fallos += 1

func esperar() -> void:
	var limite := Time.get_ticks_msec() + 7000
	while panel._ocupado and Time.get_ticks_msec() < limite:
		await process_frame
	verificar(not panel._ocupado, "turno liberado")

func elegir(indice: int) -> void:
	var dialogo: Control = root.get_node("Interfaz").dialogo
	dialogo._terminar_de_escribir()
	for i in 3:
		await process_frame
	dialogo.get_node("Caja/Columna/Opciones").get_child(indice).pressed.emit()
	for i in 3:
		await process_frame

func _correr() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		salida = args[0]
		DirAccess.make_dir_recursive_absolute(salida)
	root.size = Vector2i(1600,900)
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	for i in 25:
		await process_frame
	jugador = current_scene.get_node("Jugador")
	instructor = current_scene.get_node("InstructorJunco")
	panel = root.get_node("Interfaz").combate
	panel.pausa_de_resultado = .04
	jugador.teletransportar(instructor.global_position + Vector3(0,.1,1.5))
	for i in 12:
		await physics_frame
	instructor.get_node("Interactuable").usar(jugador)
	for i in 3:
		await process_frame
	await elegir(4)
	await elegir(1)
	await elegir(0)
	var dialogo: Control = root.get_node("Interfaz").dialogo
	dialogo._terminar_de_escribir()
	dialogo._avanzado.emit()
	for i in 3:
		await process_frame
	await elegir(3)
	var perfil: Dictionary = panel.reglas.leer()
	jugador.estilo_de_pelea.aplicar_al_duelo(perfil)
	verificar(perfil.player.abilities[1].id == "guardia_asta", "técnica elegida en diálogo real")
	for estilo: String in KitGuerrero.ALTERNATIVAS:
		jugador.entrenar_estilo(instructor, estilo, KitGuerrero.ALTERNATIVAS[estilo][0])
		for id: String in KitGuerrero.ALTERNATIVAS[estilo]:
			jugador.elegir_tecnica(instructor, id)
			jugador.pv_actuales = 20
			var rival: CharacterBody3D = load("res://fauna/uscita.tscn").instantiate()
			current_scene.add_child(rival)
			rival.set_physics_process(false)
			rival.global_position = jugador.global_position + Vector3(3,0,0)
			panel.iniciar(jugador.modelo, rival.get_node("Modelo"), "Uscita", 12,4,ManiobrasDeCombate.Estilo.USCITA)
			panel.motor.tirar = func(_caras: int) -> int: return 1
			await esperar()
			verificar(panel.motor.jugador.habilidad(2).id == id, estilo + " carga " + id)
			panel._habilidades[1].pressed.emit()
			for i in 3:
				await process_frame
			if panel.motor.fase == MotorDeCombate.Fase.JUGADOR and not panel._ocupado:
				panel._atacar.pressed.emit()
			await esperar()
			verificar(panel.motor.jugador.turno == 2, "una principal por turno · " + id)
			if not salida.is_empty() and DisplayServer.get_name() != "headless":
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(salida.path_join(estilo + "_" + id + ".png"))
			panel.motor.rival.pv = 1
			panel.motor.tirar = func(caras: int) -> int: return caras
			panel._atacar.pressed.emit()
			await esperar()
			verificar(panel.motor.fase == MotorDeCombate.Fase.VICTORIA, "termina el duelo · " + id)
			panel._cerrar()
			rival.queue_free()
			for i in 4:
				await process_frame
	# Se comprueba la insignia desde su botón real.
	jugador.entrenar_estilo(instructor, "barbaro", "rompeguardia")
	jugador.pv_actuales = 27
	var rival: CharacterBody3D = load("res://fauna/uscita.tscn").instantiate()
	current_scene.add_child(rival)
	rival.set_physics_process(false)
	rival.global_position = jugador.global_position + Vector3(3,0,0)
	panel.iniciar(jugador.modelo, rival.get_node("Modelo"), "Uscita",12,4,ManiobrasDeCombate.Estilo.USCITA)
	panel.motor.tirar = func(_caras: int) -> int: return 1
	await esperar()
	panel._habilidades[0].pressed.emit()
	await esperar()
	verificar(panel.motor.historial.size() == 3 and panel.motor.jugador.preparados.has(1), "Insignia inmediata y apertura por botón")
	print("HABILIDADES_JUGABLES_FINAL: ",fallos," fallos")
	quit(0 if fallos == 0 else 1)
