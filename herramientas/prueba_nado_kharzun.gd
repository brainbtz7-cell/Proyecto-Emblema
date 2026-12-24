extends SceneTree
var controles:=0
var fallos:=0
func _initialize() -> void:correr.call_deferred()
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("NADO_KHARZUN: ",texto," = ",ok)
func correr() -> void:
	root.get_node("Guardado").automatico=false;Sonido.silencio=true
	var figura: Node3D=load("res://herramientas/dobles/figura_nado_acotada.gd").new();root.add_child(figura);figura.preparar()
	var s: Skeleton3D=figura.esqueleto;var cabeza: int=figura._huesos.Cabeza
	var frente_local: Vector3=(s.global_basis*s.get_bone_global_rest(cabeza).basis).inverse()*Vector3.FORWARD
	var pose: Resource=load("res://jugador/nado_horizontal.gd").new()
	verificar(s.get_bone_count()==35,"reposos reales del protagonista sin cargar su geometría")
	for fase: float in [0.0,.2,.5,.8,1.2]:
		s.reset_bone_poses();figura._inclinacion.rotation.x=-deg_to_rad(pose.inclinacion);pose.tiempo=fase;pose.aplicar(figura,0)
		var frente: Vector3=(s.global_basis*s.get_bone_global_pose(cabeza).basis)*frente_local
		verificar(frente.normalized().dot(Vector3.FORWARD)>.98,"mirada horizontal durante fase "+str(fase))
		var sanos:=true
		for i in s.get_bone_count():
			var escala:=s.get_bone_pose_scale(i);var giro:=s.get_bone_pose_rotation(i)
			sanos=sanos and escala.is_equal_approx(Vector3.ONE) and giro.is_finite() and absf(giro.length()-1)<.001 and s.get_bone_pose_position(i).is_equal_approx(s.get_bone_rest(i).origin)
		verificar(sanos,"articulaciones finitas, sin estirar ni desplazar huesos "+str(fase))
		var cuello: int=figura._huesos.Cuello
		var diferencia:=s.get_bone_rest(cuello).basis.get_rotation_quaternion().angle_to(s.get_bone_pose_rotation(cuello))
		verificar(diferencia<deg_to_rad(40),"cuello reparte la compensación, sin concentrar toda la inclinación")
	var pierna: int=figura._huesos.MusloDerecho;pose.tiempo=0;s.reset_bone_poses();pose.aplicar(figura,0)
	var antes:=s.get_bone_pose_rotation(pierna);pose.tiempo=.18;s.reset_bone_poses();pose.aplicar(figura,0)
	verificar(antes.angle_to(s.get_bone_pose_rotation(pierna))>.05,"piernas participan del ciclo de nado")
	figura._inclinacion.rotation.x=0;s.reset_bone_poses();pose.aplicar(figura,0)
	verificar(s.get_bone_pose_rotation(cabeza).is_equal_approx(s.get_bone_rest(cabeza).basis.get_rotation_quaternion()),"la corrección desaparece al volver a vertical")
	figura.free();for i in 5:await process_frame
	print("NADO_KHARZUN_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
