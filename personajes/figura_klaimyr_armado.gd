class_name FiguraKlaimyrArmado
extends FiguraBandidoRobusto
## Reutiliza marcha, reacción y derrota; solo cambia el gesto visual según el arma.
enum ArmaVisual { TRIDENTE, ESPADA }
## Familia del arma presente en la malla. No cambia estadísticas ni habilidades.
@export var arma_visual: ArmaVisual = ArmaVisual.TRIDENTE
## Adapta las poses a la altura del tórax, respetando las proporciones de cada diseño.
@export var adaptar_proporciones := true
## Altura del tórax del capitán usado para ajustar las primeras poses; no es una altura canónica.
@export var altura_torax_referencia := 1.18611
## Ángulo inicial del corte de espada, medido desde su reposo con la punta baja.
@export_range(90,180,1) var alzada_espada := 158.0
## Ángulo al terminar el corte diagonal de espada.
@export_range(0,90,1) var cierre_espada := 37.0
## Empuñadura de espada en guardia, en metros de la figura de referencia.
@export var guardia_espada := Vector3(.24,1.20,-.12)
## Empuñadura al alzar la espada y al terminar el corte, en metros de referencia.
@export var anticipacion_espada := Vector3(.30,1.23,-.12)
## Posición final de la mano armada en el corte diagonal.
@export var final_espada := Vector3(.04,1.08,-.25)
## Posición de la mano libre al cubrirse con espada, en metros de referencia.
@export var guardia_mano_libre := Vector3(-.28,1.25,-.24)
## Posición del agarre principal al presentar el tridente, relativa al modelo en metros.
@export var agarre_de_combate := Vector3(.08,1.14,-.12)
## Inclinación hacia adelante desde el asta vertical, en grados.
@export_range(0,90,1) var inclinacion_tridente := 68.0
## Avance adicional del arma durante la estocada, en metros.
@export var avance_tridente := .24
## Separación entre agarres al usar ambas manos, en metros.
@export var separacion_manos := .30
## La mano de apoyo se sitúa hacia las puntas; desactivado conserva el agarre del capitán.
@export var agarre_secundario_delante := false

var _medida := 1.0
var _arma_en_reposo := Transform3D.IDENTITY
var _agarre_derecho := Transform3D.IDENTITY
var _mano_izquierda := Transform3D.IDENTITY

func _ready() -> void:
	super._ready()
	if esqueleto==null or not _huesos.has("Arma"):return
	var a_modelo := global_transform.affine_inverse()*esqueleto.global_transform
	_arma_en_reposo = a_modelo*_reposos[_huesos["Arma"]]
	_agarre_derecho = _reposos[_huesos["Arma"]].affine_inverse()*_reposos[_huesos["ManoDerecho"]]
	_mano_izquierda = a_modelo*_reposos[_huesos["ManoIzquierdo"]]
	if adaptar_proporciones:
		_medida = (a_modelo*_reposos[_huesos["Torax"]]).origin.y/maxf(altura_torax_referencia,.01)

func _animar_tronco() -> void:
	_girar("Columna",Vector3.RIGHT,.18*_impacto-.10*_carga-.65*_caida)
	_girar("Torax",Vector3.UP,(-.18 if arma_visual==ArmaVisual.TRIDENTE else .40)*_golpe*amplitud_golpe+.025*sin(_fase)*_marcha)
	_girar("Cabeza",Vector3.RIGHT,.12*_impacto-.06*_guardia)

