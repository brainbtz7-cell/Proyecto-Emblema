class_name InventarioDeExploracion
extends Control
## Tipografía compartida con pausa y diario, independiente del HUD.
@export var tipografia: Resource=preload("res://interfaz/menu/tipografia_partida.tres")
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
var consumibles: PanelConsumibles
var objetos_clave: PanelLlaves
var retrato: RetratoDeEquipo
var resumen_equipo: Label
var pista_ranura: Label
var saldo: Label
var posturas: OptionButton
var descripcion_postura: Label
var habilidades_muro: PanelHabilidadesMuro
var ayuda_armas: Label
var _jugador: Node3D
var _id_elegido := ""
var _ranura := "torso"
var armas: ItemList
var equipar_arma: Button
var detalle_arma: Label
var _arma_elegida := ""

func _ready() -> void:
	theme=tipografia.crear_tema(theme if theme!=null else preload("res://interfaz/tema.tres"))
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var velo := ColorRect.new()
	velo.color = Color(.025, .055, .065, .82)
	add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var marco:=ScrollContainer.new()
	marco.name="InventarioDesplazable"
	marco.follow_focus=true
	add_child(marco)
	marco.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	marco.offset_left=16;marco.offset_top=16;marco.offset_right=-16;marco.offset_bottom=-16
	var centro := CenterContainer.new()
	centro.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	centro.size_flags_vertical=Control.SIZE_EXPAND_FILL
	marco.add_child(centro)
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
	var cabecera := HBoxContainer.new()
	columna.add_child(cabecera)
	var titulo := Label.new()
	titulo.text = "Inventario y equipo"
	titulo.add_theme_font_size_override("font_size", 26)
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cabecera.add_child(titulo)
	saldo = Label.new()
	saldo.add_theme_font_size_override("font_size",16)
	cabecera.add_child(saldo)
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
	var personaje := HBoxContainer.new()
	personaje.add_theme_constant_override("separation",12)
	izquierda.add_child(personaje)
	retrato = RetratoDeEquipo.new()
	personaje.add_child(retrato)
	var rejilla := VBoxContainer.new()
	rejilla.add_theme_constant_override("separation",4)
	personaje.add_child(rejilla)
	for ranura: String in EquipoJugador.RANURAS:
		var boton := Button.new()
		boton.custom_minimum_size = Vector2(204, 55)
		boton.add_theme_font_size_override("font_size",16)
		boton.toggle_mode = true
		boton.expand_icon = true
		boton.add_theme_constant_override("icon_max_width",32)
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
	bolsa.text = "Piezas que llevás · Elegí una para equipar"
	bolsa.add_theme_font_size_override("font_size",16)
	derecha.add_child(bolsa)
	lista = ItemList.new()
	lista.custom_minimum_size = Vector2(400, 184)
	lista.fixed_icon_size = Vector2i(32,32)
	lista.add_theme_font_size_override("font_size",16)
	lista.item_selected.connect(_seleccionar)
	derecha.add_child(lista)
	equipar = Button.new()
	equipar.text = "Equipar pieza seleccionada"
	equipar.pressed.connect(_equipar)
	derecha.add_child(equipar)
	resumen_equipo = Label.new()
	resumen_equipo.add_theme_font_size_override("font_size",16)
	derecha.add_child(resumen_equipo)
	pista_ranura = Label.new()
	pista_ranura.custom_minimum_size = Vector2(400,64)
	pista_ranura.add_theme_font_size_override("font_size",16)
	pista_ranura.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	derecha.add_child(pista_ranura)
	texto = RichTextLabel.new()
	texto.bbcode_enabled = true
	texto.custom_minimum_size = Vector2(840, 124)
	texto.add_theme_font_size_override("normal_font_size",16)
	equipo.add_child(texto)
	var arsenal := VBoxContainer.new()
	arsenal.name = "Armas"
	secciones.add_child(arsenal)
	var ayuda := Label.new()
	ayuda_armas = ayuda
	ayuda.text = "Clase fija: Guerrero · Aprendé estilos y elegí sus técnicas con un instructor."
	arsenal.add_child(ayuda)
	armas = ItemList.new()
	armas.custom_minimum_size = Vector2(820,190)
	armas.item_selected.connect(_seleccionar_arma)
	arsenal.add_child(armas)
	detalle_arma = Label.new()
	detalle_arma.custom_minimum_size = Vector2(820,100)
	detalle_arma.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	arsenal.add_child(detalle_arma)
	equipar_arma = Button.new()
	equipar_arma.text = "Equipar arma seleccionada"
	equipar_arma.pressed.connect(_equipar_arma)
	arsenal.add_child(equipar_arma)
	pasivas = PanelPasivasGuerrero.new()
	pasivas.name = "Pasivas"
	secciones.add_child(pasivas)
	pasivas.aprendida.connect(func() -> void: actualizar(_jugador))
	consumibles = PanelConsumibles.new()
	consumibles.name = "Consumibles"
	secciones.add_child(consumibles)
	objetos_clave = PanelLlaves.new()
	objetos_clave.name = "Objetos clave"
	secciones.add_child(objetos_clave)
	var panel_posturas := VBoxContainer.new()
	panel_posturas.name = "Posturas"
	secciones.add_child(panel_posturas)
	posturas = OptionButton.new()
	panel_posturas.add_child(posturas)
	posturas.item_selected.connect(_equipar_postura)
	descripcion_postura = Label.new()
	descripcion_postura.custom_minimum_size = Vector2(800, 150)
	descripcion_postura.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel_posturas.add_child(descripcion_postura)
	var desplazamiento := ScrollContainer.new()
	desplazamiento.follow_focus = true
	desplazamiento.name = "Habilidades"
	desplazamiento.custom_minimum_size = Vector2(840,350)
	secciones.add_child(desplazamiento)
	habilidades_muro = PanelHabilidadesMuro.new()
	habilidades_muro.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desplazamiento.add_child(habilidades_muro)
	habilidades_muro.aprendida.connect(func() -> void: actualizar(_jugador))
	var cerrar_boton := Button.new()
	cerrar_boton.text = "Cerrar · I / Esc"
	cerrar_boton.pressed.connect(func() -> void: cerrar.emit())
	columna.add_child(cerrar_boton)
	tipografia.asegurar_legibilidad(self)
	hide()

