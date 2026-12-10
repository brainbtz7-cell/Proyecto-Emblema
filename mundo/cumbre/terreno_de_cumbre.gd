extends Terreno
## El ascenso conserva la circulación horizontal y eleva tres terrazas entre quebradas.
@export var ascenso := false
const CORTES := [-14.0, 0.0, 14.0]

func altura_del_camino(x: float) -> float:
	return 1.25 + clampf((x+31.0)/62.0,0,1)*14.0 if ascenso else 1.25

func _calcular_altura(ruido: FastNoiseLite,x: float,z: float) -> float:
	var h := altura_del_camino(x)
	if ascenso:
		for corte: float in CORTES:
			if absf(x-corte)<3.4 and absf(z)<11:return -7.0
	var borde := smoothstep(8,20,absf(z))
	return h+borde*(5.0+ruido.get_noise_2d(x*3,z*3)*2.2)

func _publicar_mapa_de_altura() -> void:
	pass
