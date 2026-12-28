@tool
extends Arboleda
## Conserva el reparto, la semilla y las separaciones de la arboleda de Salbruma.
const PALMERAS := preload("res://mundo/costa/palmeras_de_playa.gd")


func _tiene_arboles() -> bool:
	return true


func _plantar(lugar: Vector2, azar: RandomNumberGenerator) -> void:
	var variante := azar.randi() % 2
	var giro := azar.randf() * TAU
	var escala := azar.randf_range(escala_minima, escala_maxima)
	# La antigua copa consumía una muestra para el tinte. Conserva la secuencia.
	if not tintes.is_empty():
		azar.randi()
	var arbol := PALMERAS.crear(variante, escala)
	arbol.position = to_local(Vector3(lugar.x, terreno.altura_en(lugar.x, lugar.y) - 0.15, lugar.y))
	arbol.rotation.y = giro
	add_child(arbol)
