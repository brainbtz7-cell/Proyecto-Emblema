extends Resource
## Misma fuente de la portada, ya incluida en el proyecto.
@export var fuente: Font=preload("res://interfaz/fuentes/cormorant_garamond.ttf")
## Tamaños independientes para conservar jerarquía y legibilidad.
@export_range(18,32,1) var texto := 24
@export_range(20,34,1) var opciones := 26
@export_range(32,52,1) var titulo := 44
@export_range(18,28,1) var secundario := 22
@export_range(0,8,1) var separacion_lineas := 3

func crear_tema(base: Theme) -> Theme:
	# Copia local: la pausa, el inventario, el diario y el HUD conservan su tema.
	var resultado:=base.duplicate() as Theme
	resultado.default_font=fuente
	resultado.default_font_size=texto
	resultado.set_font_size("font_size","Label",texto)
	resultado.set_constant("line_spacing","Label",separacion_lineas)
	resultado.set_font_size("font_size","Titulo",titulo)
	resultado.set_font_size("font_size","Secundario",secundario)
	for tipo: String in ["Button","OptionButton","PopupMenu"]:
		resultado.set_font("font",tipo,fuente)
		resultado.set_font_size("font_size",tipo,opciones)
	return resultado
