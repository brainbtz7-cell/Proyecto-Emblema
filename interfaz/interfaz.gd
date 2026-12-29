extends CanvasLayer
## Tipografía del HUD independiente de los temas de diálogo, comercio y menús.
@export var tipografia_hud: Resource=preload("res://interfaz/menu/tipografia_hud.tres")
var _tema_hud: Theme
## Mantiene un solo panel activo y actualiza los atajos según el dispositivo.

signal solicitar_mapa
signal dispositivo_cambiado

## Duración de la entrada de menús, diálogos y mapa, en segundos.
@export_range(0.0, 0.4, 0.01) var duracion_de_entrada := 0.16
## Segundos que se mantiene cada aviso de encargo durante la exploración.
@export_range(2.0, 6.0, 0.1) var duracion_del_aviso := 3.5
## Segundos que queda a la vista el nombre del lugar al entrar.
@export_range(1.0, 6.0, 0.1) var duracion_del_lugar := 2.6

const MARGEN_TRAS_CIERRE := 200
const MARGEN_DEL_GUARDADO := 100.0
const BOTONES_MANDO := {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y",
	JOY_BUTTON_BACK: "Vista", JOY_BUTTON_START: "Menú", JOY_BUTTON_LEFT_STICK: "L3",
}
const NOMBRES_TECLAS := {KEY_ESCAPE: "Esc", KEY_SPACE: "Espacio", KEY_ENTER: "Enter"}

var _narrativos_hud: PanelContainer
var _narrativos_texto: Label
var _companeros_hud: PanelContainer
var _cancion_hud: Label
var _lista_companeros: VBoxContainer
var _firma_companeros := ""
var _retrato_vida: SubViewportContainer
var inventario: InventarioDeExploracion
var tablon: Control
var _pausa_tablon := false
var _raton_tablon := Input.MOUSE_MODE_VISIBLE
var comercio: PanelComercio
var _pausa_comercio := false
var _raton_comercio := Input.MOUSE_MODE_VISIBLE
var _hallazgos_pendientes: Array[Dictionary] = []
var brujula: BrujulaDeExploracion
var _boton_inventario: Button
var _panel_vida: PanelContainer
var _barra_vida: ProgressBar
var _texto_vida: Label
var _panel_experiencia: PanelContainer
var _barra_experiencia: ProgressBar
var _texto_experiencia: Label
var _pausa_inventario := false
var _raton_inventario := Input.MOUSE_MODE_VISIBLE

var con_mando := false
## Mantiene bloqueada la exploración entre los duelos de una misma emboscada.
var en_secuencia := false:
	set(valor):
		en_secuencia = valor
		if is_node_ready(): _actualizar_hud()
## Bloquea las acciones durante el fundido del bote.
var en_travesia := false:
	set(valor):
		en_travesia = valor
		if is_node_ready():
			_actualizar_hud()
var mapa_abierto := false:
	set(valor):
		mapa_abierto = valor
		_actualizar_hud()

var _ultimo_cierre := -100000
var _raton_anterior := Input.MOUSE_MODE_VISIBLE
var _pausado_antes := false
var _en_menu_principal := false
var _avisos_pendientes: Dictionary[Encargo, int] = {}
var _tiempo_del_aviso := 0.0
var _explorando := true
var _tiempo_de_guardado := 0.0
var _error_de_guardado := false
var _ultimo_lugar := ""
var _animacion_del_lugar: Tween

@onready var dialogo: Dialogo = $Dialogo
@onready var combate: CombateDePrueba = $Combate
@onready var _pausa: MenuDePausa = $Pausa
@onready var _aviso: CenterContainer = $Aviso
@onready var _accion: Label = $Aviso/Caja/Fila/Accion
@onready var _tecla_del_aviso: Label = $Aviso/Caja/Fila/Tecla/Texto
@onready var _atajos: HBoxContainer = $Atajos
@onready var _mapa: Button = $Atajos/Mapa
@onready var _diario: Button = $Atajos/Diario
@onready var _boton_pausa: Button = $Atajos/Pausa
@onready var _seguimiento: Seguimiento = $Seguimiento
@onready var _notificacion: PanelContainer = $Notificacion
@onready var _estado_del_aviso: Label = $Notificacion/Columna/Estado
@onready var _titulo_del_aviso: Label = $Notificacion/Columna/Titulo
@onready var _estado_guardado: PanelContainer = $EstadoGuardado
@onready var _texto_guardado: Label = $EstadoGuardado/Texto
@onready var _lugar: Control = $Lugar
@onready var _rotulos: Control = $Rotulos
@onready var _nombre_del_lugar: Label = $Lugar/Columna/Nombre


