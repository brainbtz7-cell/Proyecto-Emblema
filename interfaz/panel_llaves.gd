class_name PanelLlaves
extends VBoxContainer
var lista: ItemList
var detalle: Label
var _jugador: Node3D

func _ready() -> void:
	add_theme_constant_override("separation",12)
	var ayuda := Label.new()
	ayuda.text = "Llaves obtenidas · Se conservan después de abrir su cofre."
	add_child(ayuda)
	lista = ItemList.new()
	lista.custom_minimum_size = Vector2(820,180)
	lista.item_selected.connect(_seleccionar)
	add_child(lista)
	detalle = Label.new()
	detalle.custom_minimum_size = Vector2(820,90)
	detalle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(detalle)

func actualizar(jugador: Node3D) -> void:
	_jugador = jugador
	lista.clear()
	var llaves: LlavesJugador = jugador.llaves
	for id: String in llaves.propiedad:
		lista.add_item(llaves.catalogo[id].nombre)
		lista.set_item_metadata(lista.item_count-1,id)
	if lista.item_count>0:
		lista.select(0)
		_seleccionar(0)
	else:detalle.text = "Todavía no llevás llaves."

func _seleccionar(indice: int) -> void:
	var id: String = str(lista.get_item_metadata(indice))
	var llave: Llave = _jugador.llaves.catalogo[id]
	detalle.text = llave.nombre+"\n"+llave.descripcion
