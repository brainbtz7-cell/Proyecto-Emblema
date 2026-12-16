extends Control

## Tipografía exclusiva del menú inicial, su selector y sus controles.
@export var tipografia: Resource=preload("res://interfaz/menu/tipografia_menu.tres")
## Inicio de las opciones respecto del alto de pantalla; el título pertenece al fondo.
@export_range(.35,.65,.01) var eje_opciones := .52

const SALBRUMA := "res://mundo/salbruma/salbruma.tscn"
var _selector_clase: OptionButton
var _seleccion: SeleccionDeClase
var _zona_seleccion: ScrollContainer
var _fondo_cueva: TextureRect
var _respuestas: Dictionary = {}
var _comenzar: Button
var _velo_lectura: ColorRect
var _en_portada := true
var _transicion_entrada := false
var _preparacion:=preload("res://interfaz/menu/preparacion_de_escena.gd").new(SALBRUMA)
var _cargando_mundo:=false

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
	theme=tipografia.crear_tema(theme)
	_inicio.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	$Inicio/Columna/Titulo.hide()
	$Inicio/Columna/Division.hide()
	for boton: Button in _acciones.get_children():boton.custom_minimum_size.y=36
	_crear_fondo()
	Interfaz.establecer_en_menu_principal(true)
	tree_exiting.connect(Interfaz.establecer_en_menu_principal.bind(false))
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_continuar.pressed.connect(_cargar_partida)
	_nueva.pressed.connect(_pedir_partida_nueva)
	_zona_seleccion=ScrollContainer.new()
	_zona_seleccion.name="SeleccionDesplazable"
	_zona_seleccion.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	_zona_seleccion.follow_focus=true
	$Inicio/Columna.add_child(_zona_seleccion)
	_seleccion=SeleccionDeClase.new()
	_seleccion.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_zona_seleccion.add_child(_seleccion)
	_zona_seleccion.hide()
	_seleccion.visibility_changed.connect(func() -> void:_zona_seleccion.visible=_seleccion.visible)
	_selector_clase=_seleccion.clases
	_seleccion.comenzar.connect(_confirmar_seleccion)
	_seleccion.volver.connect(_cancelar_borrado)
	_crear_portada()
	_conectar_respuestas(self)
	resized.connect(_acomodar_menu)
	_acomodar_menu.call_deferred()
	_ver_controles.pressed.connect(_mostrar_controles.bind(true))
	$Inicio/Columna/Acciones/Salir.pressed.connect(get_tree().quit)
	_cancelar.pressed.connect(_cancelar_borrado)
	$Inicio/Columna/Confirmacion/Confirmar.pressed.connect(_empezar_de_nuevo)
	_volver.pressed.connect(_mostrar_controles.bind(false))
	_continuar.disabled = not _hay_partida()
	_mostrar_portada()

func _crear_portada() -> void:
	_comenzar=Button.new()
	_comenzar.name="ComenzarAventura"
	_comenzar.text="Comenzar aventura"
	_comenzar.add_theme_font_override("font",tipografia.fuente)
	_comenzar.add_theme_font_size_override("font_size",42)
	_comenzar.add_theme_color_override("font_color",Color("dedccc"))
	_comenzar.add_theme_color_override("font_hover_color",Color("fff1c9"))
	_comenzar.add_theme_color_override("font_focus_color",Color("fff1c9"))
	_comenzar.add_theme_color_override("font_pressed_color",Color("b5d7e5"))
	_comenzar.add_theme_color_override("font_shadow_color",Color(0,0,0,.85))
	_comenzar.add_theme_constant_override("shadow_offset_y",2)
	for estado: String in ["normal","hover","pressed","disabled","focus"]:
		_comenzar.add_theme_stylebox_override(estado,StyleBoxEmpty.new())
	add_child(_comenzar)
	_comenzar.pressed.connect(_abrir_menu)

func _mostrar_portada() -> void:
	_en_portada=true
	_inicio.hide()
	_controles.hide()
	_velo_lectura.hide()
	_comenzar.disabled=false
	_comenzar.self_modulate=Color.WHITE
	_comenzar.show()
	_comenzar.grab_focus()

