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
## Centro de la palma en rigs cuya malla no tiene falanges articuladas.
@export var agarre_sin_dedos := Vector3(-.027,.065,0)
const POSTURA := preload("res://personajes/postura_erguida_kharzun.gd")
const RECIBIDOS := preload("res://mundo/kharzun/recursos_recibidos.gd")
var _lanza_de_guardia: Node3D
var _escudo_de_guardia: Node3D
var _martillo_del_oficio: Node3D
var _martillo_en_reposo: Node3D
var _longitud_martillo := .4
var _mano_del_martillo := -1
var _agarre_del_martillo := Vector3.ZERO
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
	if nombre_recibido=="Guardia del distrito":
		_lanza_de_guardia = _equipo_de_guardia("lanza","ManoDerecho","LanzaDeGuardia")
		_escudo_de_guardia = _equipo_de_guardia("escudo","AntebrazoIzquierdo","EscudoDeGuardia")
		_posar_guardia()
	if nombre_recibido=="Primer aspirante":
		activar_equipo_del_duelo()
	if animador!=null and not clip_conversacion.is_empty() and animador.has_animation(clip_conversacion):animador.get_animation(clip_conversacion).loop_mode=Animation.LOOP_LINEAR

func activar_equipo_del_duelo() -> void:
	if modelo_arma_del_duelo.is_empty() or _arma_del_duelo!=null or esqueleto==null:return
	var mano := esqueleto.find_bone("ManoDerecho")
	var indice := esqueleto.find_bone("Indice1Derecho")
	var medio := esqueleto.find_bone("Medio1Derecho")
	if mano<0:return
	var catalogo: Resource = load("res://objetos/modelos/armas/catalogo_meshy.tres")
	if not catalogo.modelos.has(modelo_arma_del_duelo):return
	# El mango cruza el ancho de la palma, cerca de los nudillos, y sigue su giro en el corte.
	var agarre := agarre_sin_dedos
	if mini(indice,medio)>=0:
		var centro_nudillos := (_reposos[indice].origin+_reposos[medio].origin)*.5
		agarre = _reposos[mano].affine_inverse()*centro_nudillos*.75-Vector3(.027,0,0)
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
	if _clip_accion.is_empty() and not _derrotado and _guardia<.001:
		var peso := 1.0-smoothstep(.06,.33,maxf(_rapidez,_rapidez_objetivo))
		POSTURA.aplicar(esqueleto,_huesos,_reposos,-global_basis.z,peso)
	_animar_gestos_cotidianos(delta)
	if is_instance_valid(_lanza_de_guardia):
		_posar_guardia()
	if absf(_retroceso)>.001:_girar("Torax",Vector3.RIGHT,_retroceso*.12)
	if _guardia>.001:
		_girar("BrazoDerecho",Vector3.RIGHT,-_guardia*.08)
		_girar("BrazoIzquierdo",Vector3.RIGHT,-_guardia*.08)
	_ajustar_hoja_del_duelo()

func animar_trabajo(pieza: Marker3D,activo: bool) -> void:
	_pieza_de_trabajo=pieza
	_trabajando=activo

func preparar_martillo_del_oficio(banco: Node3D) -> void:
	_mano_del_martillo = esqueleto.find_bone("ManoDerecho") if esqueleto != null else -1
	var indice := esqueleto.find_bone("Indice1Derecho") if _mano_del_martillo >= 0 else -1
	var medio := esqueleto.find_bone("Medio1Derecho") if _mano_del_martillo >= 0 else -1
	if mini(_mano_del_martillo, mini(indice, medio)) < 0:
		return
	var centro_nudillos := (_reposos[indice].origin + _reposos[medio].origin) * .5
	_agarre_del_martillo = (_reposos[_mano_del_martillo].affine_inverse() * centro_nudillos) * .68 - Vector3(.039,0,0)
	var mano := BoneAttachment3D.new()
	mano.name = "AgarreDelMartillo"
	mano.bone_name = "ManoDerecho"
	esqueleto.add_child(mano)
	var limite := Vector3(.28,.44,.23)
	_martillo_del_oficio = RECIBIDOS.colocar("martillo", mano, "MartilloDelForjador", Vector3.ZERO, limite)
	if _martillo_del_oficio == null:
		mano.free()
		return
	var medidas: Vector3 = _martillo_del_oficio.get_meta("medidas")
	_longitud_martillo = medidas.y
	_martillo_del_oficio.hide()
	var tablero: Vector3 = banco.get_meta("medidas", Vector3(4,1.3,1.6))
	var sobre_tablero := Vector3(.37, float(banco.get_meta("altura_tablero",tablero.y)) + medidas.x*.50 + .004, -tablero.z*.16)
	_martillo_en_reposo = RECIBIDOS.colocar("martillo", banco, "MartilloApoyado", sobre_tablero, limite)
	_martillo_en_reposo.rotation.z = -PI*.5

