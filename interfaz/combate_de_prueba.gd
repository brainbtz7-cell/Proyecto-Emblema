class_name CombateDePrueba
extends Control
## Presenta los encuentros con ficha en v2 y conserva el adaptador para rivales pendientes.

signal terminado(victoria: bool)

## Convenciones de prueba y datos del duelo, sin alterar el Documento Maestro.
@export var reglas: ReglasDeCombate = preload("res://nucleo/combate/reglas_especialista.tres")
## Duración de lectura entre resultados, independiente del motor.
@export var pausa_de_resultado := .65
## Breve lectura de victoria antes del retorno automático; no requiere confirmación.
@export_range(0.0, 3.0, .05) var pausa_de_victoria := .45
## Aspecto y respuesta animada, independientes de los turnos.
@export var piel: PielDeCombate = preload("res://interfaz/piel_salbruma.tres")

var _usando_legado := false
var _premio: Dictionary = {}
var _victoria_registrada := false
var _retorno_pendiente := false
var _encuentro := 0

var cerrado_en := -100000
var motor: MotorDeCombate
var arena: ArenaDeCombate
var _legado: Control
var _jugador_explorando: Node3D
var _raton_anterior := Input.MOUSE_MODE_VISIBLE
var _ocupado := false
var _ciclo: Label
var _despejar: Button
var _anclaje: Button
var _obstaculo_visual: Node3D
var _cerrando := false
var _titulo: Label
var _lugar: Label
var _postura: Label
var _resultado: Label
var _estado_propio: Label
var _estado_rival: Label
var _identidad: Label
var _pv_propio: Label
var _pv_rival: Label
var _barra_propia: ProgressBar
var _barra_rival: ProgressBar
var _atacar: Button
var _guardia: Button
var _retirada: Button
var _permite_retirada := false
var _habilidades: Array[Button] = []
var _volver: Button
var _reintentar: Button
var _ficha: PopupPanel
var _texto_ficha: RichTextLabel
var _ficha_propia := true
var _pestana := 0
var _gestos: GestosDeCombate
var _controles: Control
var _animador: AnimadorDeHud
var _ultimo_resultado := ""
var _preparadas_antes: Array[bool] = [false, false, false, false]
var _magia: GestosAsedio
var _costes: PopupPanel
var _opciones_coste: VBoxContainer
var _guardia_duelo: Button
var _gestos_duelista: GestosDuelista
var _gestos_domador: GestosDomador
var _gestos_cazador: Node
var _acciones_hud: HBoxContainer
var _espacio_basicas: CenterContainer
var _espacio_habilidades: CenterContainer
var _espacio_ficha: CenterContainer
var _boton_ficha: Button
var _filas_habilidades: Array[HBoxContainer] = []
var _banda_hud: Panel
var _resumen_hud: Control
var _jugador_hud: Control
var _rival_hud: Control
var _turno_hud: Control
var _extras_hud: VBoxContainer
var _aviso_accion: Label
var _tiempo_aviso: Tween
var _grano: ShaderMaterial
var _lugar_de_piel := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = piel.tema(preload("res://interfaz/tema.tres"))
	_animador = AnimadorDeHud.new()
	_animador.piel = piel
	add_child(_animador)
	arena = get_node("Arena")
	arena.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_gestos = GestosDeCombate.new()
	arena.escenario.add_child(_gestos)
	_construir_hud()
	hide()

func _caja(padre: Node, posicion: Vector2, tamano: Vector2, ancla: Vector2) -> VBoxContainer:
	var panel := PanelContainer.new()
	padre.add_child(panel)
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	panel.anchor_left = ancla.x
	panel.anchor_right = ancla.x
	panel.anchor_top = ancla.y
	panel.anchor_bottom = ancla.y
	panel.offset_left = posicion.x
	panel.offset_top = posicion.y
	panel.offset_right = posicion.x + tamano.x
	panel.offset_bottom = posicion.y + tamano.y
	panel.custom_minimum_size = tamano
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 4)
	panel.add_child(columna)
	return columna

func _etiqueta(padre: Node, texto: String, fuente := 17) -> Label:
	var etiqueta := Label.new()
	etiqueta.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	etiqueta.text = texto
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta.add_theme_font_size_override("font_size",maxi(piel.tipografia.secundario,fuente))
	padre.add_child(etiqueta)
	return etiqueta

func _boton(padre: Node, texto: String, accion: Callable, tamano: Vector2) -> Button:
	var boton := preload("res://interfaz/boton_con_ayuda.gd").new()
	boton.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	boton.text = texto
	boton.custom_minimum_size = tamano
	padre.add_child(boton)
	boton.add_theme_font_size_override("font_size",piel.tipografia.opciones)
	boton.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	boton.mouse_entered.connect(_animador.pulso.bind(boton, Color("fff0c2")))
	boton.focus_entered.connect(_animador.pulso.bind(boton, Color("fff0c2")))
	boton.button_down.connect(_animador.pulso.bind(boton, Color("c6d69a")))
	boton.pressed.connect(accion)
	return boton

