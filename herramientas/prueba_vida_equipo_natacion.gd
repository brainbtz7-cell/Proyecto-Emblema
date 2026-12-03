extends SceneTree
## Equipo real, servicio de descanso y cruce de agua del recorte jugable.
var fallos := 0
var comprobaciones := 0
var jugador: CharacterBody3D
var interfaz: Node
var salida := ""

func _initialize() -> void:
	call_deferred("_correr")

func verificar(valor: bool, texto: String) -> void:
	comprobaciones += 1
	print("VIDA_EQUIPO: ", texto, " = ", valor)
	if not valor:
		fallos += 1

func cuadros(n := 6) -> void:
	for i in n:
		await process_frame

func fisica(n := 10) -> void:
	for i in n:
		await physics_frame

func tecla(codigo: Key) -> void:
	for presionado in [true, false]:
		var evento := InputEventKey.new()
		evento.keycode = codigo
		evento.physical_keycode = codigo
		evento.pressed = presionado
		Input.parse_input_event(evento)
		await cuadros(3)

func foto(nombre: String) -> void:
	if salida.is_empty() or DisplayServer.get_name() == "headless":
		return
	for i in 3:
		RenderingServer.force_draw()
		await process_frame
	root.get_texture().get_image().save_png(salida.path_join(nombre + ".png"))

func elegir(indice: int) -> void:
	interfaz.dialogo._terminar_de_escribir()
	await cuadros()
	interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(indice).pressed.emit()
	await cuadros()

func cerrar_dialogo() -> void:
	interfaz.dialogo._terminar_de_escribir()
	await tecla(KEY_E)
	await create_timer(.28).timeout

func usar_descanso(nombre: String, cancelar := false) -> void:
	var descanso: Node3D = current_scene.get_node(nombre)
	jugador.teletransportar(descanso.punto_de_atencion())
	await fisica(18)
	await tecla(KEY_E)
	verificar(interfaz.dialogo.abierto, nombre + " responde con E")
	await elegir(1 if cancelar else 0)
	if not cancelar:
		interfaz.dialogo._terminar_de_escribir()
		await create_timer(.2).timeout
		await foto("01_" + nombre)
		await cerrar_dialogo()
	else:
		await create_timer(.28).timeout

func seleccionar_pieza(id: String) -> void:
	var inventario: Control = interfaz.inventario
	for i in inventario.lista.item_count:
		if inventario.lista.get_item_metadata(i) == id:
			inventario.lista.select(i)
			inventario.lista.item_selected.emit(i)
			inventario.equipar.pressed.emit()
			await cuadros()
			return
	verificar(false, "pieza listada: " + id)

