@tool
extends Terreno
## Terraza de montaña. El centro se mantiene firme; los bordes forman laderas visibles.
func _calcular_altura(ruido: FastNoiseLite,x: float,z: float) -> float:
	var ladera := smoothstep(12,24,absf(z))
	return 1.25+ladera*(4.0+ruido.get_noise_2d(x*3,z*3)*1.3)

func _publicar_mapa_de_altura() -> void:
	# Material regional propio: no reemplaza el mapa global de los shaders costeros.
	pass
