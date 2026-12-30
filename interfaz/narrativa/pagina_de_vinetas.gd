extends Control
## Página reutilizable: geometría fija, texto interior y revelación por interacción.
signal solicitar_avance
## Composición definida en el catálogo de páginas.
@export var tipo := "primera"
@export_file("*.json") var archivo_paginas := "res://interfaz/narrativa/paginas_vinetas.json"
## Tiempo de aparición de cada viñeta.
@export_range(.1,2,.05) var duracion_aparicion := .7
## El entramado aparece después de terminar la última viñeta, nunca anticipa la composición.
@export var estilo_borde: Resource = preload("res://interfaz/narrativa/borde_metalico.tres")
@export_range(.1,1,.05) var duracion_entrada_borde := .45
var _tiempo_borde := 0.0
var _malla_borde: ArrayMesh
var datos: Dictionary
var variante_primera := ""
var mostradas := 0
var expansion := 0.0
## Durante un empalme, la ilustración se funde directamente con la escena que hay detrás.
var fondo_transparente := false
var _marco_pagina := Rect2()
var _dimensiones_base := Vector2(1600,1400)
## Permite retirar las cartelas antes de ampliar la última imagen.
var opacidad_dialogos := 1.0
var avanzar: Button
var _dialogos: Array[Dictionary] = []
var _progresos: Array[float] = []
var _texturas: Array[Texture2D] = []
var _error_visible := false
var _mensaje_error: Panel
const FUENTE=preload("res://interfaz/fuentes/cormorant_garamond.ttf")

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	avanzar=Button.new();avanzar.name="AvanzarVineta";avanzar.tooltip_text="Continuar · clic, Enter o Espacio";avanzar.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for estado in ["normal","hover","pressed","focus","disabled"]:avanzar.add_theme_stylebox_override(estado,StyleBoxEmpty.new())
	avanzar.pressed.connect(func() -> void:solicitar_avance.emit());add_child(avanzar)
	_mensaje_error=cartela("No se pudo guardar","");add_child(_mensaje_error)
	resized.connect(_dimensionar);cargar_pagina(tipo)

func cargar_pagina(nueva: String) -> void:
	for fila: Dictionary in _dialogos:fila.caja.hide();fila.caja.queue_free()
	_dialogos.clear();_progresos.clear();_texturas.clear();mostradas=0;expansion=0;opacidad_dialogos=1;modulate.a=1;_error_visible=false;_tiempo_borde=0;tipo=nueva
	fondo_transparente=false
	datos=JSON.parse_string(FileAccess.get_file_as_string(archivo_paginas))[tipo]
	_dimensiones_base=Vector2(float(datos.get("ancho",1600)),float(datos.get("alto",1400)))
	if not variante_primera.is_empty() and not datos.paneles.is_empty():
		var primero: Dictionary = datos.paneles[0]
		var variantes: Dictionary = primero.get("variantes", {})
		if variantes.has(variante_primera):
			primero.region_uv = variantes[variante_primera]
	var compartidas: Dictionary={}
	for panel: Dictionary in datos.paneles:
		var textura: Texture2D
		if panel.get("fondo_negro",false):_texturas.append(null);_progresos.append(0.0);continue
		if compartidas.has(panel.imagen):_texturas.append(compartidas[panel.imagen]);_progresos.append(0.0);continue
		if FileAccess.file_exists(str(panel.imagen)+".import"):textura=load(panel.imagen)
		else:
			var imagen:=Image.new();var error:=imagen.load_png_from_buffer(FileAccess.get_file_as_bytes(panel.imagen))
			if error==OK:imagen.convert(Image.FORMAT_RGBA8);textura=ImageTexture.create_from_image(imagen)
		compartidas[panel.imagen]=textura;_texturas.append(textura);_progresos.append(0.0)
	for dialogo: Dictionary in datos.dialogos:
		var habla: String=str(dialogo.habla).replace("{nombre}",Guardado.nombre_protagonista)
		if dialogo.get("entidad","")=="voz":habla=preload("res://nucleo/conocimiento_de_la_voz.gd").nombre_visible(habla)
		var texto: String=str(dialogo.texto).replace("{nombre}",Guardado.nombre_protagonista)
		var caja:=cartela(habla,texto)
		if dialogo.get("sobre_negro",false):
			var estilo:=caja.get_theme_stylebox("panel").duplicate() as StyleBoxFlat;estilo.bg_color=Color.BLACK;estilo.border_color=Color.BLACK;caja.add_theme_stylebox_override("panel",estilo)
		add_child(caja);_dialogos.append({"caja":caja,"panel":int(dialogo.panel),"rect":dialogo.rect,"tamano_maximo":int(dialogo.get("tamano_maximo",32))})
	_dimensionar();actualizar_ui()