func _construir_hud() -> void:
	_gestos_cazador=load("res://efectos/gestos_cazador.gd").new()
	add_child(_gestos_cazador)
	_gestos_domador=GestosDomador.new()
	add_child(_gestos_domador)
	_gestos_duelista=GestosDuelista.new()
	add_child(_gestos_duelista)
	_magia=GestosAsedio.new()
	add_child(_magia)
	_costes=PopupPanel.new()
	add_child(_costes)
	_opciones_coste=VBoxContainer.new()
	_costes.add_child(_opciones_coste)
	_controles = Control.new()
	add_child(_controles)
	_controles.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_controles.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var banda := Panel.new()
	_banda_hud=banda
	_controles.add_child(banda)
	banda.anchor_top = 1
	banda.anchor_bottom = 1
	banda.anchor_right = 1
	banda.offset_top = -148
	banda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banda.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	var textura := ColorRect.new()
	textura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banda.add_child(textura)
	textura.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_grano = ShaderMaterial.new()
	_grano.shader = preload("res://interfaz/grano_de_combate.gdshader")
	textura.material = _grano
	var turno := _caja(_controles, Vector2(-137, 20), Vector2(274, 58), Vector2(.5,0))
	_turno_hud=turno.get_parent()
	_titulo = _etiqueta(turno, "Turno", 20)
	_lugar = _etiqueta(turno, "", 13)
	_ciclo = _etiqueta(turno,"",12)
	_ciclo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_extras_hud=VBoxContainer.new()
	_extras_hud.add_theme_constant_override("separation",4)
	_extras_hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_controles.add_child(_extras_hud)
	_guardia_duelo=_boton(_extras_hud,"Cambiar guardia",_cambiar_guardia_duelo,Vector2(146,35))
	_despejar=_boton(_extras_hud,"Despejar obstáculo",_accion_contextual.bind(false),Vector2(146,35))
	_anclaje=_boton(_extras_hud,"Retirar el anclaje",_accion_contextual.bind(true),Vector2(146,35))
	_anclaje.tooltip_text = "Retirar el anclaje ocupa tu acción y termina el combate sin matar a Serrabeak."
	_anclaje.add_theme_stylebox_override("normal", piel.estilo(Color("526047")))
	_anclaje.add_theme_stylebox_override("hover", piel.estilo(Color("647356")))
	var enemigo := _caja(_controles, Vector2(-245, 20), Vector2(220, 74), Vector2(1, 0))
	_rival_hud=enemigo.get_parent()
	_rival_hud.gui_input.connect(_tarjeta_rival)
	var cabecera_rival:=HBoxContainer.new()
	enemigo.add_child(cabecera_rival)
	_pv_rival = _etiqueta(cabecera_rival, "", 18)
	_pv_rival.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_pv_rival.custom_minimum_size.x=110
	_pv_rival.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var inspeccion := _boton(cabecera_rival, "i", _abrir_ficha.bind(false), Vector2(34, 34))
	inspeccion.autowrap_mode=TextServer.AUTOWRAP_OFF
	inspeccion.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
	inspeccion.tooltip_text = "Inspeccionar rival · clic derecho o I"
	_barra_rival = ProgressBar.new()
	_barra_rival.show_percentage = false
	_barra_rival.custom_minimum_size.y = 8
	enemigo.add_child(_barra_rival)
	_estado_rival = _etiqueta(enemigo, "", 11)
	_estado_rival.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var jugador := _caja(_controles, Vector2(18, -122), Vector2(194, 104), Vector2(0, 1))
	_jugador_hud=jugador.get_parent()
	_jugador_hud.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_identidad = _etiqueta(jugador, "", 19)
	_identidad.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_pv_propio = _etiqueta(jugador, "", 17)
	_barra_propia = ProgressBar.new()
	_barra_propia.show_percentage = false
	_barra_propia.custom_minimum_size.y = 8
	jugador.add_child(_barra_propia)
	_postura = _etiqueta(jugador, "", 13)
	_postura.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_estado_propio = _etiqueta(jugador, "", 11)
	_estado_propio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var acciones := HBoxContainer.new()
	_acciones_hud = acciones
	_controles.add_child(acciones)
	acciones.anchor_top = 1
	acciones.anchor_bottom = 1
	acciones.anchor_right = 1
	acciones.add_theme_constant_override("separation", 12)
	acciones.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_espacio_basicas = CenterContainer.new()
	acciones.add_child(_espacio_basicas)
	var basicas := HBoxContainer.new()
	basicas.add_theme_constant_override("separation", 8)
	_espacio_basicas.add_child(basicas)
	_atacar = _boton(basicas, "Atacar", _accion.bind("atacar"), Vector2(92, 54))
	_guardia = _boton(basicas, "Defender", _accion.bind("guardia"), Vector2(92, 54))
	_atacar.autowrap_mode = TextServer.AUTOWRAP_OFF
	_guardia.autowrap_mode = TextServer.AUTOWRAP_OFF
	_espacio_habilidades = CenterContainer.new()
	_espacio_habilidades.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	acciones.add_child(_espacio_habilidades)
	var habilidades := VBoxContainer.new()
	habilidades.add_theme_constant_override("separation", 8)
	_espacio_habilidades.add_child(habilidades)
	for i in 2:
		var fila := HBoxContainer.new()
		fila.alignment = BoxContainer.ALIGNMENT_CENTER
		fila.add_theme_constant_override("separation", 8)
		habilidades.add_child(fila)
		_filas_habilidades.append(fila)
		for j in 2:
			var boton := _boton(fila, "", _preparar.bind(i * 2 + j + 1), Vector2(146, 44))
			boton.add_theme_font_size_override("font_size", piel.tipografia.secundario)
			_habilidades.append(boton)
	_espacio_ficha = CenterContainer.new()
	acciones.add_child(_espacio_ficha)
	_boton_ficha = _boton(_espacio_ficha, "Ficha", _abrir_ficha.bind(true), Vector2(146, 35))
	_retirada = _boton(_extras_hud, "Retirarse", _retirarse, Vector2(146,35))
	_retirada.tooltip_text = "Abandonar el encuentro conservando los PV restantes, sin EXP ni avance de encargos."
	var resumen := _caja(_controles, Vector2(-224, -136), Vector2(448, 35), Vector2(.5, 1))
	_resumen_hud=resumen.get_parent()
	_resumen_hud.grow_vertical=Control.GROW_DIRECTION_BEGIN
	_resultado = _etiqueta(resumen, "", 15)
	_resultado.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_resultado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso_accion = _etiqueta(resumen,"",17)
	_aviso_accion.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_aviso_accion.add_theme_color_override("font_color",Color("ffe2a4"))
	_aviso_accion.hide()
	var finales := HBoxContainer.new()
	_controles.add_child(finales)
	finales.anchor_left = .5
	finales.anchor_right = .5
	finales.anchor_top = .55
	finales.anchor_bottom = .55
	finales.offset_left = -150
	_reintentar = _boton(finales, "Reintentar", _reiniciar, Vector2(145, 42))
	_volver = _boton(finales, "Volver al sendero", _cerrar, Vector2(170, 42))
	_ficha = PopupPanel.new()
	add_child(_ficha)
	_ficha.theme=theme
	var contenido := VBoxContainer.new()
	_ficha.add_child(contenido)
	var pestanas := HBoxContainer.new()
	contenido.add_child(pestanas)
	for i in 3:
		_boton(pestanas, ["Estadísticas", "Equipo", "Pasivas"][i], _cambiar_pestana.bind(i), Vector2(120, 35))
	_texto_ficha = RichTextLabel.new()
	_texto_ficha.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	_texto_ficha.custom_minimum_size = Vector2(480, 350)
	_texto_ficha.bbcode_enabled = true
	contenido.add_child(_texto_ficha)
	_boton(contenido, "Cerrar", _ficha.hide, Vector2(100, 38))
	acciones.minimum_size_changed.connect(_ajustar_frente_de_acciones.call_deferred)
	_extras_hud.minimum_size_changed.connect(_ajustar_frente_de_acciones.call_deferred)
	resized.connect(_ajustar_frente_de_acciones.call_deferred)
	_ajustar_frente_de_acciones.call_deferred()

func _ajustar_frente_de_acciones() -> void:
	var estrecho := size.x < 950.0
	var margen_izquierdo := 18.0 if estrecho else 230.0
	var margen_derecho := 18.0 if estrecho else 22.0
	var ancho_ficha := 98.0 if estrecho else 146.0
	var ancho_boton := 88.0 if estrecho else 106.0
	_atacar.custom_minimum_size.x = ancho_boton
	_guardia.custom_minimum_size.x = ancho_boton
	_boton_ficha.custom_minimum_size.x = ancho_ficha
	for boton in _habilidades:
		boton.custom_minimum_size.x = 110.0 if estrecho else 146.0
	_espacio_ficha.custom_minimum_size.x = ancho_ficha + (8.0 if estrecho else 24.0)
	var disponible := size.x - margen_izquierdo - margen_derecho - _espacio_ficha.custom_minimum_size.x
	_espacio_basicas.custom_minimum_size.x = maxf(2.0 * ancho_boton + 8.0, disponible * .31)
	var alto := maxf(_acciones_hud.get_combined_minimum_size().y, 100.0)
	var margen_inferior := 18.0
	if estrecho:
		_jugador_hud.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_jugador_hud.custom_minimum_size.x=166
		_jugador_hud.grow_vertical=Control.GROW_DIRECTION_END
		_jugador_hud.offset_left=18
		_jugador_hud.offset_right=184
		_jugador_hud.offset_top=18
		_jugador_hud.offset_bottom=122
		_turno_hud.custom_minimum_size.x=162
		_turno_hud.offset_left=-81
		_turno_hud.offset_right=81
		_rival_hud.custom_minimum_size.x=170
		_rival_hud.offset_left=-188
		_rival_hud.offset_right=-18
	else:
		_jugador_hud.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		_jugador_hud.custom_minimum_size.x=194
		_jugador_hud.grow_vertical=Control.GROW_DIRECTION_BEGIN
		_jugador_hud.offset_left=18
		_jugador_hud.offset_right=212
		_jugador_hud.offset_top=-122
		_jugador_hud.offset_bottom=-18
		_turno_hud.custom_minimum_size.x=274
		_turno_hud.offset_left=-137
		_turno_hud.offset_right=137
		_rival_hud.custom_minimum_size.x=220
		_rival_hud.offset_left=-245
		_rival_hud.offset_right=-25
	var extra := _extras_hud.get_combined_minimum_size()
	_extras_hud.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_extras_hud.position = Vector2(size.x - extra.x - margen_derecho, size.y - margen_inferior - alto - 8.0 - extra.y)
	_extras_hud.size = extra
	_acciones_hud.offset_left = margen_izquierdo
	_acciones_hud.offset_right = -margen_derecho
	_acciones_hud.offset_top = -margen_inferior - alto
	_acciones_hud.offset_bottom = -margen_inferior
	_banda_hud.offset_top = -margen_inferior - alto - 12.0
	_resumen_hud.offset_top = -margen_inferior - alto - 58.0
	_resumen_hud.offset_bottom = -margen_inferior - alto - 15.0

