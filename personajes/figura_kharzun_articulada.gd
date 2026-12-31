extends FiguraHabitante
const POSTURA := preload("res://personajes/postura_erguida_kharzun.gd")

## Usa el rig ajustado a la pose neutra de un modelo recibido sin animaciones.
@export var oficio_de_kharzun: StringName

func _ready() -> void:
	super._ready()
	oficio = oficio_de_kharzun

func animar(delta: float, velocidad: Vector3, maxima: float, en_suelo: bool, _direccion := Vector3.FORWARD) -> void:
	animar_movimiento(delta, velocidad, maxima, en_suelo)

func _process(delta: float) -> void:
	super._process(delta)
	if esqueleto != null and _puede_animarse() and _animacion_en_alcance(delta):
		var peso := 1.0-smoothstep(.05,.32,maxf(_rapidez,_rapidez_objetivo))
		POSTURA.aplicar(esqueleto,_huesos,_reposos,-global_basis.z,peso)
