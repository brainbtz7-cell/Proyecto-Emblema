extends Control

## Tipografía exclusiva del menú inicial, su selector y sus controles.
@export var tipografia: Resource=preload("res://interfaz/menu/tipografia_menu.tres")
## Distancia igual a los bordes izquierdo e inferior, en la referencia de 1280 × 720.
@export_range(48,200,4) var margen_esquina := 140.0
## Altura reservada al selector; el contenido largo se desplaza sin mover todo el panel.
@export_range(300,720,10) var altura_selector := 430.0
## Fundidos consecutivos al comenzar una partida nueva.
@export_range(.2,4,.1) var duracion_salida_menu := 1.5
@export_range(.2,5,.1) var duracion_salida_entorno := 1.8
@export_range(0,3,.05) var pausa_en_negro := .4
## Apertura Klaimyr independiente; reemplazable al incorporar los otros orígenes.
@export var escena_primera_vision: PackedScene=preload("res://interfaz/narrativa/primera_vision.tscn")
var _vision: Control
## El negro completo precede siempre a la primera visión.
signal pantalla_en_negro
signal fase_de_apertura(fase: StringName)
var fase_salida: StringName=&""
var _capa_negra: ColorRect

const SALBRUMA := "res://mundo/salbruma/salbruma.tscn"
## Texto del prólogo de Kharzun. Vacío usa el resumen provisional del selector.
@export_multiline var descripcion_origen_kharzun := ""
var _seleccion_origen: VBoxContainer
var _origen_elegido := ""
var _selector_clase: OptionButton
var _seleccion: SeleccionDeClase
var _identidad: VBoxContainer
var _nombre_elegido := ""
var _zona_seleccion: ScrollContainer
var _fondo_cueva: TextureRect
var _respuestas: Dictionary = {}
var _comenzar: Button
var _velo_lectura: ColorRect
var _en_portada := true
var _transicion_entrada := false
var _preparacion:=preload("res://interfaz/menu/preparacion_de_escena.gd").new(SALBRUMA)
var _cargando_mundo:=false
var fabrica_de_preparacion: Callable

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
	for boton: Button in _acciones.get_children():
		boton.custom_minimum_size.y=36
		boton.alignment=HORIZONTAL_ALIGNMENT_LEFT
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
	_zona_seleccion.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_RESERVE
	$Inicio/Columna.add_child(_zona_seleccion)
	_seleccion_origen = preload("res://interfaz/menu/seleccion_de_origen.gd").new()
	_seleccion_origen.name = "SeleccionDeOrigen"
	_seleccion_origen.descripcion_kharzun = descripcion_origen_kharzun
	_seleccion_origen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_zona_seleccion.add_child(_seleccion_origen)
	_seleccion=SeleccionDeClase.new()
	_seleccion.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_zona_seleccion.add_child(_seleccion)
	_zona_seleccion.hide()
	_seleccion.visibility_changed.connect(_actualizar_visibilidad_seleccion)
	_seleccion_origen.visibility_changed.connect(_actualizar_visibilidad_seleccion)
	_seleccion_origen.confirmado.connect(_confirmar_origen)
	_seleccion_origen.volver.connect(_cancelar_borrado)
	_selector_clase=_seleccion.clases
	_seleccion.comenzar.connect(_confirmar_seleccion)
	_seleccion.volver.connect(_volver_a_origen)
	_seleccion.paso_actualizado.connect(_acomodar_menu.call_deferred)
	_seleccion.minimum_size_changed.connect(_acomodar_menu.call_deferred)
	_identidad=preload("res://interfaz/menu/eleccion_de_nombre.gd").new();_identidad.name="EleccionDeNombre";$Inicio/Columna.add_child(_identidad)
	_identidad.confirmado.connect(_confirmar_nombre);_identidad.volver.connect(_volver_a_clase)
	_crear_portada()
	_crear_brillo()
	_crear_fundido()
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

