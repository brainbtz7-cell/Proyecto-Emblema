class_name FiguraCapitanOcre
extends FiguraBandidoRobusto
## Reutiliza marcha, reacción y derrota. El tridente guía las manos, sin alterar el combate.
## Posición del agarre principal al presentar el tridente, relativa al modelo en metros.
@export var agarre_de_combate := Vector3(.08,1.14,-.12)
## Inclinación hacia adelante desde el asta vertical, en grados.
@export_range(0,90,1) var inclinacion_tridente := 68.0
## Avance adicional del arma durante la estocada, en metros.
@export var avance_tridente := .24
## Separación entre agarres al usar ambas manos, en metros.
@export var separacion_manos := .30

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

func _animar_tronco() -> void:
	_girar("Columna",Vector3.RIGHT,.18*_impacto-.10*_carga-.65*_caida)
	_girar("Torax",Vector3.UP,-.18*_golpe*amplitud_golpe+.025*sin(_fase)*_marcha)
	_girar("Cabeza",Vector3.RIGHT,.12*_impacto-.06*_guardia)

func _animar_brazos() -> void:
	if not _huesos.has("Arma"):return
	var presentar := clampf(maxf(maxf(_guardia,_carga),absf(_golpe)*4),0,1)
	var angulo := -deg_to_rad(inclinacion_tridente)*presentar-.08*_golpe
	var giro := Basis(Vector3.RIGHT,angulo)
	var pose := _arma_en_reposo
	pose.basis = giro*pose.basis
	pose.origin = pose.origin.lerp(agarre_de_combate,presentar)
	pose.origin += Vector3(0,sin(_tiempo*2)*.006,-avance_tridente*_golpe*amplitud_golpe)
	pose.origin.y -= .30*_caida
	pose.basis = Basis(Vector3.FORWARD,.65*_caida)*pose.basis
	_poner_transformacion("Arma",pose)
	var derecha := pose*_agarre_derecho
	_resolver_mano("Derecho",derecha)
	var izquierda := _mano_izquierda
	var segundo := pose
	segundo.origin += giro*Vector3(0,-separacion_manos,0)
	# La mano libre acompaña el asta durante el combate y vuelve al costado al descansar.
	segundo.basis = giro*_mano_izquierda.basis
	izquierda = izquierda.interpolate_with(segundo,presentar)
	izquierda.origin.y -= .30*_caida*(1-presentar)
	_resolver_mano("Izquierdo",izquierda)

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