func _ready() -> void:
	_tema_hud=tipografia_hud.crear_tema(preload("res://interfaz/tema.tres"))
	for control: Control in [_seguimiento,_notificacion,_aviso,_atajos,_estado_guardado,_lugar]:control.theme=_tema_hud
	_crear_hud_nuevo()
	dialogo.visibility_changed.connect(_actualizar_hud)
	combate.visibility_changed.connect(_actualizar_hud)
	_mapa.pressed.connect(_pedir_mapa)
	_diario.pressed.connect(_abrir_pausa.bind(MenuDePausa.DIARIO))
	_boton_pausa.pressed.connect(_abrir_pausa.bind(MenuDePausa.PARTIDA))
	_pausa.volver.connect(_cerrar_pausa)
	_pausa.reiniciar.connect(_reiniciar_partida)
	_pausa.pedir_inventario.connect(_abrir_desde_menu.bind(true))
	_pausa.pedir_mapa.connect(_abrir_desde_menu.bind(false))
	Encargos.hito.connect(_anotar_hito)
	Encargos.nuevas_ofertas.connect(_anotar_ofertas)
	Guardado.resultado.connect(_mostrar_resultado_guardado)
	_estado_guardado.minimum_size_changed.connect(ajustar_alto.bind(_estado_guardado, MARGEN_DEL_GUARDADO).call_deferred)
	_notificacion.minimum_size_changed.connect(ajustar_alto.bind(_notificacion).call_deferred)
	# Conserva el filtrado de los marcos; la fuente dinámica mantiene su suavizado propio.
	for hijo in get_children():
		if hijo is CanvasItem:
			hijo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for control: Control in [_seguimiento,_notificacion,_aviso,_atajos,_estado_guardado,_lugar,_panel_experiencia,_panel_vida,_companeros_hud,_narrativos_hud]:tipografia_hud.asegurar_legibilidad(control)
	_seguimiento.scale=Vector2.ONE*.75
	_texto_experiencia.add_theme_font_size_override("font_size",16)
	brujula.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	_rotulos.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	_mapa.icon = preload("res://interfaz/iconos/mapa.svg")
	_diario.icon = preload("res://interfaz/iconos/diario.svg")
	_boton_pausa.icon = preload("res://interfaz/iconos/pausa.svg")
	_actualizar_atajos()
	_actualizar_hud()


