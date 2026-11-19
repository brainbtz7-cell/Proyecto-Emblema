class_name EstiloPixelado
extends StyleBox
## Marco de píxel dibujado por código; sin texturas ni suavizado externo.

@export var fondo := Color("253c3a")
@export var borde := Color("9e976a")
@export var luz := Color("d1bf87")
@export var sombra := Color("102224")
@export_range(1, 6) var pixel := 2
@export var hundido := false

func _draw(lienzo: RID, caja: Rect2) -> void:
	var r := Rect2(caja.position.round(), caja.size.round())
	_capa(lienzo, Rect2(r.position + Vector2(0, pixel * 2), r.size), sombra.darkened(.3))
	_capa(lienzo, r, sombra)
	_capa(lienzo, r.grow(-pixel), borde)
	var interior := r.grow(-pixel * 2)
	_capa(lienzo, interior, fondo)
	var brillo := sombra if hundido else luz
	var oscuro := luz if hundido else sombra
	RenderingServer.canvas_item_add_rect(lienzo, Rect2(interior.position + Vector2(pixel, 0), Vector2(maxf(0, interior.size.x - pixel * 2), pixel)), brillo)
	RenderingServer.canvas_item_add_rect(lienzo, Rect2(interior.position + Vector2(0, pixel), Vector2(pixel, maxf(0, interior.size.y - pixel * 2))), brillo)
	RenderingServer.canvas_item_add_rect(lienzo, Rect2(Vector2(interior.position.x + pixel, interior.end.y - pixel), Vector2(maxf(0, interior.size.x - pixel * 2), pixel)), oscuro)

func _capa(lienzo: RID, r: Rect2, color: Color) -> void:
	if r.size.x <= 0 or r.size.y <= 0:
		return
	# Tres rectángulos forman esquinas escalonadas; no hay aristas diagonales filtradas.
	var corte := minf(pixel * 2, minf(r.size.x, r.size.y) * .25)
	RenderingServer.canvas_item_add_rect(lienzo, Rect2(r.position + Vector2(corte, 0), Vector2(r.size.x - corte * 2, r.size.y)), color)
	RenderingServer.canvas_item_add_rect(lienzo, Rect2(r.position + Vector2(0, corte), Vector2(r.size.x, r.size.y - corte * 2)), color)
	RenderingServer.canvas_item_add_rect(lienzo, Rect2(r.position + Vector2(pixel, pixel), r.size - Vector2.ONE * pixel * 2), color)
