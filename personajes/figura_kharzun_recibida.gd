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
const RECIBIDOS := preload("res://mundo/kharzun/recursos_recibidos.gd")
var _martillo_del_oficio: Node3D
var _martillo_en_reposo: Node3D
var _longitud_martillo := .4
var _arma_del_duelo: BoneAttachment3D
var _mano_del_duelo := -1
var _agarre_del_duelo := Vector3.ZERO
var _longitud_hoja := 0.0
var _conversando:=false
var _retroceso:=0.0
var _guardia:=0.0
var _reaccion_recibida: Tween
var _pieza_de_trabajo: Marker3D
var _trabajando := false
var _peso_trabajo := 0.0
var _peso_atencion := 0.0
var _destino_indicado := Vector3.ZERO
var _tiempo_indicacion := 1.35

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
	if esqueleto==null or not _puede_animarse() or not _animacion_en_alcance(delta):return
	_animar_gestos_cotidianos(delta)
	if absf(_retroceso)>.001:_girar("Torax",Vector3.RIGHT,_retroceso*.12)
	if _guardia>.001:
		_girar("BrazoDerecho",Vector3.RIGHT,-_guardia*.08)
		_girar("BrazoIzquierdo",Vector3.RIGHT,-_guardia*.08)
	_ajustar_hoja_del_duelo()

func animar_trabajo(pieza: Marker3D,activo: bool) -> void:
	_pieza_de_trabajo=pieza
	_trabajando=activo

func preparar_martillo_del_oficio(contacto: Marker3D) -> void:
	if esqueleto == null or esqueleto.find_bone("ManoDerecho") < 0:
		return
	var mano := BoneAttachment3D.new()
	mano.name = "AgarreDelMartillo"
	mano.bone_name = "ManoDerecho"
	esqueleto.add_child(mano)
	var limite := Vector3(.32,.49,.28)
	_martillo_del_oficio = RECIBIDOS.colocar("martillo", mano, "MartilloDelForjador", Vector3.ZERO, limite)
	if _martillo_del_oficio == null:
		mano.free()
		return
	var medidas: Vector3 = _martillo_del_oficio.get_meta("medidas")
	_longitud_martillo = medidas.y
	_martillo_del_oficio.hide()
	_martillo_en_reposo = RECIBIDOS.colocar("martillo", contacto, "MartilloApoyado", Vector3(-.53,.005,-.08), limite)
	_martillo_en_reposo.rotation.z = -PI*.5

func _acomodar_martillo(pieza: Vector3, lateral: Vector3, vaiven: float) -> void:
	var alzada := smoothstep(0.0, 1.0, clampf(.5 + vaiven*.35, 0, 1))
	var direccion := (Vector3.UP * lerpf(-.56,.55,alzada) - global_basis.z.normalized()).normalized()
	var la_mano := pieza + lateral*.09 + global_basis.z.normalized()*.24 + Vector3.UP*(.18+alzada*.23)
	_alcanzar_con_mano("Derecho", la_mano, _peso_trabajo)
	var hueso := esqueleto.find_bone("ManoDerecho")
	var indice := esqueleto.find_bone("Indice1Derecho")
	var medio := esqueleto.find_bone("Medio1Derecho")
	var pose := esqueleto.global_transform * esqueleto.get_bone_global_pose(hueso)
	var centro := pose.origin - pose.basis.x.normalized() * .027
	if indice >= 0 and medio >= 0:
		centro = centro.lerp((_posicion_hueso("Indice1Derecho") + _posicion_hueso("Medio1Derecho"))*.5, .72)
	var longitud := _longitud_martillo * .80
	var altura_segura := clampf((pieza.y - centro.y) / longitud, -.95, 0.90)
	if direccion.y < altura_segura:
		var rumbo := Vector3(direccion.x, 0, direccion.z).normalized()
		direccion = rumbo * sqrt(1.0-altura_segura*altura_segura) + Vector3.UP*altura_segura
	var giro := Basis(Quaternion(Vector3.UP, direccion))
	_martillo_del_oficio.global_transform = Transform3D(giro, centro - direccion * _longitud_martillo*.20)

func indicar_camino(destino: Vector3) -> void:
	_destino_indicado=destino
	_tiempo_indicacion=0.0