func _input(evento: InputEvent) -> void:
	_detectar_dispositivo(evento)
	if _en_menu_principal or evento.is_echo():
		return
	var diario := evento.is_action_pressed(&"ver_diario")
	var pausa := evento.is_action_pressed(&"pausar")
	var mochila := evento.is_action_pressed(&"ver_inventario")
	if tablon.visible:
		if pausa or evento.is_action_pressed(&"ui_cancel"):
			_cerrar_tablon()
			get_viewport().set_input_as_handled()
		elif evento.is_action_pressed(&"interactuar"):
			get_viewport().set_input_as_handled()
			tablon._activar()
		return
	if comercio.visible:
		if pausa or mochila or evento.is_action_pressed(&"ui_cancel"):
			_cerrar_comercio()
			get_viewport().set_input_as_handled()
		return
	if inventario.visible:
		if mochila or pausa or evento.is_action_pressed(&"ui_cancel"):
			_cerrar_inventario()
			get_viewport().set_input_as_handled()
		return
	if mochila and not ocupada():
		_abrir_inventario()
		get_viewport().set_input_as_handled()
		return
	if _pausa.visible:
		if pausa or evento.is_action_pressed(&"ui_cancel") or (diario and _pausa.pagina == MenuDePausa.DIARIO):
			if not _pausa.cancelar_borrado():
				_cerrar_pausa()
		elif diario:
			_pausa.mostrar_pagina(MenuDePausa.DIARIO)
		else:
			return
		get_viewport().set_input_as_handled()
	elif (pausa or diario) and not ocupada():
		if pausa and evento.is_action_pressed(&"soltar_raton") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			_abrir_pausa(MenuDePausa.DIARIO if diario else MenuDePausa.PARTIDA)
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_actualizar_companeros_hud()
	_actualizar_vida_hud()
	_actualizar_experiencia()
	if not _explorando:
		return
	if not _error_de_guardado:
		_tiempo_de_guardado = maxf(0.0, _tiempo_de_guardado - delta)
	_estado_guardado.visible = _error_de_guardado or _tiempo_de_guardado > 0.0
	_estado_guardado.modulate.a = 1.0 if _error_de_guardado else minf(_tiempo_de_guardado * 3.0, 1.0)
	_tiempo_del_aviso = maxf(0.0, _tiempo_del_aviso - delta)
	if _tiempo_del_aviso <= 0.0 and not _avisos_pendientes.is_empty():
		var encargo: Encargo = _avisos_pendientes.keys()[0]
		var estado: int = _avisos_pendientes[encargo]
		_avisos_pendientes.erase(encargo)
		_titulo_del_aviso.text = encargo.titulo
		_titulo_del_aviso.theme_type_variation = &"EnfasisDeLaVoz" if encargo.de_la_voz else &"Enfasis"
		match estado:
			Encargos.Estado.DISPONIBLE:
				_estado_del_aviso.text = "Nuevo encargo disponible"
				_titulo_del_aviso.text += "\nHablá con " + encargo.entregar_a
			Encargos.Estado.ACTIVO:
				_estado_del_aviso.text = "Encargo aceptado"
			Encargos.Estado.CUMPLIDO:
				_estado_del_aviso.text = "Objetivo cumplido"
			Encargos.Estado.COMPLETADO:
				_estado_del_aviso.text = "Encargo entregado"
		if estado in [Encargos.Estado.DISPONIBLE, Encargos.Estado.ACTIVO] and encargo.clave_de_conteo == &"emboscada_de_junco":
			_titulo_del_aviso.text += "\nDescansá antes de partir: tres enemigos seguidos, sin pausa."
		_tiempo_del_aviso = duracion_del_aviso
		ajustar_alto.call_deferred(_notificacion)
	if _tiempo_del_aviso<=0 and not _hallazgos_pendientes.is_empty():
		var hallazgo: Dictionary = _hallazgos_pendientes.pop_front()
		_titulo_del_aviso.text = hallazgo.titulo
		_titulo_del_aviso.theme_type_variation = &"Enfasis"
		_estado_del_aviso.text = "Añadido al inventario · I → "+str(hallazgo.get("destino","Consumibles")) if not hallazgo.has("detalle") else str(hallazgo.detalle)
		_tiempo_del_aviso = duracion_del_aviso
		ajustar_alto.call_deferred(_notificacion)
	_notificacion.visible = _tiempo_del_aviso > 0.0
	_notificacion.modulate.a = clampf(minf((duracion_del_aviso - _tiempo_del_aviso) * 6.0, _tiempo_del_aviso * 3.0), 0.0, 1.0)


## Evita reutilizar la misma pulsación al volver a explorar.
func ocupada(ignorar_secuencia := false) -> bool:
	var ultimo_cierre := maxi(_ultimo_cierre, maxi(dialogo.cerrado_en, combate.cerrado_en))
	if en_secuencia and not ignorar_secuencia: return true
	return (tablon != null and tablon.visible) or (comercio != null and comercio.visible) or (inventario != null and inventario.visible) or en_travesia or _en_menu_principal or mapa_abierto or _pausa.visible or dialogo.abierto or combate.visible or Time.get_ticks_msec() - ultimo_cierre < MARGEN_TRAS_CIERRE


## Suspende los atajos y el HUD hasta que el menú abra el mundo.
func establecer_en_menu_principal(activo: bool) -> void:
	_en_menu_principal = activo
	_actualizar_hud()


func establecer_mapa_disponible(disponible: bool) -> void:
	_mapa.visible = disponible
	if not disponible:
		establecer_ubicacion("Isla de pruebas", "")


func establecer_ubicacion(nombre: String, primer_paso: String) -> void:
	_seguimiento.establecer_ubicacion(nombre, primer_paso)
	if nombre != _ultimo_lugar:
		_ultimo_lugar = nombre
		_mostrar_lugar(nombre)


