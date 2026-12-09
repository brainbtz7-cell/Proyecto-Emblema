extends Terreno
## Terraza firme; las laderas empiezan después del recinto transitable.
@export var recinto := Rect2(-70,-62,140,124)

func _calcular_altura(ruido: FastNoiseLite,x: float,z: float) -> float:
	var fuera_x := maxf(recinto.position.x-x,x-recinto.end.x)
	var fuera_z := maxf(recinto.position.y-z,z-recinto.end.y)
	var fuera := maxf(fuera_x,fuera_z)
	return 1.25+smoothstep(5,24,fuera)*(6.5+ruido.get_noise_2d(x*2,z*2)*1.4)

func _publicar_mapa_de_altura() -> void:
	pass
