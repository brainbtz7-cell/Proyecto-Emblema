extends Control
## Lista completa de publicaciones habilitadas; no concede entregas ajenas al tablón.
signal cerrar
var tablon: Node3D
var lista: ItemList
var detalle: Label
var _detalle_scroll: ScrollContainer
var accion: Button
var _grupo_pendientes: Button
var _grupo_completados: Button
var _mostrar_completados := false
var _publicaciones: Array[Resource] = []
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
	var grupos := HBoxContainer.new()
	columna.add_child(grupos)
	_grupo_pendientes = Button.new()
	_grupo_completados = Button.new()
	for boton: Button in [_grupo_pendientes,_grupo_completados]:
		boton.toggle_mode = true
		grupos.add_child(boton)
	_grupo_pendientes.pressed.connect(mostrar_grupo.bind(false))
	_grupo_completados.pressed.connect(mostrar_grupo.bind(true))
	lista = ItemList.new()
	lista.custom_minimum_size = Vector2(820,190)
	columna.add_child(lista)
	lista.item_selected.connect(_seleccionar)
	var scroll := ScrollContainer.new()
	_detalle_scroll=scroll
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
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
	_mostrar_completados = false
	show()
	actualizar()
	if not _seleccionar_accion(Encargos.Estado.CUMPLIDO,0):
		_seleccionar_accion(Encargos.Estado.DISPONIBLE,0)
	lista.grab_focus()

func actualizar() -> void:
	if not visible or not is_instance_valid(tablon):return
	var todas: Array[Resource]=[]
	todas.append_array(tablon.publicaciones())
	todas.append_array(tablon.cacerias_publicadas())
	_publicaciones.clear()
	var completadas := 0
	for encargo: Resource in todas:
		var completa: bool = Encargos.estado_de(encargo)==Encargos.Estado.COMPLETADO if encargo is Encargo else tablon.progreso_cacerias().completada(str(encargo.clave))
		completadas += int(completa)
		if completa==_mostrar_completados:_publicaciones.append(encargo)
	_grupo_pendientes.text = "Disponibles y en curso (%d)"%(todas.size()-completadas)
	_grupo_completados.text = "Completados (%d)"%completadas
	_grupo_pendientes.set_pressed_no_signal(not _mostrar_completados)
	_grupo_completados.set_pressed_no_signal(_mostrar_completados)
	lista.clear()
	for encargo: Resource in _publicaciones:
		if not encargo is Encargo:
			var c: CaceriasDelExplorador=tablon.progreso_cacerias()
			var etiqueta_caza: String="Completada" if c.completada(str(encargo.clave)) else "En curso" if str(encargo.clave) in c.asignadas else "Hablar con el Maestro de cacerías"
			lista.add_item("%s · %s"%[etiqueta_caza,encargo.titulo])
			continue
		var estado: int = Encargos.estado_de(encargo)
		var etiqueta: String = ["Disponible","En curso","Por entregar","Entregado"][estado]
		if Encargos.consulta_pendiente(encargo):etiqueta="Hablar con %s"%encargo.contacto_previo
		lista.add_item("%s · %s"%[etiqueta,encargo.titulo])
	_seleccion = clampi(_seleccion,0,maxi(0,_publicaciones.size()-1))
	if not _publicaciones.is_empty():lista.select(_seleccion)
	_describir()

func _seleccionar(indice: int) -> void:
	if not lista.is_selected(indice):
		lista.select(indice)
	lista.ensure_current_is_visible()
	_detalle_scroll.scroll_vertical=0
	_seleccion = indice
	_describir()

