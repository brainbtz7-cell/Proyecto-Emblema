class_name FiguraFauna
extends Node3D
## Presentación visual compartida; los encuentros y recompensas siguen en CriaturaDePrueba.
## Especie que determina la marcha y el gesto de ataque.
@export_enum("Uscita", "Escarion", "Krabchio", "Desgarracarnes") var especie := 0
## Recorrido del pie por ciclo, en metros.
@export var largo_paso := .30
## Altura de recuperación de las patas.
@export var altura_paso := .06
## Compensación visual máxima del relieve.
@export var ajuste_suelo := .12
## Intensidad del gesto de ataque, sin alterar daño o alcance.
@export var amplitud_golpe := 1.0
## Sólo reduce el ritmo visual lejos de la cámara; paseo, encuentros y reaparición siguen activos.
@export var distancia_animacion_completa := 45.0
@export var intervalo_animacion_lejana := .20
@export var distancia_animacion_remota := 120.0
@export var intervalo_animacion_remota := .60
var _tiempo_pendiente := 0.0
var _hasta_actualizar := 0.0
var _intervalo_anterior := -1.0
var _desfase_visual := 0.0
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
var _caida := 0.0
var _accion: Tween
var _reaccion: Tween

func _ready() -> void:
	_desfase_visual=float(posmod(hash(str(get_path())),997))/997.0
	var encontrados := find_children("*","Skeleton3D",true,false)
	if encontrados.is_empty():
		push_error("La figura de fauna necesita su GLB con esqueleto.")
		return
	esqueleto = encontrados[0] as Skeleton3D
	for i in esqueleto.get_bone_count():
		_huesos[esqueleto.get_bone_name(i)] = i
		_reposos[i] = esqueleto.get_bone_global_rest(i)

func animar_movimiento(_delta: float,velocidad: Vector3,maxima: float,_en_suelo: bool) -> void:
	_rapidez = Vector2(velocidad.x,velocidad.z).length()
	_marcha = clampf(_rapidez/maxf(maxima,.01),0,1)

func _process(delta: float) -> void:
	if esqueleto == null:return
	delta=_paso_visual(delta)
	if delta<0:return
	_animar_figura(delta)

func _paso_visual(delta: float) -> float:
	if delta<=0:return delta
	_tiempo_pendiente+=delta
	var camara := get_viewport().get_camera_3d()
	var distancia := global_position.distance_to(camara.global_position) if camara else 0.0
	var intervalo := intervalo_animacion_remota if distancia>distancia_animacion_remota else intervalo_animacion_lejana if distancia>distancia_animacion_completa else 0.0
	if intervalo!=_intervalo_anterior:
		_hasta_actualizar=_desfase_visual*intervalo
		_intervalo_anterior=intervalo
	_hasta_actualizar-=delta
	if intervalo>0 and _hasta_actualizar>0:return -1.0
	_hasta_actualizar+=intervalo
	var paso := _tiempo_pendiente
	_tiempo_pendiente=0.0
	return paso

func _animar_figura(delta: float) -> void:
	_tiempo += delta
	_fase += delta*_rapidez*TAU*.58/maxf(largo_paso,.05)
	for i: int in _reposos:
		var reposo := esqueleto.get_bone_rest(i)
		esqueleto.set_bone_pose_position(i,reposo.origin)
		esqueleto.set_bone_pose_rotation(i,reposo.basis.get_rotation_quaternion())
	var golpe := _golpe*amplitud_golpe
	var cuerpo := _huesos["Cuerpo"]
	var p := esqueleto.get_bone_pose_position(cuerpo)
	p.y += (.004*sin(_tiempo*2)+.008*absf(sin(_fase))*_marcha-.16*_caida)/esqueleto.global_basis.get_scale().y
	esqueleto.set_bone_pose_position(cuerpo,p)
	_girar("Cuerpo",Vector3.RIGHT,.08*_impacto-.13*_caida-.05*_carga)
	_girar("Cabeza",Vector3.RIGHT,-.10*_guardia+.12*_impacto+(.45*golpe if especie==0 else .16*golpe))
	_girar("Cola",Vector3.UP,.10*sin(_tiempo*2.3)*(.2+_marcha)+.23*golpe)
	_girar("ColaPunta",Vector3.UP,.13*sin(_tiempo*2.3-.8)*(.2+_marcha))
	if especie==2:
		_girar("PinzaDerecha",Vector3.RIGHT,.40*_guardia+.75*golpe)
		_girar("PinzaIzquierda",Vector3.RIGHT,.30*_guardia-.20*golpe)
		for lado: String in ["D","I"]:
			for i in 3:_pisada(lado+str(i),PI*float((i+int(lado=="I"))%2))
	else:
		for sufijo: String in ["DD","DI","TD","TI"]:
			_pisada(sufijo,0.0 if sufijo in ["DD","TI"] else PI)