func cartela(habla: String,texto: String) -> Panel:
	var caja:=Panel.new();caja.mouse_filter=MOUSE_FILTER_IGNORE;caja.clip_contents=true
	var estilo:=StyleBoxFlat.new();estilo.bg_color=Color(.035,.065,.08,.92);estilo.border_color=Color("89958b");estilo.set_border_width_all(1);estilo.set_content_margin_all(6);caja.add_theme_stylebox_override("panel",estilo)
	var columna:=VBoxContainer.new();columna.mouse_filter=MOUSE_FILTER_IGNORE;columna.add_theme_constant_override("separation",1);caja.add_child(columna);columna.set_anchors_and_offsets_preset(PRESET_FULL_RECT);columna.offset_left=6;columna.offset_top=6;columna.offset_right=-6;columna.offset_bottom=-6
	for s in [habla,texto]:
		var l:=Label.new();l.visible=not (columna.get_child_count()==0 and habla.is_empty());l.text=s;l.mouse_filter=MOUSE_FILTER_IGNORE;l.add_theme_font_override("font",FUENTE);l.add_theme_color_override("font_color",Color("eee6d2"));l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;columna.add_child(l)
	return caja

func _punto(base: Array) -> Vector2:
	return _marco_pagina.position+Vector2(float(base[0]),float(base[1]))/_dimensiones_base*_marco_pagina.size

func _rect(base: Array) -> Rect2:
	return Rect2(_punto(base),Vector2(float(base[2]),float(base[3]))/_dimensiones_base*_marco_pagina.size)

func _colocar(control: Control,base: Array) -> void:
	var r:=_rect(base);control.position=r.position;control.size=r.size;control.custom_minimum_size=Vector2.ZERO
func _dimensionar() -> void:
	if datos.is_empty():return
	var encajar: bool=datos.get("encajar_pagina",false)
	var tamano_pagina:=size
	var escala:=minf(size.x/_dimensiones_base.x,size.y/_dimensiones_base.y)
	if encajar:tamano_pagina=_dimensiones_base*escala
	_marco_pagina=Rect2((size-tamano_pagina)*.5,tamano_pagina)
	var tamano:=clampi(roundi(27*size.y/720),17,32)
	for fila: Dictionary in _dialogos:
		_colocar(fila.caja,fila.rect)
		var letra:=maxi(16,mini(int(fila.tamano_maximo),mini(tamano,floori((_rect(fila.rect).size.y-13)/2.3))))
		var locutor:=maxi(13,letra-8)
		var columna: VBoxContainer=fila.caja.get_child(0)
		if encajar:
			letra=clampi(roundi(33*escala),12,32)
			locutor=clampi(roundi(24*escala),9,24)
			var margen:=clampf(13*escala,3,6)
			columna.offset_left=margen;columna.offset_right=-margen
			columna.offset_top=margen;columna.offset_bottom=-margen
		columna.get_child(0).add_theme_font_size_override("font_size",locutor)
		columna.get_child(1).add_theme_font_size_override("font_size",letra)
	_colocar(_mensaje_error,datos.get("error",[70,1090,1100,250]))
	_mensaje_error.get_child(0).get_child(0).add_theme_font_size_override("font_size",maxi(13,tamano-8));_mensaje_error.get_child(0).get_child(1).add_theme_font_size_override("font_size",tamano)
	var bordes: Array=[]
	for linea: Array in datos.bordes:
		var extremos: Array=[]
		for p: Array in linea:extremos.append([p[0]*1600/_dimensiones_base.x,p[1]*1400/_dimensiones_base.y])
		bordes.append(extremos)
	_malla_borde=estilo_borde.crear_malla(bordes,_marco_pagina.size)
	queue_redraw()

func revelar(indice: int) -> void:
	if indice!=mostradas or indice>=_progresos.size():return
	completar_aparicion()
	mostradas+=1;actualizar_ui();queue_redraw()

func completar_aparicion() -> void:
	if mostradas == 0 or _progresos[mostradas-1] >= 1.0:
		return
	_progresos[mostradas-1] = 1.0
	actualizar_ui()
	queue_redraw()

func habilitar_avance(activo := true) -> void:
	var recuperar_foco := avanzar.disabled and activo
	avanzar.disabled = not activo
	if recuperar_foco:
		avanzar.grab_focus()

