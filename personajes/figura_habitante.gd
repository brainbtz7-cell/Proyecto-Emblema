class_name FiguraHabitante
extends Node3D
## Anima la copia visual según su desplazamiento real. No conduce al NPC ni cambia sus servicios.
## Permite comparar la figura con su fuente estática.
@export var animaciones_activas := true
## Detecta los pasos del rescate/acompañamiento sin reescribir esas rutas.
@export var caminar_al_moverse := true
## Recorrido nominal del pie en una pisada.
@export var largo_paso := .42
## Elevación del pie al recuperarlo.
@export var altura_paso := .07
## Máximo ajuste visual de apoyo sobre el relieve.
@export var ajuste_suelo := .12
## Permite desactivar el ajuste en una figura colocada sobre mobiliario.
@export var ajustar_relieve := true
## Cuerpo propio que no debe considerarse piso; vacío busca un ancestro físico.
@export var cuerpo_a_excluir: NodePath
## Un traslado mayor por cuadro se trata como reaparición, sin pasos acelerados.
@export var distancia_de_traslado := 2.0
## Límite de ciclos por segundo al recuperar distancia con el jugador.
@export var frecuencia_maxima := 4.5
## Velocidad que mezcla la pose de carrera con la marcha.
@export var rapidez_de_carrera := 4.0
## Respiración discreta del tórax.
@export var respiracion := .005
## Giro máximo de la cabeza durante el reposo, en radianes.
@export var amplitud_mirada := .025
## Balanceo de brazos; menor para quien sostiene una caña.
@export var amplitud_brazos := .32
## Intervalo de reposo entre parpadeos, en segundos.
@export var intervalo_parpadeo := Vector2(3.5,7.0)
## Tiempo de cierre y apertura de ojos.
@export var duracion_parpadeo := .16
## Solo limita el cálculo visual de NPC remotos; no suspende sus cuerpos ni misiones.
## Cero permite comparar con la animación continua original.
@export_range(0.0,600.0,5.0) var distancia_maxima_animacion := 120.0
var _pose_inicializada := false
var esqueleto: Skeleton3D
var _huesos: Dictionary[String,int] = {}
var _reposos: Dictionary[int,Transform3D] = {}
var _ultima_posicion := Vector3.ZERO
var _rapidez_objetivo := 0.0
var _rapidez := 0.0
var _marcha := 0.0
var _sentido := 1.0
var _fase := 0.0
var _tiempo := 0.0
var _hasta_parpadeo := 4.0
var _parpadeo := -1.0
var _azar := RandomNumberGenerator.new()
var _cuerpo: CollisionObject3D
var _estaba_activo := false
var oficio: StringName
var _nombre_de_charla := ""
var _peso_del_oficio := 0.0

## Las escenas asignan el oficio a la instancia, incluso cuando comparten un modelo.
static func asignar_oficio(actor: Node3D,clave: StringName,nombre: String) -> void:
	for nodo: Node3D in actor.find_children("*","Node3D",true,false):
		if nodo is FiguraHabitante:
			nodo.oficio=clave
			nodo._nombre_de_charla=nombre
			return

func _ready() -> void:
	var encontrados := find_children("*","Skeleton3D",true,false)
	if encontrados.is_empty():
		push_error("La figura del habitante necesita su copia articulada.")
		return
	esqueleto = encontrados[0] as Skeleton3D
	for i in esqueleto.get_bone_count():
		_huesos[esqueleto.get_bone_name(i)] = i
		_reposos[i] = esqueleto.get_bone_global_rest(i)
	_ultima_posicion = global_position
	_azar.seed = hash(get_path())
	_hasta_parpadeo = _azar.randf_range(intervalo_parpadeo.x,intervalo_parpadeo.y)

func _puede_animarse() -> bool:
	# El testigo tendido mantiene su pose; tampoco anima figuras ocultas por una misión.
	return animaciones_activas and is_visible_in_tree() and global_basis.y.normalized().dot(Vector3.UP)>.65

## Conserva la última pose válida a distancia. Siempre permite inicializar o posar manualmente.
func _animacion_en_alcance(delta: float) -> bool:
	var primera:=not _pose_inicializada
	_pose_inicializada=true
	if primera or delta<=0 or distancia_maxima_animacion<=0:return true
	var camara:=get_viewport().get_camera_3d()
	return camara==null or global_position.distance_squared_to(camara.global_position)<=distancia_maxima_animacion*distancia_maxima_animacion

func _physics_process(delta: float) -> void:
	var avance := global_position-_ultima_posicion
	_ultima_posicion = global_position
	if not _puede_animarse():
		_rapidez_objetivo = 0
		return
	if caminar_al_moverse:
		if avance.length()>distancia_de_traslado:
			restaurar_pose()
		else:
			_rapidez_objetivo = Vector2(avance.x,avance.z).length()/maxf(delta,.001)
			if avance.length_squared()>.00001:
				var local := global_basis.orthonormalized().inverse()*avance
				_sentido = 1.0 if local.z<=0 else -1.0

