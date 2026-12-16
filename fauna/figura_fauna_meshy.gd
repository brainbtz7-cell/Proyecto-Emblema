extends FiguraFauna
## Presentación Meshy: reutiliza los gestos/timings del combate y la marcha articulada existente.
## Clips opcionales del creador; Escarión usa su rig sin clips mediante la misma marcha IK.
@export var reposo: StringName = &""
@export var caminar: StringName = &""
@export var correr: StringName = &""
## Velocidades de referencia visuales, sin cambiar velocidad o alcance del animal.
@export var velocidad_clip_marcha := 1.5
@export var umbral_carrera := 3.0
@export var velocidad_clip_carrera := 5.0
## Alias del rig recibido; el cuerpo y sus pesos permanecen intactos.
@export var articulaciones: Dictionary[String,String] = {}
@export var plantas: Array[String] = []
## Ajuste visual limitado de apoyo; no modifica colisiones ni suprime fases aéreas de carrera.
@export var margen_apoyo := .004
@export var altura_region_apoyo := .14
@export var maximo_ajuste_apoyo := .18
var animador: AnimationPlayer
var clip_actual: StringName = &""
var estado := "reposo"
var apoyo := preload("res://fauna/apoyo_patas_meshy.gd").new()
@onready var visual: Node3D = $Visual
func nombre_articulacion(alias: String) -> String:
	return articulaciones.get(alias,alias)
func _ready() -> void:
	super._ready()
	for alias: String in articulaciones:
		if _huesos.has(articulaciones[alias]):_huesos[alias] = _huesos[articulaciones[alias]]
	if not reposo.is_empty():
		var lista := find_children("*","AnimationPlayer",true,false)
		if not lista.is_empty():
			animador = lista[0] as AnimationPlayer
			animador.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
			for nombre in animador.get_animation_library_list():
				var copia := animador.get_animation_library(nombre).duplicate(true) as AnimationLibrary
				animador.remove_animation_library(nombre)
				animador.add_animation_library(nombre,copia)
			for clip in [reposo,caminar,correr]:
				if animador.has_animation(clip):animador.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	apoyo.preparar(visual,esqueleto,plantas,altura_region_apoyo)
	_process(0)
func _process(delta: float) -> void:
	if esqueleto==null:return
	visual.position.y = 0.0
	if animador==null:
		super._process(delta)
		estado = "caminar" if _rapidez>.1 else "reposo"
	else:
		estado = "carrera" if _rapidez>umbral_carrera else "caminar" if _rapidez>.1 else "reposo"
		var clip := correr if estado=="carrera" else caminar if estado=="caminar" else reposo
		if clip!=clip_actual and animador.has_animation(clip):
			animador.play(clip,.15)
			clip_actual = clip
		var ritmo := clampf(_rapidez/maxf(.1,velocidad_clip_carrera if estado=="carrera" else velocidad_clip_marcha),.2,1.8) if estado!="reposo" else 1.0
		animador.advance(delta*ritmo)
		_tiempo += delta
		_girar("Cabeza",Vector3.RIGHT,.45*_golpe+.10*_impacto-.10*_guardia)
		_girar("Cuerpo",Vector3.RIGHT,-.07*_carga-.12*_caida)
		_girar("Cuerpo",Vector3.FORWARD,.45*_caida)
		_girar("Cola",Vector3.UP,.12*_golpe)
	if estado!="carrera" and _caida<.01:
		var p := apoyo.punto_mas_bajo()
		if p.is_finite():
			var suelo := Suelo.altura_en(self,p.x,p.z)
			if is_nan(suelo):suelo = global_position.y
			visual.position.y = clampf((suelo+margen_apoyo-p.y)/maxf(.001,global_basis.y.length()),-maximo_ajuste_apoyo,maximo_ajuste_apoyo)
func restaurar_pose() -> void:
	super.restaurar_pose()
	clip_actual = &""
	if is_node_ready():_process(0.0)

func _apuntar(i: int,destino: Vector3) -> void:
	# En el rig importado, el eje Y del hueso no siempre apunta a su hijo.
	var hijos := esqueleto.get_bone_children(i)
	if hijos.is_empty():return
	var actual := esqueleto.get_bone_global_pose(i)
	var hijo := esqueleto.get_bone_global_pose(hijos[0])
	var eje := (hijo.origin-actual.origin).normalized()
	var direccion := (esqueleto.to_local(destino)-actual.origin).normalized()
	var nueva := Basis(Quaternion(eje,direccion))*actual.basis.orthonormalized()
	var padre := esqueleto.get_bone_parent(i)
	var base := esqueleto.get_bone_global_pose(padre).basis.orthonormalized() if padre>=0 else Basis.IDENTITY
	esqueleto.set_bone_pose_rotation(i,(base.inverse()*nueva).get_rotation_quaternion().normalized())
