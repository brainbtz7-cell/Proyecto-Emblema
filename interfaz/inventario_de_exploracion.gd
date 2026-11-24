class_name InventarioDeExploracion
extends Control
## Equipo persistente; las piezas se reciben por el mismo inventario desde botín, comercio o recetas.
signal cerrar
var texto: RichTextLabel
var ranuras: Dictionary[String, Button] = {}
var lista: ItemList
var equipar: Button
var retirar: Button
var detalle: Label
var secciones: TabContainer
var pasivas: PanelPasivasGuerrero
var _jugador: Node3D
var _id_elegido := ""
var _ranura := "torso"

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var velo := ColorRect.new()
	velo.color = Color(.025, .055, .065, .82)
	add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var centro := CenterContainer.new()
	add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(880, 560)
	centro.add_child(panel)
	var margen := MarginContainer.new()
	for lado in ["left","right","top","bottom"]:
		margen.add_theme_constant_override("margin_" + lado, 20)
	panel.add_child(margen)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 12)
	margen.add_child(columna)
	var titulo := Label.new()
	titulo.text = "Inventario y equipo"
	titulo.add_theme_font_size_override("font_size", 26)
	columna.add_child(titulo)
	secciones = TabContainer.new()
	columna.add_child(secciones)
	var equipo := VBoxContainer.new()
	equipo.name = "Equipo"
	secciones.add_child(equipo)
	var cuerpo := HBoxContainer.new()
	cuerpo.add_theme_constant_override("separation", 20)
	equipo.add_child(cuerpo)
	var izquierda := VBoxContainer.new()
	izquierda.custom_minimum_size.x = 400
	cuerpo.add_child(izquierda)
	var rejilla := GridContainer.new()
	rejilla.columns = 2
	izquierda.add_child(rejilla)
	for ranura: String in EquipoJugador.RANURAS:
		var boton := Button.new()
		boton.custom_minimum_size = Vector2(196, 82)
		boton.pressed.connect(_elegir_ranura.bind(ranura))
		rejilla.add_child(boton)
		ranuras[ranura] = boton
	detalle = Label.new()
	detalle.custom_minimum_size = Vector2(400, 60)
	detalle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detalle.add_theme_font_size_override("font_size", 16)
	izquierda.add_child(detalle)
	retirar = Button.new()
	retirar.text = "Quitar pieza de la ranura"
	retirar.pressed.connect(_retirar)
	izquierda.add_child(retirar)
	var derecha := VBoxContainer.new()
	derecha.custom_minimum_size.x = 400
	cuerpo.add_child(derecha)
	var bolsa := Label.new()
	bolsa.text = "Piezas que llevás"
	derecha.add_child(bolsa)
	lista = ItemList.new()
	lista.custom_minimum_size = Vector2(400, 184)
	lista.item_selected.connect(_seleccionar)
	derecha.add_child(lista)
	equipar = Button.new()
	equipar.text = "Equipar pieza seleccionada"
	equipar.pressed.connect(_equipar)
	derecha.add_child(equipar)
	texto = RichTextLabel.new()
	texto.bbcode_enabled = true
	texto.custom_minimum_size = Vector2(840, 124)
	equipo.add_child(texto)
	pasivas = PanelPasivasGuerrero.new()
	pasivas.name = "Pasivas"
	secciones.add_child(pasivas)
	pasivas.aprendida.connect(func() -> void: actualizar(_jugador))
	var cerrar_boton := Button.new()
	cerrar_boton.text = "Cerrar · I / Esc"
	cerrar_boton.pressed.connect(func() -> void: cerrar.emit())
	columna.add_child(cerrar_boton)
	hide()

