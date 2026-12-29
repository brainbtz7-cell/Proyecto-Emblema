extends Node3D
## Presentación del compañero: no tira dados, concede premios ni crea turnos.
const MODELO := preload("res://fauna/companeros/whiskerwolf/whiskerwolf.glb")
## Tamaño técnico provisional, independiente de las evoluciones futuras.
@export var escala_visual := 1.0
## El modelo fuente mira hacia +Z; la aventura usa -Z.
@export var giro_del_modelo := PI
## Separación mínima de la planta respecto al terreno, en lugar de elevar todo el clip 9 cm.
@export var margen_de_apoyo := .003
## Reposo generado desde la pose neutra del modelo; respiración, orejas y cola suaves.
@export var periodo_reposo := 4.8
@export var amplitud_respiracion := .012
## Desplazamiento suave del peso del pecho en reposo.
@export_range(0.0,.08,.002) var balanceo_reposo := .026
@export var amplitud_cola_reposo := .035
## Umbral para pasar a carrera; la curva fuente de caminar se conserva.
@export var umbral_carrera := 3.8
## Selección visual editable; no altera los efectos de las órdenes.
@export var ataques := {"acoso":"leopard_skill_feipu","orden_impacto":"leopard_skill_feipu","orden_cegadora":"leopard_skill2","orden_desgarro":"leopard_skill_shuaiwei"}
## Momento del contacto dentro de cada clip, en fracción de su duración.
@export var contactos := {"acoso":.46,"orden_impacto":.46,"orden_cegadora":.58,"orden_desgarro":.60}
var cuerpo: Node3D
var animaciones: AnimationPlayer
var estado := ""
var esqueleto: Skeleton3D
var apoyo := preload("res://fauna/companeros/apoyo_visual_whiskerwolf.gd").new()
const REPOSO := &"Reposo_Whiskerwolf"
const ASUSTADO := &"Asustado_Whiskerwolf"

func _ready() -> void:
	cuerpo = MODELO.instantiate()
	cuerpo.rotation.y = giro_del_modelo
	cuerpo.scale = Vector3.ONE*escala_visual
	add_child(cuerpo)
	animaciones = cuerpo.find_children("*","AnimationPlayer",true,false)[0] as AnimationPlayer
	animaciones.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	esqueleto = cuerpo.find_children("*","Skeleton3D",true,false)[0] as Skeleton3D
	# Sólo se duplican recursos para indicar bucles; las curvas importadas quedan intactas.
	for nombre in animaciones.get_animation_library_list():
		var copia := animaciones.get_animation_library(nombre).duplicate(true) as AnimationLibrary
		animaciones.remove_animation_library(nombre)
		animaciones.add_animation_library(nombre,copia)
	for clip in ["dog_walk","dog_run","horse_Swim_Forward"]:
		animaciones.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	_crear_reposo()
	_crear_postura_asustada()
	apoyo.preparar(cuerpo,esqueleto)
	locomocion(0.0,false)
	_process(0.0)

func _crear_reposo() -> void:
	var animacion := animaciones.get_animation("dog_walk").duplicate(true) as Animation
	animacion.length = periodo_reposo
	animacion.loop_mode = Animation.LOOP_LINEAR
	for pista in animacion.get_track_count():
		var ruta := animacion.track_get_path(pista)
		if ruta.get_subname_count()==0:continue
		var nombre := str(ruta.get_subname(0))
		var indice := esqueleto.find_bone(nombre)
		if indice<0:continue
		var base := esqueleto.get_bone_rest(indice)
		var tipo := animacion.track_get_type(pista)
		for llave in range(animacion.track_get_key_count(pista)-1,-1,-1):animacion.track_remove_key(pista,llave)
		for i in 5:
			var t := periodo_reposo*i/4.0
			var onda := sin(TAU*i/4.0)
			if tipo==Animation.TYPE_POSITION_3D:animacion.track_insert_key(pista,t,base.origin)
			elif tipo==Animation.TYPE_ROTATION_3D:
				var angulo := onda*(amplitud_cola_reposo if nombre.begins_with("tail_") else .018 if nombre in ["head_02","head_05","head_06"] else 0.0)
				var torso := onda*balanceo_reposo if nombre=="spine_03" else 0.0
				var giro := Quaternion(Vector3.UP,angulo)*Quaternion(Vector3.FORWARD,torso)
				animacion.track_insert_key(pista,t,base.basis.get_rotation_quaternion()*giro)
			elif tipo==Animation.TYPE_SCALE_3D:
				var respiracion := Vector3(1.0+onda*amplitud_respiracion,1.0,1.0+onda*amplitud_respiracion*.5) if nombre=="spine_03" else Vector3.ONE
				animacion.track_insert_key(pista,t,base.basis.get_scale()*respiracion)
	_agregar_respiracion_del_torax(animacion)
	animaciones.get_animation_library(&"").add_animation(REPOSO,animacion)

