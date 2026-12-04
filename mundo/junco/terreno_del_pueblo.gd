@tool
extends "res://mundo/junco/terreno_de_junco.gd"
## Una única superficie física une los tres barrios; no publica alturas del continente.
func _calcular_altura(_ruido: FastNoiseLite,x: float,z: float) -> float:
	var ciudad_x := x+global_position.x
	var borde_x := maxf((-33-ciudad_x)/9,(ciudad_x-101)/10)
	var h := 1.25+.025*sin(ciudad_x*.4)*sin(z*.4)
	h -= smoothstep(0,1,borde_x)*2.0
	h -= smoothstep(20.8,27,absf(z))*2.0
	return h