func _aplicar_piel(lugar: String) -> void:
	if lugar==_lugar_de_piel:return
	_lugar_de_piel=lugar
	var regional: PielDeCombate = piel.para_lugar(lugar)
	theme=regional.tema(preload("res://interfaz/tema.tres"))
	_ficha.theme=theme
	_animador.piel=regional
	var mineral := PielDeCombate.es_zona_montanosa(lugar)
	var base := regional.panel.darkened(.18) if mineral else regional.panel.lightened(.14)
	base.a=.94
	_grano.set_shader_parameter("base",base)
	_grano.set_shader_parameter("detalle",regional.marco)
	_grano.set_shader_parameter("piedra",1.0 if mineral else 0.0)

func _mostrar_impedimento(texto: String) -> void:
	if _tiempo_aviso and _tiempo_aviso.is_valid():_tiempo_aviso.kill()
	_aviso_accion.text=texto
	_aviso_accion.show()
	_resumen_hud.show()
	_tiempo_aviso=create_tween()
	_tiempo_aviso.tween_interval(2.25)
	_tiempo_aviso.tween_callback(func() -> void:
		_aviso_accion.hide()
		_resumen_hud.visible=_resultado.visible)

func _motivo_habilidad(opcion: Dictionary, casilla: int) -> String:
	var actor:=motor.jugador
	var id: String=opcion.id
	var espera:=actor.espera(casilla)
	if espera>0:return "Se requiere esperar %d turno(s)."%espera
	if actor.domador!=null and id in KitDomador.ORDENES:
		if not actor.datos.get("vinculo_persecucion",false):return "Se requiere el vínculo con tu compañero."
		return "Se requiere Rastreado."
	if id=="contrarreplica":return "Se requiere un Parry exitoso en el turno anterior."
	if id=="cambio_presa":return "Se requiere cambiar de postura este turno."
	if id=="replica_salvaje":return "Se requiere haber recibido daño en el turno anterior."
	if id=="martillo_manada" and actor.unicos_usados.has(id):return "Ya usaste Martillo de Manada en este combate."
	if actor.asedio!=null and actor.asedio.cargas<int(opcion.get("coste_minimo",0)):return "Se requieren %d cargas."%int(opcion.coste_minimo)
	if motor.encuentro!=null and motor.encuentro.obstruye(actor.datos.weapon.get("tipo","")=="magico"):return "Se requiere despejar el obstáculo."
	if opcion.get("actionType","")=="heal" and actor.pv>=int(actor.datos.hpMax):return "Se requiere haber perdido vida."
	return "Esta acción todavía no está disponible."

func iniciar(protagonista: Node3D, rival: Node3D, nombre: String, vida: int, dano: int,
		estilo: ManiobrasDeCombate.Estilo, limite := 0, ficha: FichaRival = null, premio: Dictionary = {}) -> void:
	_usando_legado = estilo != ManiobrasDeCombate.Estilo.USCITA and ficha == null
	_permite_retirada = ficha != null and ficha.permite_retirada and not bool(premio.get("encadenado", false))
	_premio = premio
	_victoria_registrada = false
	_retorno_pendiente = false
	_encuentro += 1
	_cerrando = false
	_animador.limpiar()
	_ultimo_resultado = ""
	_aviso_accion.hide()
	_preparadas_antes = [false, false, false, false]
	_raton_anterior = Input.mouse_mode
	_jugador_explorando = protagonista.get_parent() as Node3D
	if _jugador_explorando != null:
		_jugador_explorando.progreso.ultimo_aviso = ""
	if estilo != ManiobrasDeCombate.Estilo.USCITA and ficha == null:
		# Otros encuentros mantienen sus valores provisionales hasta definir sus fichas v2.
		if _legado == null:
			_legado = load("res://interfaz/combate_legacy.tscn").instantiate()
			_legado.theme=theme
			add_child(_legado)
			_legado.terminado.connect(_cerrar_legado)
			_legado.victoria_confirmada.connect(_al_ganar_legado)
		arena.hide()
		_controles.hide()
		show()
		await _legado.iniciar(protagonista, rival, nombre, vida, dano, estilo, limite)
		return
	arena.show()
	_controles.show()
	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var datos := reglas.leer()
	datos.rules["limiteTurnosPropios"] = limite
	if ficha != null:
		datos.enemy = ficha.crear()
		datos.enemy.species = nombre
	if _jugador_explorando != null:
		datos.player.hpInitial = _jugador_explorando.pv_actuales
		_jugador_explorando.configurar_duelo(datos)
	datos.player["bonos_companero"] = CancionesDelBardo.bonos_en(get_tree())
	motor = ficha.crear_motor(reglas,datos) if ficha!=null and ficha.has_method("crear_motor") else MotorDeCombate.new(reglas, datos)
	arena.presentar(protagonista, rival, str(motor.jugador.datos.weapon.id))
	_actualizar()
	_animador.poner_vida(_barra_propia, motor.jugador.pv, int(motor.jugador.datos.hpMax), true)
	_animador.poner_vida(_barra_rival, motor.rival.pv, int(motor.rival.datos.hpMax), true)
	_animador.aparecer(_controles)
	_empezar_respuesta()

