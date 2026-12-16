extends Node
## Cornamenta original de ensayo: identifica al ejemplar sin convertirlo en Fauna Anómala.
func _ready() -> void:_construir.call_deferred()

func _construir() -> void:
	var figura := get_parent() as Node3D
	var encontrados := figura.find_children("*","Skeleton3D",true,false)
	if encontrados.is_empty():return
	var esqueleto := encontrados[0] as Skeleton3D
	if esqueleto.has_node("CornamentaDeCaceria"):return
	var cabeza := BoneAttachment3D.new()
	cabeza.name="CornamentaDeCaceria"
	cabeza.bone_name=figura.call("nombre_articulacion","RasgoCabeza") if figura.has_method("nombre_articulacion") else "Cabeza"
	esqueleto.add_child(cabeza)
	var escala := maxf(.001,esqueleto.global_basis.get_scale().x)
	var soporte := Node3D.new()
	var hueso := esqueleto.find_bone(cabeza.bone_name)
	soporte.basis = esqueleto.get_bone_global_rest(hueso).basis.orthonormalized().inverse()*esqueleto.global_basis.orthonormalized().inverse()*figura.global_basis.orthonormalized()
	soporte.scale = Vector3.ONE/escala
	cabeza.add_child(soporte)
	var material := StandardMaterial3D.new()
	material.albedo_color=Color("ded0a3")
	material.roughness=.95
	for lado in [-1,1]:
		var cuerno := MeshInstance3D.new()
		cuerno.name="CuernoEspecial%d"%lado
		var cono := CylinderMesh.new()
		cono.height=.32
		cono.bottom_radius=.045
		cono.top_radius=0
		cono.radial_segments=8
		cuerno.mesh=cono
		cuerno.material_override=material
		cuerno.position=Vector3(lado*.08,.20,.02)
		cuerno.rotation.z=-lado*.28
		soporte.add_child(cuerno)
