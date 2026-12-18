extends RefCounted
## Textura pequeña de niebla original, compartida por semilla y sin shaders sobre las letras.
static var _texturas: Dictionary={}
static func _textura(semilla: int) -> Texture2D:
	if _texturas.has(semilla):return _texturas[semilla]
	var imagen:=Image.create(192,56,false,Image.FORMAT_RGBA8)
	var ruido:=FastNoiseLite.new();ruido.seed=semilla;ruido.frequency=.055;ruido.fractal_octaves=3
	for y in 56:
		for x in 192:
			var uv:=Vector2(x/191.0,y/55.0)
			var n:=ruido.get_noise_2d(x,y)
			var centro:=(uv-Vector2.ONE*.5)*Vector2(1.9,2.1)
			var forma:=1-smoothstep(.30,.98,centro.length()+n*.18)
			var borde:=smoothstep(0,.12,uv.x)*smoothstep(0,.12,1-uv.x)*smoothstep(0,.18,uv.y)*smoothstep(0,.18,1-uv.y)
			imagen.set_pixel(x,y,Color(.19,.25,.26,forma*borde*(.65+n*.28)))
	var textura:=ImageTexture.create_from_image(imagen);_texturas[semilla]=textura;return textura
static func aplicar(control: Control,intensidad:=.16) -> TextureRect:
	if control.has_node("NieblaDeFondo"):return control.get_node("NieblaDeFondo")
	var niebla:=TextureRect.new();niebla.name="NieblaDeFondo"
	niebla.mouse_filter=Control.MOUSE_FILTER_IGNORE;niebla.show_behind_parent=true
	niebla.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;niebla.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	niebla.texture=_textura(absi(str(control.name).hash()%10007));niebla.self_modulate.a=intensidad
	niebla.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	niebla.offset_left=-14;niebla.offset_right=14;niebla.offset_top=-7;niebla.offset_bottom=7;control.add_child(niebla)
	if control is Button:
		for senal: String in ["mouse_entered","mouse_exited","focus_entered","focus_exited"]:
			control.connect(senal,func() -> void:
				niebla.self_modulate.a=.29 if not control.disabled and (control.has_focus() or control.is_hovered()) else intensidad)
	control.resized.connect(actualizar.bind(control))
	control.minimum_size_changed.connect(actualizar.bind(control).call_deferred)
	if control is OptionButton:control.item_selected.connect(func(_indice: int) -> void:actualizar.call_deferred(control))
	actualizar.call_deferred(control)
	return niebla

static func actualizar(referencia: Variant) -> void:
	if not is_instance_valid(referencia) or not referencia is Button:return
	var control:=referencia as Button
	var niebla:=control.get_node_or_null("NieblaDeFondo") as TextureRect
	if niebla==null:return
	var fuente:=control.get_theme_font("font")
	var tamano:=control.get_theme_font_size("font_size")
	var estilo:=control.get_theme_stylebox("normal")
	var ancho:=minf(fuente.get_string_size(control.text,HORIZONTAL_ALIGNMENT_LEFT,-1,tamano).x,maxf(1,control.size.x-estilo.get_minimum_size().x))
	var alto:=fuente.get_height(tamano)
	var x:=estilo.get_content_margin(SIDE_LEFT)
	if control.alignment==HORIZONTAL_ALIGNMENT_CENTER:x=(control.size.x-ancho)*.5
	elif control.alignment==HORIZONTAL_ALIGNMENT_RIGHT:x=control.size.x-estilo.get_content_margin(SIDE_RIGHT)-ancho
	niebla.set_anchors_preset(Control.PRESET_TOP_LEFT)
	niebla.position=Vector2(x-26,(control.size.y-alto)*.5-7)
	niebla.size=Vector2(ancho+52,alto+14)