# Cartel breve con el nombre del lugar al entrar; después se desvanece.
func _mostrar_lugar(nombre: String) -> void:
	if _animacion_del_lugar and _animacion_del_lugar.is_valid():
		_animacion_del_lugar.kill()
	_nombre_del_lugar.text = nombre
	_lugar.modulate.a = 0.0
	_lugar.visible = _explorando and not nombre.is_empty()
	if not _lugar.visible:
		return
	_animacion_del_lugar = _lugar.create_tween()
	_animacion_del_lugar.tween_property(_lugar, "modulate:a", 1.0, 0.35)
	_animacion_del_lugar.tween_interval(duracion_del_lugar)
	_animacion_del_lugar.tween_property(_lugar, "modulate:a", 0.0, 0.6)
	_animacion_del_lugar.tween_callback(_lugar.hide)


func mostrar_aviso(accion: String) -> void:
	if _accion.text == accion:
		return
	_accion.text = accion
	_aviso.visible = _explorando and not accion.is_empty()


## Etiqueta de la tecla o el botón configurado para una acción.
func tecla(accion: StringName, mando: bool) -> String:
	for evento in InputMap.action_get_events(accion):
		if mando and evento is InputEventJoypadButton:
			return BOTONES_MANDO.get(evento.button_index, "Botón %d" % evento.button_index)
		if not mando and evento is InputEventKey:
			var codigo: Key = evento.physical_keycode if evento.physical_keycode else evento.keycode
			return NOMBRES_TECLAS.get(codigo, OS.get_keycode_string(codigo))
	return "—"


func registrar_cierre() -> void:
	_ultimo_cierre = Time.get_ticks_msec()
	mostrar_aviso("")


func _pedir_mapa() -> void:
	if not ocupada():
		solicitar_mapa.emit()


func _abrir_pausa(pagina: int) -> void:
	if ocupada():
		return
	_raton_anterior = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_pausado_antes = get_tree().paused
	get_tree().paused = true
	_pausa.show()
	animar_entrada(_pausa)
	_pausa.mostrar_pagina(pagina)
	_actualizar_hud()


func _cerrar_pausa() -> void:
	_pausa.hide()
	get_tree().paused = _pausado_antes
	Input.mouse_mode = _raton_anterior
	registrar_cierre()
	_actualizar_hud()


func _abrir_desde_menu(mochila: bool) -> void:
	_pausa.hide()
	get_tree().paused=_pausado_antes
	Input.mouse_mode=_raton_anterior
	_actualizar_hud()
	# Es un cambio de panel, sin el bloqueo breve que evita reinteractuar al cerrar.
	if mochila:_abrir_inventario()
	else:_pedir_mapa()


func _anotar_hito(encargo: Encargo, estado: int) -> void:
	_avisos_pendientes[encargo] = estado

func _anotar_ofertas(ofertas: Array[Encargo]) -> void:
	for oferta in ofertas:
		if not oferta.oculto_hasta_iniciar and not oferta.inicio_en_evento and Encargos.puede_aceptar(oferta):_avisos_pendientes[oferta] = Encargos.Estado.DISPONIBLE


func _actualizar_hud() -> void:
	_explorando = not ((tablon != null and tablon.visible) or (comercio != null and comercio.visible) or (inventario != null and inventario.visible) or en_travesia or _en_menu_principal or mapa_abierto or _pausa.visible or dialogo.visible or combate.visible)
	_explorando = _explorando and not en_secuencia
	if brujula != null:
		brujula.visible = _explorando
	_atajos.visible = false
	_seguimiento.visible = _explorando
	_aviso.visible = _explorando and not _accion.text.is_empty()
	_notificacion.visible = _explorando and _tiempo_del_aviso > 0.0
	_estado_guardado.visible = _explorando and (_error_de_guardado or _tiempo_de_guardado > 0.0)
	_rotulos.visible = _explorando
	if not _explorando:
		_lugar.hide()


func _actualizar_atajos() -> void:
	_mapa.text = "%s   Mapa" % tecla(&"ver_mapa", con_mando)
	_diario.text = "%s   Diario" % tecla(&"ver_diario", con_mando)
	_boton_pausa.text = "%s   Pausa" % tecla(&"pausar", con_mando)
	_tecla_del_aviso.text = tecla(&"interactuar", con_mando)


func _detectar_dispositivo(evento: InputEvent) -> void:
	var mando := con_mando
	if evento is InputEventJoypadButton and evento.pressed:
		mando = true
	elif evento is InputEventJoypadMotion and absf(evento.axis_value) > 0.52:
		mando = true
	elif evento is InputEventKey and evento.pressed or evento is InputEventMouseButton and evento.pressed:
		mando = false
	if con_mando != mando:
		con_mando = mando
		_actualizar_atajos()
		_pausa.actualizar_atajos()
		dispositivo_cambiado.emit()