func _actualizar() -> void:
	if motor == null:
		return
	if is_instance_valid(arena.modelo_rival) and arena.modelo_rival.has_method("preparar_postura"):
		arena.modelo_rival.preparar_postura(.30 if motor.rival.concentrado else (-.25 if motor.rival.guardia > 0 else 0.0))
	if motor.fase == MotorDeCombate.Fase.VICTORIA:
		_registrar_victoria()
		_programar_retorno()
	if motor.fase==MotorDeCombate.Fase.DERROTA and _premio.get("retorno_automatico_derrota",false):_programar_retorno()
	var nombres := ["Tu turno", "Turno rival", "Resolviendo", "Victoria", "Derrota"]
	_titulo.text = nombres[motor.fase]
	if motor.fase == MotorDeCombate.Fase.JUGADOR and motor._muro_rival_primero:
		_titulo.text = "Elegí acción · Rival más rápido"
	var limite := int(motor.datos.rules.get("limiteTurnosPropios", 0))
	if limite > 0: _titulo.text += " · %d/%d" % [motor.jugador.turno, limite]
	_lugar.text = arena.entorno.nombre
	_aplicar_piel(_lugar.text)
	_ciclo.visible=motor.encuentro!=null or motor.has_method("resumen_narrativo")
	_despejar.visible=motor.encuentro!=null and motor.encuentro.obstaculo
	_anclaje.visible=motor.puede_retirar_anclaje()
	_despejar.disabled=_ocupado or not motor.puede_despejar()
	_anclaje.disabled=_ocupado or not motor.puede_retirar_anclaje()
	if motor.encuentro!=null:
		_ciclo.text = motor.encuentro.resumen(str(motor.rival.datos.species).get_slice(" · ", 0))
		_actualizar_obstaculo_visual()
	if motor.has_method("resumen_narrativo"):_ciclo.text=motor.resumen_narrativo()
	_postura.visible = not motor.jugador.postura_actual.is_empty()
	_postura.text = str(EstiloDelGuerrero.POSTURAS.get(motor.jugador.postura_actual,{}).get("nombre",""))+" · " + (("Cólera" if motor.jugador.datos.variant == "Bárbaro" else "Maestría") if motor.jugador.turnos_en_postura >= 2 else "Activa")
	_postura.tooltip_text = motor.kit.descripcion(motor.jugador.postura_actual)
	if motor.jugador.domador!=null and not motor.jugador.domador.resumen(motor.jugador).is_empty():
		_postura.visible=true
		_postura.text=motor.jugador.domador.resumen(motor.jugador)
		_postura.tooltip_text=motor.jugador.domador.kit.descripcion("vinculo_persecucion")
	if motor.jugador.cazador!=null:
		_postura.visible=true
		_postura.text=motor.jugador.cazador.resumen(motor.jugador)
		_postura.tooltip_text=motor.jugador.cazador.kit.descripcion("disparo_acecho")
	if motor.jugador.asedio!=null:
		_postura.visible=true
		_postura.text=motor.jugador.asedio.resumen()
		_postura.tooltip_text=motor.jugador.asedio.kit.descripcion("aura_asedio")
		_magia.actualizar_aura(arena.modelo_propio,motor.jugador.asedio.aura,motor.jugador.asedio.cargas)
	if motor.jugador.asesino!=null:
		_postura.visible=true
		_postura.text=motor.jugador.asesino.resumen()
		_postura.tooltip_text=motor.jugador.asesino.kit.descripcion("camuflaje")
	_guardia_duelo.visible=motor.jugador.duelista!=null or (motor.jugador.datos.get("class","")=="Guerrero" and int(motor.jugador.datos.level)>=4)
	if motor.jugador.duelista!=null:
		var duelo:=motor.jugador.duelista
		_postura.visible=true
		_postura.text=duelo.resumen()
		_postura.tooltip_text=duelo.kit.descripcion("parry")
		_guardia_duelo.text="Cambiar a Guardia " + ("cerrada" if duelo.guardia=="apertura" else "de apertura")
		_guardia_duelo.disabled=_ocupado or motor.fase!=MotorDeCombate.Fase.JUGADOR or duelo.cambio_usado
		_guardia_duelo.tooltip_text="Gratis, una vez al inicio de tu turno. Conserva las Lecturas; no consume una acción."
	elif _guardia_duelo.visible:
		_guardia_duelo.text="Cambiar a "+("Buey" if motor.jugador.postura_actual=="escorpion" else "Escorpión")
		_guardia_duelo.disabled=_ocupado or motor.fase!=MotorDeCombate.Fase.JUGADOR or motor.jugador.cambio_postura
		_guardia_duelo.tooltip_text="Gratis, una vez al inicio de tu turno. Reinicia Cólera/Maestría. No ocupa una habilidad activa."
	var nombre_jugador: String=get_tree().root.get_node("Guardado").nombre_protagonista
	_identidad.text=nombre_jugador if not nombre_jugador.is_empty() else "Portavoz"
	var estados_propios := motor.estados(motor.jugador).split(" · ")
	var sin_repetidos := PackedStringArray()
	for texto: String in estados_propios:
		if not texto.is_empty() and (not _postura.visible or not texto in _postura.text.split(" · ")):
			sin_repetidos.append(texto)
	_estado_propio.text = " · ".join(sin_repetidos)
	_estado_rival.text = motor.estados(motor.rival)
	_estado_propio.visible = not _estado_propio.text.is_empty()
	_estado_rival.visible = not _estado_rival.text.is_empty()
	var mensaje:=motor.ultimo_mensaje
	var mensaje_inicial:=motor.historial.is_empty() and (mensaje=="Tu turno" or mensaje.begins_with("Turno de "))
	_resultado.text="" if mensaje_inicial else mensaje
	_resultado.visible=not _resultado.text.is_empty()
	_resumen_hud.visible=_resultado.visible or _aviso_accion.visible
	_mostrar_pv(motor.jugador.pv,motor.rival.pv)
	if _ultimo_resultado != motor.ultimo_mensaje:
		_ultimo_resultado = motor.ultimo_mensaje
		_animador.pulso(_resultado, piel.pergamino)
	_atacar.disabled = _ocupado or motor.fase!=MotorDeCombate.Fase.JUGADOR
	_atacar.self_modulate=Color.WHITE if motor.puede_atacar() else Color(.77,.77,.77,1)
	var rastreo := motor.ataque_es_rastreo()
	_atacar.text = "Rastrear" if rastreo else "Atacar"
	_atacar.tooltip_text = "%s [A]\nProbabilidad de acierto: %.1f %%" % [
		"Rastreo" if rastreo else "Ataque básico", motor.probabilidad_acierto()]
	_guardia.tooltip_text = "Defender [D]"
	if not is_equal_approx(motor.factor_de_ritmo(),1.0):_atacar.tooltip_text+="\nDaño ante este rival ×%.2f"%motor.factor_de_ritmo()
	if motor.jugador.duelista!=null:_atacar.tooltip_text+="\nBásico en esta Guardia: %d %% del daño."%roundi(motor.jugador.duelista.factor_basico()*100)
	if motor.jugador.cazador!=null:_atacar.tooltip_text+="\nDaño directo: %.2f B"%motor.jugador.cazador.factor(motor.jugador,"")
	if motor.jugador.asesino!=null:_atacar.tooltip_text+="\nDaño directo: %.2f B"%motor.jugador.asesino.factor(motor.jugador,motor.rival,"")
	if rastreo:
		_atacar.tooltip_text+="\n"+motor.jugador.domador.kit.descripcion(motor.jugador.domador.kit.insignia())
	elif motor.jugador.domador!=null and motor.jugador.domador.tiene_companero(motor.jugador):
		_atacar.tooltip_text+="\n"+(motor.jugador.domador.kit.descripcion("vinculo_persecucion") if motor.jugador.datos.get("vinculo_persecucion",false) else "El compañero se une al ataque tras completar la cacería del Uscita especial.")
	_guardia.disabled = _ocupado or motor.fase != MotorDeCombate.Fase.JUGADOR
	_retirada.visible = _permite_retirada and not motor.terminado()
	_retirada.disabled = _atacar.disabled
	for i in 4:
		var opcion := motor.jugador.habilidad(i + 1)
		_habilidades[i].visible = not opcion.is_empty()
		var estado := ""
		if motor.jugador.preparados.has(i + 1):
			estado = " · Lista"
		if opcion.get("id")=="aura_asedio" and motor.jugador.asedio.aura:estado=" · Activa"
		if opcion.get("id")=="camuflaje" and motor.jugador.asesino.camuflado:estado=" · Lista"
		_habilidades[i].text = str(opcion.get("label", "Sin equipar")) + estado
		var coste_variable := motor.jugador.asedio!=null and int(opcion.get("coste_maximo",0))>int(opcion.get("coste_minimo",0))
		var disponible := motor.puede_elegir_coste(i+1) if coste_variable else motor.puede_usar(i+1)
		_habilidades[i].disabled = _ocupado or motor.fase!=MotorDeCombate.Fase.JUGADOR or opcion.is_empty()
		_habilidades[i].self_modulate=Color.WHITE if disponible else Color(.77,.77,.77,1)
		var tipo: String = str(opcion.get("actionType", ""))
		_habilidades[i].tooltip_text = str(opcion.get("descripcion", "")) + "\n" + ("Cambio gratuito al inicio del turno" if tipo == "posture" else
			"Refuerzo y ataque en una acción" if opcion.get("ataque_inmediato", false) else "Preparación opcional antes de la acción" if tipo == "preparation" else "Acción principal")
		_habilidades[i].tooltip_text += "\nTecla %d" % (i + 1)
		var probabilidad := motor.probabilidad_acierto(i+1)
		if probabilidad >= 0:
			_habilidades[i].tooltip_text += "\n%s: %.1f %%" % ["Acierto del primer impacto" if opcion.get("id") == "furia_encadenada" else "Probabilidad de acierto",probabilidad]
			if motor.jugador.asesino!=null:_habilidades[i].tooltip_text+="\nDaño directo: %.2f B"%motor.jugador.asesino.factor(motor.jugador,motor.rival,str(opcion.id))
			if motor.jugador.cazador!=null:_habilidades[i].tooltip_text+="\nDaño directo: %.2f B"%motor.jugador.cazador.factor(motor.jugador,str(opcion.id))
		if not is_equal_approx(motor.factor_de_ritmo(),1.0) and (probabilidad>=0 or opcion.get("id")=="aura_asedio"):_habilidades[i].tooltip_text+="\nDaño ante este rival ×%.2f"%motor.factor_de_ritmo()
		var lista := motor.jugador.preparados.has(i + 1)
		if lista and not _preparadas_antes[i]:
			_animador.pulso(_habilidades[i], Color("ffd587"))
		_preparadas_antes[i] = lista
	for i in _filas_habilidades.size():
		_filas_habilidades[i].visible = _habilidades[i * 2].visible or _habilidades[i * 2 + 1].visible
	if _ficha.visible:
		_refrescar_ficha()
	_reintentar.visible = motor.fase == MotorDeCombate.Fase.DERROTA and not _premio.get("retorno_automatico_derrota",false)
	_volver.visible = motor.fase == MotorDeCombate.Fase.DERROTA and not _premio.get("retorno_automatico_derrota",false)

