extends SceneTree
## Ciclo real: ganar, retirar, continuar, entrar al pueblo y descansar sin premios duplicados.
const SALBRUMA := "res://mundo/salbruma/salbruma.tscn"
var jugador: CharacterBody3D
var interfaz: Node
var guardado: Node
var panel: Control
var fallos := 0
var comprobaciones := 0
var salida := ""
var ruta := ""

func _initialize() -> void:
	call_deferred("_correr")

func verificar(valor: bool, texto: String) -> void:
	comprobaciones += 1
	if not valor:
		fallos += 1
	print("CICLO: ",texto," = ",valor)

func cuadros(n := 8) -> void:
	for i in n:
		await process_frame

func fisica(n := 10) -> void:
	for i in n:
		await physics_frame

func foto(nombre: String) -> void:
	if salida.is_empty() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join(nombre + ".png"))

func elegir(indice: int) -> void:
	interfaz.dialogo._terminar_de_escribir()
	await cuadros()
	interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(indice).pressed.emit()
	await cuadros()

func descansar(nombre: String, aceptar := true) -> void:
	var posada: Node3D = current_scene.get_node(nombre)
	jugador.teletransportar(posada.punto_de_atencion())
	# Al mover la prueba entre pueblos, esperar el apoyo y el alcance reales del interior.
	for i in 120:
		await physics_frame
		if posada.en_interior and not interfaz.ocupada() and jugador.get_node("Alcance")._a_mano==posada.get_node("Interactuable"):
			break
	print("CICLO_DESCANSO: ",nombre," jugador=",jugador.global_position," interior=",posada.en_interior," dentro=",posada.contiene(jugador.global_position)," ocupada=",interfaz.ocupada()," alcance=",jugador.get_node("Alcance")._a_mano)
	var evento := InputEventKey.new()
	evento.keycode = KEY_E
	evento.physical_keycode = KEY_E
	evento.pressed = true
	Input.parse_input_event(evento)
	await cuadros(3)
	evento = evento.duplicate()
	evento.pressed = false
	Input.parse_input_event(evento)
	await cuadros()
	verificar(interfaz.dialogo.abierto, "posada responde con E: " + nombre)
	if not interfaz.dialogo.abierto:
		return
	await elegir(0 if aceptar else 1)
	if aceptar:
		interfaz.dialogo._terminar_de_escribir()
		await foto("03_descanso")
		interfaz.dialogo._seguir_dialogo()
	await create_timer(.3).timeout

func cazar(grupo: Node3D, legado := false, nombre := "Estocada") -> String:
	var rival := grupo.get_children().filter(func(n: Node) -> bool: return n is CharacterBody3D and not n.is_queued_for_deletion())[0] as CharacterBody3D
	var clave: String = rival.clave_de_experiencia
	rival.set_physics_process(false)
	jugador.teletransportar(rival.global_position + Vector3(1.5,.15,0))
	await fisica()
	var posicion: Vector3 = jugador.global_position
	var referencia: WeakRef = weakref(rival)
	rival.entrar_en_combate(jugador)
	await cuadros(20)
	var emisiones := [0]
	var contar := func(_ganada: bool) -> void: emisiones[0] += 1
	panel.terminado.connect(contar)
	verificar(panel.visible and panel._usando_legado == legado, "encuentro correcto")
	if legado:
		var fin_iniciativa := Time.get_ticks_msec() + 8000
		while panel._legado._en_animacion and Time.get_ticks_msec() < fin_iniciativa:
			await process_frame
		panel._legado._vida_rival_actual = 1
		panel._legado._certero_listo = true
		panel._legado._al_atacar()
	else:
		var limite := Time.get_ticks_msec() + 10000
		while (panel._ocupado or panel.motor.fase != MotorDeCombate.Fase.JUGADOR) and Time.get_ticks_msec() < limite:
			await process_frame
		verificar(panel._habilidades[0].text.begins_with(nombre), "botón muestra " + nombre + " sin etiqueta genérica")
		panel.motor.rival.pv = 1
		panel.motor.tirar = func(caras: int) -> int: return caras
		await foto("01_habilidades" + ("_barbaro" if nombre == "Tajo descendente" else ""))
		panel._accion("atacar")
	var fin := Time.get_ticks_msec() + 10000
	while interfaz.ocupada() and Time.get_ticks_msec() < fin:
		await process_frame
	await cuadros()
	verificar(not panel.visible and not interfaz.ocupada(), "retorno automático sin confirmación")
	verificar(not is_instance_valid(referencia.get_ref()), "enemigo retirado del mundo")
	print("CICLO_POSICION: inicio=",posicion," final=",jugador.global_position," distancia=",jugador.global_position.distance_to(posicion))
	verificar(jugador.global_position.distance_to(posicion) < .25, "retorno conserva la posición")
	verificar(emisiones[0] == 1, "fin de encuentro emitido una sola vez")
	panel.terminado.disconnect(contar)
	await foto("02_retorno")
	return clave

