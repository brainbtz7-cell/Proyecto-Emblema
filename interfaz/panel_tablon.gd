extends Control
## Lista completa de publicaciones habilitadas; no concede entregas ajenas al tablón.
signal cerrar
var tablon: Node3D
var lista: ItemList
var detalle: Label
var accion: Button
var _publicaciones: Array[Encargo] = []
var _seleccion := 0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var velo := ColorRect.new()
	velo.color = Color(.025,.055,.065,.8)
	add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var centro := CenterContainer.new()
	add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(850,540)
	centro.add_child(panel)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation",12)
	panel.add_child(columna)
	var titulo := Label.new()
	titulo.text = "Tablón de encargos"
	titulo.add_theme_font_size_override("font_size",26)
	columna.add_child(titulo)
	lista = ItemList.new()
	lista.custom_minimum_size = Vector2(820,190)
	columna.add_child(lista)
	lista.item_selected.connect(_seleccionar)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(820,190)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columna.add_child(scroll)
	detalle = Label.new()
	detalle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detalle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scroll.add_child(detalle)
	var fila := HBoxContainer.new()
	columna.add_child(fila)
	accion = Button.new()
	accion.pressed.connect(_activar)
	fila.add_child(accion)
	var salir := Button.new()
	salir.text = "Esc · Volver"
	salir.pressed.connect(cerrar.emit)
	fila.add_child(salir)
	Encargos.cambiado.connect(actualizar)
	hide()

func abrir(origen: Node3D) -> void:
	tablon = origen
	_seleccion = 0
	show()
	actualizar()
	lista.grab_focus()

func actualizar() -> void:
	if not visible or not is_instance_valid(tablon):return
	_publicaciones = tablon.publicaciones()
	lista.clear()
	for encargo: Encargo in _publicaciones:
		var estado: int = Encargos.estado_de(encargo)
		var etiqueta: String = ["Disponible","En curso","Por entregar","Entregado"][estado]
		if Encargos.consulta_pendiente(encargo):etiqueta="Hablar con solicitante"
		lista.add_item("%s · %s"%[etiqueta,encargo.titulo])
	_seleccion = clampi(_seleccion,0,maxi(0,_publicaciones.size()-1))
	if not _publicaciones.is_empty():lista.select(_seleccion)
	_describir()

func _seleccionar(indice: int) -> void:
	_seleccion = indice
	_describir()

func _describir() -> void:
	accion.disabled = true
	if _publicaciones.is_empty():
		detalle.text = "Todavía no hay anuncios disponibles. Las próximas tandas aparecen al avanzar y entregar los encargos."
		accion.text = "Sin anuncios"
		return
	var encargo := _publicaciones[_seleccion]
	var estado: int = Encargos.estado_de(encargo)
	detalle.text = encargo.titulo+"\n\n"+encargo.oferta+"\n\nEntrega: "+encargo.entregar_a
	if estado==Encargos.Estado.DISPONIBLE:
		var previo := not encargo.contacto_previo.is_empty() and not encargo.contacto_es_parte_del_objetivo
		detalle.text += "\n\n"+("Antes de partir, hablá con %s."%encargo.contacto_previo if previo else encargo.indicacion)
		accion.text = "Consultar al solicitante" if previo else "Aceptar encargo"
		accion.disabled = encargo.inicio_en_evento or Encargos.consulta_pendiente(encargo)
	elif estado==Encargos.Estado.COMPLETADO:
		detalle.text += "\n\nEntregado. "+encargo.cierre
		accion.text = "Entregado"
	else:
		detalle.text += "\n\n%s · %d/%d\n%s"%[encargo.objetivo,Encargos.avance_de(encargo),encargo.cantidad,encargo.indicacion_para(Encargos.avance_de(encargo))]
		accion.text = "Entregar en el tablón" if estado==Encargos.Estado.CUMPLIDO and encargo.entregar_a in ["el tablón","Puerto Junco"] else encargo.texto_de_entrega() if estado==Encargos.Estado.CUMPLIDO else "En curso"
		accion.disabled = not (estado==Encargos.Estado.CUMPLIDO and encargo.entregar_a in ["el tablón","Puerto Junco"])

func _activar() -> void:
	if _publicaciones.is_empty() or accion.disabled:return
	var encargo := _publicaciones[_seleccion]
	if Encargos.puede_aceptar(encargo):
		if not encargo.contacto_previo.is_empty() and not encargo.contacto_es_parte_del_objetivo:Encargos.solicitar_contacto(encargo)
		else:Encargos.aceptar(encargo)
	elif Encargos.estado_de(encargo)==Encargos.Estado.CUMPLIDO:Encargos.entregar(encargo)
	Guardado.solicitar_guardado()
	actualizar()
