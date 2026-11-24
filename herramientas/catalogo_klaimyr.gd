extends "res://herramientas/estudio_bandido_robusto.gd"
## Catálogo de piezas por referencia; comparte cámara y herramientas del estudio individual.
## Ejecutable local de Blender para abrir la pieza seleccionada.
@export_file("*.exe") var ejecutable_blender := "C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"
var catalogo: Array = []
var indice := 0
var _selector: OptionButton
var _referencia: TextureRect
var _estado: Label

func _ready() -> void:
	catalogo = JSON.parse_string(FileAccess.get_file_as_string("res://personajes/modelos/klaimyr/catalogo/catalogo.json"))
	modelo = load(catalogo[0].modelo) as PackedScene
	nombre_modelo = catalogo[0].nombre
	super._ready()
	var capa := CanvasLayer.new()
	add_child(capa)
	_selector = OptionButton.new()
	_selector.position = Vector2(22,58)
	_selector.custom_minimum_size = Vector2(390,36)
	_selector.focus_mode = Control.FOCUS_NONE
	for dato: Dictionary in catalogo:
		_selector.add_item(dato.nombre)
	_selector.item_selected.connect(seleccionar)
	capa.add_child(_selector)
	_estado = Label.new()
	_estado.position = Vector2(22,102)
	_estado.add_theme_font_size_override("font_size",16)
	_estado.text = "← / →: cambiar modelo · F: referencia original · B: abrir en Blender"
	capa.add_child(_estado)
	_referencia = TextureRect.new()
	capa.add_child(_referencia)
	_referencia.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_referencia.offset_left = -310
	_referencia.offset_right = -22
	_referencia.offset_top = 58
	_referencia.offset_bottom = 390
	_referencia.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_referencia.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_referencia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_referencia.hide()
	_actualizar_referencia()

func seleccionar(nuevo: int) -> void:
	indice = posmod(nuevo,catalogo.size())
	var dato: Dictionary = catalogo[indice]
	cambiar_modelo(load(dato.modelo) as PackedScene,dato.nombre)
	_selector.select(indice)
	_actualizar_referencia()

func _actualizar_referencia() -> void:
	if _referencia == null:
		return
	var ruta: String = catalogo[indice].referencia
	var imagen := Image.load_from_file(ProjectSettings.globalize_path(ruta))
	_referencia.texture = ImageTexture.create_from_image(imagen)

func _unhandled_key_input(evento: InputEvent) -> void:
	if evento is InputEventKey and evento.pressed and not evento.echo:
		match evento.keycode:
			KEY_RIGHT:
				seleccionar(indice+1)
				return
			KEY_LEFT:
				seleccionar(indice-1)
				return
			KEY_F:
				_referencia.visible = not _referencia.visible
				return
			KEY_B:
				var nativo: String = catalogo[indice].nativo
				OS.create_process(ejecutable_blender,[ProjectSettings.globalize_path(nativo)])
				return
	super._unhandled_key_input(evento)