func _reiniciar_partida() -> void:
	_cerrar_pausa()
	reiniciar_avisos_de_encargos()
	# El autoload conserva la interfaz y la escena repone los valores iniciales.
	get_tree().reload_current_scene()


## Transición breve que no retrasa las entradas ni cambia el tamaño del panel.
func animar_entrada(panel: CanvasItem) -> void:
	var anterior: Tween
	if panel.has_meta(&"entrada_de_interfaz"):
		anterior = panel.get_meta(&"entrada_de_interfaz")
	if anterior and anterior.is_valid():
		anterior.kill()
	panel.modulate.a = 0.0
	var entrada := panel.create_tween()
	panel.set_meta(&"entrada_de_interfaz", entrada)
	entrada.tween_property(panel, "modulate:a", 1.0, duracion_de_entrada).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


## Mantiene el ancho. En cajas ancladas abajo, vuelve a fijar el borde inferior.
func ajustar_alto(panel: Control, margen_inferior := -1.0) -> void:
	var alto := panel.get_combined_minimum_size().y
	if margen_inferior >= 0.0:
		panel.offset_bottom = -margen_inferior
		panel.offset_top = -margen_inferior - alto
	else:
		panel.size.y = alto


func _mostrar_resultado_guardado(correcto: bool, mensaje: String) -> void:
	_error_de_guardado = not correcto
	_tiempo_de_guardado = 3.0
	_texto_guardado.text = ("✓  " if correcto else "!  ") + mensaje
	_texto_guardado.theme_type_variation = &"Confirmado" if correcto else &"Advertencia"
	_estado_guardado.visible = _explorando
	ajustar_alto.call_deferred(_estado_guardado, MARGEN_DEL_GUARDADO)


func _crear_hud_nuevo() -> void:
	_notificacion.offset_top = 244
	_notificacion.offset_bottom = 244
	brujula = BrujulaDeExploracion.new()
	brujula.theme=_tema_hud
	add_child(brujula)
	brujula.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	brujula.offset_left = -232
	brujula.offset_right = -20
	brujula.offset_top = 16
	brujula.offset_bottom = 228
	_panel_experiencia = PanelContainer.new()
	_panel_experiencia.theme = _tema_hud
	_panel_experiencia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel_experiencia)
	_panel_experiencia.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_panel_experiencia.offset_left = -140
	_panel_experiencia.offset_right = 140
	_panel_experiencia.offset_top = 4
	_panel_experiencia.offset_bottom = 38
	var columna := VBoxContainer.new()
	columna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	columna.add_theme_constant_override("separation", 2)
	_panel_experiencia.add_child(columna)
	_texto_experiencia = Label.new()
	_texto_experiencia.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto_experiencia.add_theme_font_size_override("font_size",tipografia_hud.secundario)
	_texto_experiencia.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_texto_experiencia.custom_minimum_size.x=236
	columna.add_child(_texto_experiencia)
	_barra_experiencia = ProgressBar.new()
	_barra_experiencia.show_percentage = false
	_barra_experiencia.custom_minimum_size = Vector2(236, 5)
	_barra_experiencia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	columna.add_child(_barra_experiencia)
	_panel_experiencia.minimum_size_changed.connect(ajustar_alto.bind(_panel_experiencia).call_deferred)
	_panel_experiencia.resized.connect(_acomodar_cartel_bajo_experiencia.call_deferred)
	_panel_experiencia.visibility_changed.connect(_acomodar_cartel_bajo_experiencia.call_deferred)
	inventario = InventarioDeExploracion.new()
	inventario.theme = preload("res://interfaz/tema.tres")
	add_child(inventario)
	inventario.cerrar.connect(_cerrar_inventario)
	comercio = PanelComercio.new()
	comercio.theme = preload("res://interfaz/tema.tres")
	add_child(comercio)
	comercio.cerrar.connect(_cerrar_comercio)
	tablon = preload("res://interfaz/panel_tablon.gd").new()
	tablon.theme = preload("res://interfaz/tema.tres")
	add_child(tablon)
	tablon.cerrar.connect(_cerrar_tablon)
	_crear_vida_hud()
	_crear_companeros_hud()

