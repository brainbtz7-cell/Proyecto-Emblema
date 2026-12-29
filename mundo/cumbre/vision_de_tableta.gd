extends Control
## Una página de la Tableta, revelada por el jugador antes de volver a la cumbre.
signal terminada
signal presencia_revelada

const PAGINA := preload("res://interfaz/narrativa/pagina_de_vinetas.gd")
const ARCHIVO := "res://mundo/cumbre/pagina_tableta.json"
var resolucion := "piedad"
var pagina: Control
var _tiempo := 0.0
var _cerrando := false

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	pagina = PAGINA.new()
	pagina.tipo = "tableta"
	pagina.archivo_paginas = ARCHIVO
	# La primera imagen cambia sin duplicar la página ni sus diálogos.
	pagina.variante_primera = resolucion
	add_child(pagina)
	pagina.solicitar_avance.connect(_avanzar)
	pagina.avanzar.disabled = true

func _process(delta: float) -> void:
	if not get_window().has_focus() and DisplayServer.get_name() != "headless":
		return
	_tiempo += delta
	if _cerrando:
		modulate.a = 1.0 - smoothstep(0.0, .65, _tiempo)
		if _tiempo >= .65:
			set_process(false)
			terminada.emit()
		return
	pagina.avanzar_tiempo(delta)
	if pagina.mostradas == 0 and _tiempo >= .7:
		pagina.revelar(0)
	var puede_leer: bool = pagina.terminada_aparicion() and (not pagina.todas_aparecieron() or pagina.opacidad_borde() >= .99)
	if puede_leer and pagina.avanzar.disabled:
		pagina.avanzar.disabled = false
		pagina.avanzar.grab_focus()

func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed(&"interactuar") and not evento.is_echo():
		_avanzar()
		get_viewport().set_input_as_handled()

func _avanzar() -> void:
	if _cerrando or pagina.avanzar.disabled:
		return
	pagina.avanzar.disabled = true
	if pagina.todas_aparecieron():
		_cerrando = true
		_tiempo = 0.0
		return
	pagina.revelar(pagina.mostradas)
	if pagina.mostradas == 4:
		presencia_revelada.emit()