func actualizar(jugador: Node3D) -> void:
	_jugador = jugador
	saldo.text = "%s: %d"%[jugador.monedero.reglas.nombre_moneda,jugador.monedero.saldo]
	var equipo: EquipoJugador = jugador.equipo
	for ranura: String in ranuras:
		var id: String = str(equipo.equipados.get(ranura, ""))
		ranuras[ranura].text = EquipoJugador.RANURAS[ranura] + "\n" + (equipo.catalogo[id].nombre if not id.is_empty() else "Sin equipar")
		ranuras[ranura].icon = equipo.catalogo[id].icono if not id.is_empty() else null
		ranuras[ranura].set_pressed_no_signal(ranura == _ranura)
		ranuras[ranura].tooltip_text = ("%s · Equipada · Defensa +%d"%[equipo.catalogo[id].nombre,equipo.catalogo[id].defensa]) if not id.is_empty() else "Ranura vacía · Seleccioná una pieza que lleves."
	lista.clear()
	for id: String in equipo.propiedad:
		var pieza: PiezaArmadura = equipo.catalogo[id]
		lista.add_item("%s%s" % [pieza.nombre, " · Equipada" if id in equipo.equipados.values() else " ×%d"%int(equipo.propiedad[id])],pieza.icono)
		var indice := lista.item_count - 1
		lista.set_item_metadata(indice, id)
		lista.set_item_tooltip(indice,"%s · Defensa +%d\n%s\n%s"%[EquipoJugador.RANURAS[pieza.ranura],pieza.defensa,pieza.descripcion,pieza.obtencion])
		if id == _id_elegido:
			lista.select(indice)
	resumen_equipo.text = "Ranuras ocupadas: %d / %d · Defensa +%d"%[equipo.equipados.size(),EquipoJugador.RANURAS.size(),equipo.defensa_total()]
	retrato.actualizar(jugador)
	var estilo: EstiloDelGuerrero = jugador.estilo_de_pelea
	var con_hitos := estilo is EstiloConHitos
	secciones.set_tab_hidden(2,con_hitos)
	secciones.set_tab_hidden(5,con_hitos)
	secciones.set_tab_hidden(6,false)
	ayuda_armas.text = "Clase fija: %s · %s" % [estilo.clase,(estilo.nombre_de_arma(estilo.arma)+". Técnicas en Habilidades.") if con_hitos else "Aprendé estilos y elegí sus técnicas con un instructor."]
	posturas.clear()
	for id: String in estilo.posturas_disponibles(jugador.nivel_de_prueba):
		posturas.add_item(EstiloDelGuerrero.POSTURAS[id].nombre)
		posturas.set_item_metadata(posturas.item_count - 1, id)
		if id == estilo.postura_equipada(jugador.nivel_de_prueba): posturas.select(posturas.item_count - 1)
	posturas.disabled = posturas.item_count < 2
	descripcion_postura.text = preload("res://nucleo/combate/kit_guerrero_prueba.tres").descripcion(estilo.postura_equipada(jugador.nivel_de_prueba)) if posturas.item_count > 0 else "Las posturas se desbloquean a partir del nivel 2."
	var contenido := "[b]%s · Nivel %d · Defensa por armadura +%d[/b]\nEstilo: %s · Arma: %s\n" % [estilo.clase,jugador.nivel_de_prueba, equipo.defensa_total(), estilo.nombre_estilo(), estilo.nombre_de_arma(estilo.arma)]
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
	habilidades_muro.actualizar(jugador)
	if not con_hitos:pasivas.actualizar(jugador)
	secciones.set_tab_title(2,"Pasivas · Elegir" if estilo.tiene_pasiva_pendiente(jugador.nivel_de_prueba) else "Pasivas")
	_actualizar_armas()
	consumibles.actualizar(jugador)
	objetos_clave.actualizar(jugador)
	tipografia.asegurar_legibilidad(self)