func _acomodar_cartel_bajo_experiencia() -> void:
	var arriba:=40.0
	if _panel_experiencia.visible:arriba=maxf(arriba,_panel_experiencia.position.y+_panel_experiencia.size.y+8)
	_lugar.offset_top=arriba
	_lugar.offset_bottom=arriba+60

func _actualizar_experiencia() -> void:
	var jugador := get_tree().get_first_node_in_group("protagonista") as Node3D
	_panel_experiencia.visible = jugador != null and not (_en_menu_principal or mapa_abierto or _pausa.visible or tablon.visible or inventario.visible or comercio.visible or dialogo.visible or en_secuencia or combate.visible)
	if jugador == null:
		return
	var progreso: ProgresoJugador = jugador.progreso
	_barra_experiencia.value = progreso.porcentaje
	_texto_experiencia.text = "Nivel %d · EXP %s %%" % [progreso.nivel, String.num(progreso.porcentaje, 1)] if progreso.nivel < progreso.reglas.nivel_maximo else "Nivel %d · Nivel máximo" % progreso.nivel
	if jugador.estilo_de_pelea.tiene_pasiva_pendiente(progreso.nivel):
		_texto_experiencia.text += " · Elegí pasiva (I)"
	_panel_experiencia.tooltip_text = progreso.ultimo_aviso

func _abrir_inventario() -> void:
	if ocupada():
		return
	var jugador := get_tree().get_first_node_in_group("protagonista") as Node3D
	if jugador == null:
		return
	inventario.abrir(jugador)
	_pausa_inventario = get_tree().paused
	_raton_inventario = Input.mouse_mode
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	inventario.show()
	animar_entrada(inventario)
	_actualizar_hud()

func _cerrar_inventario() -> void:
	inventario.hide()
	get_tree().paused = _pausa_inventario
	Input.mouse_mode = _raton_inventario
	registrar_cierre()
	_actualizar_hud()

func abrir_comercio(mercader: Node3D, jugador: Node3D) -> void:
	if ocupada() or not mercader.accesible(jugador) or not mercader.habilitado():return
	comercio.abrir(mercader,jugador)
	_pausa_comercio = get_tree().paused
	_raton_comercio = Input.mouse_mode
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	comercio.show()
	comercio.move_to_front()
	animar_entrada(comercio)
	_actualizar_hud()

func _cerrar_comercio() -> void:
	if not comercio.visible:return
	comercio.hide()
	comercio.liberar()
	get_tree().paused = _pausa_comercio
	Input.mouse_mode = _raton_comercio
	registrar_cierre()
	_actualizar_hud()


func _crear_vida_hud() -> void:
	_panel_vida = PanelContainer.new()
	_panel_vida.theme = _tema_hud
	_panel_vida.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	_panel_vida.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel_vida)
	_panel_vida.position=Vector2(24,244)
	var fila:=HBoxContainer.new()
	fila.add_theme_constant_override("separation",10)
	_panel_vida.add_child(fila)
	_retrato_vida=preload("res://interfaz/retrato_circular.gd").new()
	fila.add_child(_retrato_vida)
	var columna := VBoxContainer.new()
	columna.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	columna.add_theme_constant_override("separation",5)
	fila.add_child(columna)
	_texto_vida = Label.new()
	_texto_vida.add_theme_font_size_override("font_size",18)
	columna.add_child(_texto_vida)
	_barra_vida = ProgressBar.new()
	_barra_vida.show_percentage = false
	_barra_vida.custom_minimum_size = Vector2(126, 7)
	var relleno := StyleBoxFlat.new()
	relleno.bg_color = Color("b76c50")
	relleno.corner_radius_top_left=3;relleno.corner_radius_top_right=3
	relleno.corner_radius_bottom_left=3;relleno.corner_radius_bottom_right=3
	_barra_vida.add_theme_stylebox_override("fill", relleno)
	columna.add_child(_barra_vida)
	inventario.move_to_front()

func _actualizar_vida_hud() -> void:
	var jugador := get_tree().get_first_node_in_group("protagonista") as Node3D
	_panel_vida.visible = _explorando and jugador != null
	if jugador != null:
		_retrato_vida.actualizar(jugador)
		_barra_vida.max_value = jugador.salud_maxima()
		_barra_vida.value = jugador.pv_actuales
		_texto_vida.text = "%d / %d" % [jugador.pv_actuales, jugador.salud_maxima()]
	elif is_instance_valid(_retrato_vida.modelo):_retrato_vida.limpiar()


