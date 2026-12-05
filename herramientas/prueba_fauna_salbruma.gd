extends SceneTree
## Prueba integrada de hábitats, neutralidad, perfiles, intenciones y caza voluntaria.
var fallos := 0
var salida := ""
var panel: Control
var jugador: CharacterBody3D
var reglas: ReglasDeCombate = preload("res://nucleo/combate/reglas_especialista.tres")

func _initialize() -> void:
	call_deferred("_correr")

func comprobar(valor: bool, nombre: String) -> void:
	print("FAUNA: ", nombre, " = ", valor)
	if not valor:
		fallos += 1

func esperar(n := 10) -> void:
	for i in n:
		await physics_frame

func guardar(nombre: String) -> void:
	if salida.is_empty() or DisplayServer.get_name() == "headless":
		return
	for i in 3:
		RenderingServer.force_draw()
		await process_frame
	root.get_texture().get_image().save_png(salida.path_join(nombre + ".png"))

func esperar_turno() -> void:
	var limite := Time.get_ticks_msec() + 10000
	while panel._ocupado or panel.motor.fase not in [MotorDeCombate.Fase.JUGADOR, MotorDeCombate.Fase.VICTORIA, MotorDeCombate.Fase.DERROTA]:
		await process_frame
		if Time.get_ticks_msec() > limite:
			comprobar(false, "respuesta dentro de diez segundos")
			return

func pulsar(accion: String) -> void:
	for presionado in [true, false]:
		var evento := InputEventAction.new()
		evento.action = accion
		evento.pressed = presionado
		Input.parse_input_event(evento)
		await esperar(4)

func crear(ficha: FichaRival) -> MotorDeCombate:
	var datos := reglas.leer()
	EstiloDelGuerrero.new().aplicar_al_duelo(datos)
	datos.enemy = ficha.crear()
	return MotorDeCombate.new(reglas, datos, func(caras: int) -> int: return caras)

func respuesta(m: MotorDeCombate) -> void:
	m.cubrirse()
	m.avanzar()
	m.responder()
	m.avanzar()

func _correr() -> void:
	seed(74216)
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		salida = args[0]
		DirAccess.make_dir_recursive_absolute(salida)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1600, 900)
	var escarion: FichaRival = load("res://nucleo/combate/escarion_prueba.tres")
	var krabchio: FichaRival = load("res://nucleo/combate/krabchio_prueba.tres")
	var m := crear(escarion)
	comprobar(m.rival.pv == 18 and m.rival.armadura() == 2, "perfil Escarión")
	comprobar(m.intencion_rival() == "Cubrirse", "pronóstico de primera guardia")
	respuesta(m)
	comprobar(m.rival.guardia == 2 and m.historial.is_empty(), "guardia ocupa turno sin ataque")
	comprobar(m.intencion_rival() == "Atacar", "pronóstico avanza al siguiente turno")
	respuesta(m)
	comprobar(m.historial.size() == 1, "golpe normal tras guardia")
	respuesta(m)
	comprobar(m.rival.concentrado and m.intencion_rival() == "Embestir", "carga visible prepara embestida")
	m.atacar()
	comprobar(not m.rival.concentrado, "crítico interrumpe la carga según reglas existentes")
	m.avanzar()
	m.responder()
	comprobar(m.rival.ventaja_ataque == 0, "ventaja de embestida no persiste")
	m = crear(escarion)
	for i in 3:
		respuesta(m)
	m.cubrirse()
	m.avanzar()
	var tiradas := [0]
	m.tirar = func(caras: int) -> int:
		if caras == 20:
			tiradas[0] += 1
		return caras
	m.responder()
	comprobar(tiradas[0] == 3 and not m.rival.concentrado, "embestida cargada tira con Ventaja y consume carga")
	m = crear(krabchio)
	comprobar(m.rival.pv == 14 and m.rival.armadura() == 1 and m.rival.datos.weapon.damageDice.sides == 3, "perfil Krabchio independiente")
	var copia := krabchio.crear()
	copia.patron.clear()
	comprobar(krabchio.patron.size() == 3, "encuentros no mutan el recurso compartido")
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	var escena := current_scene as Node3D
	await esperar(45)
	panel = root.get_node("Interfaz").combate
	jugador = escena.get_node("Jugador")
	var escariones := 0
	var krabchios := 0
	for nombre in ["LagartosPoniente", "LagartosOriente", "LagartosFaros", "Krabchios"]:
		var grupo: Node = escena.get_node(nombre)
		comprobar(grupo.get_child_count() > 0, "población con suelo válido: " + nombre)
		for animal: CharacterBody3D in grupo.get_children():
			comprobar(animal.nivel_hostil == 0 and animal.ficha_de_combate != null, "neutral con ficha: " + animal.nombre_de_combate)
			comprobar(animal.is_on_floor(), "colisión de suelo: " + animal.nombre_de_combate)
			if animal.ficha_de_combate == escarion:
				escariones += 1
			elif animal.ficha_de_combate == krabchio:
				krabchios += 1
	comprobar(escariones == 13 and krabchios == 7, "trece Escariones y siete Krabchio en hábitats actuales")
	for nombre in ["LagartosPoniente", "Krabchios"]:
		var animal: CharacterBody3D = escena.get_node(nombre).get_child(0)
		animal.set_physics_process(false)
		animal._modelo.rotation.y = 0.45
		var punto := animal.global_position + Vector3(0.9, 0.15, 0.3)
		jugador.teletransportar(punto)
		await esperar(35)
		comprobar(not panel.visible and not animal._en_combate, "acercarse no provoca combate: " + nombre)
		var referencia: WeakRef = weakref(animal)
		var posicion := jugador.global_position
		jugador.pv_actuales = 27
		await guardar(nombre + "_exploracion")
		await pulsar("interactuar")
		comprobar(panel.visible and panel.motor != null and (panel._legado == null or not panel._legado.visible), "E inicia combate actual: " + nombre)
		if not panel.visible or panel.motor == null:
			quit(1)
			return
		panel.motor.tirar = func(caras: int) -> int: return caras
		await esperar_turno()
		comprobar(panel.motor.rival.datos.species == animal.nombre_de_combate, "nombre y perfil correctos")
		await guardar(nombre + "_combate")
		# Pasar un turno en guardia permite ver la respuesta propia del animal.
		panel._accion("guardia")
		await esperar_turno()
		comprobar(panel.motor.rival.guardia > 0 and panel.motor.historial.is_empty(), "guardia real sin golpe fantasma")
		await guardar(nombre + "_guardia")
		for i in 8:
			if panel.motor.terminado():
				break
			panel._accion("atacar")
			await esperar_turno()
		comprobar(panel.motor.fase == MotorDeCombate.Fase.VICTORIA, "victoria: " + nombre)
		panel._cerrar()
		await esperar(35)
		comprobar(not is_instance_valid(referencia.get_ref()), "caza retira un único animal")
		comprobar(not panel.visible and not root.get_node("Interfaz").ocupada(), "retorno libera exploración")
		comprobar(jugador.global_position.distance_to(posicion) < .25, "retorno al lugar de caza")
	# El reconocimiento de Junco aparece sólo durante su encargo, separado de la fauna.
	var reconocimiento: Node = escena.get_node("Asaltantes")
	comprobar(reconocimiento.is_in_group("reconocimiento_de_junco") and reconocimiento.escena_del_rival != null, "hostiles de misión conservados")
	print("FAUNA_FINAL: ", fallos, " fallos")
	quit(0 if fallos == 0 else 1)
