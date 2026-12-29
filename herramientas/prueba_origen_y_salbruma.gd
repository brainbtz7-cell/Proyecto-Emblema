extends SceneTree
## Recorrido de interfaz y estado persistente con un perfil temporal.
const JUNCO := preload("res://encargos/la_voz_camino_a_junco.tres")
const LOMOS := preload("res://encargos/puerto_junco_pescador_lomos.tres")
var revisados := 0
var fallos := 0

func _initialize() -> void:
	correr.call_deferred()


func verificar(condicion: bool, detalle: String) -> void:
	revisados += 1
	if not condicion:fallos += 1
	print("ORIGEN_Y_SALBRUMA: ", detalle, " = ", condicion)


func cuadros(cantidad: int) -> void:
	for i in cantidad:
		await physics_frame


func correr() -> void:
	var guardado := root.get_node("Guardado")
	var encargos := root.get_node("Encargos")
	var interfaz := root.get_node("Interfaz")
	guardado.automatico = false
	guardado.ruta = "user://prueba_origen_y_salbruma.json"
	Sonido.silencio = true
	change_scene_to_file("res://interfaz/menu_principal.tscn")
	await scene_changed
	var menu := current_scene
	menu._en_portada = false
	menu._inicio.show()
	menu._pedir_partida_nueva()
	var origen: VBoxContainer = menu._seleccion_origen
	verificar(origen.visible and not menu._seleccion.visible and origen.opciones.item_count == 1 and origen.aceptar.disabled,
		"Origen es el primer paso y solo lista prólogos disponibles")
	origen.opciones.select(0)
	origen.opciones.item_selected.emit(0)
	await create_timer(.18).timeout
	verificar(origen._descripcion.text.begins_with("Sos un orgulloso Klaimyr de Kharzun") and
		origen._descripcion.text.ends_with("¡Levántate, joven kharzuniano, y anda!"),
		"El selector muestra el texto aprobado del origen Klaimyr")
	var modelo: Node3D = origen._retrato.modelo
	print("REPOSO: ", modelo.animador.current_animation, " esperado=", modelo.perfil.reposo,
		" tiempo=", modelo.animador.current_animation_position, " suelo=", modelo._en_suelo)
	verificar(is_instance_valid(modelo) and modelo.animador.is_playing() and modelo.animador.current_animation == modelo.perfil.reposo and modelo.animador.current_animation_position > 0.0,
		"El Portavoz usa el clip de reposo en la vista previa")
	origen.aceptar.pressed.emit()
	verificar(menu._origen_elegido == "kharzun" and menu._seleccion.visible and not origen.visible,
		"Elegir Kharzun abre el selector de clases")
	var clase: VBoxContainer = menu._seleccion
	clase.clases.select(3)
	clase.clases.item_selected.emit(3)
	clase.subclases.select(0)
	clase.subclases.item_selected.emit(0)
	verificar("Maestro del látigo. Viste muchas películas de aventuras" in clase.descripcion.text,
		"El Domador muestra el texto solicitado")
	clase.aceptar.pressed.emit()
	verificar(menu._identidad.visible and not clase.visible, "Después de clase y subclase se elige el nombre")
	menu._volver_a_clase()
	menu._volver_a_origen()
	verificar(origen.visible and origen.opciones.selected == 0, "Volver a Origen conserva la selección")
	verificar(menu._fondo_cueva.titulo.material == null and is_equal_approx(menu.get_node("BrilloDePortada").material.get_shader_parameter("brillo"), 1.1),
		"Logo en primer plano y brillo global del 10 por ciento")
	var tecla_a := InputEventKey.new()
	tecla_a.physical_keycode = KEY_A
	var tecla_d := InputEventKey.new()
	tecla_d.physical_keycode = KEY_D
	verificar(InputMap.event_is_action(tecla_a, &"combate_atacar") and InputMap.event_is_action(tecla_d, &"combate_defender"),
		"Combate asigna A y D a atacar y defender")

	if "--solo-menu" in OS.get_cmdline_user_args():
		finalizar()
		return

	guardado.clase_inicial = "Explorador"
	guardado.subclase_inicial = "domador"
	guardado.nombre_protagonista = "Prueba"
	guardado.primera_vision_completada = true
	guardado._datos = {
		"escenarios": {"res://mundo/kharzun/kharzun.tscn": {"ProgresoDelOrigen": {"paso": "completado"}}},
	}
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	var mundo := current_scene
	var jugador: Node3D = mundo.get_node("Jugador")
	var rescate: Node3D = mundo.get_node("RescateWhiskerwolf")
	rescate.con_modelos = false
	jugador.whiskerwolf_reclutado = false
	jugador._actualizar_acompanante_domador()
	await cuadros(12)
	verificar(encargos.estado_de(JUNCO) == encargos.Estado.ACTIVO and JUNCO.de_la_voz,
		"El objetivo dorado aparece después de la huida de Kharzun")
	var punto: Vector2 = rescate.ajustes.posicion_enemigo + Vector2(-8, 0)
	var y: float = mundo.terreno.altura_en(punto.x, punto.y)
	jugador.teletransportar(Vector3(punto.x, y + .08, punto.y))
	for i in 120:
		if interfaz.dialogo.abierto:break
		await physics_frame
	verificar(interfaz.dialogo.abierto and not interfaz.combate.visible,
		"El radio ampliado presenta el rescate antes de abrir combate")
	for i in 2:
		if interfaz.dialogo.abierto:
			interfaz.dialogo._terminar_de_escribir()
			interfaz.dialogo._seguir_dialogo()
		await cuadros(2)
	for i in 120:
		if interfaz.combate.visible:break
		await physics_frame
	verificar(interfaz.combate.visible and rescate.ocupado,
		"El rescate abre combate al acercarse, sin pulsar interactuar")
	if interfaz.combate.visible:
		interfaz.combate._finalizar_encuentro(true, false)
	await cuadros(2)
	verificar(rescate.fase == "rescatado" and jugador.whiskerwolf_reclutado and is_instance_valid(jugador.acompanante_domador),
		"La victoria hace que el compañero empiece a seguir al jugador")
	if is_instance_valid(jugador.acompanante_domador):
		var rotulo: Label3D = jugador.acompanante_domador.get_node("NombreDelAcompanante")
		verificar(not rotulo.visible and rotulo.text.is_empty(),"Sin rótulo hasta elegir un nombre")
	var anfitrion: Node3D = mundo.get_node("MaestroYLeyendas").maestro
	verificar(is_instance_valid(anfitrion) and anfitrion.necesita_nombre(jugador),
		"El maestro detecta al acompañante aún sin nombre")
	jugador.teletransportar(anfitrion.global_position + Vector3(1.4, .1, 0))
	for i in 90:
		if interfaz.dialogo.abierto:break
		await physics_frame
	verificar(interfaz.dialogo.abierto and anfitrion._nombrando,
		"El Maestro llama automáticamente al acercarse con el compañero")
	if interfaz.dialogo.abierto:
		interfaz.dialogo._terminar_de_escribir()
		interfaz.dialogo._seguir_dialogo()
	await process_frame
	var pantalla: Control = interfaz.get_node_or_null("NombrarAcompanante")
	verificar(is_instance_valid(pantalla) and interfaz.en_secuencia, "El diálogo abre la pantalla de nombre")
	if not is_instance_valid(pantalla):
		quit(1)
		return
	var selector: VBoxContainer = pantalla.get_child(0).get_child(0).get_child(0)
	selector.campo.text = "Bruma"
	selector.aceptar.pressed.emit()
	await process_frame
	verificar(jugador.nombre_whiskerwolf == "Bruma", "El selector valida el nombre y el jugador lo guarda")
	verificar(jugador.a_diccionario().get("nombre_whiskerwolf") == "Bruma" and
		jugador.acompanante_domador.get_node("NombreDelAcompanante").text == "Bruma" and
		not anfitrion.necesita_nombre(jugador), "Nombre persistente visible sobre el compañero")

	var respaldo: Dictionary = guardado._leer(guardado.ruta)
	verificar(respaldo.escenarios["res://mundo/salbruma/salbruma.tscn"].Jugador.nombre_whiskerwolf == "Bruma", "El archivo de partida conserva el nombre elegido")

	jugador.teletransportar(Vector3(-26, 1.5, 908))
	await cuadros(3)
	verificar(encargos.entregado(JUNCO.id), "La misión dorada termina al entrar a Junco")
	var tablon: Node3D = mundo.get_node("Tablon")
	tablon._actualizar()
	verificar(tablon._globo.visible and tablon._globo.modulate == Color.WHITE, "Marca clara para encargos por aceptar")
	var segunda := Encargo.new()
	segunda.id = &"prueba_aviso_tablon"
	tablon.encargos.append(segunda)
	encargos.aceptar(LOMOS)
	for i in LOMOS.cantidad:
		encargos.contar(LOMOS.clave_de_conteo)
	tablon._actualizar()
	verificar(tablon._globo.visible and tablon._globo.modulate == Color("ffda57"), "El amarillo tiene prioridad sobre una oferta")
	encargos.entregar(LOMOS)
	tablon._actualizar()
	verificar(tablon._globo.visible and tablon._globo.modulate == Color.WHITE, "Entregar la última pendiente devuelve la marca de oferta")
	finalizar()


func finalizar() -> void:
	print("ORIGEN_Y_SALBRUMA_FINAL controles=", revisados, " fallos=", fallos)
	quit(1 if fallos else 0)