func _preparacion_activa(id: String) -> bool:
	for casilla: int in motor.jugador.preparados:
		if motor.jugador.habilidad(casilla).get("id") == id:
			return true
	return false

func _postura_preparada() -> void:
	var lanza := arena.arma_propia
	if lanza == null:
		return
	var p := ArmaDelGuerrero.Postura
	var insignia := _preparacion_activa("specialist_signature")
	var palanca := _preparacion_activa("punta_palanca")
	var pose := lanza.reposo()
	if motor.jugador.cazador!=null:
		lanza.colocar(p.GUARDIA if motor.jugador.guardia>0 or motor.jugador.cazador.protegido else lanza.reposo(),.17)
		return
	if motor.jugador.asesino!=null:
		lanza.colocar(p.INSIGNIA if motor.jugador.asesino.camuflado else p.GUARDIA if motor.jugador.guardia>0 else lanza.reposo(),.17)
		return
	if motor.jugador.duelista!=null:
		lanza.colocar(p.GUARDIA if motor.jugador.duelista.parry_activo or motor.jugador.duelista.guardia=="cerrada" or motor.jugador.guardia>0 else lanza.reposo(),.17)
		return
	if motor.jugador.muro != null:
		lanza.colocar(p.GUARDIA if motor.jugador.muro.activa or motor.jugador.guardia > 0 else lanza.reposo(),.17)
		return
	if insignia and palanca:
		pose = p.COMBINADA
	elif insignia:
		pose = p.INSIGNIA
	elif palanca:
		pose = p.PALANCA
	if lanza.pesada():
		if _preparacion_activa("rompeguardia") or _preparacion_activa("barbarian_signature"):
			pose = p.ALZAR
		elif motor.jugador.cadena_activa:
			pose = p.GANCHO
	if motor.jugador.postura and pose == lanza.reposo():
		pose = p.ESCORPION
	lanza.colocar(pose, .17)

func _preparar(casilla: int, coste_confirmado := false) -> void:
	if _ocupado or _ficha.visible or _costes.visible or motor == null:
		return
	var opcion := motor.jugador.habilidad(casilla)
	if opcion.is_empty() or motor.fase!=MotorDeCombate.Fase.JUGADOR:return
	if not coste_confirmado and motor.jugador.asedio!=null and int(opcion.get("coste_maximo",0))>int(opcion.get("coste_minimo",0)):
		if motor.puede_elegir_coste(casilla):_abrir_costes(casilla,opcion)
		else:_mostrar_impedimento(_motivo_habilidad(opcion,casilla))
		return
	var cantidad := motor.historial.size()
	if not motor.usar(casilla):
		_mostrar_impedimento(_motivo_habilidad(opcion,casilla))
		return
	_aviso_accion.hide()
	if motor.fase == MotorDeCombate.Fase.JUGADOR:
		_postura_preparada()
		_actualizar()
		if opcion.id=="camuflaje":_animador.pulso(_postura,Color("a3c7bb"))
		return
	_ocupado = true
	if motor.jugador.muro != null or motor.jugador.asedio!=null or motor.jugador.duelista!=null or motor.jugador.asesino!=null or motor.jugador.domador!=null or motor.jugador.cazador!=null or _hay_pasivos(cantidad):
		await _mostrar_eventos_muro(cantidad)
		await _terminar_accion()
		return
	if motor.historial.size() > cantidad:
		var golpe: Dictionary = motor.historial.back()
		var arma := arena.arma_propia
		_titulo.text = "Resolviendo"
		_resultado.text = ""
		_atacar.disabled = true
		_guardia.disabled = true
		for habilidad in _habilidades:
			habilidad.disabled = true
		if arma.pesada():
			var contacto := func() -> void:
				_actualizar()
				_gestos.impacto_del_arma(arena.modelo_propio, arena.modelo_rival, int(golpe.dano))
			await _gestos.corte(arma, arena.modelo_propio, arena.modelo_rival, false, true, contacto)
		else:
			await _gestos.estocada(arma, arena.modelo_propio, arena.modelo_rival, int(golpe.dano), opcion.id == "specialist_signature", opcion.id == "punta_palanca", _actualizar, opcion.id == "contencion")
	else:
		_actualizar()
		if opcion.id == "guardia_asta":
			arena.arma_propia.colocar(ArmaDelGuerrero.Postura.GUARDIA, .20)
		else:
			_animador.pulso(_pv_propio, Color("b8e0a0"))
	await _terminar_accion()