func _pose_de_la_mano_del_martillo() -> Transform3D:
	return esqueleto.global_transform * esqueleto.get_bone_global_pose(_mano_del_martillo)

func _acomodar_martillo(pieza: Vector3) -> void:
	var fase := fposmod(_tiempo / 1.55, 1.0)
	var alzada := .5 - .5*cos(TAU*fase)
	var angulo := lerpf(.025, .72, alzada)
	var rumbo := -global_basis.z.normalized()
	var eje_mango := rumbo*cos(angulo) + Vector3.UP*sin(angulo)
	var eje_cara := rumbo*sin(angulo) - Vector3.UP*cos(angulo)
	var giro := Basis(eje_cara, eje_mango, eje_cara.cross(eje_mango))
	var mango_local := Vector3.UP * (_longitud_martillo*.21)
	var cara_local := Vector3(.226,.865,0) * _longitud_martillo
	var cara_objetivo := pieza + Vector3.UP*(.006+.26*alzada)
	var centro_objetivo := cara_objetivo - giro*(cara_local - mango_local)
	for i in 4:
		_alinear_muneca_del_martillo(eje_mango)
		var pose_actual := _pose_de_la_mano_del_martillo()
		var correccion_de_mano := centro_objetivo - (pose_actual * _agarre_del_martillo)
		if correccion_de_mano.length_squared() < .000004:
			break
		_alcanzar_con_mano("Derecho", pose_actual.origin + correccion_de_mano, _peso_trabajo, true)
	var mano := _pose_de_la_mano_del_martillo()
	# El agarre gobierna la herramienta. Se corrige el brazo si un borde de la cabeza baja del yunque.
	var centro := mano * _agarre_del_martillo
	var borde := giro * (cara_local-mango_local)
	var margen := absf(eje_mango.y) * _longitud_martillo*.135
	var correccion := maxf(0.0, pieza.y + margen - (centro+borde).y)
	if correccion > .001:
		_alcanzar_con_mano("Derecho", mano.origin+Vector3.UP*correccion, 1.0, true)
		_alinear_muneca_del_martillo(eje_mango)
		centro = _pose_de_la_mano_del_martillo() * _agarre_del_martillo
	_martillo_del_oficio.transform = _pose_de_la_mano_del_martillo().affine_inverse()*Transform3D(giro, centro-giro*mango_local)
	_cerrar_mano_del_martillo()

func _alinear_muneca_del_martillo(eje_mango: Vector3) -> void:
	var pose := _pose_de_la_mano_del_martillo()
	var antebrazo := (_posicion_hueso("ManoDerecho")-_posicion_hueso("AntebrazoDerecho")).normalized()
	var dedos := pose.basis.y.normalized()
	var objetivo := antebrazo.slide(eje_mango).normalized()
	if objetivo.is_zero_approx() or dedos.dot(objetivo)<.05:
		return
	var giro := Quaternion(dedos,objetivo)
	var peso := minf(.56,.28/maxf(.01,giro.get_angle()))*_peso_trabajo
	_orientar_muneca(_mano_del_martillo,Basis(Quaternion.IDENTITY.slerp(giro,peso))*pose.basis)