func _crear_postura_asustada() -> void:
	var animacion := animaciones.get_animation(REPOSO).duplicate(true) as Animation
	var raiz := animaciones.get_node(animaciones.root_node).get_path_to(esqueleto)
	var postura := {
		"spine_04":.10, "head_01":.24, "head_02":-.08,
		"head_05":-.32, "head_06":-.32, "tail_01":-.28, "tail_02":-.16,
		"frontLeg.L_02":-.21, "frontLeg.R_02":-.21,
		"frontLeg.L_03":.28, "frontLeg.R_03":.28,
	}
	for nombre: String in postura:
		var indice := esqueleto.find_bone(nombre)
		if indice<0:
			continue
		var ruta := NodePath(str(raiz)+":"+nombre)
		var pista := animacion.find_track(ruta,Animation.TYPE_ROTATION_3D)
		var reposo := esqueleto.get_bone_rest(indice).basis.get_rotation_quaternion()
		if pista<0:
			pista = animacion.add_track(Animation.TYPE_ROTATION_3D)
			animacion.track_set_path(pista,ruta)
		var angulo: float = postura[nombre]
		for i in 5:
			var tiempo := periodo_reposo*i/4.0
			var temblor := sin(TAU*i/4.0)*.025
			animacion.rotation_track_insert_key(pista,tiempo,reposo*Quaternion(Vector3.RIGHT,angulo+temblor))
	animaciones.get_animation_library(&"").add_animation(ASUSTADO,animacion)

func _agregar_respiracion_del_torax(animacion: Animation) -> void:
	var torax:=esqueleto.find_bone("spine_03")
	if torax<0:return
	var referencia:=esqueleto.get_bone_rest(torax)
	var ruta:=NodePath(str(animaciones.get_node(animaciones.root_node).get_path_to(esqueleto))+":spine_03")
	# El clip de marcha del archivo recibido no tiene pistas para este hueso.
	for tipo: int in [Animation.TYPE_ROTATION_3D,Animation.TYPE_SCALE_3D]:
		if animacion.find_track(ruta,tipo)>=0:continue
		var pista:=animacion.add_track(tipo)
		animacion.track_set_path(pista,ruta)
		for i in 5:
			var tiempo:=periodo_reposo*i/4.0
			var onda:=sin(TAU*i/4.0)
			if tipo==Animation.TYPE_ROTATION_3D:
				animacion.rotation_track_insert_key(pista,tiempo,referencia.basis.get_rotation_quaternion()*Quaternion(Vector3.FORWARD,onda*balanceo_reposo))
			else:
				var dilatacion:=Vector3(1+onda*amplitud_respiracion,1,1+onda*amplitud_respiracion*.5)
				animacion.scale_track_insert_key(pista,tiempo,referencia.basis.get_scale()*dilatacion)

func _process(delta: float) -> void:
	if animaciones==null:return
	animaciones.advance(delta)
	if estado not in ["reposo","caminar","asustado"]:return
	cuerpo.position.y = 0.0
	var padre := get_parent() as CharacterBody3D
	if padre!=null and not padre.is_on_floor():return
	var punto: Vector3 = apoyo.punto_mas_bajo()
	if not punto.is_finite():return
	var desde := Vector3(punto.x,global_position.y+.5,punto.z)
	var consulta := PhysicsRayQueryParameters3D.create(desde,desde-Vector3.UP*2.0,Suelo.CAPA_DEL_MUNDO)
	if padre!=null:consulta.exclude = [padre.get_rid()]
	var piso := get_world_3d().direct_space_state.intersect_ray(consulta)
	var altura: float = global_position.y if piso.is_empty() else float(piso.position.y)
	cuerpo.position.y = (altura+margen_de_apoyo-punto.y)/maxf(.001,global_basis.y.length())

func locomocion(rapidez: float,nadando: bool) -> void:
	var nuevo := "nado" if nadando else "carrera" if rapidez>umbral_carrera else "caminar" if rapidez>.1 else "reposo"
	if estado == nuevo:return
	estado = nuevo
	cuerpo.position.y = 0.0
	var clip: StringName = &"horse_Swim_Forward" if nadando else &"dog_run" if nuevo=="carrera" else REPOSO if nuevo=="reposo" else &"dog_walk"
	animaciones.play(clip,.10)

func asustarse(activo: bool) -> void:
	if activo and estado!="asustado":
		estado = "asustado"
		animaciones.play(ASUSTADO,.12)
	elif not activo and estado=="asustado":
		locomocion(0.0,false)

func atacar(orden: String) -> float:
	estado = "ataque"
	cuerpo.position.y = 0.0
	var clip: String = ataques.get(orden,ataques.acoso)
	animaciones.play(clip,0.0)
	animaciones.seek(0.0,true)
	return animaciones.get_animation(clip).length

func fraccion_de_contacto(orden: String) -> float:
	return clampf(float(contactos.get(orden,contactos.acoso)),.05,.95)
