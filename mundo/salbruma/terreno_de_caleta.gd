@tool
extends Terreno
@export var interior := false
## Terraza de ribera aislada, para los renegados. No altera el relieve de la ruta civil.
func _calcular_altura(ruido: FastNoiseLite, x: float, z: float) -> float:
	if interior:
		var borde := maxf(absf(x)/35,absf(z)/12)
		return lerpf(1.25,-3.4,smoothstep(.98,1.12,borde))
	var radio := Vector2(x / 1.18, z).length()
	var orilla := lerpf(1.25 + ruido.get_noise_2d(x*3,z*3)*.6, -3.4, smoothstep(22, 36, radio))
	var sendero := (1.0-smoothstep(2.4,4.2,absf(z)))*(1.0-smoothstep(35,38,absf(x)))
	return lerpf(orilla,1.25,sendero)

func _publicar_mapa_de_altura() -> void:
	# El recorte utiliza materiales propios: no reemplaza el mapa global de la ruta civil.
	pass