func _orientar_muneca(hueso: int,orientacion: Basis) -> void:
	var padre := esqueleto.get_bone_parent(hueso)
	var base := esqueleto.global_basis*esqueleto.get_bone_global_pose(padre).basis
	esqueleto.set_bone_pose_rotation(hueso,(base.inverse()*orientacion).orthonormalized().get_rotation_quaternion())

func _cerrar_mano_del_martillo() -> void:
	# Cada falange se flexiona hacia su sección del mango. El pulgar cierra desde el otro lado.
	var eje := _martillo_del_oficio.global_basis.y.normalized()
	var centro := _martillo_del_oficio.to_global(Vector3.UP*_longitud_martillo*.21)
	var radio := _longitud_martillo*.061
	for dedo: String in ["Indice", "Medio", "Anular", "Menique", "Pulgar"]:
		for falange in [1,2,3]:
			var id := esqueleto.find_bone(dedo + str(falange) + "Derecho")
			if id < 0:
				continue
			var pose := esqueleto.global_transform * esqueleto.get_bone_global_pose(id)
			var direccion := pose.basis.y.normalized()
			var hacia_eje := -(pose.origin-centro).slide(eje)
			if hacia_eje.length_squared() < .00001:
				continue
			var interior := hacia_eje.normalized()
			var tangente := eje.cross(interior)
			if tangente.dot(direccion)<0.0:
				tangente = -tangente
			var proporcion := clampf(radio/hacia_eje.length(),.1,1.0)
			var hacia_contacto := (interior*sqrt(1-proporcion*proporcion) + tangente*proporcion + eje*direccion.dot(eje)*.3).normalized()
			var transversal := direccion.cross(hacia_contacto)
			if transversal.length_squared() < .01:
				continue
			var limite := .36 if dedo=="Pulgar" else (.52 if falange==1 else .66)
			var angulo := minf(limite, direccion.angle_to(hacia_contacto)) * _peso_trabajo
			var padre := esqueleto.get_bone_parent(id)
			var base := esqueleto.global_basis * esqueleto.get_bone_global_pose(padre).basis
			var giro := Basis(Quaternion(transversal.normalized(), angulo))
			esqueleto.set_bone_pose_rotation(id, (base.inverse()*giro*pose.basis).orthonormalized().get_rotation_quaternion())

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
			_acomodar_martillo(pieza)
			_sostener_pieza(pieza-lateral*.18)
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

func _sostener_pieza(apoyo: Vector3) -> void:
	var mano: int = _huesos["ManoIzquierdo"]
	_alcanzar_con_mano("Izquierdo",apoyo+Vector3.UP*.065,_peso_trabajo*.96,true)
	var pose := esqueleto.global_transform*esqueleto.get_bone_global_pose(mano)
	var dedos := pose.basis.y.normalized()
	var direccion := (apoyo-pose.origin).normalized()
	var giro := Quaternion(dedos,direccion)
	var peso := minf(.62,.32/maxf(.01,giro.get_angle()))*_peso_trabajo
	_orientar_muneca(mano,Basis(Quaternion.IDENTITY.slerp(giro,peso))*pose.basis)
	for dedo: String in ["Indice","Medio","Anular","Menique","Pulgar"]:
		for tramo in [1,2]:
			var id := esqueleto.find_bone(dedo+str(tramo)+"Izquierdo")
			if id < 0:
				continue
			var falange := esqueleto.global_transform*esqueleto.get_bone_global_pose(id)
			var eje := falange.basis.y.normalized()
			var hacia := (apoyo-falange.origin).normalized()
			var curva := Quaternion(eje,hacia)
			var fuerza := minf(.45,.30/maxf(.01,curva.get_angle()))*_peso_trabajo
			_orientar_muneca(id,Basis(Quaternion.IDENTITY.slerp(curva,fuerza))*falange.basis)

func _equipo_de_guardia(id: String,hueso: String,nombre: String) -> Node3D:
	if esqueleto == null or not _huesos.has(hueso):
		return null
	var enlace := BoneAttachment3D.new()
	enlace.name = nombre
	enlace.bone_name = hueso
	esqueleto.add_child(enlace)
	var catalogo: Resource = load("res://objetos/modelos/armas/catalogo_meshy.tres")
	catalogo.instanciar(id,enlace)
	return enlace.get_node("ModeloMeshy") as Node3D