func avanzar_tiempo(delta: float) -> void:
	var completa_antes:=todas_aparecieron()
	for i in mostradas:
		var duracion:=maxf(.1,float(datos.paneles[i].get("duracion_aparicion",duracion_aparicion)))
		_progresos[i]=minf(1,_progresos[i]+maxf(0,delta)/duracion)
	if completa_antes:_tiempo_borde+=maxf(0,delta)
	actualizar_ui();queue_redraw()
func todas_aparecieron() -> bool:
	return not _progresos.is_empty() and mostradas==_progresos.size() and _progresos.all(func(p: float) -> bool:return p>=1.0)
func opacidad_borde() -> float:
	if expansion>0 or not todas_aparecieron():return 0.0
	return smoothstep(0,1,clampf(_tiempo_borde/duracion_entrada_borde,0,1))
func terminada_aparicion() -> bool:return mostradas>0 and _progresos[mostradas-1]>=1
func mostrar_error(texto: String) -> void:
	expansion=0;opacidad_dialogos=1;modulate.a=1;fondo_transparente=false;_error_visible=true;_mensaje_error.get_child(0).get_child(1).text=texto;actualizar_ui();avanzar.grab_focus()
func actualizar_ui() -> void:
	for fila: Dictionary in _dialogos:
		fila.caja.visible=int(fila.panel)<mostradas;fila.caja.modulate.a=_progresos[int(fila.panel)]*(1-expansion)*opacidad_dialogos
	_mensaje_error.visible=_error_visible

func _draw() -> void:
	if not fondo_transparente:draw_rect(Rect2(Vector2.ZERO,size),Color.BLACK)
	if datos.is_empty():return
	for i in mostradas:
		var panel: Dictionary=datos.paneles[i];var puntos:=PackedVector2Array()
		for p: Array in panel.poligono:puntos.append(_punto(p))
		var marco:=_rect(panel.marco)
		var ultimo: bool=i==datos.paneles.size()-1
		if ultimo and expansion>0:
			var destino:=PackedVector2Array([Vector2.ZERO,Vector2(size.x,0),size,Vector2(0,size.y)])
			for j in 4:puntos[j]=puntos[j].lerp(destino[j],expansion)
			marco=Rect2(marco.position.lerp(Vector2.ZERO,expansion),marco.size.lerp(size,expansion))
		var textura:=_texturas[i]
		if textura==null:continue
		var region: Array=panel.get("region_uv",[0,0,1,1]);var origen_uv:=Vector2(region[0],region[1]);var extension_uv:=Vector2(region[2],region[3])
		var relacion:=marco.size.x/marco.size.y
		var imagen_relacion:=float(textura.get_width())*extension_uv.x/(textura.get_height()*extension_uv.y)
		# En ilustraciones de cuerpo entero, una pantalla ultrapanorámica añade margen lateral.
		if panel.get("conservar_altura",false) and relacion>imagen_relacion:
			var ancho := marco.size.y*imagen_relacion
			marco = Rect2(Vector2(marco.get_center().x-ancho*.5,marco.position.y),Vector2(ancho,marco.size.y))
			puntos = PackedVector2Array([marco.position,Vector2(marco.end.x,marco.position.y),marco.end,Vector2(marco.position.x,marco.end.y)])
			relacion = imagen_relacion
			if fondo_transparente and ultimo:
				draw_rect(Rect2(0,0,marco.position.x,size.y),Color.BLACK)
				draw_rect(Rect2(marco.end.x,0,size.x-marco.end.x,size.y),Color.BLACK)
		var ancho_uv:=minf(1,relacion/imagen_relacion);var alto_uv:=minf(1,imagen_relacion/relacion)
		var foco:=Vector2(float(panel.foco[0]),float(panel.foco[1]));var inicio:=Vector2(clampf(foco.x-ancho_uv*.5,0,1-ancho_uv),clampf(foco.y-alto_uv*.5,0,1-alto_uv));var uvs:=PackedVector2Array()
		for p: Vector2 in puntos:uvs.append(origen_uv+(inicio+(p-marco.position)/marco.size*Vector2(ancho_uv,alto_uv))*extension_uv)
		var alfa: float=smoothstep(0,1,_progresos[i])*(1 if ultimo else 1-expansion)
		var luz: float=clampf(float(panel.get("luminosidad",1.0)),0,1)
		luz *= lerpf(float(panel.get("luz_inicial", 1.0)), 1.0, smoothstep(.2, 1.0, _progresos[i]))
		draw_polygon(puntos,PackedColorArray([Color(luz,luz,luz,alfa)]),uvs,textura)
	var alfa_borde:=opacidad_borde()
	if alfa_borde>0 and _malla_borde!=null:draw_mesh(_malla_borde,null,Transform2D(0.0,_marco_pagina.position),Color(1,1,1,alfa_borde))
