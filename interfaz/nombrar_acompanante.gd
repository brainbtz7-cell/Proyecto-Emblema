extends ColorRect
## Pantalla modal de nombre. El maestro conserva el diálogo y la decisión de guardarlo.
signal elegido(nombre: String)

func _ready() -> void:
	name = "NombrarAcompanante"
	color = Color(.015, .026, .034, .86)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 75
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(centro)
	var marco := MarginContainer.new()
	marco.custom_minimum_size.x = minf(390, get_viewport_rect().size.x - 32)
	centro.add_child(marco)
	var selector := preload("res://interfaz/menu/eleccion_de_nombre.gd").new()
	selector.theme = preload("res://interfaz/menu/tipografia_menu.tres").crear_tema(Theme.new())
	selector.texto_titulo = "Elegí un nombre para tu compañero"
	selector.texto_campo = "Nombre del Whiskerwolf"
	selector.texto_aceptar = "Guardar nombre"
	selector.texto_volver = "Más tarde"
	marco.add_child(selector)
	selector.show()
	selector.campo.grab_focus()
	selector.confirmado.connect(_salir)
	selector.volver.connect(_salir.bind(""))


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_salir("")


func _salir(nombre: String) -> void:
	hide()
	elegido.emit(nombre)
	queue_free()
