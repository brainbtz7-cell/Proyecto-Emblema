extends SceneTree
## Selección con botones reales, ascenso, confirmación, guardado y pasiva dentro de la arena.
const SALBRUMA := "res://mundo/salbruma/salbruma.tscn"
var jugador: CharacterBody3D
var interfaz: Node
var inventario: Control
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
	print("N3_INTERFAZ: ",texto," = ",valor)

func cuadros(n := 6) -> void:
	for i in n:
		await process_frame

func fisica(n := 12) -> void:
	for i in n:
		await physics_frame

func tecla(codigo: Key) -> void:
	for presionado in [true,false]:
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
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join(nombre + ".png"))

func cerrar_inventario() -> void:
	await tecla(KEY_I)
	await create_timer(.25).timeout

func turno() -> void:
	var fin := Time.get_ticks_msec() + 10000
	while panel._ocupado or (not panel.motor.terminado() and panel.motor.fase != MotorDeCombate.Fase.JUGADOR):
		await process_frame
		if Time.get_ticks_msec() > fin:
			verificar(false,"turno responde dentro del plazo")
			return

func _correr() -> void:
	var guardado: Node = root.get_node("Guardado")
	ruta = "res://.godot/pasivas_n3_%d.json" % OS.get_process_id()
	guardado.ruta = ruta
	guardado.reiniciar_progreso()
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		salida = args[0]
		DirAccess.make_dir_recursive_absolute(salida)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280,720)
	change_scene_to_file(SALBRUMA)
	await scene_changed
	await fisica(25)
	interfaz = root.get_node("Interfaz")
	jugador = current_scene.get_node("Jugador")
	inventario = interfaz.inventario
	panel = interfaz.combate
	guardado.automatico = true
	await tecla(KEY_I)
	inventario.secciones.current_tab = 2
	verificar(inventario.visible and get_tree_paused(), "inventario accesible y mundo pausado")
	verificar(inventario.pasivas.botones[0].disabled and inventario.pasivas.botones[1].disabled, "nivel 2 muestra alternativas bloqueadas")
	await foto("01_nivel_2_bloqueado")
	await cerrar_inventario()
	jugador.progreso.sumar(100,"Prueba temporal de ascenso")
	await cuadros()
	verificar(jugador.nivel_de_prueba == 3 and "Elegí pasiva" in interfaz._texto_experiencia.text, "ascenso a 3 anuncia una elección pendiente")
	await tecla(KEY_I)
	verificar(inventario.secciones.current_tab == 2 and not inventario.pasivas.botones[0].disabled, "I abre Pasivas al tener una elección pendiente")
	inventario.pasivas.botones[1].pressed.emit()
	await cuadros()
	verificar(jugador.estilo_de_pelea.pasiva_elegida().is_empty(), "primer clic solo pide confirmación")
	verificar(root.get_visible_rect().encloses(inventario.pasivas.confirmar.get_global_rect()), "confirmación dentro de pantalla")
	await foto("02_confirmacion")
	inventario.pasivas.cancelar.pressed.emit()
	verificar(jugador.estilo_de_pelea.pasiva_elegida().is_empty(), "cancelar no aprende la pasiva")
	inventario.pasivas.botones[1].pressed.emit()
	inventario.pasivas.confirmar.pressed.emit()
	await cuadros()
	verificar(jugador.estilo_de_pelea.pasiva_elegida() == "linea_inmovil", "confirmar aprende Línea Inmóvil")
	verificar(inventario.pasivas.botones[0].disabled and inventario.pasivas.botones[1].disabled, "no reemplaza gratis la elección")
	await foto("03_linea_aprendida")
	await cerrar_inventario()
	verificar(not ("Elegí pasiva" in interfaz._texto_experiencia.text), "aviso de elección desaparece al aprender")
	verificar(FileAccess.file_exists(ruta), "confirmar solicita autoguardado sin pulsar Guardar")
	if not FileAccess.file_exists(ruta):
		quit(1)
		return
	var archivo := FileAccess.open(ruta,FileAccess.READ)
	var contenido: Dictionary = JSON.parse_string(archivo.get_as_text())
	archivo.close()
	verificar(contenido.escenarios[SALBRUMA]["Jugador"].equipo_guerrero.pasivas.especialista == "linea_inmovil", "la elección está en el archivo de guardado")
	var instructor: Node3D = get_first_node_in_group("instructores_de_estilos")
	jugador.teletransportar(instructor.global_position + Vector3(.8,.2,.8))
	await fisica(15)
	verificar(jugador.entrenar_estilo(instructor,"barbaro","rompeguardia"), "instructor cambia estilo sin cambiar clase")
	verificar(jugador.elegir_tecnica(instructor,"rompeguardia") and jugador.estilo_de_pelea.postura_equipada(3)=="escorpion", "puede combinar técnica, pasiva y postura del nivel anterior")
	await tecla(KEY_I)
	verificar(jugador.estilo_de_pelea.pasiva_elegida().is_empty() and "Piel de Guerra" in inventario.pasivas.botones[1].text, "nuevo estilo muestra sus dos alternativas")
	inventario.pasivas.botones[1].pressed.emit()
	inventario.pasivas.confirmar.pressed.emit()
	await cuadros()
	verificar(jugador.estilo_de_pelea.pasiva_elegida() == "piel_de_guerra", "Bárbaro conserva su elección separada")
	await cerrar_inventario()
	var criatura: CharacterBody3D = current_scene.get_node("ManadaOeste").get_child(0)
	criatura.set_physics_process(false)
	jugador.teletransportar(criatura.global_position + Vector3(1.5,.15,0))
	await fisica(15)
	criatura.entrar_en_combate(jugador)
	await cuadros(10)
	panel.motor.tirar = func(caras: int) -> int: return caras
	await turno()
	verificar(panel.motor.jugador.tiene_pasiva("piel_de_guerra") and not panel.motor.jugador.tiene_pasiva("linea_inmovil"), "solo la pasiva del estilo activo entra a combate")
	verificar(not jugador.elegir_pasiva("furia_ascendente"), "no se puede elegir otra pasiva durante combate")
	# Rival de ensayo resistente: el nuevo ritmo no debe rematarlo antes de comprobar la reacción de Piel.
	panel.motor.rival.datos.hpMax = 100
	panel.motor.rival.pv = 100
	panel.motor.jugador.pv = 19
	panel._preparar(2)
	await turno()
	panel._accion("guardia")
	await turno()
	verificar(panel.motor.jugador.piel_activada and "Piel de Guerra" in panel._estado_propio.text, "Piel se activa por daño y aparece en HUD real")
	await cuadros()
	verificar(root.get_visible_rect().encloses(panel._pv_propio.get_parent().get_parent().get_global_rect()), "tarjeta con postura y pasiva dentro de pantalla")
	await foto("04_pasiva_hud")
	panel._abrir_ficha(true)
	panel._cambiar_pestana(2)
	verificar("Piel de Guerra" in panel._texto_ficha.text and not ("ninguna elegida" in panel._texto_ficha.text), "ficha describe la pasiva equipada")
	await foto("05_ficha_pasiva")
	panel._ficha.hide()
	panel.motor.rival.pv = 1
	panel._accion("atacar")
	var fin := Time.get_ticks_msec() + 10000
	while interfaz.ocupada() and Time.get_ticks_msec() < fin:
		await process_frame
	verificar(not panel.visible and not interfaz.ocupada(), "victoria sigue retornando automáticamente")
	verificar(guardado.guardar() and guardado.cargar(), "guardar y continuar con pasivas")
	await scene_changed
	await fisica(25)
	jugador = current_scene.get_node("Jugador")
	verificar(jugador.nivel_de_prueba == 3 and jugador.estilo_de_pelea.pasiva_elegida() == "piel_de_guerra", "cargar conserva nivel y pasiva del estilo activo")
	var equipo: RefCounted = jugador.estilo_de_pelea
	equipo.entrenar("especialista")
	verificar(equipo.pasiva_elegida() == "linea_inmovil", "la elección del otro estilo también persiste")
	guardado.automatico = false
	for sufijo in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(ruta+sufijo):
			DirAccess.remove_absolute(ruta+sufijo)
	print("N3_INTERFAZ_FINAL: ",comprobaciones," comprobaciones, ",fallos," fallos")
	quit(0 if fallos == 0 else 1)

func get_tree_paused() -> bool:
	return paused
