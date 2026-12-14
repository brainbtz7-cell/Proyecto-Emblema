extends CanvasLayer
## Estado del recinto actual; no añade otra cámara o un HUD de combate paralelo.
var _panel: PanelContainer
var _texto: Label
var _barra: ProgressBar

func _ready() -> void:
	layer = 3
	_panel = PanelContainer.new()
	_panel.theme = preload("res://interfaz/menu/tipografia_hud.tres").crear_tema(preload("res://interfaz/tema.tres"))
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.custom_minimum_size.x = 310
	add_child(_panel)
	_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_panel.offset_left = -155
	_panel.offset_right = 155
	_panel.offset_top = 112
	_panel.offset_bottom = 172
	var columna := VBoxContainer.new()
	_panel.add_child(columna)
	_texto = Label.new()
	_texto.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.add_theme_font_size_override("font_size",18)
	columna.add_child(_texto)
	_barra = ProgressBar.new()
	_barra.max_value = 1
	_barra.show_percentage = false
	_barra.custom_minimum_size = Vector2(300,10)
	columna.add_child(_barra)
	_panel.hide()

func mostrar_estado(mostrar: bool,sospecha: float) -> void:
	_panel.visible = mostrar
	_barra.value = sospecha
	_texto.text = "Sigilo · Fuera de su vista" if sospecha<=0 else "Sigilo · Te están viendo: buscá cobertura"