func _pisada(sufijo: String,desfase: float) -> void:
	var muslo := _huesos["Muslo"+sufijo]
	var pierna := _huesos["Pierna"+sufijo]
	var pie := _huesos["Pie"+sufijo]
	var t := fposmod(_fase+desfase,TAU)/TAU
	var apoyo := .60
	var avance := lerpf(-.5,.5,t/apoyo) if t<apoyo else lerpf(.5,-.5,smoothstep(0,1,(t-apoyo)/(1-apoyo)))
	var levantar := 0.0 if t<apoyo else sin(PI*(t-apoyo)/(1-apoyo))*altura_paso
	var objetivo := esqueleto.to_global(_reposos[pie].origin)
	objetivo += global_basis.orthonormalized()*Vector3(0,0,avance*largo_paso*_marcha)
	objetivo.y += levantar*_marcha
	var suelo := Suelo.altura_en(self,objetivo.x,objetivo.z)
	if not is_nan(suelo):objetivo.y += clampf(suelo-global_position.y,-ajuste_suelo,ajuste_suelo)
	_cadena(muslo,pierna,pie,objetivo)
	var padre := esqueleto.get_bone_parent(pie)
	var base := esqueleto.get_bone_global_pose(padre).basis.orthonormalized()
	esqueleto.set_bone_pose_rotation(pie,(base.inverse()*_reposos[pie].basis.orthonormalized()).get_rotation_quaternion())

func preparar_golpe(carga: float,avance: float,regreso: float,_fuerza: float) -> void:
	if _accion and _accion.is_valid():_accion.kill()
	_accion = create_tween().set_trans(Tween.TRANS_SINE)
	_accion.tween_property(self,"_golpe",-.25,carga)
	_accion.tween_property(self,"_golpe",1.0,avance)
	_accion.tween_property(self,"_golpe",0.0,regreso)

func poner_guardia(activa: bool) -> void:
	_guardia = 1.0 if activa else 0.0

func preparar_postura(angulo: float) -> void:
	_guardia = 1.0 if angulo<-.1 else 0.0
	_carga = clampf(angulo/.30,0,1)

func recibir_impacto(dano: int,defendido: bool) -> void:
	if _reaccion and _reaccion.is_valid():_reaccion.kill()
	_impacto = 1.0 if dano>0 and not defendido else .3
	_reaccion = create_tween()
	_reaccion.tween_property(self,"_impacto",0.0,.27)

func animar_caida(duracion: float) -> void:
	if _accion and _accion.is_valid():_accion.kill()
	_golpe = 0
	_guardia = 0
	_marcha = 0
	_accion = create_tween()
	_accion.tween_property(self,"_caida",1.0,duracion)
	await _accion.finished

func restaurar_pose() -> void:
	_tiempo_pendiente=0.0
	_intervalo_anterior=-1.0
	if _accion and _accion.is_valid():_accion.kill()
	if _reaccion and _reaccion.is_valid():_reaccion.kill()
	_golpe = 0
	_guardia = 0
	_carga = 0
	_impacto = 0
	_caida = 0
	_marcha = 0
	_rapidez = 0

func _girar(nombre: String,eje: Vector3,angulo: float) -> void:
	if not _huesos.has(nombre):return
	var i := _huesos[nombre]
	var en_esqueleto := esqueleto.global_basis.orthonormalized().inverse()*(global_basis.orthonormalized()*eje)
	var en_hueso := _reposos[i].basis.orthonormalized().inverse()*en_esqueleto
	esqueleto.set_bone_pose_rotation(i,esqueleto.get_bone_pose_rotation(i)*Quaternion(en_hueso.normalized(),angulo))

func _cadena(superior: int,inferior: int,extremo: int,objetivo: Vector3) -> void:
	var inicio := esqueleto.to_global(esqueleto.get_bone_global_pose(superior).origin)
	var a := esqueleto.to_global(_reposos[superior].origin).distance_to(esqueleto.to_global(_reposos[inferior].origin))
	var b := esqueleto.to_global(_reposos[inferior].origin).distance_to(esqueleto.to_global(_reposos[extremo].origin))
	var distancia := clampf(inicio.distance_to(objetivo),.01,a+b-.002)
	var direccion := inicio.direction_to(objetivo)
	var polo := (esqueleto.global_basis*(_reposos[inferior].origin-_reposos[superior].origin)).slide(direccion).normalized()
	if polo.length_squared()<.001:polo = (global_basis.orthonormalized()*Vector3.FORWARD).slide(direccion).normalized()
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
