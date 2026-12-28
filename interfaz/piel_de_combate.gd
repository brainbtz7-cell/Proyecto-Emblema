class_name PielDeCombate
extends Resource
## Paleta del HUD y respuesta visual, reemplazables en el Inspector.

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
## Fuente de portada con trazo reforzado y tamaños aptos para los datos del combate.
@export var tipografia: Resource=preload("res://interfaz/menu/tipografia_hud.tres")

static func es_zona_montanosa(lugar: String) -> bool:
	var nombre:=lugar.to_lower()
	return "riscabruna" in nombre or "cumbre" in nombre or "veta" in nombre

func para_lugar(lugar: String) -> PielDeCombate:
	var resultado := duplicate() as PielDeCombate
	var texto := lugar.to_lower()
	if es_zona_montanosa(texto):
		resultado.panel=Color("493c34")
		resultado.boton=Color("574b42")
		resultado.marco=Color("8e8982")
		resultado.pergamino=Color("f1e7d8")
		resultado.arcilla=Color("695549")
		resultado.vida=Color("b18263")
	elif not texto.contains("kharzun") and not texto.contains("cueva prohibida"):
		resultado.panel=Color("524432")
		resultado.boton=Color("634f34")
		resultado.marco=Color("ae9268")
		resultado.pergamino=Color("fff0d0")
		resultado.arcilla=Color("785a37")
		resultado.vida=Color("d1a56d")
	return resultado

func estilo(color: Color, presionado := false) -> StyleBoxFlat:
	var caja := StyleBoxFlat.new()
	caja.bg_color=color
	caja.border_color=marco.darkened(.27) if presionado else marco
	caja.set_border_width_all(1)
	caja.set_corner_radius_all(4)
	caja.shadow_color=Color(0,0,0,.23)
	caja.shadow_size=1
	caja.shadow_offset=Vector2(0,2)
	caja.content_margin_left=8
	caja.content_margin_right=8
	caja.content_margin_top=6
	caja.content_margin_bottom=6
	return caja

func tema(base: Theme) -> Theme:
	var resultado: Theme=tipografia.crear_tema(base)
	resultado.set_stylebox("panel", "PanelContainer", estilo(panel))
	resultado.set_stylebox("panel", "PopupPanel", estilo(panel))
	resultado.set_stylebox("normal", "Button", estilo(boton))
	resultado.set_stylebox("hover", "Button", estilo(boton.lightened(.12)))
	resultado.set_stylebox("pressed", "Button", estilo(boton.darkened(.15), true))
	resultado.set_stylebox("disabled", "Button", estilo(panel.lerp(marco.darkened(.45), .4), true))
	var foco := StyleBoxFlat.new()
	foco.draw_center = false
	foco.border_color = pergamino
	foco.set_border_width_all(pixel)
	foco.anti_aliasing = false
	resultado.set_stylebox("focus", "Button", foco)
	resultado.set_color("font_color", "Button", pergamino)
	resultado.set_color("font_hover_color", "Button", Color("fff1cd"))
	resultado.set_color("font_pressed_color", "Button", Color("fff1cd"))
	resultado.set_color("font_disabled_color", "Button", pergamino.darkened(.30))
	var fondo_vida := estilo(panel.darkened(.46), true)
	var relleno := StyleBoxFlat.new()
	relleno.bg_color = vida
	relleno.border_color = vida.lightened(.3)
	relleno.border_width_top = pixel
	resultado.set_stylebox("background", "ProgressBar", fondo_vida)
	resultado.set_stylebox("fill", "ProgressBar", relleno)
	return resultado