func animar_movimiento(_delta: float,velocidad: Vector3,_maxima: float,_en_suelo: bool) -> void:
	_rapidez_objetivo = Vector2(velocidad.x,velocidad.z).length()

func _process(delta: float) -> void:
	if esqueleto==null:return
	if not _puede_animarse():
		if _estaba_activo:restaurar_pose()
		_estaba_activo = false
		return
	_estaba_activo = true
	if not _animacion_en_alcance(delta):return
	_tiempo += delta
	_rapidez = lerpf(_rapidez,_rapidez_objetivo,1-exp(-10*delta))
	_marcha = move_toward(_marcha,clampf(_rapidez/.6,0,1),delta*7)
	var carrera := clampf(_rapidez/maxf(rapidez_de_carrera,.1),0,1)
	var paso := largo_paso*lerpf(1.0,1.65,carrera)
	_fase += delta*minf(frecuencia_maxima,_rapidez*.58/maxf(paso,.05))*TAU
	_neutra()
	var pelvis := _huesos["Pelvis"]
	var p := esqueleto.get_bone_pose_position(pelvis)
	p.y += (.007*absf(sin(_fase))*_marcha-.04*carrera*_marcha)/esqueleto.global_basis.get_scale().y
	esqueleto.set_bone_pose_position(pelvis,p)
	_girar("Torax",Vector3.RIGHT,-.10*carrera*_marcha)
	_girar("Torax",Vector3.UP,.025*sin(_fase)*_marcha)
	var pecho := _huesos["Torax"]
	var aire := sin(_tiempo*1.8)*respiracion
	esqueleto.set_bone_pose_scale(pecho,Vector3(1+aire,1,1+aire))
	_girar("Cabeza",Vector3.UP,sin(_tiempo*.7)*amplitud_mirada*(1-_marcha))
	_girar("Cuello",Vector3.RIGHT,sin(_tiempo*1.8)*.007)
	for sufijo: String in ["Derecho","Izquierdo"]:
		var fase: float = _fase+(0.0 if sufijo=="Derecho" else PI)
		_girar("Brazo"+sufijo,Vector3.RIGHT,sin(fase)*amplitud_brazos*_marcha+.012*sin(_tiempo*1.4))
		_girar("Antebrazo"+sufijo,Vector3.RIGHT,.15*carrera*_marcha)
		_girar("Falda"+sufijo,Vector3.RIGHT,-sin(fase)*.055*_marcha)
		_pisada(sufijo,paso,carrera)
	if oficio!=&"":_animar_oficio(delta)
	_hasta_parpadeo -= delta
	if _hasta_parpadeo<=0 and _parpadeo<0:_parpadeo = 0
	if _parpadeo>=0:
		_parpadeo += delta
		var apertura := 1-.92*sin(clampf(_parpadeo/maxf(duracion_parpadeo,.05),0,1)*PI)
		for sufijo: String in ["Derecho","Izquierdo"]:esqueleto.set_bone_pose_scale(_huesos["Parpado"+sufijo],Vector3(1,apertura,1))
		if _parpadeo>=duracion_parpadeo:
			_parpadeo = -1
			_hasta_parpadeo = _azar.randf_range(intervalo_parpadeo.x,intervalo_parpadeo.y)

func _animar_oficio(delta: float) -> void:
	_peso_del_oficio=move_toward(_peso_del_oficio,1.0-_marcha,delta*4.5)
	if _peso_del_oficio<.001:return
	var desfase := float(absi(_azar.seed%997))/997.0
	var fase := fposmod(_tiempo*.22+desfase,1.0)
	var tarea := smoothstep(.06,.26,fase)*(1.0-smoothstep(.64,.89,fase))
	var alternar := sin(_tiempo*3.2+desfase*TAU)*.5+.5
	var dialogo := Interfaz.dialogo
	var atiende := dialogo.abierto and dialogo._nombre.text==_nombre_de_charla
	var gesto := tarea*_peso_del_oficio*(.68 if atiende else 1.0)
	# Los vectores describen hombro, codo y apertura lateral, en radianes.
	var derecha := Vector3.ZERO
	var izquierda := Vector3.ZERO
	var cabeza := Vector2.ZERO
	match oficio:
		&"pescador":
			derecha=Vector3(.25,.24+alternar*.20,.04)
			izquierda=Vector3(.30,.33+alternar*.16,-.10)
			cabeza=Vector2(-.19,-.06)
		&"redes":
			derecha=Vector3(.36,.56-alternar*.26,.15)
			izquierda=Vector3(.34,.30+alternar*.25,-.20)
			cabeza=Vector2(-.21,.11*(alternar-.5))
		&"barquero":
			derecha=Vector3(.28+alternar*.19,.48,.24)
			izquierda=Vector3(.51-alternar*.18,.33,-.18)
			cabeza=Vector2(-.07,.33)
		&"mercader":
			derecha=Vector3(.38,.61,.09)
			izquierda=Vector3(.30,.41+alternar*.20,-.08)
			cabeza=Vector2(-.22,-.10)
		&"instructor":
			derecha=Vector3(.43,.42,.13)
			izquierda=Vector3(.19,.38,-.14)
			cabeza=Vector2(.025,-.18)
		&"tabernera":
			derecha=Vector3(.27,.36+alternar*.23,.08)
			izquierda=Vector3(.36,.55,-.09)
			cabeza=Vector2(-.18,.06)
		&"maestro_de_obras":
			derecha=Vector3(.53,.29,.32)
			izquierda=Vector3(.31,.55,-.18)
			cabeza=Vector2(-.12,.34*(alternar-.5))
		&"lider":
			derecha=Vector3(.40,.48,.18)
			cabeza=Vector2(.06,-.16)
		&"guardia":
			cabeza=Vector2(.035,(alternar-.5)*.65)
		&"vecino":
			derecha=Vector3(.14,.35,.08) if atiende else Vector3.ZERO
			cabeza=Vector2(-.06,.34*(alternar-.5))
	_girar("Torax",Vector3.RIGHT,cabeza.x*.25*gesto)
	_girar("Cabeza",Vector3.RIGHT,cabeza.x*gesto*(.25 if atiende else 1.0))
	_girar("Cabeza",Vector3.UP,cabeza.y*gesto)
	_gesto_del_brazo("Derecho",derecha*gesto)
	_gesto_del_brazo("Izquierdo",izquierda*gesto)

