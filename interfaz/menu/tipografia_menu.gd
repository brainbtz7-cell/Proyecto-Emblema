extends Resource
## Misma fuente de la portada, ya incluida en el proyecto.
@export var fuente: Font=preload("res://interfaz/fuentes/cormorant_garamond.ttf")
## Tamaños independientes para conservar jerarquía y legibilidad.
@export_range(18,32,1) var texto := 22
@export_range(20,34,1) var opciones := 22
@export_range(28,52,1) var titulo := 34
@export_range(18,28,1) var secundario := 20
@export_range(0,8,1) var separacion_lineas := 3
## Solo el menú inicial usa opciones sin recuadros; los paneles de partida conservan sus fondos.
@export var solo_palabras := true
## Refuerzo discreto del trazo para datos pequeños, sin cambiar de familia tipográfica.
@export_range(0,.6,.05) var refuerzo := 0.0

func fuente_de_lectura() -> Font:
	if refuerzo<=0:return fuente
	var lectura:=FontVariation.new()
	lectura.base_font=fuente
	lectura.variation_embolden=refuerzo
	return lectura

func crear_tema(base: Theme) -> Theme:
	# Nunca cambia el recurso compartido por el HUD y el combate.
	var resultado:=base.duplicate() as Theme
	var lectura:=fuente_de_lectura()
	resultado.default_font=lectura
	resultado.default_font_size=texto
	resultado.set_font_size("font_size","Label",texto)
	resultado.set_constant("line_spacing","Label",separacion_lineas)
	resultado.set_font_size("font_size","Titulo",titulo)
	resultado.set_font_size("font_size","Secundario",secundario)
	for tipo: String in ["Button","OptionButton","PopupMenu"]:
		resultado.set_font("font",tipo,lectura)
		resultado.set_font_size("font_size",tipo,opciones)
	for tipo: String in ["ItemList","TabBar","TabContainer","TooltipLabel"]:
		resultado.set_font("font",tipo,lectura)
		resultado.set_font_size("font_size",tipo,secundario)
	var negrita:=FontVariation.new()
	negrita.base_font=fuente
	negrita.variation_embolden=.35+refuerzo
	for estilo: String in ["normal","bold","italics","bold_italics","mono"]:
		resultado.set_font(estilo+"_font","RichTextLabel",negrita if "bold" in estilo else lectura)
		resultado.set_font_size(estilo+"_font_size","RichTextLabel",texto)
	if solo_palabras:
		for tipo: String in ["Button","BotonPrincipal","BotonPeligro","OptionButton"]:
			for estado: String in ["normal","hover","pressed","disabled","focus"]:
				resultado.set_stylebox(estado,tipo,StyleBoxEmpty.new())
			for estado: String in ["font_color","font_hover_color","font_focus_color","font_pressed_color"]:
				resultado.set_color(estado,tipo,Color("e8e3d4") if estado=="font_color" else Color("fff1c9"))
			resultado.set_color("font_disabled_color",tipo,Color("737d7d"))
			resultado.set_color("font_shadow_color",tipo,Color(0,0,0,.85))
			resultado.set_constant("shadow_offset_y",tipo,1)
	return resultado

func asegurar_legibilidad(nodo: Control) -> void:
	if nodo is Label or nodo is Button or nodo is ItemList or nodo is RichTextLabel:
		nodo.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	if nodo is Label or nodo is Button or nodo is ItemList:
		if nodo.get_theme_font_size("font_size")<secundario:nodo.add_theme_font_size_override("font_size",secundario)
	if nodo is RichTextLabel:
		for estilo: String in ["normal","bold","italics","bold_italics","mono"]:
			if nodo.get_theme_font_size(estilo+"_font_size")<secundario:nodo.add_theme_font_size_override(estilo+"_font_size",secundario)
	# El retrato 3D no necesita un recorrido de sus mallas para cambiar letras.
	if nodo is SubViewportContainer:return
	for hijo: Node in nodo.get_children():
		if hijo is Control:asegurar_legibilidad(hijo)
