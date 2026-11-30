class_name FiguraBandidoRobusto
extends Node3D
## Anima únicamente el esqueleto del robusto; las reglas y la cápsula siguen en CriaturaDePrueba.
## Longitud recorrida por cada pie durante el apoyo, en metros.
@export var largo_paso := .42
## Altura de recuperación del pie.
@export var altura_paso := .09
## Ajuste visual máximo del pie al relieve.
@export var ajuste_suelo := .18
## Amplitud lateral de la cola en reposo y marcha.
@export var balanceo_cola := .07
## Intensidad del gesto visual, sin modificar daño ni alcance.
@export var amplitud_golpe := 1.0
## Límites locales de la malla en reposo, para adornos sin depender del render al aparecer.
@export var caja_visual_de_referencia := AABB()

var esqueleto: Skeleton3D
var _huesos: Dictionary[String,int] = {}
var _reposos: Dictionary[int,Transform3D] = {}
var _fase := 0.0
var _tiempo := 0.0
var _rapidez := 0.0
var _marcha := 0.0
var _golpe := 0.0
var _guardia := 0.0
var _carga := 0.0
var _impacto := 0.0
var _esquiva := 0.0
var _caida := 0.0
var _accion: Tween
var _reaccion: Tween

func caja_visual_en_reposo() -> AABB:
	return caja_visual_de_referencia

func _ready() -> void:
	var encontrados := find_children("*","Skeleton3D",true,false)
	if encontrados.is_empty():
		push_error("El bandido robusto necesita el GLB jugable con esqueleto.")
		return
	esqueleto = encontrados[0] as Skeleton3D
	for i in esqueleto.get_bone_count():
		_huesos[esqueleto.get_bone_name(i)] = i
		_reposos[i] = esqueleto.get_bone_global_rest(i)

func animar_movimiento(_delta: float,velocidad: Vector3,maxima: float,_en_suelo: bool) -> void:
	_rapidez = Vector2(velocidad.x,velocidad.z).length()
	_marcha = clampf(_rapidez/maxf(maxima,.01),0,1)

func _process(delta: float) -> void:
	if esqueleto==null:return
	_tiempo += delta
	_fase += delta*_rapidez*TAU*.58/maxf(largo_paso,.05)
	for i: int in _reposos:
		var reposo := esqueleto.get_bone_rest(i)
		esqueleto.set_bone_pose_position(i,reposo.origin)
		esqueleto.set_bone_pose_rotation(i,reposo.basis.get_rotation_quaternion())
	var pelvis := _huesos["Pelvis"]
	var p := esqueleto.get_bone_pose_position(pelvis)
	p.y += (sin(_tiempo*2)*.006+absf(sin(_fase))*.012*_marcha-.35*_caida)/esqueleto.global_basis.get_scale().y
	esqueleto.set_bone_pose_position(pelvis,p)
	for sufijo: String in ["Derecho","Izquierdo"]:
		_pisada(sufijo)
	_animar_tronco()
	_animar_brazos()
	for i in 6:_girar("Cola%d"%i,Vector3.UP,sin(_tiempo*2.1-i*.55)*balanceo_cola*(.2+_marcha)*(1-_caida))

func _animar_tronco() -> void:
	_girar("Columna",Vector3.RIGHT,.18*_impacto-.12*_carga-.65*_caida)
	_girar("Torax",Vector3.UP,-.30*_golpe*amplitud_golpe+.025*sin(_fase)*_marcha)
	_girar("Cabeza",Vector3.RIGHT,.12*_impacto-.10*_guardia)

func _animar_brazos() -> void:
	var guardia := maxf(_guardia,.35*_carga)
	for sufijo: String in ["Derecho","Izquierdo"]:
		var derecho := sufijo=="Derecho"
		var fase: float = _fase+(0.0 if derecho else PI)
		var brazo: float = -.14*sin(fase)*_marcha+1.05*guardia
		var codo: float = .12+.95*guardia
		if not is_zero_approx(_golpe):
			if derecho:
				var extendido := clampf(_golpe,0,1)
				brazo = lerpf(.88,1.66,extendido)*amplitud_golpe
				codo = lerpf(1.40,.08,extendido)
			else:
				brazo = .80
				codo = .95
		_girar("Brazo"+sufijo,Vector3.RIGHT,brazo-.4*_caida)
		_girar("Brazo"+sufijo,Vector3.FORWARD,(.10 if derecho else -.10)*(guardia+_caida))
		_girar("Antebrazo"+sufijo,Vector3.RIGHT,codo)


func preparar_golpe(carga: float,avance: float,regreso: float,_fuerza: float) -> void:
	if _accion and _accion.is_valid():_accion.kill()
	_accion = create_tween().set_trans(Tween.TRANS_SINE)
	_accion.tween_property(self,"_golpe",-.35,carga)
	_accion.tween_property(self,"_golpe",1.0,avance).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_accion.tween_property(self,"_golpe",0.0,regreso)

func poner_guardia(activa: bool) -> void:
	_guardia = 1.0 if activa else 0.0

