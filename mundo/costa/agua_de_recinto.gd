extends RefCounted
## La profundidad sale del terreno físico: no se inventa una isla distinta en el shader.
static func crear(padre: Node3D,terreno: Terreno,jugador: CharacterBody3D,limites: Rect2) -> MeshInstance3D:
	var imagen := Image.create(257,257,false,Image.FORMAT_RF)
	for z in 257:
		for x in 257:
			var p := limites.position+limites.size*Vector2(x,z)/256.0
			imagen.set_pixel(x,z,Color(terreno.altura_en(p.x,p.y),0,0))
	var material := ShaderMaterial.new()
	material.shader = preload("res://mundo/costa/agua_definida.gdshader")
	preload("res://mundo/costa/paleta_de_agua.gd").aplicar(material)
	material.set_shader_parameter("usar_relieve_local",true)
	material.set_shader_parameter("relieve_local",ImageTexture.create_from_image(imagen))
	material.set_shader_parameter("limites_locales",Vector4(limites.position.x,limites.position.y,limites.size.x,limites.size.y))
	var agua := MeshInstance3D.new()
	agua.name = "Agua"
	var plano := PlaneMesh.new()
	plano.size = limites.size
	agua.mesh = plano
	agua.material_override = material
	agua.position = padre.to_local(Vector3(limites.get_center().x,-.03,limites.get_center().y))
	agua.set_script(preload("res://mundo/agua_con_pisadas.gd"))
	agua.set("jugador",jugador)
	agua.set("terreno",terreno)
	padre.add_child(agua)
	return agua