func _accion(accion: String) -> void:
	if _ocupado or _ficha.visible or _costes.visible or motor == null:
		return
	var atacar := accion == "atacar"
	# El motor consume las preparaciones al resolver el intento.
	var insignia := atacar and _preparacion_activa("specialist_signature")
	var palanca := atacar and _preparacion_activa("punta_palanca")
	var cantidad := motor.historial.size()
	var aceptada := motor.atacar() if atacar else motor.cubrirse()
	if not aceptada:
		if motor.fase==MotorDeCombate.Fase.JUGADOR and atacar:
			var bloqueado:=motor.encuentro!=null and motor.encuentro.obstruye(motor.jugador.datos.weapon.get("tipo","")=="magico")
			_mostrar_impedimento("Se requiere despejar el obstáculo." if bloqueado else "Se requiere esperar a que se recupere tu ataque.")
		return
	_aviso_accion.hide()
	_ocupado = true
	if motor.jugador.muro != null or motor.jugador.asedio!=null or motor.jugador.duelista!=null or motor.jugador.asesino!=null or motor.jugador.domador!=null or motor.jugador.cazador!=null or _hay_pasivos(cantidad):
		await _mostrar_eventos_muro(cantidad)
		await _terminar_accion()
		return
	var lanza := arena.arma_propia
	if atacar and lanza != null:
		_titulo.text = "Resolviendo"
		_resultado.text = ""
		_ultimo_resultado = ""
		_atacar.disabled = true
		_guardia.disabled = true
		for habilidad in _habilidades:
			habilidad.disabled = true
		var golpe: Dictionary = motor.historial.back()
		if lanza.pesada():
			var contacto := func() -> void:
				_actualizar()
				_gestos.impacto_del_arma(arena.modelo_propio, arena.modelo_rival, int(golpe.dano))
			await _gestos.corte(lanza, arena.modelo_propio, arena.modelo_rival, false, false, contacto)
		else:
			await _gestos.estocada(lanza, arena.modelo_propio, arena.modelo_rival, int(golpe.dano), insignia, palanca, _actualizar)
	else:
		_actualizar()
		if atacar:
			var golpe: Dictionary = motor.historial.back()
			await _gestos.golpear(arena.modelo_propio, arena.modelo_rival, int(golpe.dano), false, func() -> void: pass)
		elif lanza != null:
			lanza.colocar(ArmaDelGuerrero.Postura.GUARDIA, .16)
		else:
			await _gestos.defender(arena.modelo_propio)
	await _terminar_accion()

func _terminar_accion() -> void:
	await get_tree().create_timer(pausa_de_resultado).timeout
	await _esperar_ficha()
	motor.avanzar()
	_ocupado = false
	_actualizar()
	_empezar_respuesta()

func _empezar_respuesta() -> void:
	if motor.fase != MotorDeCombate.Fase.RIVAL:
		return
	_ocupado = true
	_actualizar()
	await get_tree().create_timer(pausa_de_resultado).timeout
	await _esperar_ficha()
	var golpes_antes := motor.historial.size()
	if not motor.responder():
		_ocupado = false
		_actualizar()
		return
	_actualizar()
	if motor.jugador.muro != null or motor.jugador.asedio!=null or motor.jugador.duelista!=null or motor.jugador.asesino!=null or motor.jugador.domador!=null or motor.jugador.cazador!=null or motor.historial.size()>golpes_antes+1 or _hay_pasivos(golpes_antes):
		await _mostrar_eventos_muro(golpes_antes)
	elif motor.historial.size() > golpes_antes:
		var golpe: Dictionary = motor.historial.back()
		await _gestos.golpear(arena.modelo_rival, arena.modelo_propio, int(golpe.dano), motor.jugador.guardia > 0, func() -> void: pass)
	else:
		await _gestos.alistar(arena.modelo_rival, .30 if motor.rival.concentrado else -.25, "", Color("d6c692"))
	await get_tree().create_timer(pausa_de_resultado).timeout
	await _esperar_ficha()
	motor.avanzar()
	_ocupado = false
	_postura_preparada()
	_actualizar()

func _mostrar_eventos_muro(desde: int) -> void:
	_postura_preparada()
	if desde<motor.historial.size():
		var primero: Dictionary=motor.historial[desde]
		if primero.has("pv_jugador_antes"):_mostrar_pv(int(primero.pv_jugador_antes),int(primero.pv_rival_antes),true)
	for i in range(desde,motor.historial.size()):
		var golpe: Dictionary = motor.historial[i]
		if golpe.get("instancia","")=="pasivos":
			await _mostrar_pasivo(golpe)
			continue
		_titulo.text="Respuesta inmediata" if golpe.get("instancia","")=="respuesta" else "Daños directos"
		if golpe.get("propio",false):
			if motor.jugador.cazador!=null:
				await _gestos_cazador.disparar(arena.arma_propia,arena.modelo_propio,arena.modelo_rival,int(golpe.dano),_gestos)
			elif motor.jugador.domador!=null:
				if golpe.get("tipo","")=="companero":await _gestos_domador.acosar(arena.modelo_propio,arena.modelo_rival,int(golpe.dano),_gestos,arena.companero_domador,str(golpe.get("orden_domador","")))
				else:await _gestos_domador.atacar(arena.arma_propia,arena.modelo_propio,arena.modelo_rival,int(golpe.dano),_gestos)
			elif motor.jugador.duelista!=null or motor.jugador.asesino!=null:
				if golpe.get("tipo","")=="proteccion":
					arena.arma_propia.colocar(ArmaDelGuerrero.Postura.GUARDIA,.17)
					await get_tree().create_timer(.17).timeout
				else:await _gestos_duelista.atacar(arena.arma_propia,arena.modelo_propio,arena.modelo_rival,int(golpe.dano),_gestos)
			elif motor.jugador.asedio!=null:
				await _magia.lanzar(arena.escenario,arena.modelo_propio,arena.modelo_rival,golpe,_gestos,arena.arma_propia)
			elif golpe.get("evento","")=="Respuesta de Buey" and arena.arma_propia!=null:
				await _gestos.estocada(arena.arma_propia,arena.modelo_propio,arena.modelo_rival,int(golpe.dano),false,false,_mostrar_pv_evento.bind(golpe))
			elif motor.jugador.datos.get("class","")=="Guerrero" and arena.arma_propia!=null and not arena.arma_propia.pesada():
				await _gestos.estocada(arena.arma_propia,arena.modelo_propio,arena.modelo_rival,int(golpe.dano),bool(golpe.get("insignia",false)),bool(golpe.get("palanca",false)),_mostrar_pv_evento.bind(golpe))
			elif arena.arma_propia != null and golpe.get("evento","") != "Escudo":
				var contacto := func() -> void:
					_mostrar_pv_evento(golpe)
					_gestos.impacto_del_arma(arena.modelo_propio,arena.modelo_rival,int(golpe.dano))
				await _gestos.corte(arena.arma_propia,arena.modelo_propio,arena.modelo_rival,false,true,contacto)
			else:await _gestos.golpear(arena.modelo_propio,arena.modelo_rival,int(golpe.dano),false,func() -> void: pass)
		else:await _gestos.golpear(arena.modelo_rival,arena.modelo_propio,int(golpe.dano),motor.jugador.guardia>0 or golpe.get("parry_exitoso",false),func() -> void: pass)
		_mostrar_pv_evento(golpe)
	if motor.jugador.duelista!=null or motor.jugador.asesino!=null:_postura_preparada()
	_actualizar()

func _hay_pasivos(desde: int) -> bool:
	for i in range(desde,motor.historial.size()):
		if motor.historial[i].get("instancia","")=="pasivos":return true
	return false

func _mostrar_pv(propia: int,enemiga: int,inmediato := false) -> void:
	_pv_propio.text="Nivel %d · PV %d / %d"%[motor.jugador.datos.level,propia,motor.jugador.datos.hpMax]
	_pv_rival.text="%s · Nivel %d\nPV %d / %d"%[motor.rival.datos.species,motor.rival.datos.level,enemiga,motor.rival.datos.hpMax]
	_animador.poner_vida(_barra_propia,propia,int(motor.jugador.datos.hpMax),inmediato)
	_animador.poner_vida(_barra_rival,enemiga,int(motor.rival.datos.hpMax),inmediato)

func _mostrar_pv_evento(golpe: Dictionary) -> void:
	if golpe.has("pv_jugador"):_mostrar_pv(int(golpe.pv_jugador),int(golpe.pv_rival))

