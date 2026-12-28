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
var _velocidad_animada:=0.0
var _apoyo_por_pata: Array[Vector3i]=[]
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
	if especie==1:
		for nombre: String in plantas:
			var pie:=esqueleto.find_bone(nombre)
			var inferior:=esqueleto.get_bone_parent(pie) if pie>=0 else -1
			var superior:=esqueleto.get_bone_parent(inferior) if inferior>=0 else -1
			_apoyo_por_pata.append(Vector3i(superior,inferior,pie))
	_process(0)

func _process(delta: float) -> void:
	if animador==null or esqueleto==null:return
	delta=_paso_visual(delta)
	if delta<0:return
	visual.position.y=0
	var accion:=not _clip_accion.is_empty()
	_velocidad_animada=lerpf(_velocidad_animada,_rapidez,1.0-exp(-13.0*delta)) if delta>0 else _rapidez
	var umbral := umbral_carrera*.86 if estado=="carrera" else umbral_carrera
	estado="derrota" if _cayendo else "ataque" if accion else "carrera" if _velocidad_animada>umbral else "caminar" if _velocidad_animada>.1 else "reposo"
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
		var ritmo:=clampf(_velocidad_animada/maxf(.1,referencia),.2,maximo_ritmo) if estado!="reposo" else 1.0
		animador.advance(delta*ritmo)
	if not _cayendo:
		_girar("Cabeza",Vector3.RIGHT,-.07*_guardia+.08*_impacto)
		_ajustar_apoyo(accion)

func _ajustar_apoyo(accion: bool) -> void:
	var cuerpo := get_parent() as CharacterBody3D
	if cuerpo!=null and not cuerpo.is_on_floor():return
	var individual:=not accion and cuerpo!=null and not _apoyo_por_pata.is_empty() and _intervalo_anterior<=0.0
	var puntos: PackedVector3Array=apoyo.puntos_de_apoyo(_apoyo_por_pata.size()) if individual else PackedVector3Array([apoyo.punto_mas_bajo()])
	var pisos:=PackedFloat32Array()
	pisos.resize(puntos.size())
	pisos.fill(NAN)
	var correccion:=-INF
	for indice in puntos.size():
		var punto:=puntos[indice]
		if not punto.is_finite():continue
		var referencia:=Vector3(punto.x,global_position.y,punto.z)
		var contacto:=Suelo.apoyo_cercano(self,referencia,.27,.35)
		var suelo: float=global_position.y
		if not contacto.is_empty() and contacto.normal.y>.70:suelo=contacto.position.y
		pisos[indice]=suelo+.004
		var compensacion:=pisos[indice]-punto.y
		# En Escarión el cuerpo no se alza entero por una sola pata en un canto.
		if individual:compensacion=minf(compensacion,global_position.y+.055-punto.y)
		correccion=maxf(correccion,compensacion)
	if not is_finite(correccion):return
	var escala_y:=maxf(.001,global_basis.y.length())
	if estado=="carrera":correccion=maxf(0,correccion)
	visual.position.y=clampf(correccion/escala_y,-ajuste_maximo,ajuste_maximo)
	if not individual:return
	for i in puntos.size():
		var falta:=pisos[i]-puntos[i].y-visual.position.y*escala_y
		if is_finite(falta) and falta>.012:_acomodar_pata(_apoyo_por_pata[i],minf(falta,.14))

func _acomodar_pata(cadena: Vector3i, altura: float) -> void:
	if cadena.x<0:return
	var superior:=esqueleto.get_bone_global_pose(cadena.x)
	var medio:=esqueleto.get_bone_global_pose(cadena.y)
	var pie:=esqueleto.get_bone_global_pose(cadena.z)
	var destino:=pie.origin+esqueleto.global_basis.inverse()*(Vector3.UP*altura)
	var a:=superior.origin.distance_to(medio.origin)
	var b:=medio.origin.distance_to(pie.origin)
	var linea:=superior.origin.direction_to(destino)
	var polo:=(medio.origin-superior.origin).slide(linea)
	if a<.008 or b<.008 or polo.length_squared()<.00001:return
	var distancia:=clampf(superior.origin.distance_to(destino),absf(a-b)+.002,a+b-.002)
	var avance:=(a*a-b*b+distancia*distancia)/(2*distancia)
	var codo:=superior.origin+linea*avance+polo.normalized()*sqrt(maxf(0,a*a-avance*avance))
	_girar_hacia(cadena.x,cadena.y,codo)
	_girar_hacia(cadena.y,cadena.z,superior.origin+linea*distancia)
	var base:=esqueleto.get_bone_global_pose(cadena.y).basis.orthonormalized()
	esqueleto.set_bone_pose_rotation(cadena.z,(base.inverse()*pie.basis.orthonormalized()).get_rotation_quaternion())

func _girar_hacia(hueso: int, hijo: int, destino: Vector3) -> void:
	var pose:=esqueleto.get_bone_global_pose(hueso)
	var tramo:=pose.origin.direction_to(esqueleto.get_bone_global_pose(hijo).origin)
	var destino_local:=pose.origin.direction_to(destino)
	var giro:=Basis(Quaternion(tramo,destino_local))
	var padre:=esqueleto.get_bone_parent(hueso)
	var base:=esqueleto.get_bone_global_pose(padre).basis.orthonormalized() if padre>=0 else Basis.IDENTITY
	esqueleto.set_bone_pose_rotation(hueso,(base.inverse()*giro*pose.basis).orthonormalized().get_rotation_quaternion())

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
	_velocidad_animada=0.0
	_tiempo_accion=0
	clip_actual=&""
	if animador:
		animador.play(&"Reposo")
		animador.seek(0,true)
		_process(0)