func contar_clave(grupo: Node3D, clave: String) -> int:
	var total := 0
	for vivo in grupo.get_children():
		if vivo is CharacterBody3D and not vivo.is_queued_for_deletion() and vivo.clave_de_experiencia == clave:
			total += 1
	return total

func _correr() -> void:
	var kit: Resource = load("res://nucleo/combate/kit_guerrero_prueba.tres")
	verificar(kit.habilidad("specialist_signature",1).label == "Estocada", "nombre aprobado de Especialista")
	verificar(kit.habilidad("barbarian_signature",1).label == "Tajo descendente", "nombre aprobado de Bárbaro")
	guardado = root.get_node("Guardado")
	interfaz = root.get_node("Interfaz")
	ruta = "res://.godot/ciclo_descanso_%d.json" % OS.get_process_id()
	guardado.ruta = ruta
	guardado.reiniciar_progreso()
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		salida = args[0]
		DirAccess.make_dir_recursive_absolute(salida)
	change_scene_to_file(SALBRUMA)
	await scene_changed
	await fisica(30)
	jugador = current_scene.get_node("Jugador")
	panel = interfaz.combate
	guardado.automatico = true
	var grupo: Node3D = current_scene.get_node("ManadaOeste")
	var clave := await cazar(grupo)
	var xp: float = jugador.progreso.porcentaje
	grupo.reponer()
	verificar(contar_clave(grupo,clave) == 0, "reponer normal no revive una baja")
	jugador.teletransportar(Vector3(74,1,33))
	await fisica(20)
	verificar(contar_clave(grupo,clave) == 0, "entrar al poblado no repone enemigos")
	verificar(guardado.guardar(), "guardar baja")
	verificar(guardado.cargar(), "continuar partida con baja")
	await scene_changed
	await fisica(25)
	jugador = current_scene.get_node("Jugador")
	grupo = current_scene.get_node("ManadaOeste")
	verificar(contar_clave(grupo,clave) == 0, "baja sigue ausente después de continuar")
	verificar(is_equal_approx(jugador.progreso.porcentaje,xp), "continuar conserva EXP")
	jugador.pv_actuales = 8
	await descansar("DescansoJunco",false)
	verificar(jugador.pv_actuales == 8 and contar_clave(grupo,clave) == 0, "cancelar no cura ni repone")
	await descansar("DescansoJunco")
	verificar(jugador.pv_actuales == jugador.salud_maxima(), "descanso cura")
	verificar(contar_clave(grupo,clave) == 0, "descanso no adelanta la reaparición")
	grupo._physics_process(180.0)
	await fisica(3)
	verificar(contar_clave(grupo,clave) == 1, "tres minutos reponen el punto una sola vez")
	await descansar("DescansoJunco")
	verificar(contar_clave(grupo,clave) == 1, "descanso con vida completa no duplica población")
	var hostiles: Node3D = current_scene.get_node("ManadaEste")
	var clave_hostil := await cazar(hostiles)
	verificar(contar_clave(hostiles,clave_hostil) == 0, "fauna común retirada tras victoria anterior")
	# El acceso a Albor ahora exige las siete entregas; el ciclo de descanso prepara ese estado.
	var gestor: Node = root.get_node("Encargos")
	var entregas: Dictionary = gestor.a_diccionario()
	var cadena: CadenaDeEncargos = preload("res://encargos/cadenas/puerto_junco.tres")
	for id: StringName in cadena.encargos:
		var encargo := load("res://encargos/%s.tres" % id) as Encargo
		entregas.encargos.append({"id":String(id),"estado":3,"avance":encargo.cantidad,"elementos":[]})
	gestor.desde_diccionario(entregas)
	gestor.aceptar(preload("res://encargos/la_voz_desenmascara_al_impostor.tres"))
	verificar(current_scene.get_node("AccesoAlbor").abierto,"Albor habilitado antes de probar su posada")
	await descansar("DescansoAlbor")
	verificar(contar_clave(hostiles,clave_hostil) == 0, "Albor no adelanta las cuentas de fauna")
	hostiles._physics_process(180.0)
	await fisica(3)
	verificar(contar_clave(hostiles,clave_hostil) == 1, "la fauna hostil también reaparece por tiempo")
	# Cambio de estilo solo en la partida temporal para verificar ambos botones reales.
	jugador.estilo_de_pelea.entrenar("barbaro")
	jugador._actualizar_arma_visible()
	await cazar(current_scene.get_node("ManadaEste"),false,"Tajo descendente")
	verificar(guardado.guardar(), "guardar población repuesta")
	verificar(guardado.cargar(), "continuar tras descansar")
	await scene_changed
	await fisica(25)
	grupo = current_scene.get_node("ManadaOeste")
	verificar(contar_clave(grupo,clave) == 1, "descanso persiste al continuar")
	guardado.automatico = false
	for sufijo in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(ruta + sufijo):
			DirAccess.remove_absolute(ruta + sufijo)
	print("CICLO_FINAL: ",comprobaciones," comprobaciones, ",fallos," fallos")
	quit(0 if fallos == 0 else 1)