func _mostrar_pasivo(golpe: Dictionary) -> void:
	_titulo.text="Cierre de ronda %d · Daños pasivos"%int(golpe.ronda)
	_resultado.text="%s · %d de daño"%[golpe.evento,golpe.dano]
	_mostrar_pv_evento(golpe)
	var blanco:=arena.modelo_propio if golpe.objetivo=="jugador" else arena.modelo_rival
	await _gestos.dano_pasivo(blanco,int(golpe.dano),str(golpe.evento),str(golpe.tipo))

func _cambiar_guardia_duelo() -> void:
	if _ocupado or motor==null or _ficha.visible or _costes.visible:return
	if motor.jugador.duelista==null:
		if motor.cambiar_postura("buey" if motor.jugador.postura_actual=="escorpion" else "escorpion"):
			_postura_preparada()
			_actualizar()
		return
	var destino:="cerrada" if motor.jugador.duelista.guardia=="apertura" else "apertura"
	if motor.cambiar_guardia_duelo(destino):
		_postura_preparada()
		_actualizar()

func _abrir_costes(casilla: int, opcion: Dictionary) -> void:
	if _ocupado or not motor.puede_elegir_coste(casilla):return
	for hijo in _opciones_coste.get_children():
		_opciones_coste.remove_child(hijo)
		hijo.queue_free()
	var texto:=_etiqueta(_opciones_coste,str(opcion.label)+" · Elegí cuántas cargas gastar",16)
	texto.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	texto.custom_minimum_size=Vector2(450,60)
	for coste in range(int(opcion.coste_minimo),int(opcion.coste_maximo)+1):
		var boton:=Button.new()
		boton.text="%d cargas · %s"%[coste,motor.jugador.asedio.kit.resumen_coste(opcion.id,coste,motor.factor_de_ritmo())]
		boton.tooltip_text=str(opcion.descripcion)
		var probabilidad:=motor.probabilidad_acierto(casilla,coste)
		if probabilidad>=0:boton.tooltip_text+="\nProbabilidad de acierto: %.1f %%"%probabilidad
		var propuesta:=opcion.duplicate()
		propuesta.coste_elegido=coste
		boton.disabled=motor.jugador.espera(casilla)>0 or not motor.jugador.asedio.puede(motor.jugador,propuesta)
		boton.pressed.connect(_elegir_coste.bind(casilla,coste))
		_opciones_coste.add_child(boton)
	var cancelar:=Button.new()
	cancelar.text="Cancelar"
	cancelar.pressed.connect(_costes.hide)
	_opciones_coste.add_child(cancelar)
	_costes.popup_centered(Vector2i(470,240))
	cancelar.grab_focus()

func _elegir_coste(casilla: int, coste: int) -> void:
	if not motor.seleccionar_coste(casilla,coste):return
	_costes.hide()
	_preparar(casilla,true)

func _reiniciar() -> void:
	if _ocupado or motor == null or motor.fase != MotorDeCombate.Fase.DERROTA:
		return
	_gestos.bajar_guardia(arena.modelo_propio)
	_animador.limpiar()
	motor.reiniciar()
	_postura_preparada()
	_actualizar()
	_animador.poner_vida(_barra_propia, motor.jugador.pv, int(motor.jugador.datos.hpMax), true)
	_animador.poner_vida(_barra_rival, motor.rival.pv, int(motor.rival.datos.hpMax), true)
	_empezar_respuesta()

func _cerrar() -> void:
	if _ocupado or _cerrando or motor == null or not motor.terminado():
		return
	_finalizar_encuentro(motor.fase == MotorDeCombate.Fase.VICTORIA, motor.fase == MotorDeCombate.Fase.VICTORIA)

func _retirarse() -> void:
	if not visible or _usando_legado or not _permite_retirada or _ocupado or _cerrando or _ficha.visible or motor == null or motor.fase != MotorDeCombate.Fase.JUGADOR:
		return
	_finalizar_encuentro(false, true)

func _finalizar_encuentro(ganada: bool, conservar_vida: bool) -> void:
	_cerrando = true
	_animador.limpiar()
	if conservar_vida and _jugador_explorando != null:
		_jugador_explorando.pv_actuales = motor.jugador.pv
	if is_instance_valid(_obstaculo_visual):_obstaculo_visual.queue_free()
	_obstaculo_visual=null
	arena.limpiar()
	_ficha.hide()
	cerrado_en = Time.get_ticks_msec()
	hide()
	Input.mouse_mode = _raton_anterior
	terminado.emit(ganada)
	if conservar_vida and not ganada:
		Guardado.solicitar_guardado()

func _cerrar_legado(ganada: bool) -> void:
	if _cerrando:
		return
	_cerrando = true
	if ganada:
		_registrar_victoria()
	cerrado_en = Time.get_ticks_msec()
	hide()
	terminado.emit(ganada)

func _al_ganar_legado() -> void:
	_registrar_victoria()
	_programar_retorno()

func _programar_retorno() -> void:
	if _retorno_pendiente:
		return
	_retorno_pendiente = true
	_ficha.hide()
	var encuentro := _encuentro
	# La victoria puede notificarse al impactar: se deja terminar el gesto del ataque.
	while _ocupado and visible and encuentro == _encuentro:
		await get_tree().process_frame
	await get_tree().create_timer(pausa_de_victoria).timeout
	while _ocupado and visible and encuentro==_encuentro:
		await get_tree().process_frame
	if encuentro != _encuentro or not visible or _cerrando:
		return
	if _usando_legado:
		if _legado.visible and _legado._victoria:
			_legado._cerrar()
	elif motor != null and (motor.fase == MotorDeCombate.Fase.VICTORIA or (motor.fase==MotorDeCombate.Fase.DERROTA and _premio.get("retorno_automatico_derrota",false))):
		if motor.has_method("golpe_final_narrativo"):
			_ocupado=true
			_titulo.text="Último golpe"
			var preparar: Callable=_premio.get("preparar_remate",Callable())
			if preparar.is_valid():await preparar.call(arena)
			if encuentro!=_encuentro or not visible or _cerrando:return
			var golpe_final: Callable=_premio.get("al_impactar_remate",Callable())
			var contacto:=func() -> void:
				motor.call("golpe_final_narrativo")
				_mostrar_pv(0,motor.rival.pv,true)
				if golpe_final.is_valid():golpe_final.call()
			await _gestos.golpear(arena.modelo_rival,arena.modelo_propio,motor.jugador.pv,false,contacto,1.25)
			if encuentro!=_encuentro or not visible or _cerrando:return
			_ocupado=false
		_cerrar()

func _abrir_ficha(propia: bool) -> void:
	if motor == null or motor.terminado():
		return
	_ficha_propia = propia
	_pestana = 0
	_refrescar_ficha()
	_ficha.popup_centered()

func _cambiar_pestana(indice: int) -> void:
	_pestana = indice
	_refrescar_ficha()

