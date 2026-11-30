class_name IKDeDosHuesos
extends RefCounted
## Resuelve una cadena visual sin mover la colisión del personaje.

static func resolver(esqueleto: Skeleton3D,reposos: Dictionary[int,Transform3D],superior: int,inferior: int,pie: int,objetivo: Vector3,frente: Vector3) -> void:
	var inicio := esqueleto.to_global(esqueleto.get_bone_global_pose(superior).origin)
	var a := esqueleto.to_global(reposos[superior].origin).distance_to(esqueleto.to_global(reposos[inferior].origin))
	var b := esqueleto.to_global(reposos[inferior].origin).distance_to(esqueleto.to_global(reposos[pie].origin))
	var distancia := clampf(inicio.distance_to(objetivo),.01,a+b-.002)
	var direccion := inicio.direction_to(objetivo)
	var polo := frente.slide(direccion).normalized()
	if polo.length_squared()<.001:polo = Vector3.RIGHT.slide(direccion).normalized()
	var avance := (a*a-b*b+distancia*distancia)/(2*distancia)
	_apuntar(esqueleto,superior,inicio+direccion*avance+polo*sqrt(maxf(0,a*a-avance*avance)))
	_apuntar(esqueleto,inferior,inicio+direccion*distancia)
	var padre := esqueleto.get_bone_parent(pie)
	var base := esqueleto.get_bone_global_pose(padre).basis.orthonormalized()
	esqueleto.set_bone_pose_rotation(pie,(base.inverse()*reposos[pie].basis.orthonormalized()).get_rotation_quaternion())

static func _apuntar(esqueleto: Skeleton3D,i: int,destino: Vector3) -> void:
	var actual := esqueleto.get_bone_global_pose(i)
	var direccion := (esqueleto.to_local(destino)-actual.origin).normalized()
	var nueva := Basis(Quaternion(actual.basis.y.normalized(),direccion))*actual.basis.orthonormalized()
	var padre := esqueleto.get_bone_parent(i)
	var base := esqueleto.get_bone_global_pose(padre).basis.orthonormalized() if padre>=0 else Basis.IDENTITY
	esqueleto.set_bone_pose_rotation(i,(base.inverse()*nueva).get_rotation_quaternion().normalized())
