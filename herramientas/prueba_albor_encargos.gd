extends SceneTree
## Recorre la primera tanda por diálogo, bote, recolección y combate reales.
## godot --headless --path . -s herramientas/prueba_albor_encargos.gd
## Con ventana: agregar -- <carpeta_de_capturas>.

const ESCENA := "res://mundo/salbruma/salbruma.tscn"
const GRUTA := preload("res://encargos/puerto_albor_gruta_olvidada.tres")
const ARENA := preload("res://encargos/puerto_albor_arena.tres")
const CAPARAZONES := preload("res://encargos/puerto_albor_caparazones.tres")
const IMPOSTOR := preload("res://encargos/la_voz_desenmascara_al_impostor.tres")
const MAREA := preload("res://encargos/puerto_junco_ultima_marea.tres")

var _jugador: CharacterBody3D
var _terreno: Node3D
var _interfaz: Node
var _encargos: Node
var _salida := ""


func _initialize() -> void:
	_correr.call_deferred()


func _correr() -> void:
	seed(31277)
	if DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().is_empty():
		_salida = OS.get_cmdline_user_args()[0]
		DirAccess.make_dir_recursive_absolute(_salida)
		root.mode = Window.MODE_WINDOWED
		root.size = Vector2i(1440, 900)
	_interfaz = root.get_node("Interfaz")
	_encargos = root.get_node("Encargos")
	if not _verificar(CAPARAZONES.cantidad==7 and "siete" in CAPARAZONES.oferta,"Encargo y diálogo piden siete caparazones"):
		return
	# Los encargos históricos cumplidos/entregados conservan su estado, sin un premio nuevo.
	for estado in [1,2,3]:
		_encargos.desde_diccionario({"encargos":[{"id":String(CAPARAZONES.id),"estado":estado,"avance":5}]})
		if not _verificar(_encargos.estado_de(CAPARAZONES)==estado and _encargos.avance_de(CAPARAZONES)==(5 if estado==1 else 7),"Compatibilidad con cinco caparazones históricos · estado "+str(estado)):
			return
	_encargos.desde_diccionario({})
	change_scene_to_file(ESCENA)
	await scene_changed
	await _fisica(35)
	_enlazar()
	for nombre in ["HabitanteDeAlbor", "Barquero", "Pescadora"]:
		if not _verificar(not current_scene.get_node(nombre + "/Interactuable").disponible, "Oferta bloqueada antes del viaje · " + nombre):
			return
	if not _verificar(current_scene.get_node("BloqueoGruta").visible, "Gruta cerrada antes del encargo"):
		return
	if not _verificar(not current_scene.get_node("Arena1").visible, "Arena oculta sin encargo activo"):
		return
	if not _verificar(not current_scene.get_node("BoteAlCayo/Interactuable").disponible, "Viaje bloqueado antes del encargo"):
		return
	# La preparación usa el mismo historial serializable que una partida real.
	var entregas: Array[Dictionary] = []
	for recurso in DirAccess.get_files_at("res://encargos"):
		if recurso.begins_with("puerto_junco_") and recurso.ends_with(".tres"):
			var encargo: Resource = load("res://encargos/" + recurso)
			entregas.append({"id":String(encargo.id),"estado":2 if encargo==MAREA else 3,"avance":encargo.cantidad})
	_encargos.desde_diccionario({"encargos":entregas})
	_encargos.entregar(MAREA)
	if not await _esperar(func() -> bool: return _interfaz.dialogo.abierto, "Visión de La Voz"):
		return
	await _cerrar_dialogo()
	if not _verificar(_encargos.estado_de(IMPOSTOR) == 1, "Misión dorada recibida"):
		return
	_colocar(Vector3(-20, 0, -141))
	await _fisica(20)
	await _cerrar_dialogo()
	for nombre in ["HabitanteDeAlbor", "Barquero", "Pescadora"]:
		if not _verificar(current_scene.get_node(nombre + "/Interactuable").disponible, "Oferta simultánea · " + nombre):
			return
	if not await _hablar("Barquero", ARENA, false):
		return
	if not await _hablar("Pescadora", CAPARAZONES, false):
		return
	if not await _hablar("HabitanteDeAlbor", GRUTA, false):
		return
	await _fisica(3)
	if not _verificar(not current_scene.get_node("BloqueoGruta").visible and current_scene.get_node("BloqueoGruta/Forma").disabled, "Aceptar abre la colisión y la boca de la gruta"):
		return
	if not await _viajar("BoteAlCayo", "LlegadaCayo"):
		return
	await _vista("cayo_muelle", Vector3(39, 13, -172), Vector3(33, 0, -121))
	if not _verificar(current_scene.get_node("Krabchios")._vivos()==7, "Hay siete Krabchio cazables sin necesitar descanso"):
		return
	# Se recarga con una arena reunida: el mismo montículo no puede duplicarse.
	if not await _recoger("Arena1", 1):
		return
	var guardado := root.get_node("Guardado")
	var temporal := ProjectSettings.globalize_path("user://pruebas/emblema_albor_%d" % OS.get_process_id())
	DirAccess.make_dir_recursive_absolute(temporal)
	guardado.ruta = temporal.path_join("partida.json")
	if not _verificar(guardado.guardar(), "Guardar avance parcial de arena"):
		return
	if not _verificar(guardado.cargar(), "Cargar avance parcial"):
		return
	await scene_changed
	await _fisica(32)
	_enlazar()
	if not _verificar(not current_scene.get_node("Arena1").visible and current_scene.get_node("Arena2").visible, "La arena recogida sigue oculta al continuar"):
		return
	if not await _recoger("Arena2", 2) or not await _recoger("Arena3", 3):
		return
	for i in CAPARAZONES.cantidad:
		if not await _cazar():
			return
		if not _verificar(_encargos.avance_de(CAPARAZONES) == i + 1, "Un caparazón por Krabchio · %d/%d" % [i+1,CAPARAZONES.cantidad]):
			return
	if not await _viajar("BoteAAlbor", "LlegadaAlbor"):
		return
	if not await _hablar("Barquero", ARENA, true) or not await _hablar("Pescadora", CAPARAZONES, true):
		return
	# Cruza físicamente la entrada y llega al fondo, sin simular su contador.
	var boca: Node3D = current_scene.get_node("BloqueoGruta")
	_jugador.teletransportar(boca.global_position + Vector3(0, 0.15, 3))
	_jugador.camara.rotation.y = 0.0
	await _fisica(12)
	await _vista("gruta_entrada", boca.global_position + Vector3(4.5, 4.2, 8), boca.global_position + Vector3(0, 1.2, -3))
	Input.action_press("mover_adelante")
	for i in 190:
		await physics_frame
		if _encargos.avance_de(GRUTA) == 1:
			break
	Input.action_release("mover_adelante")
	await _fisica(12)
	if not _verificar(_encargos.avance_de(GRUTA) == 1, "Atravesar la gruta activa el objetivo del fondo"):
		print("Posición al detenerse ", _jugador.global_position, " · fondo ", current_scene.get_node("FondoGruta").global_position)
		return
	await _foto("gruta_fondo")
	if not await _hablar("HabitanteDeAlbor", GRUTA, true):
		return
	print("ALBOR PRIMERA TANDA · OK")
	current_scene.queue_free()
	await process_frame
	await process_frame
	quit()


