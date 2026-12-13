extends Control

const SALBRUMA := "res://mundo/salbruma/salbruma.tscn"
var _selector_clase: OptionButton
var _seleccion: SeleccionDeClase
var _fondo_cueva: TextureRect
var _respuestas: Dictionary = {}

@onready var _inicio: PanelContainer = $Inicio
@onready var _acciones: VBoxContainer = $Inicio/Columna/Acciones
@onready var _continuar: Button = $Inicio/Columna/Acciones/Continuar
@onready var _nueva: Button = $Inicio/Columna/Acciones/Nueva
@onready var _ver_controles: Button = $Inicio/Columna/Acciones/Controles
@onready var _confirmacion: VBoxContainer = $Inicio/Columna/Confirmacion
@onready var _cancelar: Button = $Inicio/Columna/Confirmacion/Cancelar
@onready var _controles: PanelContainer = $Controles
@onready var _volver: Button = $Controles/Columna/Cabecera/Volver
@onready var _estado: Label = $Inicio/Columna/Estado


func _ready() -> void:
	_crear_fondo()
	Interfaz.establecer_en_menu_principal(true)
	tree_exiting.connect(Interfaz.establecer_en_menu_principal.bind(false))
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_continuar.pressed.connect(_cargar_partida)
	_nueva.pressed.connect(_pedir_partida_nueva)
	_seleccion=SeleccionDeClase.new()
	$Inicio/Columna.add_child(_seleccion)
	_selector_clase=_seleccion.clases
	_seleccion.comenzar.connect(_confirmar_seleccion)
	_seleccion.volver.connect(_cancelar_borrado)
	_conectar_respuestas(self)
	resized.connect(_acomodar_menu)
	_acomodar_menu.call_deferred()
	_ver_controles.pressed.connect(_mostrar_controles.bind(true))
	$Inicio/Columna/Acciones/Salir.pressed.connect(get_tree().quit)
	_cancelar.pressed.connect(_cancelar_borrado)
	$Inicio/Columna/Confirmacion/Confirmar.pressed.connect(_empezar_de_nuevo)
	_volver.pressed.connect(_mostrar_controles.bind(false))
	_continuar.disabled = not _hay_partida()
	if _continuar.disabled:
		_nueva.grab_focus()
	else:
		_continuar.grab_focus()
	Interfaz.animar_entrada(_inicio)

func _crear_fondo() -> void:
	_fondo_cueva=load("res://interfaz/menu/fondo_cueva.gd").new()
	_fondo_cueva.name="CuevaDeLaVoz"
	$Fondo.add_child(_fondo_cueva)
	var velo:=ColorRect.new()
	velo.name="VeloDeLectura"
	velo.mouse_filter=Control.MOUSE_FILTER_IGNORE
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var material:=ShaderMaterial.new()
	material.shader=preload("res://interfaz/menu/velo_menu.gdshader")
	velo.material=material
	$Fondo.add_child(velo)

func _acomodar_menu() -> void:
	var margen:=maxf(20,size.x*.045)
	var minimo:=_inicio.get_combined_minimum_size()
	var ancho:=minf(maxf(460,minimo.x),maxf(1,size.x-margen*2))
	var alto:=maxf(350,minimo.y)
	_inicio.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_inicio.size=Vector2(ancho,alto)
	_inicio.position=Vector2(margen,maxf(16,(size.y-alto)*.5)) if size.x>=950 else Vector2(maxf(10,(size.x-ancho)*.5),maxf(10,(size.y-alto)*.5))

func _conectar_respuestas(nodo: Node) -> void:
	for hijo in nodo.get_children():
		if hijo is Button:
			hijo.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
			for senal: String in ["mouse_entered","mouse_exited","focus_entered","focus_exited"]:hijo.connect(senal,_realzar.bind(hijo))
		_conectar_respuestas(hijo)

func _realzar(boton: Button) -> void:
	if _respuestas.has(boton) and is_instance_valid(_respuestas[boton]):_respuestas[boton].kill()
	var color:=Color("bbdbe4") if not boton.disabled and (boton.has_focus() or boton.is_hovered()) else Color.WHITE
	var respuesta:=create_tween()
	_respuestas[boton]=respuesta
	respuesta.tween_property(boton,"self_modulate",color,.16)


func _unhandled_input(evento: InputEvent) -> void:
	if not (evento.is_action_pressed(&"ui_cancel") or evento.is_action_pressed(&"pausar")):
		return
	if _controles.visible:
		_mostrar_controles(false)
	elif _confirmacion.visible:
		_cancelar_borrado()
	elif _seleccion.visible:
		_cancelar_borrado()
	else:
		return
	get_viewport().set_input_as_handled()


func _hay_partida() -> bool:
	return Guardado.automatico and Guardado.hay_partida()


func _cargar_partida() -> void:
	if not _hay_partida():
		_continuar.disabled = true
		_nueva.grab_focus()
		_mostrar_error("Ya no hay una partida guardada.")
		return
	if not Guardado.cargar():
		_mostrar_error(Guardado.ultimo_mensaje)
		return
	_abrir_salbruma()


func _pedir_partida_nueva() -> void:
	_estado.hide()
	_acciones.hide()
	_confirmacion.hide()
	_seleccion.show()
	_selector_clase.grab_focus()
	_acomodar_menu.call_deferred()

func _confirmar_seleccion() -> void:
	if not CatalogoDeClases.valida(_seleccion.clase_elegida(),_seleccion.subclase_elegida()):return
	if _hay_partida():
		_estado.hide()
		_acciones.hide()
		_seleccion.hide()
		_confirmacion.show()
		$Inicio/Columna/Confirmacion/Advertencia.text="¿Empezar como %s · %s? Se reemplazará tu partida actual y su progreso."%[_seleccion.clase_elegida(),_seleccion.subclases.get_item_text(_seleccion.subclases.selected)]
		_cancelar.grab_focus()
		_acomodar_menu.call_deferred()
	else:
		Guardado.reiniciar_progreso()
		_aplicar_clase_nueva()
		_abrir_salbruma()


func _cancelar_borrado() -> void:
	_confirmacion.hide()
	_seleccion.hide()
	_acciones.show()
	_continuar.disabled = not _hay_partida()
	_nueva.grab_focus()
	_acomodar_menu.call_deferred()


func _empezar_de_nuevo() -> void:
	if not Guardado.borrar():
		_cancelar_borrado()
		_mostrar_error(Guardado.ultimo_mensaje)
		return
	_aplicar_clase_nueva()
	_abrir_salbruma()

func _aplicar_clase_nueva() -> void:
	Guardado.clase_inicial = _seleccion.clase_elegida()
	Guardado.subclase_inicial = _seleccion.subclase_elegida()


func _abrir_salbruma() -> void:
	Interfaz.reiniciar_avisos_de_encargos()
	if get_tree().change_scene_to_file(SALBRUMA) != OK:
		_cancelar_borrado()
		_mostrar_error("No se pudo abrir Salbruma.")


func _mostrar_controles(activos: bool) -> void:
	_controles.visible = activos
	_inicio.visible = not activos
	if activos:
		_volver.grab_focus()
		Interfaz.animar_entrada(_controles)
	else:
		_ver_controles.grab_focus()


func _mostrar_error(mensaje: String) -> void:
	_estado.text = mensaje
	_estado.show()
