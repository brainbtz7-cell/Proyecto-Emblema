extends VBoxContainer
## Configuración del menú para los orígenes que tienen un prólogo jugable.
signal confirmado(origen: String)
signal volver

const TEXTO_KHARZUN := """Sos un orgulloso Klaimyr de Kharzun, una ciudad donde el combate y el respeto por la jerarquía son parte de la vida. Hoy te espera la última prueba para ganarte un lugar entre los defensores de tu pueblo. Lo que ocurra después te exigirá más de lo que te enseñaron.

¡Levántate, joven kharzuniano, y anda!"""

var opciones: OptionButton
var aceptar: Button
var descripcion_kharzun := ""
var _contenido: BoxContainer
var _descripcion: Label
var _retrato: RetratoDeEquipo


func _ready() -> void:
	add_theme_constant_override("separation", 18)
	_contenido = BoxContainer.new()
	_contenido.add_theme_constant_override("separation", 30)
	add_child(_contenido)
	var textos := VBoxContainer.new()
	textos.add_theme_constant_override("separation", 12)
	textos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_contenido.add_child(textos)

	var titulo := Label.new()
	titulo.text = "Elegí tu origen"
	titulo.add_theme_font_size_override("font_size", 30)
	textos.add_child(titulo)
	opciones = OptionButton.new()
	opciones.name = "Origen"
	opciones.custom_minimum_size.y = 46
	opciones.add_item("Klaimyr · Kharzun")
	opciones.set_item_metadata(0, "kharzun")
	opciones.item_selected.connect(_seleccionar)
	textos.add_child(opciones)
	_descripcion = Label.new()
	_descripcion.theme_type_variation = &"Secundario"
	_descripcion.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	textos.add_child(_descripcion)

	_retrato = RetratoDeEquipo.new()
	_retrato.name = "PersonajeEnReposo"
	_retrato.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_contenido.add_child(_retrato)
	_retrato.custom_minimum_size = Vector2(250, 275)
	_retrato.stretch_shrink = 1

	var acciones := HBoxContainer.new()
	acciones.add_theme_constant_override("separation", 24)
	add_child(acciones)
	var regreso := Button.new()
	regreso.text = "Volver"
	regreso.custom_minimum_size = Vector2(90, 42)
	regreso.pressed.connect(func() -> void: volver.emit())
	acciones.add_child(regreso)
	aceptar = Button.new()
	aceptar.text = "Continuar"
	aceptar.custom_minimum_size = Vector2(140, 42)
	aceptar.pressed.connect(func() -> void:
		if opciones.selected >= 0:
			confirmado.emit(str(opciones.get_item_metadata(opciones.selected))))
	acciones.add_child(aceptar)
	reiniciar()
	hide()


func adaptar(ancho: float) -> void:
	_contenido.vertical = ancho < 690


func reiniciar() -> void:
	opciones.select(-1)
	opciones.text = "Elegí un origen"
	aceptar.disabled = true
	_descripcion.text = ""
	_retrato.hide()
	if is_instance_valid(_retrato.modelo):
		_retrato.modelo.process_mode = Node.PROCESS_MODE_DISABLED


func mostrar_eleccion() -> void:
	show()
	if opciones.selected >= 0:
		_seleccionar(opciones.selected)
	opciones.grab_focus()


func _seleccionar(_indice: int) -> void:
	_descripcion.text = descripcion_kharzun if not descripcion_kharzun.is_empty() else TEXTO_KHARZUN
	if not is_instance_valid(_retrato.modelo):
		var escena: PackedScene = load("res://jugador/modelos/portavoz_meshy.tscn")
		_retrato.modelo = escena.instantiate()
		_retrato.vista.add_child(_retrato.modelo)
		_retrato.modelo.animar(0.0, Vector3.ZERO, 1.0, true, Vector3.FORWARD)
	_retrato.modelo.process_mode = Node.PROCESS_MODE_INHERIT
	_retrato.show()
	_retrato._encuadrar.call_deferred()
	aceptar.disabled = false


func ocultar_eleccion() -> void:
	if is_instance_valid(_retrato.modelo):
		_retrato.modelo.process_mode = Node.PROCESS_MODE_DISABLED
	hide()
