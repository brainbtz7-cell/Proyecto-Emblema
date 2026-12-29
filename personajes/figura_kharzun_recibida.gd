extends "res://personajes/figura_humanoide_meshy.gd"
## Modelo recibido y clips propios. Solo representa al NPC; no conduce sus misiones.
@export var es_marcado := false
## Identidad visual recibida; no cambia el nombre ni el estado de la misión.
@export var nombre_recibido := "Antico"
## Gesto recibido para las intervenciones del Veterano. Vacío conserva el reposo habitual.
@export var clip_conversacion: StringName=&""
## Reutiliza un modelo del catálogo en la mano derecha. El Marcado también lo lleva en la cueva.
@export var modelo_arma_del_duelo := ""
@export_range(.4,1.3,.01) var escala_arma_del_duelo := 1.0
var _arma_del_duelo: BoneAttachment3D
var _mano_del_duelo := -1
var _agarre_del_duelo := Vector3.ZERO
var _longitud_hoja := 0.0
var _conversando:=false
var _retroceso:=0.0
var _guardia:=0.0
var _reaccion_recibida: Tween

func _ready() -> void:
	super._ready()
	set_meta("modelo_recibido","El Marcado" if es_marcado else nombre_recibido)
	if es_marcado:
		set_meta("marca_en_pecho_recibida",true)
		activar_equipo_del_duelo()
	if animador!=null and not clip_conversacion.is_empty() and animador.has_animation(clip_conversacion):animador.get_animation(clip_conversacion).loop_mode=Animation.LOOP_LINEAR

func activar_equipo_del_duelo() -> void:
	if modelo_arma_del_duelo.is_empty() or _arma_del_duelo!=null or esqueleto==null:return
	var mano := esqueleto.find_bone("ManoDerecho")
	var indice := esqueleto.find_bone("Indice1Derecho")
	var medio := esqueleto.find_bone("Medio1Derecho")
	if mini(mano,mini(indice,medio))<0:return
	var catalogo: Resource = load("res://objetos/modelos/armas/catalogo_meshy.tres")
	if not catalogo.modelos.has(modelo_arma_del_duelo):return
	# El mango cruza el ancho de la palma, cerca de los nudillos, y sigue su giro en el corte.
	var centro_nudillos := (_reposos[indice].origin+_reposos[medio].origin)*.5
	var agarre: Vector3 = _reposos[mano].affine_inverse()*centro_nudillos*.75-Vector3(.027,0,0)
	# La copia de la arena puede traer el enlace que ya tenía durante el diálogo.
	_arma_del_duelo=esqueleto.get_node_or_null("ArmaDelDuelo") as BoneAttachment3D
	if _arma_del_duelo==null:
		_arma_del_duelo=BoneAttachment3D.new()
		_arma_del_duelo.name="ArmaDelDuelo"
		_arma_del_duelo.bone_name="ManoDerecho"
		esqueleto.add_child(_arma_del_duelo)
		catalogo.instanciar(modelo_arma_del_duelo,_arma_del_duelo)
	var arma := _arma_del_duelo.get_node("ModeloMeshy") as Node3D
	_mano_del_duelo=mano
	_agarre_del_duelo=agarre
	arma.position=agarre
	arma.rotation.x=PI*.5
	arma.scale=Vector3.ONE*escala_arma_del_duelo
	for malla: MeshInstance3D in arma.find_children("*","MeshInstance3D",true,false):
		var local := arma.global_transform.affine_inverse()*malla.global_transform*malla.get_aabb()
		_longitud_hoja=maxf(_longitud_hoja,local.end.y*escala_arma_del_duelo)
	_rapidez_objetivo=0.0
	restaurar_pose()

func animar(delta: float,velocidad: Vector3,maxima: float,en_suelo: bool,_direccion:=Vector3.BACK) -> void:
	animar_movimiento(delta,velocidad,maxima,en_suelo)

func preparar_golpe(carga: float,contacto: float,regreso: float,_fuerza: float) -> void:
	_iniciar_clip(&"Ataque",carga,contacto,regreso)

func _process(delta: float) -> void:
	super._process(delta)
	if esqueleto==null or not _puede_animarse():return
	if absf(_retroceso)>.001:_girar("Torax",Vector3.RIGHT,_retroceso*.12)
	if _guardia>.001:
		_girar("BrazoDerecho",Vector3.RIGHT,-_guardia*.08)
		_girar("BrazoIzquierdo",Vector3.RIGHT,-_guardia*.08)
	_ajustar_hoja_del_duelo()

func _ajustar_hoja_del_duelo() -> void:
	if _mano_del_duelo<0 or _longitud_hoja<.01:return
	var pose := esqueleto.global_transform*esqueleto.get_bone_global_pose(_mano_del_duelo)
	var eje := pose.basis.z.normalized()
	var altura := (pose*_agarre_del_duelo).y-global_position.y
	var pendiente := clampf((.11-altura)/_longitud_hoja,-1.0,0.0)
	if eje.y>=pendiente:return
	# Se corrige la muñeca y el arma como una sola pieza al acercarse al piso.
	var lateral := Vector3(eje.x,0,eje.z).normalized()
	if lateral.is_zero_approx():lateral=-global_basis.z.normalized()
	var direccion := lateral*sqrt(1-pendiente*pendiente)+Vector3.UP*pendiente
	var giro := Basis(Quaternion(eje,direccion.normalized()))
	var padre := esqueleto.get_bone_parent(_mano_del_duelo)
	var base := esqueleto.global_basis*esqueleto.get_bone_global_pose(padre).basis
	esqueleto.set_bone_pose_rotation(_mano_del_duelo,(base.inverse()*giro*pose.basis).orthonormalized().get_rotation_quaternion())

func poner_guardia(activa: bool) -> void:_guardia=1.0 if activa else 0.0
func preparar_postura(angulo: float) -> void:_guardia=clampf(absf(angulo)*3,0,1)
func recibir_impacto(dano: int,defendido: bool) -> void:
	if _reaccion_recibida!=null and _reaccion_recibida.is_valid():_reaccion_recibida.kill()
	_retroceso=.25 if defendido else 1.0 if dano>0 else .1
	_reaccion_recibida=create_tween();_reaccion_recibida.tween_property(self,"_retroceso",0.0,.3)
func restaurar_pose() -> void:
	if _reaccion_recibida!=null and _reaccion_recibida.is_valid():_reaccion_recibida.kill()
	_retroceso=0;_guardia=0;super.restaurar_pose()

func animar_conversacion(activa: bool) -> void:_conversando=activa
func _elegir_clip() -> StringName:
	if _conversando and _rapidez<.08 and not clip_conversacion.is_empty() and animador!=null and animador.has_animation(clip_conversacion):return clip_conversacion
	return super._elegir_clip()
