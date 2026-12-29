extends OmniLight3D
## Cada llama tiene su propio ritmo. Las brasas se emiten solo cerca de la cámara.
const MALLA_BRASA := preload("res://mundo/riscabruna/modulos_cantera/brasa.tres")
const DISTANCIA_DE_BRASAS := 18.0
const DISTANCIA_DE_LUZ := 45.0
const INTERVALO_DE_BRILLO := 1.0 / 30.0

@export var fase := 0.0
@export var energia_base := 2.1
@export var origen_de_brasas := Vector3.ZERO
var _tiempo := 0.0
var _intervalo := 0.0
var _brasas: CPUParticles3D

func _ready() -> void:
	_brasas = get_node_or_null("Brasas") as CPUParticles3D
	if _brasas == null:
		_brasas = _crear_brasas()
		add_child(_brasas)
	_brasas.emitting = false
	light_energy = energia_base

func _crear_brasas() -> CPUParticles3D:
	var brasas := CPUParticles3D.new()
	brasas.name = "Brasas"
	brasas.position = origen_de_brasas
	brasas.mesh = MALLA_BRASA
	brasas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	brasas.amount = 5
	brasas.lifetime = 1.28
	brasas.lifetime_randomness = .54
	brasas.randomness = .79
	brasas.preprocess = .35
	brasas.local_coords = false
	brasas.direction = Vector3.UP
	brasas.spread = 29.0
	brasas.initial_velocity_min = .27
	brasas.initial_velocity_max = .61
	brasas.gravity = Vector3(.018, .14, -.025)
	brasas.scale_amount_min = .48
	brasas.scale_amount_max = 1.05
	var color := Gradient.new()
	color.offsets = PackedFloat32Array([0.0, .12, .56, 1.0])
	color.colors = PackedColorArray([Color(1, .72, .28, 0), Color(1, .63, .20, 1), Color(1, .30, .07, .7), Color(.69, .08, .03, 0)])
	brasas.color_ramp = color
	return brasas

func _process(delta: float) -> void:
	_tiempo += delta
	_intervalo += delta
	if _intervalo < INTERVALO_DE_BRILLO:
		return
	_intervalo = fmod(_intervalo, INTERVALO_DE_BRILLO)
	var camara := get_viewport().get_camera_3d()
	var distancia := INF if camara == null else camara.global_position.distance_squared_to(global_position)
	var cerca := distancia < DISTANCIA_DE_BRASAS * DISTANCIA_DE_BRASAS
	if _brasas.emitting != cerca:
		_brasas.emitting = cerca
	if distancia < DISTANCIA_DE_LUZ * DISTANCIA_DE_LUZ:
		var t := _tiempo + fase
		var variacion := .047 * sin(t * 3.72) + .026 * sin(t * 6.83 + .37) + .019 * sin(t * 9.41)
		light_energy = energia_base * (1.0 + variacion)
