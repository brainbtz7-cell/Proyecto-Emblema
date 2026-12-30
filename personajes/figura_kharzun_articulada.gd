extends FiguraHabitante
## Usa el rig ajustado a la pose neutra de un modelo recibido sin animaciones.
@export var oficio_de_kharzun: StringName

func _ready() -> void:
	super._ready()
	oficio = oficio_de_kharzun

func animar(delta: float, velocidad: Vector3, maxima: float, en_suelo: bool, _direccion := Vector3.FORWARD) -> void:
	animar_movimiento(delta, velocidad, maxima, en_suelo)