func _posar_guardia() -> void:
	if not is_instance_valid(_lanza_de_guardia) or not is_instance_valid(_escudo_de_guardia):
		return
	var frente := -global_basis.z.normalized()
	var derecha := (_posicion_hueso("BrazoDerecho")-_posicion_hueso("BrazoIzquierdo")).normalized()
	var mano := _posar_brazo_de_guardia("Derecho",frente,derecha*.16)
	var apoyo := _posar_brazo_de_guardia("Izquierdo",(frente+derecha*.42+Vector3.UP*.30).normalized(),-derecha*.28)
	var base := Basis.looking_at(frente,Vector3.UP)
	var empunadura := mano.origin+mano.basis.y.normalized()*.064+derecha*.022
	_lanza_de_guardia.transform = mano.affine_inverse()*Transform3D(base.scaled(Vector3.ONE*.94),empunadura)
	var codo := _posicion_hueso("AntebrazoIzquierdo")
	var borde := (codo.lerp(apoyo.origin,.63)+frente*.13)
	var brazo: int = _huesos["AntebrazoIzquierdo"]
	var pose_brazo := esqueleto.global_transform*esqueleto.get_bone_global_pose(brazo)
	_escudo_de_guardia.transform = pose_brazo.affine_inverse()*Transform3D(base.scaled(Vector3.ONE*.86),borde)

func _posar_brazo_de_guardia(lado: String,orientacion: Vector3,salida: Vector3) -> Transform3D:
	var brazo: int = _huesos["Brazo"+lado]
	var antebrazo: int = _huesos["Antebrazo"+lado]
	var mano: int = _huesos["Mano"+lado]
	var origen := _posicion_hueso("Brazo"+lado)
	var largo_brazo := esqueleto.to_global(_reposos[brazo].origin).distance_to(esqueleto.to_global(_reposos[antebrazo].origin))
	var largo_antebrazo := esqueleto.to_global(_reposos[antebrazo].origin).distance_to(esqueleto.to_global(_reposos[mano].origin))
	var caida := (Vector3.DOWN+salida).slide(orientacion).normalized()
	var objetivo := origen+caida*largo_brazo+orientacion*largo_antebrazo
	IKDeDosHuesos.resolver(esqueleto,_reposos,brazo,antebrazo,mano,objetivo,caida,true)
	var pose := esqueleto.global_transform*esqueleto.get_bone_global_pose(mano)
	var dedos := pose.basis.y.normalized()
	_orientar_muneca(mano,Basis(Quaternion(dedos,orientacion))*pose.basis)
	return esqueleto.global_transform*esqueleto.get_bone_global_pose(mano)

func _posicion_hueso(nombre: String) -> Vector3:
	return esqueleto.to_global(esqueleto.get_bone_global_pose(_huesos[nombre]).origin)

func _alcanzar_con_mano(lado: String,objetivo: Vector3,peso: float,eje_real := false) -> void:
	var brazo: int=_huesos["Brazo"+lado]
	var antebrazo: int=_huesos["Antebrazo"+lado]
	var mano: int=_huesos["Mano"+lado]
	var hombro := esqueleto.get_bone_pose_rotation(brazo)
	var codo := esqueleto.get_bone_pose_rotation(antebrazo)
	var muneca := esqueleto.get_bone_pose_rotation(mano)
	var opuesto := "Izquierdo" if lado=="Derecho" else "Derecho"
	var exterior := (_posicion_hueso("Brazo"+lado)-_posicion_hueso("Brazo"+opuesto)).normalized()
	IKDeDosHuesos.resolver(esqueleto,_reposos,brazo,antebrazo,mano,objetivo,Vector3.DOWN+exterior*.6,eje_real)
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
	if _guardia>.01 and _rapidez<.08 and animador!=null and animador.has_animation(&"Guardia"):return &"Guardia"
	return super._elegir_clip()