func _crear_fondo() -> void:
	_fondo_cueva=load("res://interfaz/menu/fondo_cueva.gd").new()
	_fondo_cueva.name="CuevaDeLaVoz"
	$Fondo.add_child(_fondo_cueva)
	var velo:=ColorRect.new()
	velo.name="VeloDeLectura"
	velo.mouse_filter=Control.MOUSE_FILTER_IGNORE
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.color=Color.TRANSPARENT
	$Fondo.add_child(velo)
	_velo_lectura=velo

func _acomodar_menu() -> void:
	var escala:=clampf(minf(size.x/1280.0,size.y/720.0),.45,1.5)
	var margen:=minf(margen_esquina*escala,size.y*.25)
	var eligiendo := _seleccion != null and (_seleccion.visible or _seleccion_origen.visible)
	# En la ficha apilada el logo de fondo cede espacio a la lectura.
	if _fondo_cueva!=null:_fondo_cueva.titulo.self_modulate.a=0.0 if eligiendo and size.x<740 else 1.0
	if eligiendo or _confirmacion.visible or (_identidad!=null and _identidad.visible):margen=minf(margen,maxf(20,size.y*.075))
	var disponible:=maxf(1,size.x-margen*2)
	var ancho:=minf(disponible if eligiendo else 460 if _confirmacion.visible or (_identidad!=null and _identidad.visible) else 300,disponible)
	if eligiendo:
		var ancho_contenido:=maxf(1,ancho-_zona_seleccion.get_v_scroll_bar().get_combined_minimum_size().x)
		_seleccion_origen.adaptar(ancho_contenido)
		_seleccion_origen.custom_minimum_size.x = ancho_contenido
		_seleccion.adaptar(ancho_contenido)
		_seleccion.custom_minimum_size.x=ancho_contenido
		_zona_seleccion.custom_minimum_size=Vector2(ancho,minf(altura_selector,maxf(80,size.y-margen*2)))
	var alto:=maxf(1,_inicio.get_combined_minimum_size().y)
	_inicio.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_inicio.size=Vector2(ancho,alto)
	_inicio.position=Vector2(margen,maxf(margen,size.y-margen-alto))
	if _comenzar!=null:
		var ancho_entrada:=minf(480,maxf(1,size.x-32))
		_comenzar.size=Vector2(ancho_entrada,76)
		_comenzar.position=Vector2((size.x-ancho_entrada)*.5,maxf(0,size.y*.82-38))
		_comenzar.add_theme_font_size_override("font_size",42 if size.x>=700 else 34)

func _conectar_respuestas(nodo: Node) -> void:
	for hijo in nodo.get_children():
		if hijo is Button:
			hijo.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
			preload("res://interfaz/menu/niebla_de_opcion.gd").aplicar(hijo)
			if hijo is OptionButton:_estilizar_desplegable(hijo)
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
	elif _identidad.visible:
		_volver_a_clase()
	elif _seleccion.visible:
		_volver_a_origen()
	elif _seleccion_origen.visible:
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
	if not Guardado.primera_vision_completada and Guardado.nombre_protagonista.is_empty():
		_mostrar_error("Esta apertura necesita un nombre. Iniciá una nueva partida.");return
	_abrir_salbruma(not Guardado.primera_vision_completada)


func _pedir_partida_nueva() -> void:
	if _cargando_mundo:return
	_estado.hide()
	_acciones.hide()
	_confirmacion.hide()
	_identidad.hide();_identidad.reiniciar();_nombre_elegido=""
	_origen_elegido = ""
	_seleccion.hide()
	_seleccion.reiniciar()
	_seleccion_origen.reiniciar()
	_seleccion_origen.mostrar_eleccion()
	_acomodar_menu.call_deferred()


func _actualizar_visibilidad_seleccion() -> void:
	_zona_seleccion.visible = _seleccion.visible or _seleccion_origen.visible
	_acomodar_menu.call_deferred()