func actualizar(jugador: Node3D) -> void:
	_jugador = jugador
	var equipo: EquipoJugador = jugador.equipo
	for ranura: String in ranuras:
		var id: String = str(equipo.equipados.get(ranura, ""))
		ranuras[ranura].text = EquipoJugador.RANURAS[ranura] + "\n" + ("%s\nDefensa +%d" % [equipo.catalogo[id].nombre, equipo.catalogo[id].defensa] if not id.is_empty() else "Sin equipar")
		ranuras[ranura].tooltip_text = "Seleccionar " + EquipoJugador.RANURAS[ranura].to_lower()
	lista.clear()
	for id: String in equipo.propiedad:
		var pieza: PiezaArmadura = equipo.catalogo[id]
		lista.add_item("%s ×%d%s" % [pieza.nombre, int(equipo.propiedad[id]), " · Equipada" if id in equipo.equipados.values() else ""])
		var indice := lista.item_count - 1
		lista.set_item_metadata(indice, id)
		if id == _id_elegido:
			lista.select(indice)
	var estilo: EstiloDelGuerrero = jugador.estilo_de_pelea
	var contenido := "[b]Guerrero · Nivel %d · Defensa por armadura +%d[/b]\nEstilo: %s · Arma: %s\n" % [jugador.nivel_de_prueba, equipo.defensa_total(), EstiloDelGuerrero.ESTILOS[estilo.estilo], ArmaDelGuerrero.ARMAS[estilo.arma]]
	contenido += "[b]Objetos de misión[/b]"
	var hay_objetos := false
	for encargo in get_node("/root/Encargos").en_curso():
		var cantidad: int = get_node("/root/Encargos").avance_de(encargo)
		if cantidad > 0 and encargo.mostrar_objetos_en_inventario:
			contenido += "\n%s · %d" % [encargo.objetivo, cantidad]
			hay_objetos = true
	if not hay_objetos:
		contenido += " · Ninguno"
	contenido += "\nFichas Anómalas: %d" % FaunaAnomala.fichas
	texto.text = contenido
	_actualizar_seleccion()
	pasivas.actualizar(jugador)
	secciones.set_tab_title(1,"Pasivas · Elegir" if jugador.nivel_de_prueba >= 3 and estilo.pasiva_elegida().is_empty() else "Pasivas")

func abrir(jugador: Node3D) -> void:
	actualizar(jugador)
	secciones.current_tab = 1 if jugador.nivel_de_prueba >= 3 and jugador.estilo_de_pelea.pasiva_elegida().is_empty() else 0

func _actualizar_seleccion() -> void:
	var equipo: EquipoJugador = _jugador.equipo
	retirar.disabled = not equipo.equipados.has(_ranura)
	equipar.disabled = _id_elegido.is_empty() or not equipo.puede_equipar(_id_elegido, _jugador.nivel_de_prueba) or _id_elegido in equipo.equipados.values()
	detalle.text = "Ranura: " + EquipoJugador.RANURAS[_ranura]
	if equipo.catalogo.has(_id_elegido):
		var pieza: PiezaArmadura = equipo.catalogo[_id_elegido]
		detalle.text = "%s · %s\nDefensa +%d · Nivel requerido %d" % [pieza.nombre, EquipoJugador.RANURAS[pieza.ranura], pieza.defensa, pieza.nivel_minimo]

func _elegir_ranura(ranura: String) -> void:
	_ranura = ranura
	_id_elegido = str(_jugador.equipo.equipados.get(ranura, ""))
	actualizar(_jugador)

func _seleccionar(indice: int) -> void:
	_id_elegido = str(lista.get_item_metadata(indice))
	_ranura = _jugador.equipo.catalogo[_id_elegido].ranura
	_actualizar_seleccion()

func _equipar() -> void:
	if not is_instance_valid(_jugador) or get_node("/root/Interfaz").combate.visible:
		return
	_jugador.equipo.equipar(_id_elegido, _jugador.nivel_de_prueba)
	actualizar(_jugador)

func _retirar() -> void:
	if not is_instance_valid(_jugador) or get_node("/root/Interfaz").combate.visible:
		return
	_jugador.equipo.retirar(_ranura)
	actualizar(_jugador)