func _refrescar_ficha() -> void:
	var actor := motor.jugador if _ficha_propia else motor.rival
	var texto := "[b]%s[/b]\nNivel %d · PV %d / %d\n\n" % [_identidad.text if _ficha_propia else actor.datos.species, actor.datos.level, actor.pv, actor.datos.hpMax]
	if _pestana == 0:
		var atributos: Script=load("res://interfaz/ficha_de_atributos.gd")
		for atributo: String in actor.datos.attributes:
			texto += "[hint=\"%s\"]%s: %d[/hint]\n" % [atributos.descripcion(atributo,actor), atributo.capitalize(), actor.atributo(atributo)]
			for bono: Dictionary in actor.datos.get("permanentBonuses", []):
				if bono.attribute == atributo:
					texto += "  %s: %+d\n" % [bono.get("source",bono.get("id","Bono permanente")), bono.amount]
		texto += "\n[hint=\"%s\"]Ataque[/hint]: %d · atributo %d, arma %d, entrenamiento %d, preparado %d\n" % [atributos.descripcion("ataque",actor),actor.ataque() + actor.preparado("attackBonus"), actor.atributo(actor.datos.offensiveAttribute), actor.datos.weapon.accuracy, actor.entrenamiento(), actor.preparado("attackBonus")]
		texto += "[hint=\"%s\"]Defensa[/hint]: %d · base %d, entrenamiento %d, armadura %d, Guardia %d\n" % [atributos.descripcion("defensa",actor),actor.defensa(), actor.datos.defenseBase, actor.entrenamiento(), actor.armadura(), actor.guardia]
		texto += "[hint=\"%s\"]Iniciativa[/hint]: %d\n"%[atributos.descripcion("iniciativa",actor),actor.iniciativa()]
		if actor.precision_del_encuentro>0:texto += "Precisión ante este rival: +%d\n"%actor.precision_del_encuentro
		if _ficha_propia and not is_equal_approx(motor.factor_de_ritmo(),1.0):texto+="Daño ante este rival ×%.2f\n"%motor.factor_de_ritmo()
		if actor.duelista!=null:texto+="Lecturas: Ataque +%d · Defensa +%d\nBásico en esta Guardia: %d %%\n"%[actor.duelista.bono_ataque(),actor.duelista.bono_defensa(),roundi(actor.duelista.factor_basico()*100)]
		if actor.asesino!=null:texto+="Preparación gratuita: "+actor.asesino.resumen()+"\n"
		if not actor.datos.get("inmunidades",[]).is_empty():texto+="Inmunidades: "+", ".join(actor.datos.inmunidades)+"\n"
		if int(actor.datos.get("defensa_escudo",0))>0:texto += "Escudo: +%d Defensa\n"%int(actor.datos.defensa_escudo)
		var cancion: Dictionary = actor.datos.get("bonos_companero",{})
		if not cancion.is_empty(): texto += "Acompañante: "+CancionesDelBardo.resumen(cancion)+"\n"
		var estados := motor.estados(actor)
		texto += "\nEstados: %s\n" % ("Ninguno" if estados.is_empty() else estados)
		for casilla: int in actor.preparados:
			texto += actor.habilidad(casilla).label + " preparada\n"
	elif _pestana == 1:
		texto += "Arma: %s\n" % actor.datos.weapon.displayName
		for pieza: Dictionary in actor.datos.armor:
			texto += "%s: +%d Defensa\n" % [pieza.displayName, pieza.defense]
		texto += "\nArmadura total: +%d Defensa" % actor.armadura()
	else:
		var pasivas: Array = actor.datos.get("passives", [])
		texto += "Pasivas: ninguna elegida.\n\n" if pasivas.is_empty() else "[b]Pasivas aprendidas[/b]\n"
		for pasiva: Dictionary in pasivas:
			texto += "[b]%s[/b]\n%s\n\n" % [pasiva.label,pasiva.descripcion]
		texto += "[b]Habilidades activas[/b]\n\n"
		for habilidad: Dictionary in actor.datos.abilities:
			var efecto: Dictionary = habilidad.get("nextBasic", {})
			texto += "[b]%s[/b]\n%s\n" % [habilidad.label, habilidad.get("descripcion", "")]
			if not efecto.is_empty():
				texto += "Siguiente básico: +%d Ataque, +%d daño.\n" % [efecto.get("attackBonus", 0), efecto.get("flatDamage", 0)]
			texto += "CD %d · disponible turno propio %d (actual %d)\n\n" % [habilidad.cooldownOwnTurns, int(actor.disponibles.get(int(habilidad.slot), actor.turno)), actor.turno]
	_texto_ficha.text = texto

func _esperar_ficha() -> void:
	while _ficha.visible or _costes.visible:
		await get_tree().process_frame

func _tarjeta_rival(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_RIGHT:
		_abrir_ficha(false)

func _gui_input(evento: InputEvent) -> void:
	if motor == null or not visible or not arena.visible:
		return
	if evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_RIGHT:
		var punto := arena.camara.unproject_position(arena.modelo_rival.global_position + Vector3.UP * .6) * arena.stretch_shrink
		if evento.position.distance_to(punto) < 85:
			_abrir_ficha(false)

func _unhandled_key_input(evento: InputEvent) -> void:
	if not visible or motor == null or _ocupado or _ficha.visible or _costes.visible or evento.is_echo() or _legado != null and _legado.visible:
		return
	if evento.is_action_pressed("combate_atacar"):
		_accion("atacar")
	elif evento.is_action_pressed("combate_defender"):
		_accion("guardia")
	elif evento is InputEventKey and evento.pressed and not evento.ctrl_pressed and not evento.alt_pressed and not evento.meta_pressed:
		var tecla: int = evento.physical_keycode if evento.physical_keycode != 0 else evento.keycode
		if tecla >= KEY_1 and tecla <= KEY_4:
			_preparar(tecla - KEY_1 + 1)
		elif tecla >= KEY_KP_1 and tecla <= KEY_KP_4:
			_preparar(tecla - KEY_KP_1 + 1)
		elif tecla == KEY_I:
			_abrir_ficha(false)
		else:
			return
	else:
		return
	get_viewport().set_input_as_handled()


func _registrar_victoria() -> void:
	if _victoria_registrada or not is_instance_valid(_jugador_explorando):
		return
	_victoria_registrada = true
	if not _usando_legado and motor!=null:
		_jugador_explorando.registrar_victoria_de_caceria(str(motor.rival.datos.species),str(_premio.get("caceria_de_clase","")))
	if _usando_legado:
		_jugador_explorando.pv_actuales = _legado._vida_protagonista
	elif motor != null:
		_jugador_explorando.pv_actuales = motor.jugador.pv
	_jugador_explorando.progreso.por_combate(int(_premio.get("nivel", 1)),
		bool(_premio.get("repetible", true)), bool(_premio.get("anomalo", false)),
		str(_premio.get("clave", "encuentro")), bool(_premio.get("incluido_en_hito", false)))

func _accion_contextual(piedad: bool) -> void:
	if _ocupado or _ficha.visible or _costes.visible or motor==null:return
	if piedad:
		if not motor.puede_retirar_anclaje():return
		_ocupado=true
		motor.retirar_anclaje()
		_actualizar()
		await _gestos.alistar(arena.modelo_propio,0,"Retirar el anclaje",Color("e0d6b8"))
	else:
		if not motor.puede_despejar():return
		_ocupado=true
		motor.despejar_obstaculo()
		_actualizar()
		await _gestos.alistar(arena.modelo_propio,0,"Despejar el paso",Color("d6c692"))
	await _terminar_accion()

func _actualizar_obstaculo_visual() -> void:
	if not is_instance_valid(_obstaculo_visual):
		_obstaculo_visual=Node3D.new()
		_obstaculo_visual.name="ObstaculoDelEncuentro"
		arena.escenario.add_child(_obstaculo_visual)
		var roca := MeshInstance3D.new()
		var malla := PrismMesh.new()
		malla.size=Vector3(1.8,1.5,1.2)
		roca.mesh=malla
		roca.position.y=.75
		var mat := StandardMaterial3D.new()
		mat.albedo_color=Color("838b83")
		roca.material_override=mat
		_obstaculo_visual.add_child(roca)
	var origen: Vector3=arena.modelo_propio.global_position
	var destino: Vector3=arena.modelo_rival.global_position
	_obstaculo_visual.global_position=origen.lerp(destino,.5)
	_obstaculo_visual.visible=motor.encuentro.obstaculo
