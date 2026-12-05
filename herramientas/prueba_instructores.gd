extends SceneTree
var fallos := 0
var mundo: Node3D
var jugador: CharacterBody3D
var interfaz: Node
var salida := ""

func _initialize() -> void:
	call_deferred("_correr")

func verificar(valor: bool, texto: String) -> void:
	print("ESTILOS: ", texto, " = ", valor)
	if not valor:
		fallos += 1

func esperar(cuadros := 4) -> void:
	for i in cuadros:
		await process_frame

func elegir(indice: int) -> void:
	interfaz.dialogo._terminar_de_escribir()
	await esperar()
	var opciones: HBoxContainer = interfaz.dialogo.get_node("Caja/Columna/Opciones")
	verificar(opciones.get_child_count() > indice, "opción disponible")
	opciones.get_child(indice).pressed.emit()
	await esperar()

func seguir() -> void:
	interfaz.dialogo._terminar_de_escribir()
	interfaz.dialogo._avanzado.emit()
	await esperar()

func captura(nombre: String) -> void:
	if salida.is_empty() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join(nombre + ".png"))

func _correr() -> void:
	Sonido.silencio = true
	root.get_node("Guardado").automatico = false
	root.get_node("Guardado").ruta = "res://.godot/instructores_%d.json"%OS.get_process_id()
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		salida = args[0]
		DirAccess.make_dir_recursive_absolute(salida)
	root.size = Vector2i(1280,720)
	interfaz = root.get_node("Interfaz")
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await esperar(40)
	mundo = current_scene
	jugador = mundo.get_node("Jugador")
	var instructor: StaticBody3D = mundo.get_node("InstructorJunco")
	jugador.teletransportar(instructor.global_position + Vector3(0, .1, 1.5))
	await esperar(12)
	verificar(jugador.estilo_de_pelea.clase == "Guerrero", "clase inicial fija")
	verificar(not jugador.equipar_arma("greatsword"), "mandoble bloqueado antes del cambio")
	verificar(jugador.elegir_tecnica(instructor,"punta_palanca") and jugador.equipar_arma("trident"), "tridente del estilo actual permitido")
	verificar(not jugador.entrenar_estilo(mundo.get_node("InstructorAlbor"), "barbaro"), "no entrena a distancia")
	# Recorrido mediante la señal real de la zona de interacción.
	instructor.get_node("Interactuable").usar(jugador)
	await esperar()
	await elegir(2)
	await elegir(2)
	verificar(jugador.estilo_de_pelea.arma == "trident", "elección incompatible no cambia equipo")
	await seguir()
	await elegir(1)
	await elegir(1)
	verificar(jugador.estilo_de_pelea.estilo == "especialista", "cancelar entrenamiento conserva estilo")
	await elegir(1)
	await elegir(0)
	await elegir(2)
	await elegir(0)
	verificar(jugador.estilo_de_pelea.estilo == "barbaro" and jugador.estilo_de_pelea.arma == "greatsword", "instructor cambia estilo y presta mandoble")
	await seguir()
	await elegir(2)
	await elegir(3)
	verificar(jugador.estilo_de_pelea.arma == "war_axe", "hacha equipada dentro del juego")
	await captura("01_hacha_equipada")
	await seguir()
	await elegir(3)
	verificar(not interfaz.dialogo.abierto, "volver cierra diálogo")
	verificar(jugador.equipar_arma("war_spear") and jugador.estilo_de_pelea.estilo == "especialista", "estilo aprendido se activa desde inventario")
	verificar(jugador.equipar_arma("war_axe"), "regresa al Bárbaro aprendido")
	verificar(not jugador.entrenar_estilo(instructor, "Mago") and jugador.estilo_de_pelea.clase == "Guerrero", "cambio de clase rechazado")
	verificar(jugador.elegir_tecnica(instructor, "segundo_aliento"), "elegir técnica del estilo")
	var guardado: Dictionary = jugador.a_diccionario()
	jugador.desde_diccionario({"equipo_guerrero":{"clase":"Guerrero","estilo":"barbaro","arma":"war_spear"}})
	verificar(jugador.estilo_de_pelea.arma == "greatsword", "carga incompatible valida arma")
	jugador.desde_diccionario(guardado)
	verificar(jugador.estilo_de_pelea.arma == "war_axe", "equipo serializado conserva estilo y arma")
	var guardador: Node = root.get_node("Guardado")
	guardador.ruta = ProjectSettings.globalize_path("user://prueba_instructores_%d.json" % OS.get_process_id())
	verificar(guardador.guardar(), "guardar equipo en disco")
	verificar(guardador.cargar(), "cargar equipo desde disco")
	await scene_changed
	await esperar(20)
	mundo = current_scene
	jugador = mundo.get_node("Jugador")
	verificar(jugador.estilo_de_pelea.arma == "war_axe" and jugador.estilo_de_pelea.clase == "Guerrero", "partida restaura hacha y clase fija")
	guardador.borrar()
	var npc: CharacterBody3D = load("res://fauna/uscita.tscn").instantiate()
	mundo.add_child(npc)
	npc.set_physics_process(false)
	npc.global_position = jugador.global_position + Vector3(3,0,0)
	var panel: Control = interfaz.combate
	panel.pausa_de_resultado = .06
	panel.iniciar(jugador.modelo, npc.get_node("Modelo"), "Uscita", 12, 4, ManiobrasDeCombate.Estilo.USCITA)
	panel.motor.tirar = func(_caras: int) -> int: return 1
	var limite := Time.get_ticks_msec() + 6000
	while panel._ocupado and Time.get_ticks_msec() < limite:
		await process_frame
	verificar(panel.motor.jugador.habilidad(2).id == "segundo_aliento", "partida restaura técnica elegida")
	verificar(panel.arena.arma_propia.id == "war_axe", "duelo usa hacha equipada")
	verificar(panel.motor.jugador.datos.variant == "Bárbaro" and panel.motor.jugador.habilidad(1).id == "barbarian_signature" and panel.motor.jugador.habilidad(2).id == "segundo_aliento", "duelo identifica Bárbaro sin habilidades de lanza")
	verificar(not jugador.equipar_arma("greatsword"), "no cambia arma durante combate")
	var posicion: Vector3 = panel.arena.modelo_propio.position
	panel._accion("atacar")
	limite = Time.get_ticks_msec() + 6000
	while panel._ocupado and Time.get_ticks_msec() < limite:
		await process_frame
	verificar(panel.motor.historial.size() == 3 and panel.arena.modelo_propio.position.is_equal_approx(posicion), "hachazo resuelve una acción y vuelve a la marca")
	await captura("02_hacha_en_combate")
	print("INSTRUCTORES_FINAL: ", fallos, " fallos")
	quit(0 if fallos == 0 else 1)
