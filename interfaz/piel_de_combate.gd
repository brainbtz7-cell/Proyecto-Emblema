class_name PielDeCombate
extends Resource
## Paleta de Salbruma y respuesta visual del HUD, reemplazables en el Inspector.

@export var panel := Color("203934")
@export var boton := Color("34534b")
@export var marco := Color("82916b")
@export var pergamino := Color("e7d4a1")
@export var arcilla := Color("75513b")
@export var vida := Color("8aa66b")
@export_range(1, 4) var pixel := 2
@export_range(.05, .5) var entrada := .20
@export_range(.05, .5) var respuesta := .16
@export_range(.05, .7) var cambio_pv := .28
@export_range(4, 20) var cuadros_animacion := 10
@export var animaciones := true

func estilo(color: Color, presionado := false) -> EstiloPixelado:
	var caja := EstiloPixelado.new()
	caja.fondo = color
	caja.borde = marco
	caja.luz = pergamino.darkened(.15)
	caja.sombra = Color("102224")
	caja.pixel = pixel
	caja.hundido = presionado
	caja.content_margin_left = 10
	caja.content_margin_right = 10
	caja.content_margin_top = 8
	caja.content_margin_bottom = 8
	return caja

func tema(base: Theme) -> Theme:
	var resultado := base.duplicate() as Theme
	# El HUD compacto de la arena conserva la fuente de sus etiquetas pequeñas.
	resultado.default_font = preload("res://interfaz/fuentes/inter_regular.ttf")
	resultado.default_font_size = 17
	resultado.set_font("font", "Button", preload("res://interfaz/fuentes/inter_semibold.ttf"))
	resultado.set_stylebox("panel", "PanelContainer", estilo(panel))
	resultado.set_stylebox("panel", "PopupPanel", estilo(panel))
	resultado.set_stylebox("normal", "Button", estilo(boton))
	resultado.set_stylebox("hover", "Button", estilo(boton.lightened(.12)))
	resultado.set_stylebox("pressed", "Button", estilo(boton.darkened(.15), true))
	resultado.set_stylebox("disabled", "Button", estilo(panel.lerp(Color("3b4440"), .4), true))
	var foco := StyleBoxFlat.new()
	foco.draw_center = false
	foco.border_color = pergamino
	foco.set_border_width_all(pixel)
	foco.anti_aliasing = false
	resultado.set_stylebox("focus", "Button", foco)
	resultado.set_color("font_color", "Button", pergamino)
	resultado.set_color("font_hover_color", "Button", Color("fff1cd"))
	resultado.set_color("font_pressed_color", "Button", Color("fff1cd"))
	resultado.set_color("font_disabled_color", "Button", Color("919b88"))
	var fondo_vida := estilo(Color("142826"), true)
	var relleno := StyleBoxFlat.new()
	relleno.bg_color = vida
	relleno.border_color = vida.lightened(.3)
	relleno.border_width_top = pixel
	resultado.set_stylebox("background", "ProgressBar", fondo_vida)
	resultado.set_stylebox("fill", "ProgressBar", relleno)
	return resultado
