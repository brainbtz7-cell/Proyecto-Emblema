extends SceneTree
## Experiencia persistente, inventario, brújula y acciones de una pulsación.
const LOMOS := preload("res://encargos/puerto_junco_pescador_lomos.tres")
var fallos := 0
var comprobaciones := 0
var panel: Control
var interfaz: Node
var jugador: CharacterBody3D
var salida := ""

func _initialize() -> void:
	call_deferred("_correr")

func verificar(valor: bool, texto: String) -> void:
	comprobaciones += 1
	print("AJUSTES: ", texto, " = ", valor)
	if not valor:
		fallos += 1

func esperar(n := 8) -> void:
	for i in n:
		await process_frame

func tecla(codigo: Key) -> void:
	for presionado in [true, false]:
		var evento := InputEventKey.new()
		evento.physical_keycode = codigo
		evento.keycode = codigo
		evento.pressed = presionado
		Input.parse_input_event(evento)
		await esperar(4)

func foto(nombre: String) -> void:
	if salida.is_empty() or DisplayServer.get_name() == "headless":
		return
	for i in 3:
		RenderingServer.force_draw()
		await process_frame
	root.get_texture().get_image().save_png(salida.path_join(nombre + ".png"))

func turno() -> void:
	var fin := Time.get_ticks_msec() + 12000
	while panel._ocupado and Time.get_ticks_msec() < fin:
		await process_frame
	verificar(not panel._ocupado, "acción termina")
	await esperar(3)

