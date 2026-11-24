class_name FiguraKlaimyr
extends Figura
## Animación del modelo histórico deslizante y contrato compartido de armas.
## FiguraPortavoz hereda este contrato y anima el nuevo esqueleto bípedo.
@export_group("Deslizamiento Klaimyr")
## Ritmo de ondulación por metro.
@export var ritmo_de_cola := 2.5
## Desplazamiento lateral máximo de la cola.
@export var ondulacion := .12
## Oscilación suave en reposo.
@export var respiracion := .012
## El arma es visual; no aporta estadísticas ni alcance físico.
@export var amplitud_del_tridente := .85

var _ritmo := 0.0
var _esfuerzo := 0.0
var _aire := 0.0
var _carrera := 0.0
var _vertical := 0.0
var _sonido_acumulado := 0.0
@onready var _cola_visual := get_node_or_null("Inclinacion/Giro/Falda/Cola") as MeshInstance3D
@onready var _cola_material: ShaderMaterial = _cola_visual.material_override if _cola_visual != null else null

func _ready() -> void:
	# Cada copia del duelo debe tener su propia fase de cola.
	_cola_material = _cola_material.duplicate() as ShaderMaterial
	$Inclinacion/Giro/Falda/Cola.material_override = _cola_material

func animar(delta: float, velocidad: Vector3, velocidad_maxima: float, en_el_suelo: bool, direccion: Vector3, carrera := 0.0) -> void:
	var rapidez := Vector2(velocidad.x, velocidad.z).length()
	_esfuerzo = lerpf(_esfuerzo, clampf(rapidez / velocidad_maxima, 0, 1), _hacia(8, delta))
	_aire = lerpf(_aire, 0.0 if en_el_suelo or nadando else 1.0, _hacia(10, delta))
	_carrera = carrera
	_vertical = velocidad.y
	if direccion.length_squared() > .001:
		global_rotation.y = lerp_angle(global_rotation.y, atan2(-direccion.x, -direccion.z), _hacia(rapidez_de_giro, delta))
	# Conserva los sonidos disponibles; los contactos acompañan la cola, no unos pies.
	if en_el_suelo and not nadando and rapidez > .5:
		_sonido_acumulado += delta * rapidez
		if _sonido_acumulado > 1.5:
			_sonido_acumulado = 0
			Sonido.efecto_en(_superficie(), global_position)
	if not _ambiente_iniciado:
		_ambiente_iniciado = true
		Sonido.iniciar_ambiente(get_tree())

func _process(delta: float) -> void:
	_tiempo += delta
	_ritmo += delta * (.8 + _esfuerzo * ritmo_de_cola * 3)
	_cola_material.set_shader_parameter("fase", _ritmo)
	_cola_material.set_shader_parameter("amplitud", ondulacion * (.12 + _esfuerzo + (.8 if nadando else 0.0)))
	scale = scale.lerp(Vector3.ONE, _hacia(11, delta))
	_inclinacion.rotation.x = lerpf(_inclinacion.rotation.x, (-.65 if nadando else -.045 * _esfuerzo - .025 * _carrera), _hacia(8, delta))
	_torso.position.y = .68 + sin(_tiempo * 2.1) * respiracion
	_cabeza.rotation.x = clampf(_vertical * .02, -.15, .15) * _aire
	_brazo_izquierdo.rotation = Vector3(guardia_de_combate * .55, 0, -.12 - _aire * .25)
	_brazo_derecho.rotation = Vector3(golpe_de_combate * amplitud_del_tridente + guardia_de_combate * .5, 0, .1 + _aire * .2)
	if nadando:
		_brazo_izquierdo.rotation = Vector3(sin(_ritmo * 1.2) * .35, 0, -.55)
		_brazo_derecho.rotation = Vector3(-sin(_ritmo * 1.2) * .35, 0, .55)
	_falda.rotation.y = sin(_ritmo) * .015 * _esfuerzo
	if _avance_de_la_vuelta < 1:
		_avance_de_la_vuelta = minf(_avance_de_la_vuelta + delta / duracion_de_la_vuelta, 1)
		_giro.rotation.y = TAU * ease(_avance_de_la_vuelta, .4)
	else:
		_giro.rotation.y = 0
	_proximo_parpadeo -= delta
	_ojos.visible = _proximo_parpadeo > 0
	if _proximo_parpadeo < -.1:
		_proximo_parpadeo = randf_range(2, 5)
