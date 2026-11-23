extends SceneTree
## Comprueba el arma equipada y el orden de giro, golpe, aviso y vuelta.

var fallos: Array[String] = []
var salida := ""

func _initialize() -> void:
	call_deferred("_correr")

func comprobar(valor: bool, texto: String) -> void:
	print("LANZA: ", texto, " = ", valor)
	if not valor:
		fallos.append(texto)

func esperar_turno(panel: Control) -> void:
	var limite := Time.get_ticks_msec() + 5000
	while panel._ocupado and Time.get_ticks_msec() < limite:
		await process_frame
	comprobar(not panel._ocupado, "turno liberado")

func _correr() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		salida = args[0]
		DirAccess.make_dir_recursive_absolute(salida)
	root.size = Vector2i(1152, 720)
	var escena: Node3D = load("res://mundo/salbruma/salbruma.tscn").instantiate()
	root.add_child(escena)
	for i in 30:
		await process_frame
	var jugador: CharacterBody3D = escena.get_node("Jugador")
	var terreno: Node3D = escena.get_node("Terreno")
	var sitio := TrazadoSalbruma.BAJIOS
	jugador.teletransportar(Vector3(sitio.x - 1, terreno.altura_en(sitio.x - 1, sitio.y), sitio.y))
	var npc: CharacterBody3D = load("res://fauna/uscita.tscn").instantiate()
	escena.add_child(npc)
	npc.set_physics_process(false)
	npc.global_position = Vector3(sitio.x + 1, terreno.altura_en(sitio.x + 1, sitio.y), sitio.y)
	var panel: Control = root.get_node("Interfaz").combate
	panel.pausa_de_resultado = .12
	panel.iniciar(jugador.modelo, npc.get_node("Modelo"), "Uscita", 12, 4, ManiobrasDeCombate.Estilo.USCITA)
	panel.motor.tirar = func(_caras: int) -> int: return 1
	await esperar_turno(panel)
	var lanza: ArmaDelGuerrero = panel.arena.arma_propia
	if lanza == null:
		comprobar(false, "lanza visible en la arena")
		quit(1)
		return
	var equipo: Node3D = jugador.modelo.find_child("ArmaEquipada", true, false)
	comprobar(equipo != null and equipo != lanza and equipo.id == "war_spear" and not (lanza.derecha.get_node("Tridente") as Node3D).visible, "arma del duelo aislada de exploración")
	var inicio: Vector3 = panel.arena.modelo_propio.position
	await probar_ataque(panel, "01_basico", false, false)
	panel._preparar(2)
	var plazo := Time.get_ticks_msec() + 2000
	while not lanza.punto_izquierdo.is_equal_approx(lanza.EMPUNADURAS[lanza.Postura.PALANCA][1]) and Time.get_ticks_msec() < plazo:
		await process_frame
	comprobar(lanza.punto_izquierdo.is_equal_approx(lanza.EMPUNADURAS[lanza.Postura.PALANCA][1]), "Punta de Palanca baja el agarre")
	await probar_ataque(panel, "02_palanca", false, false)
	panel._preparar(1)
	await create_timer(.2).timeout
	await probar_ataque(panel, "03_insignia", false, false)
	# Esperar a que ambas preparaciones vuelvan a estar disponibles.
	for i in 4:
		if panel.motor.puede_preparar(1) and panel.motor.puede_preparar(2):
			break
		panel._accion("guardia")
		await esperar_turno(panel)
		if panel.motor.terminado():
			break
	panel._preparar(1)
	panel._accion("guardia")
	await esperar_turno(panel)
	comprobar(panel.motor.jugador.preparados.has(1), "Guardia conserva la preparación")
	panel._preparar(2)
	plazo = Time.get_ticks_msec() + 2000
	while not lanza.punto_izquierdo.is_equal_approx(lanza.EMPUNADURAS[lanza.Postura.COMBINADA][1]) and Time.get_ticks_msec() < plazo:
		await process_frame
	comprobar(lanza.punto_izquierdo.is_equal_approx(lanza.EMPUNADURAS[lanza.Postura.COMBINADA][1]), "agarre combinado")
	await probar_ataque(panel, "04_combinada", true, true)
	var regreso: Vector3 = panel.arena.modelo_propio.position
	comprobar(regreso.is_equal_approx(inicio), "regreso exacto a la marca")
	print("LANZA_FINAL: ", fallos.size(), " fallos")
	quit(0 if fallos.is_empty() else 1)

func probar_ataque(panel: Control, nombre: String, critico: bool, combinada: bool) -> void:
	var lanza: ArmaDelGuerrero = panel.arena.arma_propia
	var antes: int = panel.motor.rival.pv
	var tiradas := [0]
	panel.motor.tirar = func(caras: int) -> int:
		tiradas[0] += 1
		return caras if critico and tiradas[0] <= 2 else 1
	panel._accion("atacar")
	comprobar(panel._atacar.disabled and panel._resultado.text.is_empty(), nombre + " espera al impacto para mostrar resultado")
	var imagenes: Array[Image] = []
	var tiempo := Time.get_ticks_msec()
	var proximo_cuadro := tiempo
	var turno_de_contacto := false
	var punta_a_distancia := INF
	while panel._ocupado and Time.get_ticks_msec() < tiempo + 4000:
		if not panel._resultado.text.is_empty():
			if not turno_de_contacto:
				var punta := lanza.to_global(Vector3.UP * 1.76)
				var blanco: Vector3 = panel.arena.modelo_rival.global_position + Vector3.UP * .5
				punta_a_distancia = punta.distance_to(blanco)
				turno_de_contacto = true
		if Time.get_ticks_msec() >= proximo_cuadro and imagenes.size() < 21 and not salida.is_empty() and DisplayServer.get_name() != "headless":
			imagenes.append(root.get_texture().get_image())
			proximo_cuadro = Time.get_ticks_msec() + 45
		await process_frame
	var golpe: Dictionary = panel.motor.historial[-2]
	var dano_esperado := 10 if combinada else 0
	comprobar(panel.motor.rival.pv == antes - dano_esperado and golpe.dano == dano_esperado, nombre + " conserva daño del motor")
	comprobar(turno_de_contacto and punta_a_distancia < .7, nombre + " punta cerca del rival en el aviso (%.2f m)" % punta_a_distancia)
	comprobar(panel.motor.jugador.preparados.is_empty(), nombre + " consume preparaciones al intentar")
	for i in imagenes.size():
		imagenes[i].save_png(salida.path_join(nombre + "_%02d.png" % i))
