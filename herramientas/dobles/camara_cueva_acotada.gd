extends Node3D
var impulso_de_carrera:=0.0
var encuadrada:=false
func encuadrar_combate(_rival: Node3D) -> void:encuadrada=true
func restaurar_exploracion() -> void:encuadrada=false
func centrar() -> void:pass
