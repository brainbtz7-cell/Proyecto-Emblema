extends Control
## Mensaje real durante la preparación: sin porcentajes inventados ni botones ocultos.
var titulo: Label
var detalle: Label
var _destino:=""
var _tiempo:=0.0
var _entrando:=false
func _ready() -> void:
	name="EsperaDeEscena";z_index=200;mouse_filter=Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var negro:=ColorRect.new();negro.color=Color.BLACK;negro.mouse_filter=Control.MOUSE_FILTER_IGNORE;negro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(negro)
	var margen:=MarginContainer.new();margen.mouse_filter=Control.MOUSE_FILTER_IGNORE;margen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lado: String in ["left","right","top","bottom"]:margen.add_theme_constant_override("margin_"+lado,24)
	add_child(margen)
	var centro:=CenterContainer.new();centro.mouse_filter=Control.MOUSE_FILTER_IGNORE;margen.add_child(centro)
	var columna:=VBoxContainer.new();columna.mouse_filter=Control.MOUSE_FILTER_IGNORE;columna.add_theme_constant_override("separation",12);centro.add_child(columna)
	var fuente:=preload("res://interfaz/fuentes/cormorant_garamond.ttf")
	titulo=Label.new();titulo.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;titulo.add_theme_font_override("font",fuente);titulo.add_theme_font_size_override("font_size",28);titulo.add_theme_color_override("font_color",Color("e8dfc9"));columna.add_child(titulo)
	detalle=Label.new();detalle.text="La primera carga puede tardar unos segundos.";detalle.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;detalle.add_theme_font_override("font",fuente);detalle.add_theme_font_size_override("font_size",19);detalle.add_theme_color_override("font_color",Color("b3aa96"));columna.add_child(detalle)
func _process(delta: float) -> void:
	_tiempo+=maxf(0,delta)
	titulo.text=("Entrando a " if _entrando else "Preparando ")+_destino+".".repeat(1+floori(_tiempo*2)%3)
func mostrar(destino: String) -> void:
	_destino=destino;_process(0);show()
	# Antes de instanciar el mundo se garantiza un fotograma visible, incluso si esa fase bloquea el hilo principal.
	if DisplayServer.get_name()=="headless":await get_tree().process_frame
	else:await RenderingServer.frame_post_draw
func entrando() -> void:
	_entrando=true;_process(0)
