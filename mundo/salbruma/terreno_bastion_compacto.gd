@tool
extends Terreno
## Un solo patio firme, con agua y roca alrededor; sin corredores vacíos entre salas.
func _calcular_altura(_ruido: FastNoiseLite,x: float,z: float) -> float:
	var borde := maxf(absf(x)/26,absf(z)/16)
	return lerpf(1.25,-3.5,smoothstep(1,1.15,borde))

func _publicar_mapa_de_altura() -> void:
	pass