func _confirmar_origen(id: String) -> void:
	if _cargando_mundo or id != "kharzun":return
	_origen_elegido = id
	_seleccion_origen.ocultar_eleccion()
	_seleccion.show()
	_selector_clase.grab_focus()


func _volver_a_origen() -> void:
	if _cargando_mundo:return
	_seleccion.hide()
	_seleccion_origen.mostrar_eleccion()

func _confirmar_seleccion() -> void:
	if _cargando_mundo:return
	if not CatalogoDeClases.valida(_seleccion.clase_elegida(),_seleccion.subclase_elegida()):return
	_seleccion.hide();_identidad.show();_identidad.campo.grab_focus();_acomodar_menu.call_deferred()

func _volver_a_clase() -> void:
	if _cargando_mundo:return
	_identidad.hide();_seleccion.show();_seleccion.aceptar.grab_focus();_acomodar_menu.call_deferred()

func _confirmar_nombre(elegido: String) -> void:
	if _cargando_mundo or not _identidad.visible:return
	if not preload("res://interfaz/narrativa/nombre_de_personaje.gd").es_valido(elegido):return
	_nombre_elegido=elegido
	if _hay_partida():
		_estado.hide()
		_acciones.hide()
		_seleccion.hide();_identidad.hide()
		_confirmacion.show()
		$Inicio/Columna/Confirmacion/Advertencia.text="¿Empezar como %s · %s? Se reemplazará tu partida actual y su progreso."%[_seleccion.clase_elegida(),_seleccion.subclases.get_item_text(_seleccion.subclases.selected)]
		_cancelar.grab_focus()
		_acomodar_menu.call_deferred()
	else:
		_empezar_de_nuevo()


func _cancelar_borrado() -> void:
	if _cargando_mundo:return
	_confirmacion.hide()
	_seleccion_origen.ocultar_eleccion()
	_seleccion.hide();_identidad.hide()
	_acciones.show()
	_continuar.disabled = not _hay_partida()
	_nueva.grab_focus()
	_acomodar_menu.call_deferred()


func _empezar_de_nuevo() -> void:
	if _cargando_mundo:return
	if not Guardado.iniciar_nueva_partida(_seleccion.clase_elegida(),_seleccion.subclase_elegida(),_nombre_elegido,_origen_elegido):
		_confirmacion.hide();_identidad.show();_identidad.aviso.text=Guardado.ultimo_mensaje;_identidad.campo.grab_focus();_acomodar_menu.call_deferred();return
	_abrir_salbruma(true)


func _abrir_salbruma(nueva_aventura := false) -> void:
	if _cargando_mundo:return
	_cargando_mundo=true
	var anteriores: Dictionary={}
	for boton: Button in find_children("*","Button",true,false):
		anteriores[boton]=boton.disabled
		boton.disabled=true
	_estado.add_theme_color_override("font_color",Color("dedccc"))
	_estado.visible=not nueva_aventura
	var destino:=Guardado.escena_de_entrada()
	var nombre_destino: String="Kharzun" if Guardado.origen_kharzun else "Salbruma"
	if fabrica_de_preparacion.is_valid():_preparacion=fabrica_de_preparacion.call(destino)
	elif _preparacion.ruta!=destino:_preparacion=preload("res://interfaz/menu/preparacion_de_escena.gd").new(destino)
	var error:=_preparacion.iniciar()
	var arbol:=get_tree()
	if nueva_aventura:
		await _fundir_hacia_apertura()
		if not is_inside_tree():return
		if escena_primera_vision!=null:
			_vision=escena_primera_vision.instantiate();_vision.z_index=110;add_child(_vision)
			var continuar_aventura: bool=await _vision.terminada
			_vision.queue_free();_vision=null
			if not continuar_aventura:
				for boton: Button in anteriores:
					if is_instance_valid(boton):boton.disabled=anteriores[boton]
				_cargando_mundo=false;_restaurar_tras_error();_cancelar_borrado();return
	var espera:=preload("res://interfaz/menu/espera_de_escena.gd").new()
	add_child(espera);await espera.mostrar(nombre_destino)
	while error==OK and _preparacion.estado()==ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		_estado.text="Preparando %s…"%nombre_destino
		await arbol.process_frame
		if not is_inside_tree():return
	var escena: PackedScene=_preparacion.recoger() if error==OK else null
	if escena!=null:
		_estado.text="Entrando a %s…"%nombre_destino
		espera.entrando()
		await arbol.process_frame
		if not is_inside_tree():return
		Interfaz.reiniciar_avisos_de_encargos()
		error=arbol.change_scene_to_packed(escena)
	else:error=ERR_CANT_OPEN
	if error==OK:return
	espera.queue_free()
	for boton: Button in anteriores:
		if is_instance_valid(boton):boton.disabled=anteriores[boton]
	_cargando_mundo=false
	_restaurar_tras_error()
	_estado.remove_theme_color_override("font_color")
	_mostrar_error("No se pudo preparar %s. Podés volver a intentar."%nombre_destino)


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