func _enlazar() -> void:
	_jugador = current_scene.get_node("Jugador")
	_jugador.nivel_de_prueba = 100
	_terreno = current_scene.get_node("Terreno")


func _hablar(nombre: String, encargo: Resource, entregar: bool) -> bool:
	var habitante: Node3D = current_scene.get_node(nombre)
	_colocar(habitante.global_position + Vector3(-1.15, 0, -0.8))
	await _fisica(12)
	await _reposo() # Respeta el bloqueo breve de E al terminar una travesía.
	await _pulsar("interactuar")
	if habitante.has_method("publicaciones"):
		if not _verificar(_interfaz.tablon.visible,"Lista de anuncios de "+nombre):return false
		var indice: int = _interfaz.tablon._publicaciones.find(encargo)
		if not _verificar(indice>=0,"Anuncio publicado · "+encargo.titulo):return false
		_interfaz.tablon._seleccionar(indice)
		_interfaz.tablon._activar()
		_interfaz._cerrar_tablon()
		await _reposo()
		return _verificar(_encargos.estado_de(encargo)==(3 if entregar else 1),"Tablón · "+encargo.titulo)
	if not _interfaz.dialogo.abierto:
		print("DIAGNOSTICO_DIALOGO: ",nombre," npc=",habitante.global_position," jugador=",_jugador.global_position," alcance=",_jugador.get_node("Alcance").get("_a_mano")," disponible=",habitante.get_node("Interactuable").disponible," ocupada=",_interfaz.ocupada())
	if not _verificar(_interfaz.dialogo.abierto, "Diálogo de " + nombre):
		return false
	await _pulsar("interactuar")
	await _pulsar("interactuar" if entregar else "ui_accept")
	await _reposo()
	return _verificar(_encargos.estado_de(encargo) == (3 if entregar else 1), ("Entregado · " if entregar else "Aceptado · ") + encargo.titulo)


