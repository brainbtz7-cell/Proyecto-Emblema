extends FiguraFauna
## Cinco clips sobre el rig recibido; no calcula daño, recompensas ni movimiento del actor.
## Equivalencias para gestos y accesorios de los encuentros existentes.
@export var articulaciones: Dictionary[String,String]={}
## Huesos de las plantas, compartidos por el apoyo optimizado.
@export var plantas: Array[String]=[]
## Velocidades de lectura de los clips, editables por especie.
@export var velocidad_marcha:=1.5
@export var velocidad_carrera:=4.0
@export var umbral_carrera:=2.5
## Techo de reproducción; permite calibrar los pasos cortos de los crustáceos sin acelerarlos físicamente.
@export var maximo_ritmo:=1.8
## Límite de compensación sobre relieve: solo mueve la figura, no su colisión.
@export var ajuste_maximo:=.25
@export var region_plantas:=.14
## Segundos para mezclar el inicio de un ataque o caída con la pose anterior.
@export_range(0.0,.3,.005) var mezcla_accion:=.04
var animador: AnimationPlayer
var apoyo:=preload("res://fauna/apoyo_patas_meshy.gd").new()
var estado:="reposo"
var clip_actual: StringName=&""
var _clip_accion: StringName=&""
var _tiempo_accion:=0.0
var _cayendo:=false
@onready var visual: Node3D=$Visual

func nombre_articulacion(alias: String) -> String:return articulaciones.get(alias,alias)

func _ready() -> void:
	super._ready()
	for alias: String in articulaciones:
		if _huesos.has(articulaciones[alias]):_huesos[alias]=_huesos[articulaciones[alias]]
	var encontrados:=find_children("*","AnimationPlayer",true,false)
	if encontrados.is_empty():push_error("Faltan los cinco clips de la fauna: "+str(scene_file_path));return
	animador=encontrados[0] as AnimationPlayer
	animador.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for clip: StringName in [&"Reposo",&"Caminar",&"Correr",&"Ataque",&"Derrota"]:
		if not animador.has_animation(clip):push_error("Falta el clip "+str(clip));continue
		animador.get_animation(clip).loop_mode=Animation.LOOP_LINEAR if clip in [&"Reposo",&"Caminar",&"Correr"] else Animation.LOOP_NONE
	apoyo.preparar(visual,esqueleto,plantas,region_plantas)
	_process(0)

func _process(delta: float) -> void:
	if animador==null or esqueleto==null:return
	delta=_paso_visual(delta)
	if delta<0:return
	visual.position.y=0
	var accion:=not _clip_accion.is_empty()
	estado="derrota" if _cayendo else "ataque" if accion else "carrera" if _rapidez>umbral_carrera else "caminar" if _rapidez>.1 else "reposo"
	var clip: StringName=_clip_accion if accion else &"Correr" if estado=="carrera" else &"Caminar" if estado=="caminar" else &"Reposo"
	if clip!=clip_actual:
		animador.play(clip,.12 if not accion else mezcla_accion)
		clip_actual=clip
	if accion:
		# Seek coloca la pose, pero no consume el tiempo de mezcla de la animación anterior.
		animador.advance(delta)
		animador.seek(_tiempo_accion,true)
	else:
		var referencia:=velocidad_carrera if estado=="carrera" else velocidad_marcha
		var ritmo:=clampf(_rapidez/maxf(.1,referencia),.2,maximo_ritmo) if estado!="reposo" else 1.0
		animador.advance(delta*ritmo)
	if not _cayendo:
		_girar("Cabeza",Vector3.RIGHT,-.07*_guardia+.08*_impacto)
		var p:=apoyo.punto_mas_bajo()
		if p.is_finite():
			var suelo:=Suelo.altura_en(self,p.x,p.z)
			if is_nan(suelo):suelo=global_position.y
			var ajuste:=(suelo+.004-p.y)/maxf(.001,global_basis.y.length())
			if estado=="carrera":ajuste=maxf(0,ajuste)
			visual.position.y=clampf(ajuste,-ajuste_maximo,ajuste_maximo)

func preparar_golpe(carga: float,avance: float,regreso: float,_fuerza: float) -> void:
	if _cayendo or animador==null:return
	if _accion and _accion.is_valid():_accion.kill()
	_clip_accion=&"Ataque"
	_tiempo_accion=0
	var largo:=animador.get_animation(&"Ataque").length
	_accion=create_tween()
	_accion.tween_property(self,"_tiempo_accion",largo*.36,maxf(.001,carga))
	_accion.tween_property(self,"_tiempo_accion",largo*.68,maxf(.001,avance))
	_accion.tween_property(self,"_tiempo_accion",largo,maxf(.001,regreso))
	_accion.tween_callback(func() -> void:_clip_accion=&"";_golpe=0)
	_process(0)

func animar_caida(duracion: float) -> void:
	if animador==null:return
	if _accion and _accion.is_valid():_accion.kill()
	_cayendo=true
	_clip_accion=&"Derrota"
	_tiempo_accion=0
	_rapidez=0
	_accion=create_tween()
	_accion.tween_property(self,"_tiempo_accion",animador.get_animation(&"Derrota").length,maxf(.001,duracion))
	_accion.parallel().tween_property(self,"_caida",1.0,maxf(.001,duracion))
	_process(0)
	await _accion.finished
	if is_inside_tree():
		animador.advance(mezcla_accion)
		_process(0)

func restaurar_pose() -> void:
	super.restaurar_pose()
	_clip_accion=&""
	_cayendo=false
	_tiempo_accion=0
	clip_actual=&""
	if animador:
		animador.play(&"Reposo")
		animador.seek(0,true)
		_process(0)
