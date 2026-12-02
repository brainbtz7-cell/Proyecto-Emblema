@tool
extends Terreno
## Terraza de ribera aislada, para los renegados. No altera el relieve de la ruta civil.
func _calcular_altura(ruido: FastNoiseLite, x: float, z: float) -> float:
	var radio := Vector2(x / 1.18, z).length()
	return lerpf(1.25 + ruido.get_noise_2d(x*3,z*3)*.6, -3.4, smoothstep(22, 36, radio))

func _publicar_mapa_de_altura() -> void:
	# El recorte utiliza materiales propios: no reemplaza el mapa global de la ruta civil.
	pass
