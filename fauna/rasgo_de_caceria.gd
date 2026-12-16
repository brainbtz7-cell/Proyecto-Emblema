extends Node
## Accesorios originales de ensayo sobre el modelo existente; nunca Fauna Anómala.
## Rasgo distintivo de cada desafío, conservado también en la copia de combate.
@export_enum("placas","cresta","plumaje") var tipo := "placas"

func _ready() -> void:_construir.call_deferred()

func _construir() -> void:
	var encontrados := get_parent().find_children("*","Skeleton3D",true,false)
	if encontrados.is_empty():return
	var esqueleto := encontrados[0] as Skeleton3D
	if esqueleto.has_node("RasgoEspecialDeCaceria"):return
	var figura := get_parent() as Node3D
	var nombre: String = figura.call("nombre_articulacion","Cuerpo") if figura.has_method("nombre_articulacion") else "Cuerpo"
	var hueso := esqueleto.find_bone(nombre)
	if hueso<0:return
	var enlace := BoneAttachment3D.new()
	enlace.name="RasgoEspecialDeCaceria"
	enlace.bone_name=nombre
	esqueleto.add_child(enlace)
	var soporte := Node3D.new()
	soporte.basis=esqueleto.get_bone_global_rest(hueso).basis.orthonormalized().inverse()*esqueleto.global_basis.orthonormalized().inverse()*figura.global_basis.orthonormalized()
	enlace.add_child(soporte)
	var escala := maxf(.001,esqueleto.global_basis.get_scale().x)
	soporte.scale=Vector3.ONE/escala
	var material := StandardMaterial3D.new()
	material.albedo_color=Color("bcaa78") if tipo=="placas" else Color("c7b88e") if tipo=="cresta" else Color("547169")
	material.roughness=.95
	for i in 5:
		var punto := Vector3(0,.55,lerpf(-.38,.38,i/4.0))
		if tipo=="cresta":punto=Vector3(cos(i*TAU/5)*.28,.25,sin(i*TAU/5)*.28)
		if tipo=="plumaje":punto.y=.80
		var pieza := MeshInstance3D.new()
		pieza.name="Rasgo%02d"%i
		var forma := CylinderMesh.new()
		forma.height=.32 if tipo=="plumaje" else .20
		forma.bottom_radius=.07 if tipo=="placas" else .05
		forma.top_radius=0
		forma.radial_segments=6
		pieza.mesh=forma
		pieza.material_override=material
		pieza.position=punto
		soporte.add_child(pieza)
