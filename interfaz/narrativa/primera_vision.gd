extends Control
## Visión inicial sin cuerpo visible: reutiliza la cueva y su identidad audiovisual.
signal terminada(continuar_aventura: bool)
signal fase_cambiada(fase: StringName)
@export var ajustes: Resource=preload("res://interfaz/narrativa/ajustes_primera_vision.tres")
const NOMBRE=preload("res://interfaz/narrativa/nombre_de_personaje.gd")
var fondo: TextureRect
var fase: StringName=&"silencio"
var tiempo_fase:=0.0
var interlocutor: Label
var palabras: Label
var nombre: LineEdit
var aviso: Label
var avanzar: Button
var confirmar: Button
var omitir: Button
var regreso: Button
var seguir: Button
var _margen: MarginContainer
var _columna: VBoxContainer
var _identidad: VBoxContainer
var _salida: BoxContainer
var _indice:=0
var _nombre_confirmado:=false
var _despachada:=false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	theme=preload("res://interfaz/menu/tipografia_menu.tres").crear_tema(preload("res://interfaz/tema.tres"))
	var negro:=ColorRect.new();negro.color=Color.BLACK;negro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(negro)
	fondo=load("res://interfaz/menu/fondo_cueva.gd").new()
	fondo.ajustes=preload("res://interfaz/menu/ajustes_cueva.tres").duplicate()
	fondo.ajustes.titulo_habilitado=false
	add_child(fondo);fondo.modulate.a=0.0
	# El rótulo comercial no aparece ni cuando se recalcula el tamaño de la visión.
	fondo.titulo.hide()
	_margen=MarginContainer.new();_margen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(_margen)
	var desplazable:=ScrollContainer.new();desplazable.follow_focus=true;desplazable.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;_margen.add_child(desplazable)
	_columna=VBoxContainer.new();_columna.size_flags_horizontal=SIZE_EXPAND_FILL;_columna.add_theme_constant_override("separation",12);desplazable.add_child(_columna)
	interlocutor=_rotulo("",20);interlocutor.add_theme_color_override("font_color",Color("c6b995"))
	palabras=_rotulo("",32)
	_identidad=VBoxContainer.new();_identidad.add_theme_constant_override("separation",10);_columna.add_child(_identidad)
	nombre=LineEdit.new();nombre.placeholder_text="Escribí tu nombre";nombre.max_length=NOMBRE.MAXIMO;nombre.alignment=HORIZONTAL_ALIGNMENT_CENTER;nombre.custom_minimum_size.y=48
	nombre.size_flags_horizontal=SIZE_SHRINK_CENTER;nombre.custom_minimum_size.x=280
	var campo:=StyleBoxFlat.new();campo.bg_color=Color(.018,.028,.033,.88);campo.border_color=Color("a79a76");campo.border_width_bottom=1;campo.set_content_margin_all(8)
	nombre.add_theme_stylebox_override("normal",campo);nombre.add_theme_stylebox_override("focus",campo.duplicate());_identidad.add_child(nombre)
	aviso=Label.new();aviso.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;aviso.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;aviso.add_theme_color_override("font_color",Color("e1bba3"));_identidad.add_child(aviso)
	confirmar=_boton("Confirmar nombre",_identidad);confirmar.pressed.connect(_confirmar_nombre);nombre.text_submitted.connect(func(_texto: String) -> void:_confirmar_nombre())
	avanzar=_boton("Continuar",_columna);avanzar.pressed.connect(_avanzar)
	_salida=BoxContainer.new();_salida.alignment=BoxContainer.ALIGNMENT_CENTER;_salida.add_theme_constant_override("separation",24);_columna.add_child(_salida)
	seguir=_boton("Continuar a Kharzun" if Guardado.origen_kharzun else "Continuar a Salbruma",_salida);seguir.pressed.connect(_terminar.bind(true))
	var volver:=_boton("Volver al menú",_salida);volver.pressed.connect(_terminar.bind(false))
	regreso=_boton("Volver al menú",self);regreso.position=Vector2(24,20);regreso.pressed.connect(_terminar.bind(false))
	omitir=_boton("Omitir visión",self);omitir.pressed.connect(_iniciar_cierre)
	_nombre_confirmado=not Guardado.nombre_protagonista.is_empty()
	omitir.visible=_nombre_confirmado
	resized.connect(_dimensionar);_dimensionar();_ocultar_lectura()
	fase_cambiada.emit(fase)