func _correr() -> void:
	seed(74216)
	var p := ProgresoJugador.new()
	verificar(is_equal_approx(p.por_combate(2, false, false, "a"), 1.0), "rival igual da 1 %")
	verificar(is_equal_approx(p.por_combate(1, false, false, "b"), .1), "diferencia de nivel reduce diez veces")
	verificar(is_equal_approx(p.por_combate(2, true, false, "c"), .1), "fauna repetible reduce diez veces")
	verificar(is_equal_approx(p.por_combate(1, true, true, "d"), .02), "Anómalo duplica después de las reducciones")
	verificar(is_equal_approx(p.por_combate(2, false, false, "a"), .1), "reaparición recordada reduce premio")
	verificar(p.por_combate(2, false, false, "jefe", true) == 0, "jefe con hito no paga doble")
	p.porcentaje = 99.8
	p.sumar(.5, "Prueba")
	verificar(p.nivel == 3 and is_equal_approx(p.porcentaje, .3), "ascenso conserva excedente")
	verificar(p.por_encargo(3, "Atrasado") == 1, "encargo atrasado da 1 %")
	p.nivel = 2
	verificar(p.por_encargo(3, "Vigente") == 6, "encargo vigente da 6 %")
	var datos := p.a_diccionario()
	var copia := ProgresoJugador.new()
	copia.restaurar(datos)
	verificar(copia.victorias.has("a") and is_equal_approx(copia.porcentaje, p.porcentaje), "registro y barra restaurables")
	copia.nivel = 9
	copia.porcentaje = 99
	copia.sumar(6, "Tope")
	verificar(copia.nivel == 10 and copia.porcentaje == 0 and copia.sumar(6,"Tope") == 0, "barra cerrada en nivel 10")
	var reglas: ReglasDeCombate = load("res://nucleo/combate/reglas_especialista.tres")
	for estilo: String in KitGuerrero.ALTERNATIVAS:
		for id: String in KitGuerrero.ALTERNATIVAS[estilo]:
			var equipo := EstiloDelGuerrero.new()
			equipo.entrenar(estilo)
			equipo.elegir_tecnica(id)
			var duelo := reglas.leer()
			equipo.aplicar_al_duelo(duelo)
			var motor := MotorDeCombate.new(reglas, duelo, func(_caras: int) -> int: return 1)
			if motor.fase == MotorDeCombate.Fase.RIVAL:
				motor.responder()
				motor.avanzar()
			if id in ["punta_palanca", "rompeguardia", "furia_encadenada"]:
				motor.usar(2)
				verificar(motor.fase == MotorDeCombate.Fase.RESOLVIENDO and motor.historial.size() >= 1 and not motor.atacar(), id + " refuerza y ataca una sola vez")
			elif id == "escorpion":
				motor.usar(2)
				verificar(motor.fase == MotorDeCombate.Fase.JUGADOR and motor.puede_usar(1), "postura conserva elección ofensiva/defensiva")
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		salida = args[0]
		DirAccess.make_dir_recursive_absolute(salida)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280,720)
	var guardado: Node = root.get_node("Guardado")
	guardado.ruta = ProjectSettings.globalize_path("res://.godot/prueba_ajustes_hud.json")
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	for i in 35:
		await physics_frame
	jugador = current_scene.get_node("Jugador")
	interfaz = root.get_node("Interfaz")
	panel = interfaz.combate
	panel.pausa_de_resultado = .04
	verificar(interfaz._panel_experiencia.visible and interfaz.brujula.visible, "EXP y brújula visibles explorando")
	verificar(root.get_visible_rect().encloses(interfaz.brujula.get_global_rect()), "brújula dentro de pantalla")
	await foto("01_exploracion")
	await tecla(KEY_I)
	verificar(interfaz.inventario.visible and paused and interfaz.ocupada(), "I abre inventario modal")
	var posicion := jugador.global_position
	Input.action_press("mover_adelante")
	await create_timer(.15).timeout
	Input.action_release("mover_adelante")
	verificar(jugador.global_position.distance_to(posicion) < .02, "inventario bloquea movimiento")
	verificar("Guerrero" in interfaz.inventario.texto.text and "Arma:" in interfaz.inventario.texto.text, "equipo real visible")
	await foto("02_inventario")
	await tecla(KEY_ESCAPE)
	verificar(not interfaz.inventario.visible and not paused, "Esc cierra inventario y restaura mundo")
	await create_timer(.25).timeout
	await tecla(KEY_I)
	await tecla(KEY_I)
	verificar(not interfaz.inventario.visible and not paused, "I también cierra inventario")
	await create_timer(.25).timeout
	var animal: CharacterBody3D = current_scene.get_node("LagartosPoniente").get_child(0)
	animal.set_physics_process(false)
	jugador.teletransportar(animal.global_position + Vector3(.9, .12, 0))
	for i in 25:
		await physics_frame
	animal.entrar_en_combate(jugador)
	panel.motor.tirar = func(caras: int) -> int: return caras
	await turno()
	verificar(interfaz._panel_experiencia.visible and not interfaz.brujula.visible, "EXP visible también en combate")
	await tecla(KEY_I)
	verificar(not interfaz.inventario.visible, "I en combate no abre inventario")
	panel._ficha.hide()
	for boton: Button in panel._habilidades:
		verificar(not "Habilidad " in boton.text and not "G ·" in boton.text, "solo nombres en botones: " + boton.text)
	var antes: int = panel.motor.historial.size()
	panel._habilidades[0].pressed.emit()
	await turno()
	verificar(panel.motor.historial.size() > antes and not panel.motor.jugador.preparados.has(1), "Insignia especialista ataca al pulsar")
	await foto("03_combate")
	for i in 8:
		if panel.motor.terminado():
			break
		panel._atacar.pressed.emit()
		await turno()
	verificar(panel.motor.fase == MotorDeCombate.Fase.VICTORIA and not panel._reintentar.visible, "victoria sin botón Reintentar")
	var xp: float = jugador.progreso.porcentaje
	verificar(is_equal_approx(xp, .1), "caza libre da 0,1 % en el momento de ganar")
	panel._reiniciar()
	panel._actualizar()
	verificar(panel.motor.fase == MotorDeCombate.Fase.VICTORIA and is_equal_approx(jugador.progreso.porcentaje, xp), "victoria no reiniciable ni premio duplicado")
	await foto("04_victoria")
	var limite_retorno := Time.get_ticks_msec() + 4000
	while interfaz.ocupada() and Time.get_ticks_msec() < limite_retorno:
		await process_frame
	verificar(not panel.visible, "victoria retorna sin confirmación")
	var encargos: Node = root.get_node("Encargos")
	encargos.aceptar(LOMOS)
	for i in LOMOS.cantidad:
		encargos.contar(LOMOS.clave_de_conteo)
	interfaz._abrir_inventario()
	verificar(LOMOS.objetivo in interfaz.inventario.texto.text, "inventario muestra objetos de misión reales")
	interfaz._cerrar_inventario()
	encargos.entregar(LOMOS)
	verificar(is_equal_approx(jugador.progreso.porcentaje, xp + 6), "misión entregada actualiza la misma barra")
	encargos.entregar(LOMOS)
	verificar(is_equal_approx(jugador.progreso.porcentaje, xp + 6), "misión entregada no duplica EXP")
	verificar(guardado.guardar(), "partida con EXP guardada")
	guardado.automatico = true
	jugador.progreso.sumar(.25, "Prueba de autoguardado")
	await esperar(12)
	var archivo := FileAccess.open(guardado.ruta, FileAccess.READ)
	var contenido: String = archivo.get_as_text()
	archivo.close()
	var partida: Dictionary = JSON.parse_string(contenido)
	var persistido: Dictionary = partida.escenarios[current_scene.scene_file_path]["Jugador"]
	verificar(is_equal_approx(float(persistido.progreso.porcentaje), xp + 6.25), "ganar EXP solicita autoguardado sin acción manual")
	guardado.automatico = false
	verificar(guardado.cargar(), "partida con EXP cargada")
	await scene_changed
	for i in 20:
		await physics_frame
	jugador = current_scene.get_node("Jugador")
	verificar(is_equal_approx(jugador.progreso.porcentaje, xp + 6.25) and not jugador.progreso.victorias.is_empty(), "EXP y reapariciones persisten tras recarga")
	var guardados: Dictionary = jugador.a_diccionario()
	var antiguos := guardados.duplicate(true)
	antiguos.erase("progreso")
	jugador.desde_diccionario(antiguos)
	verificar(jugador.progreso.porcentaje == 0 and jugador.nivel_de_prueba == 2, "partida anterior sin EXP sigue siendo compatible")
	jugador.desde_diccionario(guardados)
	await esperar()
	verificar(not interfaz.brujula.get_global_rect().intersects(interfaz._notificacion.get_global_rect()), "notificaciones no tapan la brújula")
	await foto("05_experiencia_guardada")
	# Verifica también el contrato de victoria de los encuentros anteriores.
	var rival: CharacterBody3D = load("res://personajes/asaltante_klaimyr.tscn").instantiate()
	current_scene.add_child(rival)
	rival.set_physics_process(false)
	rival.global_position = jugador.global_position + Vector3(3,0,0)
	var antes_legacy: float = jugador.progreso.porcentaje
	panel.iniciar(jugador.modelo, rival.get_node("Modelo"), "Asaltante", 1, 1,
		ManiobrasDeCombate.Estilo.ASALTANTE, 0, null,
		{"nivel":2,"repetible":false,"clave":"verificacion_legacy"})
	await create_timer(.5).timeout
	await panel._legado._resolver("Victoria", "Prueba del contrato de victoria", true)
	await esperar()
	verificar(is_equal_approx(jugador.progreso.porcentaje, antes_legacy + 1) and interfaz._panel_experiencia.visible, "encuentro anterior actualiza EXP con victoria visible")
	panel._legado._continuar.pressed.emit()
	await esperar()
	verificar(is_equal_approx(jugador.progreso.porcentaje, antes_legacy + 1), "cerrar encuentro anterior no duplica premio")
	rival.queue_free()
	print("AJUSTES_HUD_FINAL: ", comprobaciones, " comprobaciones, ", fallos, " fallos")
	quit(0 if fallos == 0 else 1)