func _correr() -> void:
	seed(74216)
	var equipo := EquipoJugador.new()
	verificar(equipo.defensa_total() == 1 and equipo.equipados.torso == "tutorial_piece", "protección inicial conservada")
	verificar(not equipo.equipar("casco_sencillo",2), "no equipa piezas no obtenidas")
	verificar(not equipo.recibir("objeto_desconocido") and not equipo.recibir("casco_sencillo",0), "no inventa objetos ni cantidades")
	for id in ["casco_sencillo","brazales_sencillos","protector_cola"]:
		verificar(equipo.recibir(id) and equipo.equipar(id,2), "recibir y equipar: " + id)
	verificar(equipo.defensa_total() == 4 and equipo.para_combate().size() == 4, "cuatro ranuras suman Defensa")
	equipo.retirar("cabeza")
	verificar(equipo.defensa_total() == 3 and equipo.propiedad.casco_sencillo == 1, "quitar no pierde ni duplica pieza")
	var casco: PiezaArmadura = equipo.catalogo.casco_sencillo.duplicate()
	equipo.catalogo.casco_sencillo = casco
	casco.nivel_minimo = 4
	verificar(not equipo.equipar("casco_sencillo",2), "restricción de nivel editable")
	casco.nivel_minimo = 1
	casco.clases_permitidas = ["Mago"]
	verificar(not equipo.equipar("casco_sencillo",2), "restricción de clase sin cambiar clase")
	casco.clases_permitidas.clear()
	equipo.equipar("casco_sencillo",2)
	var copia := EquipoJugador.new()
	copia.restaurar(equipo.a_diccionario(),2)
	verificar(copia.defensa_total() == 4, "equipo serializable")
	copia.restaurar({},2)
	verificar(copia.defensa_total() == 1 and copia.propiedad.size() == 1, "migración sin regalar piezas nuevas")
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		salida = args[0]
		DirAccess.make_dir_recursive_absolute(salida)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280,720)
	var guardado: Node = root.get_node("Guardado")
	guardado.ruta = ProjectSettings.globalize_path("res://.godot/prueba_vida_equipo_%d.json"%OS.get_process_id())
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await fisica(35)
	jugador = current_scene.get_node("Jugador")
	interfaz = root.get_node("Interfaz")
	await cuadros()
	verificar(interfaz._panel_vida.visible and interfaz._barra_vida.value == 27, "vida visible en exploración")
	jugador.pv_actuales = 8
	await cuadros()
	verificar("8 / 27" in interfaz._texto_vida.text and interfaz._barra_vida.value == 8, "HUD refleja heridas reales")
	interfaz._mostrar_resultado_guardado(true,"Partida guardada.")
	await cuadros()
	verificar(not interfaz._panel_vida.get_global_rect().intersects(interfaz._estado_guardado.get_global_rect()), "vida no tapa avisos de guardado")
	await usar_descanso("DescansoJunco",true)
	verificar(jugador.pv_actuales == 8, "cancelar descanso no cura")
	guardado.automatico = true
	await usar_descanso("DescansoJunco")
	await cuadros(10)
	var archivo := FileAccess.open(guardado.ruta,FileAccess.READ)
	var persistido: Dictionary = JSON.parse_string(archivo.get_as_text())
	archivo.close()
	verificar(persistido.escenarios[current_scene.scene_file_path]["Jugador"].pv == 27, "descansar autoguarda la vida recuperada")
	guardado.automatico = false
	verificar(jugador.pv_actuales == 27, "descanso en Junco recupera toda la vida")
	jugador.pv_actuales = 11
	# El descanso de Albor se prueba una vez satisfecha la nueva admisión regional.
	var entregas: Array[Dictionary] = []
	for id: StringName in preload("res://encargos/cadenas/puerto_junco.tres").encargos:
		var encargo := load("res://encargos/%s.tres" % id) as Encargo
		entregas.append({"id":String(id),"estado":3,"avance":encargo.cantidad,"elementos":[]})
	root.get_node("Encargos").desde_diccionario({"encargos":entregas})
	root.get_node("Encargos").aceptar(preload("res://encargos/la_voz_desenmascara_al_impostor.tres"))
	verificar(current_scene.get_node("AccesoAlbor").abierto,"Albor habilitado para descanso y cruce a nado")
	await usar_descanso("DescansoAlbor")
	verificar(jugador.pv_actuales == 27, "descanso en Albor recupera toda la vida")
	interfaz.combate.show()
	verificar(jugador.recuperar_vida() == 0, "no descansa durante combate")
	interfaz.combate.hide()
	await create_timer(.28).timeout
	for id in ["casco_sencillo","brazales_sencillos","protector_cola"]:
		jugador.equipo.recibir(id)
	await tecla(KEY_I)
	for id in ["casco_sencillo","brazales_sencillos","protector_cola"]:
		await seleccionar_pieza(id)
	verificar(jugador.equipo.defensa_total() == 4, "botones equipan piezas de la bolsa")
	for boton: Button in interfaz.inventario.ranuras.values():
		verificar(root.get_visible_rect().encloses(boton.get_global_rect()), "ranura dentro de pantalla")
	await foto("02_equipo_cuatro_ranuras")
	interfaz.inventario.ranuras.torso.pressed.emit()
	interfaz.inventario.retirar.pressed.emit()
	verificar(jugador.equipo.defensa_total() == 3, "retirar desde UI actualiza Defensa")
	await seleccionar_pieza("tutorial_piece")
	verificar(jugador.equipo.defensa_total() == 4 and jugador.equipo.propiedad.tutorial_piece == 1, "reequipar no duplica piezas")
	var datos := (load("res://nucleo/combate/reglas_especialista.tres") as ReglasDeCombate).leer()
	jugador.configurar_duelo(datos)
	var motor := MotorDeCombate.new(load("res://nucleo/combate/reglas_especialista.tres"),datos)
	verificar(motor.jugador.armadura() == 4 and motor.jugador.defensa() == 15, "equipo cambia la Defensa real del combate")
	await tecla(KEY_I)
	await create_timer(.28).timeout
	# Comprueba que el encuentro anterior recibe equipo y conserva los PV reales.
	var rival: CharacterBody3D = load("res://personajes/asaltante_klaimyr.tscn").instantiate()
	current_scene.add_child(rival)
	rival.set_physics_process(false)
	rival.global_position = jugador.global_position + Vector3(3,0,0)
	interfaz.combate.iniciar(jugador.modelo,rival.get_node("Modelo"),"Asaltante",12,1,ManiobrasDeCombate.Estilo.ASALTANTE)
	verificar(interfaz.combate._legado._defensa_equipo == 4 and interfaz.combate._legado._salud_maxima == 27, "encuentro anterior recibe la armadura equipada")
	var limite := Time.get_ticks_msec() + 7000
	while interfaz.combate._legado._en_animacion and Time.get_ticks_msec() < limite:
		await process_frame
	var antes: int = interfaz.combate._legado._vida_protagonista
	interfaz.combate._legado._danar_protagonista(5)
	await interfaz.combate._legado._resolver("Victoria","Verificación de vida persistente",true)
	interfaz.combate._legado._continuar.pressed.emit()
	await cuadros(10)
	verificar(jugador.pv_actuales == antes - 5 and interfaz._barra_vida.value == antes - 5, "vida del combate anterior vuelve al HUD sin curación gratuita")
	rival.queue_free()
	jugador.recuperar_vida()
	verificar(guardado.guardar() and guardado.cargar(), "guardar y cargar equipo")
	await scene_changed
	await fisica(25)
	jugador = current_scene.get_node("Jugador")
	verificar(jugador.equipo.defensa_total() == 4 and jugador.equipo.propiedad.size() == 4 and jugador.pv_actuales == 27, "piezas, ranuras y vida persisten")
	var antiguos: Dictionary = jugador.a_diccionario()
	antiguos.erase("armaduras")
	jugador.desde_diccionario(antiguos)
	verificar(jugador.equipo.defensa_total() == 1 and jugador.equipo.equipados == {"torso":"tutorial_piece"} and jugador.equipo.propiedad.size() == 3 and jugador.equipo.propiedad.get("casco_sencillo") == 1 and jugador.equipo.propiedad.get("protector_cola") == 1 and not jugador.equipo.propiedad.has("brazales_sencillos"), "partida anterior conserva protección equipada y recupera solo premios de misiones entregadas")
	# Cruce real de la franja de agua entre Albor y Cayo.
	var terreno: Node3D = current_scene.get_node("Terreno")
	var cayo := TrazadoSalbruma.CAYO
	for z in [cayo.y-10,cayo.y-7,cayo.y-4,cayo.y]:
		print("NADO_SUELO: ",z," = ", terreno.altura_en(cayo.x+4,z))
	jugador.camara.rotation.y = PI
	var tierra := jugador.global_position
	jugador.teletransportar(Vector3(cayo.x+4,-.65,cayo.y-10))
	await fisica(45)
	verificar(jugador.nadando and jugador.modelo.nadando and absf(jugador.global_position.y + .65) < .18, "flota sin caer ni reaparecer")
	var guardada: Array = jugador.a_diccionario().posicion
	verificar(guardada[1] > 0 and Vector3(guardada[0],guardada[1],guardada[2]).distance_to(tierra) < 1, "guardar nadando conserva la última tierra segura")
	await foto("03_natacion")
	var inicio := jugador.global_position
	Input.action_press("mover_adelante")
	await fisica(60)
	Input.action_release("mover_adelante")
	verificar(jugador.global_position.z > inicio.z + 2 and jugador.pv_actuales == 27, "nada con controles normales sin daño ni gasto inventado")
	await tecla(KEY_I)
	var pausa := jugador.global_position
	Input.action_press("mover_adelante")
	await create_timer(.15).timeout
	Input.action_release("mover_adelante")
	verificar(jugador.global_position.distance_to(pausa) < .02, "inventario también pausa al nadar")
	await tecla(KEY_I)
	await create_timer(.28).timeout
	Input.action_press("mover_adelante")
	await fisica(150)
	Input.action_release("mover_adelante")
	await fisica(20)
	for i in jugador.get_slide_collision_count():
		print("NADO_COLISION: ",jugador.get_slide_collision(i).get_collider(), " normal ",jugador.get_slide_collision(i).get_normal())
	print("NADO_FINAL: ",jugador.global_position," nadando=",jugador.nadando," suelo=",jugador.is_on_floor())
	verificar(not jugador.nadando and jugador.is_on_floor() and jugador.global_position.z > cayo.y-4, "sale del agua y alcanza el Cayo")
	await foto("04_llegada_a_nado")
	verificar(jugador.equipo.propiedad.size() == 3 and jugador.equipo.origenes_recogidos.size() == 2, "solo protección inicial y dos premios únicos de misiones entregadas, sin compras ni botín ficticio")
	guardado.automatico = false
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(guardado.ruta+sufijo):DirAccess.remove_absolute(guardado.ruta+sufijo)
	print("VIDA_EQUIPO_NATACION_FINAL: ",comprobaciones," comprobaciones, ",fallos," fallos")
	quit(0 if fallos == 0 else 1)
