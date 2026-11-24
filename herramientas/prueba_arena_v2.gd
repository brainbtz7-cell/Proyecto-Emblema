extends SceneTree
## Recorrido integrado, neutralidad, encuadre, victoria/retorno y derrota/reintento.

var fallos: Array[String] = []
var salida := ""
var interfaz: Node
var panel: Control

func _initialize() -> void:
	call_deferred("_correr")

func comprobar(valor: bool, texto: String) -> void:
	print("ARENA: ", texto, " = ", valor)
	if not valor:
		fallos.append(texto)

func esperar(cantidad := 8) -> void:
	for i in cantidad:
		await process_frame

func esperar_turno() -> void:
	var limite := Time.get_ticks_msec() + 10000
	while panel._ocupado or panel.motor.fase not in [MotorDeCombate.Fase.JUGADOR, MotorDeCombate.Fase.VICTORIA, MotorDeCombate.Fase.DERROTA]:
		await process_frame
		if Time.get_ticks_msec() > limite:
			comprobar(false, "tiempo de respuesta")
			return

func guardar(nombre: String) -> void:
	if salida.is_empty() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join(nombre + ".png"))

func _correr() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		salida = args[0]
		DirAccess.make_dir_recursive_absolute(salida)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1600, 900)
	var escena: Node3D = load("res://mundo/salbruma/salbruma.tscn").instantiate()
	root.add_child(escena)
	await esperar(45)
	interfaz = root.get_node("Interfaz")
	panel = interfaz.combate
	var jugador: CharacterBody3D = escena.get_node("Jugador")
	var inicio := jugador.global_position
	Input.action_press("mover_adelante")
	for i in 25:
		await physics_frame
	Input.action_release("mover_adelante")
	for i in 15:
		await physics_frame
	comprobar(jugador.global_position.distance_to(inicio) > .5, "exploración conserva movimiento")
	await guardar("01_exploracion")
	var uscita: CharacterBody3D
	for animal in escena.find_children("*", "CharacterBody3D", true, false):
		if animal.get_script().get_global_name() == "CriaturaDePrueba" and animal.estilo_de_combate == ManiobrasDeCombate.Estilo.USCITA:
			uscita = animal
			break
	if uscita == null:
		comprobar(false, "Uscita disponible")
		quit(1)
		return
	uscita.set_physics_process(false)
	jugador.teletransportar(uscita.global_position + Vector3(1.5, .1, 0))
	for i in 15:
		await physics_frame
	comprobar(not panel.visible, "Uscita neutral no obliga a combatir")
	var posicion := jugador.global_position
	var npc: WeakRef = weakref(uscita)
	uscita.entrar_en_combate(jugador)
	await esperar(5)
	comprobar(panel.visible and panel.motor.jugador.pv == 27, "caza abre duelo v2")
	var proyeccion_propia: Vector2 = panel.arena.camara.unproject_position(panel.arena.modelo_propio.global_position)
	var proyeccion_rival: Vector2 = panel.arena.camara.unproject_position(panel.arena.modelo_rival.global_position)
	comprobar(proyeccion_propia.x < proyeccion_rival.x and proyeccion_propia.y > proyeccion_rival.y, "suroeste a noreste en pantalla")
	await esperar_turno()
	for boton in [panel._atacar, panel._guardia, panel._habilidades[0], panel._habilidades[1]]:
		comprobar(root.get_visible_rect().encloses(boton.get_global_rect()), "botón dentro de pantalla: " + boton.text)
	await guardar("02_arena_3d")
	panel.motor.jugador.pv = 22
	panel._preparar(1)
	await esperar_turno()
	comprobar(panel.motor.jugador.espera(1) > 0 and not panel.motor.jugador.preparados.has(1), "insignia ejecuta el ataque y entra en CD")
	await guardar("03_preparacion")
	panel._abrir_ficha(true)
	await guardar("04_ficha")
	panel._ficha.hide()
	# Victoria con daños previos: dados internos controlados, no sustituyen el RNG real del juego.
	panel.motor.tirar = func(caras: int) -> int: return caras
	for i in 8:
		if panel.motor.terminado():
			break
		panel._accion("atacar")
		panel._accion("atacar")
		await esperar_turno()
	comprobar(panel.motor.fase == MotorDeCombate.Fase.VICTORIA, "victoria")
	var restantes: int = panel.motor.jugador.pv
	await guardar("05_victoria")
	var plazo_cierre := Time.get_ticks_msec() + 4000
	while interfaz.ocupada() and Time.get_ticks_msec() < plazo_cierre:
		await process_frame
	comprobar(not panel.visible and not interfaz.ocupada(), "retorno automático libera controles sin pulsar un botón")
	comprobar(not is_instance_valid(npc.get_ref()), "Uscita derrotado retirado")
	comprobar(jugador.pv_actuales == restantes and restantes < 27 and restantes > 0, "PV restantes persisten")
	comprobar(jugador.global_position.distance_to(posicion) < .2, "regreso al mismo punto")
	await guardar("06_retorno")
	await get_tree_safe_timer(.25)
	# Segundo intento independiente: herida de prueba exclusivamente en memoria.
	var otro: CharacterBody3D = load("res://fauna/uscita.tscn").instantiate()
	escena.add_child(otro)
	otro.global_position = jugador.global_position + Vector3(2, 0, 0)
	otro.set_physics_process(false)
	jugador.pv_actuales = 2
	otro.entrar_en_combate(jugador)
	panel.motor.tirar = func(caras: int) -> int: return caras
	await esperar_turno()
	comprobar(panel.motor.fase == MotorDeCombate.Fase.DERROTA, "derrota")
	await guardar("07_derrota")
	panel._reiniciar()
	comprobar(panel.motor.jugador.pv == 2 and panel.motor.historial.is_empty() and panel.motor.jugador.disponibles.is_empty(), "reintento restaura entrada y estados")
	await esperar_turno()
	if panel.motor.terminado():
		panel._cerrar()
	await get_tree_safe_timer(.3)
	comprobar(is_instance_valid(otro), "derrota no retira fauna")
	print("ARENA_V2_FINAL: ", fallos.size(), " fallos")
	quit(0 if fallos.is_empty() else 1)

func get_tree_safe_timer(segundos: float) -> void:
	await create_timer(segundos).timeout