func preparar_postura(angulo: float) -> void:
	_guardia = 1.0 if angulo<-.1 else 0.0
	_carga = clampf(angulo/.30,0,1)

func recibir_impacto(dano: int,defendido: bool) -> void:
	if _reaccion and _reaccion.is_valid():_reaccion.kill()
	_impacto = 1.0 if dano>0 and not defendido else .35 if dano>0 else 0.0
	_esquiva = 1.0 if dano==0 else 0.0
	_reaccion = create_tween().set_parallel()
	_reaccion.tween_property(self,"_impacto",0.0,.27)
	_reaccion.tween_property(self,"_esquiva",0.0,.27)

func animar_caida(duracion: float) -> void:
	if _accion and _accion.is_valid():_accion.kill()
	_golpe = 0.0
	_guardia = 0.0
	_marcha = 0.0
	_accion = create_tween()
	_accion.tween_property(self,"_caida",1.0,duracion).set_trans(Tween.TRANS_CUBIC)
	await _accion.finished

func restaurar_pose() -> void:
	if _accion and _accion.is_valid():_accion.kill()
	if _reaccion and _reaccion.is_valid():_reaccion.kill()
	_golpe = 0
	_guardia = 0
	_carga = 0
	_impacto = 0
	_esquiva = 0
	_caida = 0
	_marcha = 0
	_rapidez = 0

func _girar(nombre: String,eje: Vector3,angulo: float) -> void:
	if not _huesos.has(nombre):return
	var i := _huesos[nombre]
	var en_esqueleto := esqueleto.global_basis.orthonormalized().inverse()*(global_basis.orthonormalized()*eje)
	var en_hueso := _reposos[i].basis.orthonormalized().inverse()*en_esqueleto
	esqueleto.set_bone_pose_rotation(i,esqueleto.get_bone_pose_rotation(i)*Quaternion(en_hueso.normalized(),angulo))

func _pisada(sufijo: String) -> void:
	var muslo := _huesos["Muslo"+sufijo]
	var pierna := _huesos["Pierna"+sufijo]
	var pie := _huesos["Pie"+sufijo]
	var t := fposmod(_fase+(PI if sufijo=="Izquierdo" else 0),TAU)/TAU
	var apoyo := .58
	var avance := lerpf(-.5,.5,t/apoyo) if t<apoyo else lerpf(.5,-.5,smoothstep(0,1,(t-apoyo)/(1-apoyo)))
	var levantar := 0.0 if t<apoyo else sin(PI*(t-apoyo)/(1-apoyo))*altura_paso
	var objetivo := esqueleto.to_global(_reposos[pie].origin)
	objetivo += global_basis.orthonormalized()*Vector3(_esquiva*.08,0,avance*largo_paso*_marcha-_golpe*.12*(1 if sufijo=="Derecho" else -.2))
	objetivo.y += levantar*_marcha
	var suelo := Suelo.altura_en(self,objetivo.x,objetivo.z)
	if not is_nan(suelo):objetivo.y += clampf(suelo-global_position.y,-ajuste_suelo,ajuste_suelo)
	_cadena(muslo,pierna,pie,objetivo)
	var padre := esqueleto.get_bone_parent(pie)
	var base := esqueleto.get_bone_global_pose(padre).basis.orthonormalized()
	esqueleto.set_bone_pose_rotation(pie,(base.inverse()*_reposos[pie].basis.orthonormalized()).get_rotation_quaternion())

func _cadena(superior: int,inferior: int,extremo: int,objetivo: Vector3) -> void:
	var inicio := esqueleto.to_global(esqueleto.get_bone_global_pose(superior).origin)
	var a := esqueleto.to_global(_reposos[superior].origin).distance_to(esqueleto.to_global(_reposos[inferior].origin))
	var b := esqueleto.to_global(_reposos[inferior].origin).distance_to(esqueleto.to_global(_reposos[extremo].origin))
	var distancia := clampf(inicio.distance_to(objetivo),.01,a+b-.002)
	var direccion := inicio.direction_to(objetivo)
	var polo := (global_basis.orthonormalized()*Vector3.FORWARD).slide(direccion).normalized()
	var avance := (a*a-b*b+distancia*distancia)/(2*distancia)
	_apuntar(superior,inicio+direccion*avance+polo*sqrt(maxf(0,a*a-avance*avance)))
	_apuntar(inferior,inicio+direccion*distancia)

func _apuntar(i: int,destino: Vector3) -> void:
	var actual := esqueleto.get_bone_global_pose(i)
	var direccion := (esqueleto.to_local(destino)-actual.origin).normalized()
	var nueva := Basis(Quaternion(actual.basis.y.normalized(),direccion))*actual.basis.orthonormalized()
	var padre := esqueleto.get_bone_parent(i)
	var base := esqueleto.get_bone_global_pose(padre).basis.orthonormalized() if padre>=0 else Basis.IDENTITY
	esqueleto.set_bone_pose_rotation(i,(base.inverse()*nueva).get_rotation_quaternion().normalized())
