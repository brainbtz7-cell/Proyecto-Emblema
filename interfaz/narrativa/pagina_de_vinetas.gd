extends Control
## Página reutilizable: geometría fija, texto interior y revelación por interacción.
signal solicitar_avance
signal confirmar_identidad(texto: String)
@export var tipo := "primera"
@export_range(.1,2,.05) var duracion_aparicion := .7
var datos: Dictionary
var mostradas := 0
var expansion := 0.0
var nombre: LineEdit
var confirmar: Button
var aviso: Label
var avanzar: Button
var _campo: VBoxContainer
var _respuesta: Panel
var _dialogos: Array[Dictionary] = []
var _progresos: Array[float] = []
var _texturas: Array[Texture2D] = []
var _nombre_visible := false
var _respuesta_visible := false
var _error_visible := false
var _mensaje_error: Panel
const FUENTE=preload("res://interfaz/fuentes/cormorant_garamond.ttf")

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	datos=JSON.parse_string(FileAccess.get_file_as_string("res://interfaz/narrativa/paginas_vinetas.json"))[tipo]
	for panel: Dictionary in datos.paneles:
		var textura: Texture2D
		if FileAccess.file_exists(str(panel.imagen)+".import"):textura=load(panel.imagen)
		else:
			var imagen:=Image.new();var error:=imagen.load_png_from_buffer(FileAccess.get_file_as_bytes(panel.imagen))
			if error==OK:textura=ImageTexture.create_from_image(imagen)
		_texturas.append(textura);_progresos.append(0.0)
	avanzar=Button.new();avanzar.name="AvanzarVineta";avanzar.tooltip_text="Continuar · clic, Enter o Espacio";avanzar.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for estado in ["normal","hover","pressed","focus","disabled"]:avanzar.add_theme_stylebox_override(estado,StyleBoxEmpty.new())
	avanzar.pressed.connect(func() -> void:solicitar_avance.emit());add_child(avanzar)
	for dialogo: Dictionary in datos.dialogos:
		var caja:=cartela(dialogo.habla,dialogo.texto);add_child(caja);_dialogos.append({"caja":caja,"panel":int(dialogo.panel),"rect":dialogo.rect})
	_campo=VBoxContainer.new();_campo.name="Identidad";_campo.add_theme_constant_override("separation",4);add_child(_campo)
	var fila:=HBoxContainer.new();fila.add_theme_constant_override("separation",8);_campo.add_child(fila)
	nombre=LineEdit.new();nombre.placeholder_text="Tu nombre";nombre.max_length=24;nombre.size_flags_horizontal=SIZE_EXPAND_FILL;nombre.add_theme_font_override("font",FUENTE);fila.add_child(nombre)
	confirmar=Button.new();confirmar.text="Confirmar";confirmar.add_theme_font_override("font",FUENTE);fila.add_child(confirmar)
	confirmar.pressed.connect(func() -> void:confirmar_identidad.emit(nombre.text));nombre.text_submitted.connect(func(texto: String) -> void:confirmar_identidad.emit(texto))
	for control: Control in [nombre,confirmar]:
		var campo:=StyleBoxFlat.new();campo.bg_color=Color("172c33");campo.border_color=Color("a99b78");campo.set_border_width_all(1);campo.set_content_margin_all(7)
		control.add_theme_stylebox_override("normal",campo);control.add_theme_stylebox_override("focus",campo.duplicate())
	aviso=Label.new();aviso.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;aviso.add_theme_font_override("font",FUENTE);aviso.add_theme_color_override("font_color",Color("f0c9b0"));_campo.add_child(aviso)
	_respuesta=cartela("Vos","");add_child(_respuesta)
	_mensaje_error=cartela("No se pudo guardar","");add_child(_mensaje_error)
	resized.connect(_dimensionar);_dimensionar();actualizar_ui()

func cartela(habla: String,texto: String) -> Panel:
	var caja:=Panel.new();caja.mouse_filter=MOUSE_FILTER_IGNORE;caja.clip_contents=true
	var estilo:=StyleBoxFlat.new();estilo.bg_color=Color(.035,.065,.08,.92);estilo.border_color=Color("89958b");estilo.set_border_width_all(1);estilo.set_content_margin_all(6);caja.add_theme_stylebox_override("panel",estilo)
	var columna:=VBoxContainer.new();columna.mouse_filter=MOUSE_FILTER_IGNORE;columna.add_theme_constant_override("separation",1);caja.add_child(columna);columna.set_anchors_and_offsets_preset(PRESET_FULL_RECT);columna.offset_left=6;columna.offset_top=6;columna.offset_right=-6;columna.offset_bottom=-6
	for s in [habla,texto]:
		var l:=Label.new();l.text=s;l.mouse_filter=MOUSE_FILTER_IGNORE;l.add_theme_font_override("font",FUENTE);l.add_theme_color_override("font_color",Color("eee6d2"));l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;columna.add_child(l)
	return caja