func _gesto_del_brazo(lado: String,pose: Vector3) -> void:
	if pose.is_zero_approx():return
	_girar("Brazo"+lado,Vector3.RIGHT,pose.x)
	_girar("Brazo"+lado,Vector3.BACK,pose.z)
	_girar("Antebrazo"+lado,Vector3.RIGHT,pose.y)

func _neutra() -> void:
	for i: int in _reposos:
		var reposo := esqueleto.get_bone_rest(i)
		esqueleto.set_bone_pose_position(i,reposo.origin)
		esqueleto.set_bone_pose_rotation(i,reposo.basis.get_rotation_quaternion())
		esqueleto.set_bone_pose_scale(i,Vector3.ONE)

func restaurar_pose() -> void:
	_rapidez = 0
	_rapidez_objetivo = 0
	_marcha = 0
	_peso_del_oficio = 0.0
	_parpadeo = -1
	if esqueleto!=null:_neutra()

func _girar(nombre: String,eje: Vector3,angulo: float) -> void:
	var i := _huesos[nombre]
	var en_esqueleto := esqueleto.global_basis.orthonormalized().inverse()*(global_basis.orthonormalized()*eje)
	var en_hueso := _reposos[i].basis.orthonormalized().inverse()*en_esqueleto
	esqueleto.set_bone_pose_rotation(i,esqueleto.get_bone_pose_rotation(i)*Quaternion(en_hueso.normalized(),angulo))

func _pisada(sufijo: String,paso: float,carrera: float) -> void:
	var muslo := _huesos["Muslo"+sufijo]
	var pierna := _huesos["Pierna"+sufijo]
	var pie := _huesos["Pie"+sufijo]
	var t := fposmod(_fase+(PI if sufijo=="Izquierdo" else 0),TAU)/TAU
	var apoyo := .58
	var avance := lerpf(-.5,.5,t/apoyo) if t<apoyo else lerpf(.5,-.5,smoothstep(0,1,(t-apoyo)/(1-apoyo)))
	var alzar := 0.0 if t<apoyo else sin(PI*(t-apoyo)/(1-apoyo))*altura_paso*lerpf(1,1.4,carrera)
	var objetivo := esqueleto.to_global(_reposos[pie].origin)
	objetivo += global_basis.orthonormalized()*Vector3(0,0,avance*paso*_marcha*_sentido)
	objetivo.y += alzar*_marcha
	if ajustar_relieve:
		var excluir: Array[RID] = []
		if not is_instance_valid(_cuerpo):_buscar_cuerpo()
		if is_instance_valid(_cuerpo):excluir.append(_cuerpo.get_rid())
		var suelo := Suelo.altura_en(self,objetivo.x,objetivo.z,excluir)
		if not is_nan(suelo):objetivo.y += clampf(suelo-global_position.y,-ajuste_suelo,ajuste_suelo)
	IKDeDosHuesos.resolver(esqueleto,_reposos,muslo,pierna,pie,objetivo,global_basis.orthonormalized()*Vector3.FORWARD)

func _buscar_cuerpo() -> void:
	if not cuerpo_a_excluir.is_empty():
		_cuerpo = get_node_or_null(cuerpo_a_excluir) as CollisionObject3D
		return
	var padre := get_parent()
	while padre!=null:
		if padre is CollisionObject3D:
			_cuerpo = padre as CollisionObject3D
			return
		padre = padre.get_parent()
