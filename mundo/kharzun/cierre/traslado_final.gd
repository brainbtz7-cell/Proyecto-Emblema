extends "res://mundo/kharzun/salida_de_prueba.gd"
## Reutiliza la preparación y cambio de escena; no ofrece ninguna salida de prueba.
signal fallo(texto: String)
var confirmar_fin: Callable
func iniciar(datos: Dictionary) -> void:
	if ocupado:return
	ocupado=true;await _viajar(datos)
func _guardar_llegada(datos: Dictionary) -> bool:return confirmar_fin.is_valid() and confirmar_fin.call(datos)
func _fallar(texto: String) -> void:
	_liberar();fallo.emit(texto)
