extends RefCounted
## Los claros y manchas son los mismos en el continente y al mirar desde Junco.
const T := preload("res://mundo/salbruma/trazado_salbruma.gd")
const SECCION := Rect2(-40,14,90,37)
const MANCHAS: Array[Rect2] = [
	Rect2(-35,22,13,7), Rect2(-33,37,16,9),
	Rect2(-20,20,13,5), Rect2(-16,36,14,7),
	Rect2(24,31,11,8), Rect2(31,16,13,8),
	Rect2(39,37,10,8)
]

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
