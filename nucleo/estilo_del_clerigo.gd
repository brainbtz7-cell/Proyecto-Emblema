class_name EstiloDelClerigo
extends EstiloConHitos
## Las variantes conservan sus kits y el mismo contrato de guardado.

func _init(variante := "muro") -> void:
	_estilo = "asedio" if variante=="asedio" else "muro"
	kit = load("res://nucleo/combate/kit_asedio_prueba.tres") if _estilo=="asedio" else load("res://nucleo/combate/kit_muro_prueba.tres")
	_arma = kit.arma().id

func nombre_clase() -> String: return "Clérigo"