## Evita avisos de una sesión anterior al abrir o reiniciar una partida.
func reiniciar_avisos_de_encargos() -> void:
	_avisos_pendientes.clear()
	_hallazgos_pendientes.clear()
	_tiempo_del_aviso = 0
	_notificacion.hide()

func mostrar_hallazgo(nombre: String, cantidad: int, destino := "Consumibles") -> void:
	_hallazgos_pendientes.append({"titulo":"Encontraste %s ×%d"%[nombre,cantidad],"destino":destino})

func mostrar_aviso_contextual(titulo: String, detalle: String) -> void:
	_hallazgos_pendientes.append({"titulo":titulo,"detalle":detalle})

func _crear_companeros_hud() -> void:
	_companeros_hud = PanelContainer.new()
	_companeros_hud.name = "CompanerosHUD"
	_companeros_hud.theme = _tema_hud
	_companeros_hud.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	_companeros_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_companeros_hud)
	_companeros_hud.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_companeros_hud.offset_left = -220
	_companeros_hud.offset_right = -24
	_companeros_hud.offset_top = 244
	_lista_companeros=VBoxContainer.new()
	_lista_companeros.add_theme_constant_override("separation",7)
	_lista_companeros.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_companeros_hud.add_child(_lista_companeros)
	# Conserva el nodo antiguo oculto para referencias de escenas ya cargadas.
	_narrativos_hud=PanelContainer.new()
	_narrativos_hud.name="CompaniaNarrativaHUD"
	add_child(_narrativos_hud)
	_narrativos_hud.hide()
	_companeros_hud.hide()

func _actualizar_companeros_hud() -> void:
	if _companeros_hud==null:return
	var nombres:=PackedStringArray()
	for companero: Node in get_tree().get_nodes_in_group("acompanantes"):
		if companero.get("unido")==true and not "Bardo" in nombres:nombres.append("Bardo")
	for vecino: Node in get_tree().get_nodes_in_group("companeros_narrativos"):
		if vecino.get("unido")==true or vecino.get("acompanando")==true:
			var nombre:=str(vecino.nombre)
			if not nombre in nombres:nombres.append(nombre)
	var firma:="|".join(nombres)
	if firma!=_firma_companeros:
		_firma_companeros=firma
		for hijo: Node in _lista_companeros.get_children():
			_lista_companeros.remove_child(hijo);hijo.queue_free()
		var titulo:=Label.new();titulo.text="Acompañantes"
		titulo.add_theme_font_size_override("font_size",20)
		titulo.add_theme_color_override("font_color",Color("dbcda9"))
		_lista_companeros.add_child(titulo)
		for nombre: String in nombres:
			var fila:=Label.new();fila.text=nombre
			fila.add_theme_font_size_override("font_size",18)
			fila.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			fila.custom_minimum_size.x=196
			fila.mouse_filter=Control.MOUSE_FILTER_IGNORE
			_lista_companeros.add_child(fila)
		for rotulo: Label in _lista_companeros.get_children():
			rotulo.add_theme_color_override("font_shadow_color",Color(0,0,0,.9))
			rotulo.add_theme_constant_override("shadow_offset_y",1)
		_companeros_hud.reset_size()
	var habilitado:=(_explorando or combate.visible) and not (_en_menu_principal or mapa_abierto or _pausa.visible or dialogo.visible or inventario.visible or tablon.visible or comercio.visible)
	_companeros_hud.visible=habilitado and not nombres.is_empty()
	_narrativos_hud.hide()
	var franja:=maxf(244,_seguimiento.position.y+_seguimiento.size.y*.75+16) if _seguimiento.visible else 244.0
	_panel_vida.position.y=franja
	_companeros_hud.position.y=franja
	_notificacion.position.y=franja+(_companeros_hud.size.y+18 if _companeros_hud.visible else 0)

func abrir_tablon(origen: Node3D) -> void:
	if ocupada():return
	_pausa_tablon = get_tree().paused
	_raton_tablon = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	tablon.abrir(origen)
	tablon.move_to_front()
	_actualizar_hud()

func _cerrar_tablon() -> void:
	tablon.hide()
	get_tree().paused = _pausa_tablon
	Input.mouse_mode = _raton_tablon
	registrar_cierre()
	_actualizar_hud()
