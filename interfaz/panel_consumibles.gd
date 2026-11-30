class_name PanelConsumibles
extends VBoxContainer
var lista: ItemList
var detalle: Label
var vida: Label
var usar: Button
var resultado: Label
var _jugador: Node3D
var _elegido := ""

func _ready() -> void:
	add_theme_constant_override("separation",12)
	vida = Label.new()
	add_child(vida)
	lista = ItemList.new()
	lista.custom_minimum_size = Vector2(820,180)
	lista.item_selected.connect(_seleccionar)
	add_child(lista)
	detalle = Label.new()
	detalle.custom_minimum_size = Vector2(820,85)
	detalle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(detalle)
	usar = Button.new()
	usar.text = "Usar consumible"
	usar.custom_minimum_size.y = 40
	usar.pressed.connect(_usar)
	add_child(usar)
	resultado = Label.new()
	add_child(resultado)

func actualizar(jugador: Node3D) -> void:
	_jugador = jugador
	lista.clear()
	vida.text = "Vida · %d / %d PV"%[jugador.pv_actuales,jugador.salud_maxima()]
	var bolsa: BolsaConsumibles = jugador.consumibles
	for id: String in bolsa.propiedad:
		lista.add_item("%s ×%d"%[bolsa.catalogo[id].nombre,bolsa.cantidad(id)])
		lista.set_item_metadata(lista.item_count-1,id)
		if id==_elegido:lista.select(lista.item_count-1)
	if bolsa.cantidad(_elegido)<=0:
		_elegido = str(lista.get_item_metadata(0)) if lista.item_count>0 else ""
		if lista.item_count>0:lista.select(0)
	_describir()

func _describir() -> void:
	usar.disabled = true
	usar.tooltip_text = ""
	if _elegido.is_empty():
		detalle.text = "Todavía no llevás consumibles. Podés encontrarlos explorando."
		return
	var ficha: Consumible = _jugador.consumibles.catalogo[_elegido]
	var motivo: String = _jugador.motivo_bloqueo_consumible(_elegido)
	detalle.text = "%s\nRecupera hasta %d PV.\n%s"%[ficha.nombre,ficha.curacion,motivo if not motivo.is_empty() else ficha.descripcion]
	usar.disabled = not motivo.is_empty()
	usar.tooltip_text = motivo

func _seleccionar(indice: int) -> void:
	_elegido = str(lista.get_item_metadata(indice))
	resultado.text = ""
	_describir()

func _usar() -> void:
	if not is_instance_valid(_jugador):return
	var recuperados: int = _jugador.usar_consumible(_elegido)
	actualizar(_jugador)
	resultado.text = "Recuperaste %d PV."%recuperados if recuperados>0 else "No se consumió ningún objeto."

func limpiar_aviso() -> void:
	resultado.text = ""
