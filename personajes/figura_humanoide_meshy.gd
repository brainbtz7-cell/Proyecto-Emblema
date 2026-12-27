extends FiguraHabitante
## Reproduce clips recibidos; conserva el movimiento, las interacciones y el cuerpo físico del NPC.
@export var clip_reposo: StringName=&"Reposo"
@export var clip_marcha: StringName=&"Caminar"
@export var clip_carrera: StringName=&"Correr"
## Escena separada: el hueso ApoyoLaud ya contiene el montaje ajustado para cada animación.
@export var instrumento: PackedScene
## Velocidades de referencia del ciclo, sin modificar la velocidad real del actor.
@export var marcha_de_referencia:=1.5
@export var carrera_de_referencia:=4.0
var animador: AnimationPlayer
var clip_actual: StringName=&""
var enlace_instrumento: BoneAttachment3D
var _clip_accion: StringName=&""
var _tiempo_accion:=0.0
var _accion_clip: Tween
var _derrotado:=false

func _ready() -> void:
	super()
	var encontrados:=find_children("*","AnimationPlayer",true,false)
	if encontrados.is_empty():push_error("Falta el reproductor del personaje: "+str(scene_file_path));return
	animador=encontrados[0] as AnimationPlayer
	animador.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for nombre: StringName in animador.get_animation_list():
		animador.get_animation(nombre).loop_mode=Animation.LOOP_LINEAR if nombre in [&"Reposo",&"Caminar",&"Correr",&"TocarDePie",&"TocarSentado",&"TocarCaminando"] else Animation.LOOP_NONE
	if instrumento!=null:
		enlace_instrumento=BoneAttachment3D.new()
		enlace_instrumento.name="LaudSeparado"
		enlace_instrumento.bone_name="ApoyoLaud"
		esqueleto.add_child(enlace_instrumento)
		var modelo:=instrumento.instantiate() as Node3D
		# El hueso conserva ejes locales de Blender; la geometría separada ya usa Y-arriba.
		modelo.rotation.x=PI/2
		enlace_instrumento.add_child(modelo)
	# Preparar también las figuras ocultas evita mostrar la pose de importación al revelarlas.
	var inicial:=_elegir_clip()
	if animador.has_animation(inicial):
		animador.play(inicial,0)
		animador.advance(0)
		clip_actual=inicial
	_process(0)

func _elegir_clip() -> StringName:
	return clip_carrera if _rapidez>rapidez_de_carrera else clip_marcha if _rapidez>.08 else clip_reposo

func _process(delta: float) -> void:
	if animador==null or esqueleto==null or not _puede_animarse():return
	if not _animacion_en_alcance(delta):return
	_tiempo+=delta
	_rapidez=lerpf(_rapidez,_rapidez_objetivo,1-exp(-10*delta))
	var accion:=not _clip_accion.is_empty()
	var clip: StringName=_clip_accion if accion else _elegir_clip()
	if not animador.has_animation(clip):clip=clip_reposo
	if clip!=clip_actual:
		animador.play(clip,.10 if not accion else .04)
		clip_actual=clip
	if accion:
		animador.advance(delta)
		animador.seek(_tiempo_accion,true)
	else:
		var moviendo:=clip in [clip_marcha,clip_carrera,&"TocarCaminando"]
		var referencia:=carrera_de_referencia if clip==clip_carrera else marcha_de_referencia
		var ritmo:=clampf(_rapidez/maxf(.1,referencia),.3,1.8) if moviendo else 1.0
		animador.advance(delta*ritmo)
	if ajustar_relieve and not _derrotado:_apoyar_pies()

func _apoyar_pies() -> void:
	if not is_instance_valid(_cuerpo):_buscar_cuerpo()
	var excluir: Array[RID]=[]
	if is_instance_valid(_cuerpo):excluir.append(_cuerpo.get_rid())
	for lado: String in ["Derecho","Izquierdo"]:
		var pie:=esqueleto.find_bone("Pie"+lado)
		if pie<0:continue
		var pose:=esqueleto.get_bone_global_pose(pie)
		var mundo:=esqueleto.to_global(pose.origin)
		var suelo:=Suelo.altura_en(self,mundo.x,mundo.z,excluir)
		if is_nan(suelo):continue
		var ajuste:=clampf(suelo-global_position.y,-ajuste_suelo,ajuste_suelo)
		if absf(ajuste)<.005:continue
		mundo.y+=ajuste
		IKDeDosHuesos.resolver(esqueleto,_reposos,_huesos["Muslo"+lado],_huesos["Pierna"+lado],pie,mundo,global_basis.orthonormalized()*Vector3.FORWARD)
		var padre:=esqueleto.get_bone_parent(pie)
		var base:=esqueleto.get_bone_global_pose(padre).basis.orthonormalized()
		esqueleto.set_bone_pose_rotation(pie,(base.inverse()*pose.basis.orthonormalized()).get_rotation_quaternion())

func _iniciar_clip(clip: StringName,carga: float,contacto: float,regreso: float) -> void:
	if animador==null or not animador.has_animation(clip):return
	if _accion_clip!=null and _accion_clip.is_valid():_accion_clip.kill()
	_clip_accion=clip
	_tiempo_accion=0
	var largo:=animador.get_animation(clip).length
	_accion_clip=create_tween()
	_accion_clip.tween_property(self,"_tiempo_accion",largo*.36,maxf(.001,carga))
	_accion_clip.tween_property(self,"_tiempo_accion",largo*.68,maxf(.001,contacto))
	_accion_clip.tween_property(self,"_tiempo_accion",largo,maxf(.001,regreso))
	_accion_clip.tween_callback(func() -> void:
		if not _derrotado:_clip_accion=&""
	)
	_process(0)

func animar_caida(duracion: float) -> void:
	if animador==null or not animador.has_animation(&"Derrota"):return
	_derrotado=true
	_iniciar_clip(&"Derrota",duracion*.36,duracion*.32,duracion*.32)
	await _accion_clip.finished
	if is_inside_tree():
		animador.advance(.10)
		_process(0)

func restaurar_pose() -> void:
	_rapidez=0
	_rapidez_objetivo=0
	_clip_accion=&""
	_derrotado=false
	if _accion_clip!=null and _accion_clip.is_valid():_accion_clip.kill()
	if animador!=null:
		clip_actual=&""
		animador.stop()
		_process(0)
