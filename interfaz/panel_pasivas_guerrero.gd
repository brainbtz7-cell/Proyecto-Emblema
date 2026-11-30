class_name PanelPasivasGuerrero
extends VBoxContainer
## Elección de nivel 3. No sustituye ni ocupa una casilla de habilidad activa.
signal aprendida
var configuracion: PasivasGuerrero = preload("res://nucleo/combate/pasivas_guerrero_nivel_3.tres")
var botones: Array[Button] = []
var explicaciones: Array[Label] = []
var confirmar: Button
var cancelar: Button
var estado: Label
var _aviso: Label
var _confirmacion: VBoxContainer
var _jugador: Node3D
var _pendiente := ""
var _estilo_pendiente := ""

func _ready() -> void:
	add_theme_constant_override("separation",12)
	estado = _rotulo(self,"",18)
	_rotulo(self,"Una pasiva del estilo activo, sin ocupar casilla. Se aplica contra Uscita, Escarión, Krabchio y asaltantes Klaimyr. Capitán, sicario y profeta todavía conservan el combate anterior.",16)
	for i in 2:
		var panel := PanelContainer.new()
		add_child(panel)
		var columna := VBoxContainer.new()
		columna.add_theme_constant_override("separation",6)
		panel.add_child(columna)
		explicaciones.append(_rotulo(columna,"",16))
		var boton := preload("res://interfaz/boton_con_ayuda.gd").new()
		boton.custom_minimum_size.y = 36
		boton.pressed.connect(_elegir.bind(i))
		columna.add_child(boton)
		botones.append(boton)
	_confirmacion = VBoxContainer.new()
	add_child(_confirmacion)
	_aviso = _rotulo(_confirmacion,"",16)
	var acciones := HBoxContainer.new()
	_confirmacion.add_child(acciones)
	confirmar = Button.new()
	confirmar.text = "Confirmar elección"
	confirmar.pressed.connect(_confirmar)
	acciones.add_child(confirmar)
	cancelar = Button.new()
	cancelar.text = "Cancelar"
	cancelar.pressed.connect(_cancelar)
	acciones.add_child(cancelar)
	_confirmacion.hide()

func _rotulo(padre: Node, contenido: String, fuente: int) -> Label:
	var rotulo := Label.new()
	rotulo.text = contenido
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rotulo.add_theme_font_size_override("font_size",fuente)
	padre.add_child(rotulo)
	return rotulo

func actualizar(jugador: Node3D) -> void:
	_jugador = jugador
	_cancelar()
	var estilo: EstiloDelGuerrero = jugador.estilo_de_pelea
	var elegida := estilo.pasiva_elegida()
	estado.text = "Guerrero · %s · Nivel %d\n%s" % [EstiloDelGuerrero.ESTILOS[estilo.estilo],jugador.nivel_de_prueba,
		("Pasiva aprendida: " + str(PasivasGuerrero.NOMBRES[elegida])) if not elegida.is_empty() else ("Elegí una pasiva" if jugador.nivel_de_prueba >= 3 else "Se desbloquea en nivel 3")]
	for i in 2:
		var id: String = PasivasGuerrero.ALTERNATIVAS[estilo.estilo][i]
		explicaciones[i].text = str(PasivasGuerrero.NOMBRES[id]) + "\n" + configuracion.descripcion(id)
		botones[i].text = ("Aprendida · " if id == elegida else "Elegir · ") + str(PasivasGuerrero.NOMBRES[id])
		botones[i].tooltip_text = configuracion.descripcion(id)
		botones[i].disabled = jugador.nivel_de_prueba < 3 or not elegida.is_empty()

func _elegir(indice: int) -> void:
	if not is_instance_valid(_jugador) or botones[indice].disabled:
		return
	_estilo_pendiente = _jugador.estilo_de_pelea.estilo
	_pendiente = str(PasivasGuerrero.ALTERNATIVAS[_estilo_pendiente][indice])
	_aviso.text = "¿Aprender %s? La elección se guardará para este estilo. No podrás sustituirla en esta versión." % PasivasGuerrero.NOMBRES[_pendiente]
	_confirmacion.show()
	cancelar.grab_focus()

func _confirmar() -> void:
	if not is_visible_in_tree() or not is_instance_valid(_jugador) or _pendiente.is_empty():
		return
	if _estilo_pendiente == _jugador.estilo_de_pelea.estilo and _jugador.elegir_pasiva(_pendiente):
		actualizar(_jugador)
		aprendida.emit()
	else:
		actualizar(_jugador)

func _cancelar() -> void:
	_pendiente = ""
	_estilo_pendiente = ""
	_confirmacion.hide()
