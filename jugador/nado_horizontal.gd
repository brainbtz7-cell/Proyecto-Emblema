extends Resource
## Compensa la inclinación entre espalda alta, cuello y cabeza, sin forzar una sola articulación.
@export_range(55,82,1) var inclinacion := 72.0
@export_range(.5,2,.05) var frecuencia := 1.05
@export var reparto_mirada := Vector3(.20,.50,.30)
var tiempo:=0.0
func _girar(figura: Node3D,nombre: String,angulo: float,peso: float) -> void:
	if not figura._huesos.has(nombre):return
	var s: Skeleton3D=figura.esqueleto;var i: int=figura._huesos[nombre]
	var eje: Vector3=s.global_basis.orthonormalized().inverse()*(figura._giro.global_basis.orthonormalized()*Vector3.RIGHT)
	eje=figura._reposos[i].basis.orthonormalized().inverse()*eje
	var destino: Quaternion=s.get_bone_rest(i).basis.get_rotation_quaternion()*Quaternion(eje.normalized(),angulo)
	s.set_bone_pose_rotation(i,s.get_bone_pose_rotation(i).slerp(destino,peso).normalized())
func _orientar(figura: Node3D,nombre: String,hijo: String,direccion: Vector3,peso: float) -> void:
	if not figura._huesos.has(nombre) or not figura._huesos.has(hijo):return
	var s: Skeleton3D=figura.esqueleto;var i: int=figura._huesos[nombre];var j: int=figura._huesos[hijo]
	var reposo: Transform3D=figura._reposos[i]
	var desde: Vector3=(figura._reposos[j].origin-reposo.origin).normalized()
	var hacia: Vector3=(s.global_basis.orthonormalized().inverse()*(figura._giro.global_basis.orthonormalized()*direccion)).normalized()
	var global_destino:=Basis(Quaternion(desde,hacia))*reposo.basis.orthonormalized()
	var padre:=s.get_bone_parent(i)
	var base_padre:=s.get_bone_global_pose(padre).basis.orthonormalized() if padre>=0 else Basis.IDENTITY
	var giro: Quaternion=(base_padre.inverse()*global_destino).get_rotation_quaternion().normalized()
	s.set_bone_pose_position(i,s.get_bone_pose_position(i).lerp(s.get_bone_rest(i).origin,peso))
	s.set_bone_pose_scale(i,s.get_bone_pose_scale(i).lerp(Vector3.ONE,peso))
	s.set_bone_pose_rotation(i,s.get_bone_pose_rotation(i).slerp(giro,peso).normalized())
func aplicar(figura: Node3D,delta: float) -> void:
	tiempo+=maxf(0,delta)
	var angulo: float=-figura._inclinacion.rotation.x
	var peso:=clampf(absf(angulo)/deg_to_rad(inclinacion),0,1)
	var reparto:=reparto_mirada/maxf(.001,reparto_mirada.x+reparto_mirada.y+reparto_mirada.z)
	_girar(figura,"ColumnaAlta",angulo*reparto.x,1.0)
	_girar(figura,"Cuello",angulo*reparto.y,1.0)
	_girar(figura,"Cabeza",angulo*reparto.z,1.0)
	var barrido: float=(1.0+sin(tiempo*TAU*frecuencia))*.5
	for sufijo: String in ["Derecho","Izquierdo"]:
		var lado:=1.0 if sufijo=="Derecho" else -1.0
		_orientar(figura,"Brazo"+sufijo,"Antebrazo"+sufijo,Vector3(lado*(.18+.65*barrido),.75-.65*barrido,-.12-.15*barrido),peso)
		_orientar(figura,"Antebrazo"+sufijo,"Mano"+sufijo,Vector3(lado*(.05-.25*barrido),.75-.95*barrido,-.18-.35*barrido),peso)
		_girar(figura,"Mano"+sufijo,.04*sin(tiempo*TAU*frecuencia),peso)
		var fase: float=tiempo*TAU*frecuencia*1.3+(0.0 if lado>0 else PI)
		_girar(figura,"Muslo"+sufijo,sin(fase)*.22,peso)
		_girar(figura,"Pierna"+sufijo,.12+maxf(0,-sin(fase))*.25,peso)
		_girar(figura,"Pie"+sufijo,-.10+sin(fase)*.08,peso)
