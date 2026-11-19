extends SceneTree
## Verifica estilo y transiciones visuales sin permitir que el HUD cambie las reglas.

var fallos: Array[String] = []
var salida := ""
var fotograma := 0

func _initialize() -> void:
	call_deferred("_correr")

func comprobar(valor: bool, nombre: String) -> void:
	print("HUD: ", nombre, " = ", valor)
	if not valor:
		fallos.append(nombre)

func esperar(cantidad := 4) -> void:
	for i in cantidad:
		await process_frame

func grabar(cantidad: int) -> void:
	for i in cantidad:
		await RenderingServer.frame_post_draw
		if not salida.is_empty() and DisplayServer.get_name() != "headless":
			root.get_texture().get_image().save_png(salida.path_join("cuadro_%03d.png" % fotograma))
		fotograma += 1

func _correr() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		salida = args[0]
		DirAccess.make_dir_recursive_absolute(salida)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1600, 900)
	var escena: Node3D = load("res://mundo/salbruma/salbruma.tscn").instantiate()
	root.add_child(escena)
	await esperar(30)
	var jugador: CharacterBody3D = escena.get_node("Jugador")
	jugador.set_physics_process(false)
	var terreno: Node3D = escena.get_node("Terreno")
	var sitio := TrazadoSalbruma.BAJIOS
	jugador.teletransportar(Vector3(sitio.x - 1, terreno.altura_en(sitio.x - 1, sitio.y), sitio.y))
	var npc: CharacterBody3D = load("res://fauna/uscita.tscn").instantiate()
	escena.add_child(npc)
	npc.set_physics_process(false)
	npc.global_position = Vector3(sitio.x + 1, terreno.altura_en(sitio.x + 1, sitio.y), sitio.y)
	var panel: Control = root.get_node("Interfaz").combate
	panel.pausa_de_resultado = 9999
	panel.iniciar(jugador.modelo, npc.get_node("Modelo"), "Uscita", 12, 4, ManiobrasDeCombate.Estilo.USCITA)
	await esperar(2)
	var coordenadas: Rect2 = panel._atacar.get_global_rect()
	comprobar(panel._atacar.get_theme_stylebox("normal") is EstiloPixelado, "marcos pixelados activos")
	await grabar(6)
	panel.motor.tirar = func(_caras: int) -> int: return 1
	panel.motor.responder()
	panel.motor.avanzar()
	panel._ocupado = false
	panel._actualizar()
	panel._animador.pulso(panel._atacar)
	await grabar(5)
	comprobar(panel.motor.jugador.pv == 27 and panel.motor.rival.pv == 12 and panel.motor.jugador.turno == 1, "animar no modifica PV ni turnos")
	comprobar(panel._atacar.get_global_rect() == coordenadas, "distribución conservada")
	panel._habilidades[2].pressed.emit()
	comprobar(panel.motor.jugador.preparaciones_usadas == 0, "casilla vacía no actúa")
	panel._habilidades[0].pressed.emit()
	comprobar(panel.motor.jugador.preparados.has(1) and panel.motor.fase == MotorDeCombate.Fase.JUGADOR and panel._atacar.is_visible_in_tree(), "preparación y principal")
	await grabar(6)
	panel.motor.tirar = func(caras: int) -> int: return caras
	panel._atacar.pressed.emit()
	panel._atacar.pressed.emit()
	await grabar(12)
	var limite := Time.get_ticks_msec() + 3000
	while int(panel._barra_rival.value) != panel.motor.rival.pv and Time.get_ticks_msec() < limite:
		await process_frame
	comprobar(panel.motor.rival.pv == 2 and panel.motor.historial.size() == 2, "crítico preparado y doble clic sin duplicar acción")
	comprobar(int(panel._barra_rival.value) == panel.motor.rival.pv, "barra termina en el PV vivo")
	panel._animador.piel = panel.piel.duplicate()
	panel._animador.piel.animaciones = false
	var barra := ProgressBar.new()
	root.add_child(barra)
	panel._animador.poner_vida(barra, 3, 10)
	comprobar(int(barra.value) == 3 and panel.motor.rival.pv == 2, "animaciones desactivables sin cambiar motor")
	barra.queue_free()
	print("HUD_PIXELADO_FINAL: ", fallos.size(), " fallos")
	quit(0 if fallos.is_empty() else 1)
