class_name PanelComercio
extends Control
signal cerrar
var lista: ItemList
var comprar: Button
var vender: Button
var saldo: Label
var detalle: Label
var resultado: Label
var titulo: Label
var panel: PanelContainer
var _mercader: Node3D
# No cargar la clase Jugador mientras se están inicializando los autoloads.
var _jugador: Node3D
var _elegido := ""

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var velo := ColorRect.new()
	velo.color = Color(.025,.055,.065,.82)
	add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var centro := CenterContainer.new()
	add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(840,480)
	centro.add_child(panel)
	var margen := MarginContainer.new()
	for lado in ["left","right","top","bottom"]:margen.add_theme_constant_override("margin_"+lado,20)
	panel.add_child(margen)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation",12)
	margen.add_child(columna)
	titulo = Label.new()
	titulo.add_theme_font_size_override("font_size",26)
	columna.add_child(titulo)
	saldo = Label.new()
	columna.add_child(saldo)
	lista = ItemList.new()
	lista.custom_minimum_size = Vector2(800,150)
	lista.item_selected.connect(_seleccionar)
	columna.add_child(lista)
	detalle = Label.new()
	detalle.custom_minimum_size = Vector2(800,100)
	detalle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	columna.add_child(detalle)
	var acciones := HBoxContainer.new()
	columna.add_child(acciones)
	comprar = Button.new()
	comprar.text = "Comprar 1"
	comprar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	comprar.pressed.connect(_comprar)
	acciones.add_child(comprar)
	vender = Button.new()
	vender.text = "Vender 1"
	vender.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vender.pressed.connect(_vender)
	acciones.add_child(vender)
	resultado = Label.new()
	resultado.custom_minimum_size = Vector2(800,40)
	resultado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	columna.add_child(resultado)
	var salir := Button.new()
	salir.text = "Cerrar · Esc"
	salir.pressed.connect(func() -> void: cerrar.emit())
	columna.add_child(salir)
	hide()

func abrir(mercader: Node3D, jugador: Node3D) -> void:
	liberar()
	_mercader = mercader
	_jugador = jugador
	_mercader.tree_exiting.connect(_al_salir_mercader)
	_mercader.comercio.cambiado.connect(actualizar)
	_jugador.consumibles.cambiado.connect(actualizar)
	_jugador.monedero.cambiado.connect(actualizar)
	resultado.text = ""
	actualizar()

func liberar() -> void:
	if is_instance_valid(_mercader):
		if _mercader.tree_exiting.is_connected(_al_salir_mercader):_mercader.tree_exiting.disconnect(_al_salir_mercader)
		if _mercader.comercio.cambiado.is_connected(actualizar):_mercader.comercio.cambiado.disconnect(actualizar)
	if is_instance_valid(_jugador):
		if _jugador.consumibles.cambiado.is_connected(actualizar):_jugador.consumibles.cambiado.disconnect(actualizar)
		if _jugador.monedero.cambiado.is_connected(actualizar):_jugador.monedero.cambiado.disconnect(actualizar)
	_mercader = null
	_jugador = null

func _al_salir_mercader() -> void:
	cerrar.emit()

func actualizar() -> void:
	if not is_instance_valid(_mercader) or not is_instance_valid(_jugador):return
	titulo.text = _mercader.catalogo.nombre
	saldo.text = "%s: %d"%[_jugador.monedero.reglas.nombre_moneda,_jugador.monedero.saldo]
	lista.clear()
	var comercio: EstadoTienda = _mercader.comercio
	for id: String in comercio.ofertas:
		var oferta: OfertaTienda = comercio.ofertas[id]
		lista.add_item("%s · Puesto: %d · Llevás: %d"%[oferta.objeto.nombre,comercio.existencias[id],_jugador.consumibles.cantidad(id)])
		lista.set_item_metadata(lista.item_count-1,id)
		if id == _elegido:lista.select(lista.item_count-1)
	if not comercio.ofertas.has(_elegido):
		_elegido = str(lista.get_item_metadata(0)) if lista.item_count>0 else ""
		if lista.item_count>0:lista.select(0)
	_describir()

func _describir() -> void:
	comprar.disabled = true
	vender.disabled = true
	if _elegido.is_empty():
		detalle.text = "El puesto no tiene mercadería configurada."
		return
	var comercio: EstadoTienda = _mercader.comercio
	var oferta: OfertaTienda = comercio.ofertas[_elegido]
	var bolsa: BolsaConsumibles = _jugador.consumibles
	var monedero: Monedero = _jugador.monedero
	var bloqueo_compra := comercio.motivo_compra(_elegido,bolsa,monedero)
	var bloqueo_venta := comercio.motivo_venta(_elegido,bolsa,monedero)
	comprar.text = "Comprar 1 · %d"%oferta.precio_compra
	vender.text = "Vender 1 · %d"%oferta.precio_venta
	comprar.disabled = not bloqueo_compra.is_empty()
	vender.disabled = not bloqueo_venta.is_empty()
	comprar.tooltip_text = bloqueo_compra
	vender.tooltip_text = bloqueo_venta
	detalle.text = "%s · Recupera hasta %d PV al explorar.\nPrecio por unidad (%s): compra %d · venta %d.\n%s"%[oferta.objeto.nombre,oferta.objeto.curacion,monedero.reglas.nombre_moneda.to_lower(),oferta.precio_compra,oferta.precio_venta,bloqueo_compra if not bloqueo_compra.is_empty() else "Elegí comprar o vender una unidad. Se guarda cada operación."]

func _seleccionar(indice: int) -> void:
	_elegido = str(lista.get_item_metadata(indice))
	resultado.text = ""
	_describir()

func _puede_operar() -> bool:
	var interfaz := get_node("/root/Interfaz")
	return is_visible_in_tree() and is_instance_valid(_mercader) and is_instance_valid(_jugador) and _mercader.accesible(_jugador) and _mercader.habilitado() and _jugador.pv_actuales>0 and not interfaz.combate.visible and not interfaz.dialogo.abierto

func _comprar() -> void:
	if not _puede_operar():return
	var aceptada: bool = _mercader.comercio.comprar(_elegido,_jugador.consumibles,_jugador.monedero)
	actualizar()
	resultado.text = "Compraste una unidad. Disponible en I → Consumibles." if aceptada else "No se realizó la compra."

func _vender() -> void:
	if not _puede_operar():return
	var aceptada: bool = _mercader.comercio.vender(_elegido,_jugador.consumibles,_jugador.monedero)
	actualizar()
	resultado.text = "Vendiste una unidad al puesto." if aceptada else "No se realizó la venta."