func _rotulo(texto: String,tamano: int) -> Label:
	var etiqueta:=Label.new();etiqueta.text=texto;etiqueta.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;etiqueta.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	etiqueta.add_theme_font_size_override("font_size",tamano);etiqueta.add_theme_color_override("font_color",Color("e8e3d4"));etiqueta.add_theme_color_override("font_shadow_color",Color.BLACK);etiqueta.add_theme_constant_override("shadow_offset_y",2)
	_columna.add_child(etiqueta);return etiqueta

func _boton(texto: String,padre: Node) -> Button:
	var boton:=Button.new();boton.text=texto;boton.size_flags_horizontal=SIZE_SHRINK_CENTER;boton.custom_minimum_size=Vector2(160,40);boton.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	var foco:=StyleBoxFlat.new();foco.bg_color=Color(0,0,0,.3);foco.border_color=Color("a99c77");foco.border_width_bottom=1
	boton.add_theme_stylebox_override("focus",foco);padre.add_child(boton);return boton

func _dimensionar() -> void:
	_margen.add_theme_constant_override("margin_left",roundi(size.x*.08));_margen.add_theme_constant_override("margin_right",roundi(size.x*.08))
	_margen.add_theme_constant_override("margin_top",roundi(size.y*(.34 if fase==&"final" else .58)));_margen.add_theme_constant_override("margin_bottom",20)
	palabras.add_theme_font_size_override("font_size",32 if size.y>=600 else 26)
	omitir.position=Vector2(maxf(24,size.x-184),20)
	_salida.vertical=size.x<700

func _process(delta: float) -> void:
	if get_window().has_focus() or DisplayServer.get_name()=="headless":avanzar_tiempo(delta)

func avanzar_tiempo(delta: float) -> void:
	if _despachada:return
	tiempo_fase+=maxf(0,delta)
	match fase:
		&"silencio":
			if tiempo_fase>=ajustes.silencio_inicial:_cambiar_fase(&"revelacion")
		&"revelacion":
			fondo.modulate.a=smoothstep(0,1,tiempo_fase/maxf(.001,ajustes.revelacion))
			if tiempo_fase>=ajustes.revelacion:_mostrar_linea(0)
		&"dialogo",&"respuesta",&"invitacion",&"reintentar_cierre":
			_columna.modulate.a=smoothstep(0,.6,tiempo_fase)
			avanzar.disabled=tiempo_fase<ajustes.pausa_de_lectura
		&"cierre":
			var progreso:=clampf(tiempo_fase/maxf(.001,ajustes.fundido_final),0,1)
			fondo.modulate.a=1-smoothstep(0,1,progreso)
			fondo.resonancia.volume_db=clampf(fondo.ajustes.identidad.volumen_db+Sonido.volumen_ambiente-36*progreso,-80,-18)
			if progreso>=1:_finalizar_vision()

func _cambiar_fase(nueva: StringName) -> void:
	fase=nueva;tiempo_fase=0;fase_cambiada.emit(fase)

func _ocultar_lectura() -> void:
	interlocutor.hide();palabras.hide();_identidad.hide();avanzar.hide();_salida.hide()

func _mostrar_linea(indice: int) -> void:
	_indice=indice;_ocultar_lectura();_cambiar_fase(&"dialogo")
	fondo.modulate.a=1;_columna.modulate.a=0
	interlocutor.text=ajustes.interlocutores[indice];palabras.text=ajustes.primer_llamado[indice]
	interlocutor.show();palabras.show();avanzar.show();avanzar.disabled=true;avanzar.grab_focus()

