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
	cabeza.bone_name="Cabeza"
	esqueleto.add_child(cabeza)
	var escala := maxf(.001,esqueleto.global_basis.get_scale().x)
	var material := StandardMaterial3D.new()
	material.albedo_color=Color("ded0a3")
	material.roughness=.95
	for lado in [-1,1]:
		var cuerno := MeshInstance3D.new()
		cuerno.name="CuernoEspecial%d"%lado
		var cono := CylinderMesh.new()
		cono.height=.32/escala
		cono.bottom_radius=.045/escala
		cono.top_radius=0
		cono.radial_segments=8
		cuerno.mesh=cono
		cuerno.material_override=material
		cuerno.position=Vector3(lado*.08,.20,.02)/escala
		cuerno.rotation.z=-lado*.28
		cabeza.add_child(cuerno)
