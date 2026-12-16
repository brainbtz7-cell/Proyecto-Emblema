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
## El galope retargeteado necesita más recorrido vertical que la marcha.
@export var maximo_ajuste_carrera := .75
## El idle retargeteado del Uscita levanta ambas pezuñas delanteras. Su postura
## neutra de enlace sí tiene cuatro apoyos; conserva la animación de cabeza/cola.
@export var reposo_con_apoyos_neutros := false
@export var mezcla_apoyo_reposo := .25
var _peso_apoyo_reposo := 0.0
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
	delta=_paso_visual(delta)
	if delta<0:return
	visual.position.y = 0.0
	if animador==null:
		super._animar_figura(delta)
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
		var destino_reposo := 1.0 if reposo_con_apoyos_neutros and estado=="reposo" else 0.0
		_peso_apoyo_reposo=destino_reposo if delta<=0 else move_toward(_peso_apoyo_reposo,destino_reposo,delta/maxf(.01,mezcla_apoyo_reposo))
		if _peso_apoyo_reposo>.001:
			for i in esqueleto.get_bone_count():
				var nombre := str(esqueleto.get_bone_name(i))
				if nombre.begins_with("head_") or nombre.begins_with("tail_"):continue
				var neutra := esqueleto.get_bone_rest(i)
				esqueleto.set_bone_pose_position(i,esqueleto.get_bone_pose_position(i).lerp(neutra.origin,_peso_apoyo_reposo))
				esqueleto.set_bone_pose_rotation(i,esqueleto.get_bone_pose_rotation(i).slerp(neutra.basis.get_rotation_quaternion(),_peso_apoyo_reposo))
		_girar("Cabeza",Vector3.RIGHT,.45*_golpe+.10*_impacto-.10*_guardia)
		_girar("Cuerpo",Vector3.RIGHT,-.07*_carga-.12*_caida)
		_girar("Cuerpo",Vector3.FORWARD,.45*_caida)
		_girar("Cola",Vector3.UP,.12*_golpe)
	if _caida<.01:
		var p := apoyo.punto_mas_bajo()
		if p.is_finite():
			var suelo := Suelo.altura_en(self,p.x,p.z)
			if is_nan(suelo):suelo = global_position.y
			var ajuste := (suelo+margen_apoyo-p.y)/maxf(.001,global_basis.y.length())
			# El galope fuente baja alguna pezuña bajo el plano. Sólo se eleva;
			# nunca se baja al animal cuando todas las patas están en fase aérea.
			if estado=="carrera":ajuste=maxf(0,ajuste)
			var maximo := maximo_ajuste_carrera if estado=="carrera" else maximo_ajuste_apoyo
			visual.position.y = clampf(ajuste,-maximo,maximo)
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