func _estilizar_desplegable(boton: OptionButton) -> void:
	var popup:=boton.get_popup()
	popup.theme=theme
	popup.add_theme_font_override("font",tipografia.fuente)
	popup.add_theme_font_size_override("font_size",22)
	var fondo:=StyleBoxFlat.new();fondo.bg_color=Color(.025,.044,.052,.97)
	fondo.set_corner_radius_all(8);fondo.set_content_margin_all(12)
	popup.add_theme_stylebox_override("panel",fondo)
	var foco:=StyleBoxFlat.new();foco.bg_color=Color(.12,.19,.20,.8);foco.set_corner_radius_all(5)
	popup.add_theme_stylebox_override("hover",foco)
	popup.add_theme_color_override("font_color",Color("e8e3d4"))
	popup.add_theme_color_override("font_hover_color",Color("fff1c9"))

func _crear_brillo() -> void:
	var capa := ColorRect.new()
	capa.name = "BrilloDePortada"
	capa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.z_index = 90
	var efecto := ShaderMaterial.new()
	efecto.shader = preload("res://interfaz/menu/brillo_de_portada.gdshader")
	efecto.set_shader_parameter("brillo", 1.10)
	capa.material = efecto
	add_child(capa)


func _crear_fundido() -> void:
	_capa_negra=ColorRect.new();_capa_negra.name="NegroDeApertura"
	_capa_negra.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_capa_negra.color=Color(0,0,0,0);_capa_negra.z_index=100
	_capa_negra.mouse_filter=Control.MOUSE_FILTER_STOP;add_child(_capa_negra);_capa_negra.hide()

func _fundir_hacia_apertura() -> void:
	if _inicio.has_meta(&"entrada_de_interfaz"):
		var entrada: Tween=_inicio.get_meta(&"entrada_de_interfaz")
		if entrada and entrada.is_valid():entrada.kill()
	fase_salida=&"menu";fase_de_apertura.emit(fase_salida)
	var salida:=create_tween()
	salida.tween_property(_inicio,"modulate:a",0.0,duracion_salida_menu).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await salida.finished
	_inicio.hide();_controles.hide();_comenzar.hide()
	fase_salida=&"entorno";fase_de_apertura.emit(fase_salida)
	_capa_negra.color=Color(0,0,0,0);_capa_negra.show()
	var oscuridad:=create_tween()
	oscuridad.tween_property(_capa_negra,"color:a",1.0,duracion_salida_entorno).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await oscuridad.finished
	$Fondo.hide()
	fase_salida=&"negro";fase_de_apertura.emit(fase_salida);pantalla_en_negro.emit()
	await get_tree().create_timer(pausa_en_negro).timeout

func _restaurar_tras_error() -> void:
	_capa_negra.hide();_capa_negra.color.a=0
	$Fondo.show();_inicio.show();_inicio.modulate.a=1
	fase_salida=&""