func _abrir_menu() -> void:
	if not _en_portada or _transicion_entrada:return
	_transicion_entrada=true
	_comenzar.disabled=true
	var salida:=create_tween()
	salida.tween_property(_comenzar,"self_modulate:a",0.0,.22)
	await salida.finished
	_en_portada=false
	_comenzar.hide()
	_velo_lectura.show()
	_inicio.show()
	_acomodar_menu()
	if _continuar.disabled:_nueva.grab_focus()
	else:_continuar.grab_focus()
	Interfaz.animar_entrada(_inicio)
	_transicion_entrada=false
	_preparacion.iniciar()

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
	_velo_lectura=velo

func _acomodar_menu() -> void:
	if _zona_seleccion!=null and _seleccion.visible:
		# Desplaza la selección cuando el texto no cabe para mantener accesibles sus botones.
		var alto_fijo: float=_inicio.get_theme_stylebox("panel").get_minimum_size().y
		_zona_seleccion.custom_minimum_size=Vector2(420,minf(_seleccion.get_combined_minimum_size().y,maxf(80,size.y-32-alto_fijo)))
	var margen:=maxf(20,size.x*.045)
	var minimo:=_inicio.get_combined_minimum_size()
	var ancho:=minf(maxf(460,minimo.x),maxf(1,size.x-margen*2))
	var alto:=maxf(1,minimo.y)
	_inicio.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_inicio.size=Vector2(ancho,alto)
	_inicio.position=Vector2(margen,maxf(16,(size.y-alto)*.5)) if size.x>=950 else Vector2(maxf(10,(size.x-ancho)*.5),maxf(10,(size.y-alto)*.5))
	if not _seleccion.visible and not _confirmacion.visible:
		_inicio.position.y=clampf(size.y*eje_opciones,16,maxf(16,size.y-alto-16))
	if _comenzar!=null:
		var ancho_entrada:=minf(480,maxf(1,size.x-32))
		_comenzar.size=Vector2(ancho_entrada,76)
		_comenzar.position=Vector2((size.x-ancho_entrada)*.5,maxf(0,size.y*.82-38))
		_comenzar.add_theme_font_size_override("font_size",42 if size.x>=700 else 34)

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
	if _en_portada or _transicion_entrada or _cargando_mundo:return
	if not (evento.is_action_pressed(&"ui_cancel") or evento.is_action_pressed(&"pausar")):
		return
	if _controles.visible:
		_mostrar_controles(false)
	elif _confirmacion.visible:
		_cancelar_borrado()
	elif _seleccion.visible:
		_cancelar_borrado()
	else:
		_mostrar_portada()
	get_viewport().set_input_as_handled()


func _hay_partida() -> bool:
	return Guardado.automatico and Guardado.hay_partida()


func _cargar_partida() -> void:
	if _cargando_mundo:return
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
	if _cargando_mundo:return
	_estado.hide()
	_acciones.hide()
	_confirmacion.hide()
	_seleccion.show()
	_selector_clase.grab_focus()
	_acomodar_menu.call_deferred()

func _confirmar_seleccion() -> void:
	if _cargando_mundo:return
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
	if _cargando_mundo:return
	_confirmacion.hide()
	_seleccion.hide()
	_acciones.show()
	_continuar.disabled = not _hay_partida()
	_nueva.grab_focus()
	_acomodar_menu.call_deferred()


func _empezar_de_nuevo() -> void:
	if _cargando_mundo:return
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
	if _cargando_mundo:return
	_cargando_mundo=true
	var anteriores: Dictionary={}
	for boton: Button in find_children("*","Button",true,false):
		anteriores[boton]=boton.disabled
		boton.disabled=true
	_estado.add_theme_color_override("font_color",Color("dedccc"))
	_estado.show()
	var error:=_preparacion.iniciar()
	var arbol:=get_tree()
	while error==OK and _preparacion.estado()==ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		_estado.text="Preparando Salbruma… %d %%"%roundi(_preparacion.progreso()*100)
		await arbol.process_frame
		if not is_inside_tree():return
	var escena: PackedScene=_preparacion.recoger() if error==OK else null
	if escena!=null:
		_estado.text="Entrando a Salbruma…"
		await arbol.process_frame
		if not is_inside_tree():return
		Interfaz.reiniciar_avisos_de_encargos()
		error=arbol.change_scene_to_packed(escena)
	else:error=ERR_CANT_OPEN
	if error==OK:return
	for boton: Button in anteriores:
		if is_instance_valid(boton):boton.disabled=anteriores[boton]
	_cargando_mundo=false
	_estado.remove_theme_color_override("font_color")
	_mostrar_error("No se pudo preparar Salbruma. Podés volver a intentar.")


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