func _describir() -> void:
	accion.disabled = true
	if _publicaciones.is_empty():
		detalle.text = "Todavía no completaste encargos de este pueblo." if _mostrar_completados else "Todavía no hay anuncios disponibles. Las próximas tandas aparecen al avanzar y entregar los encargos."
		accion.text = "Sin anuncios"
		return
	var encargo := _publicaciones[_seleccion]
	if not encargo is Encargo:
		var c: CaceriasDelExplorador=tablon.progreso_cacerias()
		var jugador:=get_tree().get_first_node_in_group("protagonista")
		detalle.text=str(encargo.titulo)+"\n\nSolicitante: Maestro de cacerías · junto al tablón de Junco.\n\n"+c.resumen_de(encargo,jugador.nivel_de_prueba)
		accion.text="Cacería completada" if c.completada(str(encargo.clave)) else "En curso" if str(encargo.clave) in c.asignadas else "Buscar al Maestro de cacerías"
		accion.disabled=c.completada(str(encargo.clave)) or str(encargo.clave) in c.asignadas
		return
	var estado: int = Encargos.estado_de(encargo)
	detalle.text = encargo.titulo+"\n\nSolicitante: "+encargo.entregar_a+"\nEntrega: "+("tablón del pueblo" if encargo.entrega_en_tablon else encargo.entregar_a)
	if estado==Encargos.Estado.DISPONIBLE:
		var previo: bool = not encargo.contacto_previo.is_empty() and not encargo.contacto_es_parte_del_objetivo
		detalle.text += "\n\n"+("Antes de partir, hablá con %s."%encargo.contacto_previo if previo else encargo.indicacion)+"\n\n"+encargo.oferta
		accion.text = "Hablar con %s"%encargo.contacto_previo if previo else "Aceptar encargo"
		accion.disabled = not _puede_aceptar(encargo)
	elif estado==Encargos.Estado.COMPLETADO:
		detalle.text += "\n\nEntregado. "+encargo.cierre+"\n\n"+encargo.oferta
		accion.text = "Entregado"
	else:
		detalle.text += "\n\n%s · %d/%d\n%s"%[encargo.objetivo,Encargos.avance_de(encargo),encargo.cantidad,Encargos.siguiente_paso(encargo)]+"\n\n"+encargo.oferta
		accion.text = "Entregar en el tablón" if _puede_entregar(encargo) else encargo.texto_de_entrega() if estado==Encargos.Estado.CUMPLIDO else "En curso"
		accion.disabled = not _puede_entregar(encargo)
	if not accion.disabled:
		accion.text = "%s · %s"%[Interfaz.tecla(&"interactuar",Interfaz.con_mando),accion.text]

func _puede_aceptar(encargo: Encargo) -> bool:
	return Encargos.puede_aceptar(encargo) and not encargo.inicio_en_evento and not Encargos.consulta_pendiente(encargo)

func _puede_entregar(encargo: Encargo) -> bool:
	return Encargos.estado_de(encargo)==Encargos.Estado.CUMPLIDO and (encargo.entrega_en_tablon or encargo.entregar_a in ["el tablón","Puerto Junco"])

func _seleccionar_accion(estado: int,inicio: int) -> bool:
	for avance in _publicaciones.size():
		var indice := posmod(inicio+avance,_publicaciones.size())
		var encargo := _publicaciones[indice] as Encargo
		if encargo == null:
			continue
		var disponible := _puede_aceptar(encargo) if estado==Encargos.Estado.DISPONIBLE else _puede_entregar(encargo)
		if disponible:
			_seleccionar(indice)
			return true
	return false

func _activar() -> void:
	if _publicaciones.is_empty() or accion.disabled:return
	var encargo := _publicaciones[_seleccion]
	if not encargo is Encargo:
		cerrar.emit()
		Interfaz.mostrar_aviso_contextual("Maestro de cacerías","Hablá con el Maestro de cacerías, junto al tablón de Junco, para recibir «%s»."%encargo.titulo)
		return
	var indice_anterior := _seleccion
	var aceptando := _puede_aceptar(encargo)
	if aceptando:
		if not encargo.contacto_previo.is_empty() and not encargo.contacto_es_parte_del_objetivo:Encargos.solicitar_contacto(encargo)
		else:Encargos.aceptar(encargo)
	elif _puede_entregar(encargo):Encargos.entregar(encargo)
	else:return
	Guardado.solicitar_guardado()
	actualizar()
	if aceptando:
		_seleccionar_accion(Encargos.Estado.DISPONIBLE,_publicaciones.find(encargo)+1)
	elif not _seleccionar_accion(Encargos.Estado.CUMPLIDO,indice_anterior):
		_seleccionar_accion(Encargos.Estado.DISPONIBLE,indice_anterior)
	lista.grab_focus()

func mostrar_grupo(completados: bool) -> void:
	_mostrar_completados = completados
	_detalle_scroll.scroll_vertical=0
	_seleccion = 0
	actualizar()