func _viajar(bote: String, llegada: String) -> bool:
	var nodo: Node3D = current_scene.get_node(bote)
	# Los muelles están sobre el agua: usar la altura real de la pasarela.
	_jugador.teletransportar(nodo.global_position + Vector3(0, 0.15, 0))
	await _fisica(10)
	await _pulsar("interactuar")
	if not _verificar(_interfaz.en_travesia and not nodo.get_node("Interactuable").disponible, "Travesía bloquea interacciones repetidas"):
		return false
	var anterior := _jugador.global_position
	var punto_de_llegada: Node3D = current_scene.get_node(llegada)
	var sin_caminar := true
	var traslados := 0
	Input.action_press("mover_adelante")
	for i in 6:
		await physics_frame
		if not _interfaz.en_travesia:break
		var actual := _jugador.global_position
		var delta_horizontal := Vector2(actual.x-anterior.x,actual.z-anterior.z).length()
		# El cambio instantáneo al muelle bajo negro es parte del viaje, no una caminata.
		if delta_horizontal>.025:
			var al_destino := Vector2(actual.x-punto_de_llegada.global_position.x,actual.z-punto_de_llegada.global_position.z).length()<.15
			if delta_horizontal>1 and al_destino and traslados==0:traslados+=1
			else:sin_caminar=false
		anterior = actual
	Input.action_release("mover_adelante")
	if not _verificar(sin_caminar,"El fundido bloquea caminar y solo permite el traslado al muelle"):
		return false
	await create_timer(1.5).timeout
	if bote=="BoteAAlbor":
		var testigo: Resource = load("res://encargos/puerto_albor_testigo_silenciado.tres")
		if _encargos.estado_de(testigo)==1 and _encargos.contado(testigo,&"nota"):
			return _verificar(current_scene.get_node("IntrigaAlbor/AcusacionYHuida").fase>0,"regreso activa la secuencia del Profeta")
	var destino: Node3D = current_scene.get_node(llegada)
	return _verificar(not _interfaz.en_travesia and _jugador.global_position.distance_to(destino.global_position) < 1.0, "Viaje completado · " + bote)


func _recoger(nombre: String, cantidad: int) -> bool:
	var arena: Node3D = current_scene.get_node(nombre)
	if not _verificar(arena.visible, "Arena disponible · " + nombre):
		return false
	_colocar(arena.global_position + Vector3(0.65, 0, 0))
	await _fisica(10)
	await _pulsar("interactuar")
	return _verificar(not arena.visible and _encargos.avance_de(ARENA) == cantidad, "Recogida única · " + nombre)


func _cazar() -> bool:
	var manada: Node3D = current_scene.get_node("Krabchios")
	if manada.get_child_count() == 0:
		return _verificar(false, "Quedan Krabchio")
	var rival: CharacterBody3D = manada.get_child(0)
	_colocar(rival.global_position + Vector3(1, 0, 0))
	await _fisica(8)
	await _pulsar("interactuar")
	var panel: Control = _interfaz.combate
	if not _verificar(panel.visible and panel.motor != null, "Combate actual con Krabchio por interacción"):
		return false
	# Dados controlados en esta prueba: verifica la integración con el encargo.
	panel.motor.tirar = func(caras: int) -> int: return caras
	for i in 24:
		if not await _esperar(func() -> bool: return not panel._ocupado, "Turno de combate"):
			return false
		if panel.motor.terminado():
			break
		panel._atacar.pressed.emit()
		await _fisica(4)
	if not _verificar(panel.motor.fase == MotorDeCombate.Fase.VICTORIA, "Victoria del Krabchio"):
		return false
	panel._volver.pressed.emit()
	await _fisica(24)
	await _reposo()
	return true


func _cerrar_dialogo() -> void:
	for i in 4:
		if _interfaz.dialogo.abierto:
			await _pulsar("interactuar")
	await _reposo()


func _colocar(punto: Vector3) -> void:
	if Rect2(-38,-161,72,38).has_point(Vector2(punto.x,punto.z)):
		punto = current_scene.get_node("Albor").convertir(punto)
	elif Rect2(53,9,60,46).has_point(Vector2(punto.x,punto.z)):
		punto = current_scene.get_node("Junco").etapas[0].to_global(Vector3(-22,1.4,8))
	var region := Suelo.region_en(_jugador,punto)
	var piso := region.get_node("Terreno") as Node3D
	punto.y = piso.altura_en(punto.x, punto.z) + 0.15
	_jugador.teletransportar(punto)


func _pulsar(accion: String) -> void:
	for presionado in [true, false]:
		var evento := InputEventAction.new()
		evento.action = accion
		evento.pressed = presionado
		Input.parse_input_event(evento)
		for i in 4:
			await process_frame


func _fisica(n: int) -> void:
	for i in n:
		await physics_frame


func _reposo() -> void:
	await create_timer(0.24).timeout


func _esperar(condicion: Callable, descripcion: String) -> bool:
	var fin := Time.get_ticks_msec() + 4500
	while not condicion.call() and Time.get_ticks_msec() < fin:
		await process_frame
	return _verificar(condicion.call(), descripcion)


func _verificar(condicion: bool, descripcion: String) -> bool:
	print("OK · " if condicion else "FALLO · ", descripcion)
	if not condicion:
		quit(1)
	return condicion


func _foto(nombre: String) -> void:
	if _salida.is_empty():
		return
	await RenderingServer.frame_post_draw
	var imagen := root.get_texture().get_image()
	imagen.resize(1440, roundi(1440.0 * imagen.get_height() / imagen.get_width()), Image.INTERPOLATE_NEAREST)
	_verificar(imagen.save_png(_salida.path_join(nombre + ".png")) == OK, "Captura " + nombre)


func _vista(nombre: String, origen: Vector3, destino: Vector3) -> void:
	if _salida.is_empty():
		return
	var camara := Camera3D.new()
	current_scene.add_child(camara)
	camara.global_position = origen
	camara.look_at(destino)
	camara.make_current()
	await _fisica(5)
	await _foto(nombre)
	camara.queue_free()
	_jugador.get_node("Camara/Brazo/Lente").make_current()