func _rect(base: Array) -> Rect2:return Rect2(Vector2(float(base[0])/1600*size.x,float(base[1])/1400*size.y),Vector2(float(base[2])/1600*size.x,float(base[3])/1400*size.y))
func _colocar(control: Control,base: Array) -> void:
	var r:=_rect(base);control.position=r.position;control.size=r.size;control.custom_minimum_size=Vector2.ZERO
func _dimensionar() -> void:
	if datos.is_empty():return
	var tamano:=clampi(roundi(27*size.y/720),17,32)
	for fila: Dictionary in _dialogos:
		_colocar(fila.caja,fila.rect)
		var letra:=maxi(16,mini(tamano,floori((_rect(fila.rect).size.y-13)/2.3)))
		fila.caja.get_child(0).get_child(0).add_theme_font_size_override("font_size",maxi(13,letra-8));fila.caja.get_child(0).get_child(1).add_theme_font_size_override("font_size",letra)
	if datos.has("campo_nombre"):
		_colocar(_campo,datos.campo_nombre);_colocar(_respuesta,datos.respuesta_nombre)
		nombre.add_theme_font_size_override("font_size",tamano);confirmar.add_theme_font_size_override("font_size",maxi(16,tamano-3));aviso.add_theme_font_size_override("font_size",maxi(14,tamano-6))
	_colocar(_mensaje_error,[850,1100,680,230] if tipo=="primera" else [70,1090,1100,250])
	for caja in [_respuesta,_mensaje_error]:
		caja.get_child(0).get_child(0).add_theme_font_size_override("font_size",maxi(13,tamano-8));caja.get_child(0).get_child(1).add_theme_font_size_override("font_size",tamano)
	queue_redraw()

func revelar(indice: int) -> void:
	if indice!=mostradas or indice>=_progresos.size():return
	mostradas+=1;actualizar_ui();queue_redraw()
func avanzar_tiempo(delta: float) -> void:
	for i in mostradas:_progresos[i]=minf(1,_progresos[i]+maxf(0,delta)/duracion_aparicion)
	actualizar_ui();queue_redraw()
func terminada_aparicion() -> bool:return mostradas>0 and _progresos[mostradas-1]>=1
func pedir_nombre() -> void:
	_nombre_visible=true;actualizar_ui();nombre.grab_focus()
func responder(elegido: String) -> void:
	_nombre_visible=false;_respuesta_visible=true;_respuesta.get_child(0).get_child(0).text=elegido;_respuesta.get_child(0).get_child(1).text="Me llamo %s."%elegido;actualizar_ui();avanzar.grab_focus()
func mostrar_error(texto: String) -> void:
	expansion=0;modulate.a=1;_error_visible=true;_mensaje_error.get_child(0).get_child(1).text=texto;actualizar_ui();avanzar.grab_focus()
func actualizar_ui() -> void:
	for fila: Dictionary in _dialogos:
		fila.caja.visible=int(fila.panel)<mostradas;fila.caja.modulate.a=_progresos[int(fila.panel)]*(1-expansion)
	_campo.visible=_nombre_visible;_respuesta.visible=_respuesta_visible;_respuesta.modulate.a=1-expansion;_mensaje_error.visible=_error_visible

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color.BLACK)
	if datos.is_empty():return
	for i in mostradas:
		var panel: Dictionary=datos.paneles[i];var puntos:=PackedVector2Array()
		for p: Array in panel.poligono:puntos.append(Vector2(float(p[0])/1600*size.x,float(p[1])/1400*size.y))
		var marco:=_rect(panel.marco)
		var ultimo:=i==4
		if ultimo and expansion>0:
			var destino:=PackedVector2Array([Vector2.ZERO,Vector2(size.x,0),size,Vector2(0,size.y)])
			for j in 4:puntos[j]=puntos[j].lerp(destino[j],expansion)
			marco=Rect2(marco.position.lerp(Vector2.ZERO,expansion),marco.size.lerp(size,expansion))
		var textura:=_texturas[i]
		if textura==null:continue
		var relacion:=marco.size.x/marco.size.y;var imagen_relacion:=float(textura.get_width())/textura.get_height();var ancho_uv:=minf(1,relacion/imagen_relacion);var alto_uv:=minf(1,imagen_relacion/relacion)
		var foco:=Vector2(float(panel.foco[0]),float(panel.foco[1]));var inicio:=Vector2(clampf(foco.x-ancho_uv*.5,0,1-ancho_uv),clampf(foco.y-alto_uv*.5,0,1-alto_uv));var uvs:=PackedVector2Array()
		for p: Vector2 in puntos:uvs.append(inicio+(p-marco.position)/marco.size*Vector2(ancho_uv,alto_uv))
		var alfa: float=smoothstep(0,1,_progresos[i])*(1 if ultimo else 1-expansion)
		draw_polygon(puntos,PackedColorArray([Color(1,1,1,alfa)]),uvs,textura)
	if expansion<=0:
		for borde: Array in datos.bordes:draw_line(Vector2(float(borde[0][0])/1600*size.x,float(borde[0][1])/1400*size.y),Vector2(float(borde[1][0])/1600*size.x,float(borde[1][1])/1400*size.y),Color("071116"),maxf(3,size.y/175),true)
