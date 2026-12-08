class_name EstiloDelPicaro
extends EstiloConHitos
## Solo Duelista tiene núcleo jugable; no inventa el abanico temprano pendiente.
func _init() -> void:
	_estilo = "duelista"
	kit = preload("res://nucleo/combate/kit_duelista_prueba.tres")
	_arma = kit.arma().id
func nombre_clase() -> String:return "Pícaro"
