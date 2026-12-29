extends RefCounted
## Los claros y manchas son los mismos en el continente y al mirar desde Junco.
const T := preload("res://mundo/salbruma/trazado_salbruma.gd")
const PALMERAS := preload("res://mundo/costa/palmeras_de_playa.gd")
const SECCION := Rect2(-40,14,90,37)
const MANCHAS: Array[Rect2] = [
	Rect2(-35,22,13,7), Rect2(-33,37,16,9),
	Rect2(-20,20,13,5), Rect2(-16,36,14,7),
	Rect2(24,31,11,8), Rect2(31,16,13,8),
	Rect2(39,37,10,8)
]
## Plantaciones puntuales entre las matas nuevas, fuera del sendero y del rescate.
const ARBOLES: Array[Vector2] = [
	Vector2(-31,43),Vector2(-23,41),Vector2(-10,18),Vector2(-6,44),
	Vector2(24,36),Vector2(37,11),Vector2(42,40),
]

static func reforzar_arboleda(arboleda: Node3D,terreno: Terreno) -> void:
	for i in ARBOLES.size():
		var punto := ARBOLES[i]
		var altura := terreno.altura_en(punto.x,punto.y)
		if not is_finite(altura) or altura<.55 or not terreno.admite_vegetacion(punto):
			continue
		var cerca := false
		for arbol: Node3D in arboleda.get_children():
			var posicion := arbol.global_position
			if Vector2(posicion.x,posicion.z).distance_squared_to(punto)<16.0:
				cerca = true
				break
		if cerca:
			continue
		var arbol := PALMERAS.crear(i,.95+float(i%3)*.13)
		arboleda.add_child(arbol)
		arbol.global_position = Vector3(punto.x,altura-.11,punto.y)
		arbol.rotation.y = fmod(float(i)*2.399,TAU)

static func conservar_mata(punto: Vector2, tono: float) -> bool:
	if not SECCION.has_point(punto):return true
	var distancia:=T.distancia_a_tramo(punto,T.CAMINO)
	if distancia<3.6:return false
	if distancia>=16.0:return true
	var agrupacion:=0.0
	for mancha: Rect2 in MANCHAS:
		if not mancha.has_point(punto):continue
		var radio:=((punto-mancha.get_center())/(mancha.size*.5)).length()
		agrupacion=maxf(agrupacion,1.0-smoothstep(.5,1.0,radio))
	return tono<=maxf(agrupacion,smoothstep(11.0,16.0,distancia)*.8)
