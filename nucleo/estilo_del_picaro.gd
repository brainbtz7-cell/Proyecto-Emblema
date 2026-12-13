class_name EstiloDelPicaro
extends EstiloConHitos
## Variantes fijas al crear personaje; elecciones N2–4 con el contrato compartido.
func _init(variante := "duelista") -> void:
	_estilo = "asesino" if variante=="asesino" else "duelista"
	kit = load("res://nucleo/combate/kit_asesino_prueba.tres") if _estilo=="asesino" else load("res://nucleo/combate/kit_duelista_prueba.tres")
	_arma = kit.arma().id
func nombre_clase() -> String:return "Pícaro"
