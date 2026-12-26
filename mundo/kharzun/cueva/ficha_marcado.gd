extends FichaRival
## Sustituye solo la resolución de este encuentro narrativo, conservando el motor común.
@export_range(1,6,1) var rondas_narrativas := 3
func crear_motor(reglas: ReglasDeCombate,datos: Dictionary) -> MotorDeCombate:
	var motor:=preload("res://mundo/kharzun/cueva/motor_marcado.gd").new(reglas,datos)
	motor.rondas_previstas=rondas_narrativas
	return motor