func _equipar_postura(indice: int) -> void:
	if _jugador.estilo_de_pelea.equipar_postura(str(posturas.get_item_metadata(indice)), _jugador.nivel_de_prueba):
		get_node("/root/Guardado").solicitar_guardado()
		actualizar(_jugador)

func abrir(jugador: Node3D) -> void:
	consumibles.limpiar_aviso()

	actualizar(jugador)
	secciones.current_tab = 6 if jugador.estilo_de_pelea is EstiloConHitos else 2 if jugador.estilo_de_pelea.tiene_pasiva_pendiente(jugador.nivel_de_prueba) else 0

func _actualizar_armas() -> void:
	var estilo: EstiloDelGuerrero = _jugador.estilo_de_pelea
	if _arma_elegida.is_empty():_arma_elegida = estilo.arma
	armas.clear()
	if not estilo.armas_del_estilo().has(_arma_elegida):_arma_elegida = estilo.arma
	for id: String in estilo.armas_del_estilo():
		var rol: String = estilo.armas_del_estilo()[id]
		var motivo := estilo.motivo_bloqueo(id)
		var estado := "Equipada" if id == estilo.arma else "Disponible" if motivo.is_empty() else "Bloqueada"
		armas.add_item("%s · %s · %s" % [estilo.nombre_de_arma(id),estilo.nombre_de_rol(rol),estado])
		var indice := armas.item_count-1
		armas.set_item_metadata(indice,id)
		armas.set_item_tooltip(indice,motivo if not motivo.is_empty() else "Equipar activa este estilo aprendido. La clase no cambia.")
		if not motivo.is_empty() and id != estilo.arma:armas.set_item_custom_fg_color(indice,Color("a4a7a1"))
		if id == _arma_elegida:armas.select(indice)
	_describir_arma()