func _animar_brazos() -> void:
	if not _huesos.has("Arma"):return
	if arma_visual==ArmaVisual.ESPADA:
		_animar_espada()
		return
	var presentar := clampf(maxf(maxf(_guardia,_carga),absf(_golpe)*4),0,1)
	var angulo := -deg_to_rad(inclinacion_tridente)*presentar-.08*_golpe
	var giro := Basis(Vector3.RIGHT,angulo)
	var pose := _arma_en_reposo
	pose.basis = giro*pose.basis
	pose.origin = pose.origin.lerp(agarre_de_combate*_medida,presentar)
	pose.origin += Vector3(0,sin(_tiempo*2)*.006,-avance_tridente*_golpe*amplitud_golpe)*_medida
	pose.origin.y -= .30*_caida
	pose.basis = Basis(Vector3.FORWARD,.65*_caida)*pose.basis
	_poner_transformacion("Arma",pose)
	var derecha := pose*_agarre_derecho
	_resolver_mano("Derecho",derecha)
	var izquierda := _mano_izquierda
	var segundo := pose
	segundo.origin += giro*Vector3(0,separacion_manos*_medida*(1 if agarre_secundario_delante else -1),0)
	# La mano libre acompaña el asta durante el combate y vuelve al costado al descansar.
	segundo.basis = giro*_mano_izquierda.basis
	izquierda = izquierda.interpolate_with(segundo,presentar)
	izquierda.origin.y -= .30*_caida*(1-presentar)
	_resolver_mano("Izquierdo",izquierda)

func _animar_espada() -> void:
	var presentar := clampf(maxf(maxf(_guardia,_carga),absf(_golpe)*4),0,1)
	var anticipar := clampf(maxf(_carga,-_golpe*3),0,1)
	var corte := clampf(_golpe,0,1)
	var alzar := lerpf(1.65,deg_to_rad(alzada_espada),anticipar)
	var giro := Basis(Vector3.FORWARD,lerpf(-.28,.42,corte)*presentar)*Basis(Vector3.RIGHT,lerpf(alzar,deg_to_rad(cierre_espada),corte)*presentar)
	var pose := _arma_en_reposo
	pose.basis = giro*pose.basis
	var agarre := guardia_espada.lerp(anticipacion_espada,anticipar)
	agarre = agarre.lerp(final_espada,corte)
	pose.origin = pose.origin.lerp(agarre*_medida,presentar)
	pose.origin.y += sin(_tiempo*2)*.006-.30*_caida
	pose.basis = Basis(Vector3.FORWARD,.65*_caida)*pose.basis
	_poner_transformacion("Arma",pose)
	_resolver_mano("Derecho",pose*_agarre_derecho)
	var libre := _mano_izquierda
	libre.origin = libre.origin.lerp(guardia_mano_libre*_medida,presentar)
	libre.origin.y -= .30*_caida
	_resolver_mano("Izquierdo",libre)


func _resolver_mano(sufijo: String,pose: Transform3D) -> void:
	var mano := _huesos["Mano"+sufijo]
	var polo := global_basis.orthonormalized()*Vector3(1 if sufijo=="Derecho" else -1,-.25,.35)
	IKDeDosHuesos.resolver(esqueleto,_reposos,_huesos["Brazo"+sufijo],_huesos["Antebrazo"+sufijo],mano,to_global(pose.origin),polo)
	# El IK llega al agarre; la muñeca se orienta con el asta sin desplazar el brazo.
	var en_esqueleto := esqueleto.global_basis.inverse()*global_basis*pose.basis
	var padre := esqueleto.get_bone_parent(mano)
	var base := esqueleto.get_bone_global_pose(padre).basis.orthonormalized()
	esqueleto.set_bone_pose_rotation(mano,(base.inverse()*en_esqueleto.orthonormalized()).get_rotation_quaternion())

func _poner_transformacion(nombre: String,pose: Transform3D) -> void:
	var i := _huesos[nombre]
	var en_esqueleto := esqueleto.global_transform.affine_inverse()*global_transform*pose
	var padre := esqueleto.get_bone_parent(i)
	var base := esqueleto.get_bone_global_pose(padre) if padre>=0 else Transform3D.IDENTITY
	var local := base.affine_inverse()*en_esqueleto
	esqueleto.set_bone_pose_position(i,local.origin)
	esqueleto.set_bone_pose_rotation(i,local.basis.orthonormalized().get_rotation_quaternion())