func _avanzar() -> void:
	if avanzar.disabled or _despachada:return
	if fase==&"dialogo":
		if _indice+1<ajustes.primer_llamado.size():_mostrar_linea(_indice+1)
		elif _nombre_confirmado:_mostrar_respuesta()
		else:_pedir_nombre()
	elif fase==&"respuesta":
		_cambiar_fase(&"invitacion");interlocutor.text="La Voz";palabras.text=ajustes.invitacion;avanzar.disabled=true;_columna.modulate.a=0
	elif fase==&"invitacion":_iniciar_cierre()
	elif fase==&"reintentar_cierre":_finalizar_vision()

func _pedir_nombre() -> void:
	_ocultar_lectura();_cambiar_fase(&"nombre");_columna.modulate.a=1
	interlocutor.text="Tu nombre";interlocutor.show();_identidad.show();aviso.text="Hasta 24 letras, números, espacios, apóstrofes o guiones."
	nombre.grab_focus()

func _confirmar_nombre() -> void:
	if fase!=&"nombre" or _nombre_confirmado or _despachada:return
	var elegido:=NOMBRE.normalizar(nombre.text)
	if not NOMBRE.es_valido(elegido):
		aviso.text="Escribí un nombre que empiece con una letra, de hasta 24 caracteres.";nombre.grab_focus();return
	var anterior:=Guardado.nombre_protagonista
	Guardado.nombre_protagonista=elegido
	if not Guardado.guardar_inicio():
		Guardado.nombre_protagonista=anterior;aviso.text="No se pudo guardar tu nombre. Podés volver a intentar.";return
	_nombre_confirmado=true;omitir.show();_mostrar_respuesta()

func _mostrar_respuesta() -> void:
	_ocultar_lectura();_cambiar_fase(&"respuesta");_columna.modulate.a=0
	interlocutor.text=Guardado.nombre_protagonista;palabras.text=ajustes.respuesta_nombre%Guardado.nombre_protagonista
	interlocutor.show();palabras.show();avanzar.show();avanzar.disabled=true;avanzar.grab_focus()

func _iniciar_cierre() -> void:
	if not _nombre_confirmado or fase==&"cierre" or fase==&"final" or _despachada:return
	_ocultar_lectura();omitir.hide();regreso.hide();_cambiar_fase(&"cierre")
	# El cierre no dispara nuevos grupos sonoros mientras la resonancia existente se desvanece.
	fondo.ajustes.probabilidad_resonancia=0
	fondo._grupo_ya_sono=true

func _finalizar_vision() -> void:
	var anterior:=Guardado.primera_vision_completada
	Guardado.primera_vision_completada=true
	if not Guardado.guardar_inicio():
		Guardado.primera_vision_completada=anterior
		_ocultar_lectura();_cambiar_fase(&"reintentar_cierre");_columna.modulate.a=1;palabras.text="No se pudo guardar el cierre de la visión. Volvé a intentar.";palabras.show();avanzar.show();avanzar.disabled=true;avanzar.grab_focus();return
	fondo.hide();fondo.resonancia.stop();_cambiar_fase(&"final");_dimensionar()
	_columna.modulate.a=1;interlocutor.text=Guardado.nombre_protagonista;palabras.text="La visión se desvanece."
	interlocutor.show();palabras.show();_salida.show();seguir.grab_focus()

func _terminar(continuar_aventura: bool) -> void:
	if _despachada or (continuar_aventura and fase!=&"final"):return
	_despachada=true;set_process(false);fondo.resonancia.stop();terminada.emit(continuar_aventura)

func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_echo():return
	if evento.is_action_pressed(&"ui_cancel"):
		_terminar(false);get_viewport().set_input_as_handled()
