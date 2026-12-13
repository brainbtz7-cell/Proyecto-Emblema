extends "res://interfaz/combate_de_prueba.gd"
## Se carga después de los autoloads. Omite arena y efectos para probar solo la espera.
var cierres := 0
func _ready() -> void:pass
func _cerrar() -> void:cierres+=1