func _describir_arma() -> void:
	var estilo: EstiloDelGuerrero = _jugador.estilo_de_pelea
	if not estilo.armas_del_estilo().has(_arma_elegida):return
	var rol: String = estilo.armas_del_estilo()[_arma_elegida]
	var tecnica := estilo.tecnica_de(rol)
	if estilo is EstiloConHitos and tecnica.is_empty():tecnica=estilo.kit.insignia()
	var motivo := estilo.motivo_bloqueo(_arma_elegida)
	detalle_arma.text = "%s · %s\nTécnica: %s\n%s" % [estilo.nombre_de_arma(_arma_elegida),estilo.nombre_de_rol(rol),estilo.nombre_tecnica(tecnica),motivo if not motivo.is_empty() else "Arma de tu clase."]
	equipar_arma.disabled = not motivo.is_empty() or estilo.arma == _arma_elegida
	equipar_arma.tooltip_text = motivo

func _seleccionar_arma(indice: int) -> void:
	_arma_elegida = str(armas.get_item_metadata(indice))
	_describir_arma()

func _equipar_arma() -> void:
	if is_instance_valid(_jugador) and _jugador.equipar_arma(_arma_elegida):
		actualizar(_jugador)

func _actualizar_seleccion() -> void:
	var equipo: EquipoJugador = _jugador.equipo
	retirar.disabled = not equipo.equipados.has(_ranura)
	equipar.disabled = _id_elegido.is_empty() or not equipo.puede_equipar(_id_elegido, _jugador.nivel_de_prueba, _jugador.estilo_de_pelea.clase) or _id_elegido in equipo.equipados.values()
	detalle.text = "Ranura: " + EquipoJugador.RANURAS[_ranura]
	pista_ranura.text = ""
	equipar.tooltip_text = "Seleccioná una pieza de tu inventario."
	if _id_elegido.is_empty():
		for pieza: PiezaArmadura in equipo.catalogo.values():
			if pieza.ranura == _ranura and not pieza.obtencion.is_empty():
				pista_ranura.text = pieza.obtencion
				break
	if equipo.catalogo.has(_id_elegido):
		var pieza: PiezaArmadura = equipo.catalogo[_id_elegido]
		detalle.text = "%s · %s\nDefensa +%d · Nivel requerido %d" % [pieza.nombre, EquipoJugador.RANURAS[pieza.ranura], pieza.defensa, pieza.nivel_minimo]
		pista_ranura.text = pieza.descripcion+"\n"+pieza.obtencion
		var actual: String = str(equipo.equipados.get(pieza.ranura,""))
		if actual == pieza.id:equipar.tooltip_text = "Esta pieza ya está equipada."
		elif not equipo.puede_equipar(pieza.id,_jugador.nivel_de_prueba,_jugador.estilo_de_pelea.clase):equipar.tooltip_text = "No cumplís el nivel o la clase de esta pieza."
		else:
			var antes: int = equipo.catalogo[actual].defensa if not actual.is_empty() else 0
			equipar.tooltip_text = "Defensa total: %d → %d. Reemplaza solo esta ranura."%[equipo.defensa_total(),equipo.defensa_total()-antes+pieza.defensa]

func _elegir_ranura(ranura: String) -> void:
	_ranura = ranura
	_id_elegido = str(_jugador.equipo.equipados.get(ranura, ""))
	if _id_elegido.is_empty():
		for id: String in _jugador.equipo.propiedad:
			if _jugador.equipo.catalogo[id].ranura == ranura:
				_id_elegido = id
				break
	actualizar(_jugador)

func _seleccionar(indice: int) -> void:
	_id_elegido = str(lista.get_item_metadata(indice))
	_ranura = _jugador.equipo.catalogo[_id_elegido].ranura
	for ranura: String in ranuras:ranuras[ranura].set_pressed_no_signal(ranura == _ranura)
	_actualizar_seleccion()

func _equipar() -> void:
	if not is_instance_valid(_jugador) or get_node("/root/Interfaz").combate.visible:
		return
	_jugador.equipo.equipar(_id_elegido, _jugador.nivel_de_prueba, _jugador.estilo_de_pelea.clase)
	actualizar(_jugador)

func _retirar() -> void:
	if not is_instance_valid(_jugador) or get_node("/root/Interfaz").combate.visible:
		return
	_jugador.equipo.retirar(_ranura)
	actualizar(_jugador)