func _animar_gestos_cotidianos(delta: float) -> void:
	var en_reposo := _rapidez<.12 and _rapidez_objetivo<.12 and _clip_accion.is_empty() and not _derrotado and _guardia<.001
	var trabaja := en_reposo and _trabajando and is_instance_valid(_pieza_de_trabajo)
	_peso_trabajo=move_toward(_peso_trabajo,1.0 if trabaja else 0.0,delta*3.6)
	_peso_atencion=move_toward(_peso_atencion,1.0 if en_reposo and _conversando else 0.0,delta*4.0)
	if not en_reposo or not _conversando:_tiempo_indicacion=1.35
	if is_instance_valid(_martillo_del_oficio):
		var empunado := en_reposo and _peso_trabajo > .63
		_martillo_del_oficio.visible = empunado
		_martillo_en_reposo.visible = not empunado
	if not en_reposo:return
	if _peso_trabajo>.001 and is_instance_valid(_pieza_de_trabajo):
		var vaiven := sin(_tiempo*2.1)+.35*sin(_tiempo*3.7)
		_girar("Torax",Vector3.RIGHT,-.095*_peso_trabajo)
		_girar("Cabeza",Vector3.RIGHT,-(.21+.024*vaiven)*_peso_trabajo)
		var pieza := _pieza_de_trabajo.global_position
		var lateral := (_posicion_hueso("BrazoDerecho")-_posicion_hueso("BrazoIzquierdo")).normalized()
		var sobre_mesa := Vector3.UP*(.045+.018*vaiven)
		if is_instance_valid(_martillo_del_oficio) and _martillo_del_oficio.visible:
			_acomodar_martillo(pieza, lateral, vaiven)
		else:
			_alcanzar_con_mano("Derecho",pieza+lateral*(.12+.032*vaiven)+sobre_mesa,_peso_trabajo)
		_alcanzar_con_mano("Izquierdo",pieza-lateral*.13+Vector3.UP*.08,_peso_trabajo*.96)
	if _pieza_de_trabajo!=null and _peso_atencion>.001:
		# El forjador acompaña una explicación breve con el antebrazo, sin ocupar toda la charla.
		_girar("Cabeza",Vector3.RIGHT,.065*_peso_atencion)
		_girar("AntebrazoDerecho",Vector3.RIGHT,(.12+.065*sin(_tiempo*2.4))*_peso_atencion)
	if _tiempo_indicacion>=1.35:return
	_tiempo_indicacion=minf(1.35,_tiempo_indicacion+delta)
	var fuerza := smoothstep(0.0,.38,_tiempo_indicacion)*(1.0-smoothstep(.74,1.35,_tiempo_indicacion))
	var local := to_local(_destino_indicado)
	var rumbo := Vector3(local.x,0.0,minf(-.35,local.z)).normalized()
	var derecha := _posicion_hueso("BrazoDerecho")-_posicion_hueso("BrazoIzquierdo")
	var lado := "Derecho" if derecha.dot(global_basis*rumbo)>=0.0 else "Izquierdo"
	var hombro := _posicion_hueso("Brazo"+lado)
	var objetivo := hombro+global_basis.orthonormalized()*rumbo*.62-Vector3.UP*.14
	_alcanzar_con_mano(lado,objetivo,fuerza*.94)
	_girar("Cabeza",Vector3.UP,clampf(atan2(-rumbo.x,-rumbo.z),-.25,.25)*fuerza)

func _posicion_hueso(nombre: String) -> Vector3:
	return esqueleto.to_global(esqueleto.get_bone_global_pose(_huesos[nombre]).origin)

func _alcanzar_con_mano(lado: String,objetivo: Vector3,peso: float) -> void:
	var brazo: int=_huesos["Brazo"+lado]
	var antebrazo: int=_huesos["Antebrazo"+lado]
	var mano: int=_huesos["Mano"+lado]
	var hombro := esqueleto.get_bone_pose_rotation(brazo)
	var codo := esqueleto.get_bone_pose_rotation(antebrazo)
	var muneca := esqueleto.get_bone_pose_rotation(mano)
	var opuesto := "Izquierdo" if lado=="Derecho" else "Derecho"
	var exterior := (_posicion_hueso("Brazo"+lado)-_posicion_hueso("Brazo"+opuesto)).normalized()
	IKDeDosHuesos.resolver(esqueleto,_reposos,brazo,antebrazo,mano,objetivo,Vector3.DOWN+exterior*.6)
	esqueleto.set_bone_pose_rotation(brazo,hombro.slerp(esqueleto.get_bone_pose_rotation(brazo),peso))
	esqueleto.set_bone_pose_rotation(antebrazo,codo.slerp(esqueleto.get_bone_pose_rotation(antebrazo),peso))
	esqueleto.set_bone_pose_rotation(mano,muneca)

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
	_tiempo_indicacion=1.35;_peso_trabajo=0.0;_peso_atencion=0.0
	_retroceso=0;_guardia=0;super.restaurar_pose()

func animar_conversacion(activa: bool) -> void:_conversando=activa
func _elegir_clip() -> StringName:
	if _tiempo_indicacion<1.35 and _rapidez_objetivo<.12:return clip_reposo
	if _conversando and _rapidez<.08 and not clip_conversacion.is_empty() and animador!=null and animador.has_animation(clip_conversacion):return clip_conversacion
	return super._elegir_clip()
