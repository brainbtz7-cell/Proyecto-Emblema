extends Node3D
## Pase visual del continente; respeta los cuerpos, semillas, fauna, secretos y senderos existentes.
const PERFIL := preload("res://mundo/perfil_visual_regional.gd")
## Perfil coherente con los pueblos; las regiones separadas mantienen su propia selección.
@export var ambiente: Environment = preload("res://mundo/junco/ambiente_junco.tres")
var preparada := false
func _ready() -> void:preparar.call_deferred()
func contiene(p: Vector3) -> bool:return Rect2(-210,-210,420,420).has_point(Vector2(p.x,p.z))
func preparar() -> void:
	for i in 7:await get_tree().physics_frame
	var mundo := get_parent()
	preload("res://mundo/costa/paleta_de_agua.gd").aplicar(mundo.get_node("Agua").material_override)
	var suelo: ShaderMaterial = mundo.get_node("Terreno").material
	suelo.set_shader_parameter("textura_suelo",preload("res://mundo/junco_muestra/texturas/suelo_color.png"))
	suelo.set_shader_parameter("normal_suelo",preload("res://mundo/junco_muestra/texturas/suelo_normal.png"))
	suelo.set_shader_parameter("textura_roca",preload("res://mundo/junco_muestra/texturas/piedra_color.png"))
	for arbol in mundo.get_node("Arboleda").get_children():
		var modelo := arbol.get_node("Modelo") as Node3D
		for hijo in modelo.get_children():hijo.queue_free()
		var visual := (preload("res://mundo/junco_muestra/modelos/ArbolCostero.glb") as PackedScene).instantiate()
		modelo.add_child(visual)
	# Suaviza los materiales de puentes, carteles y oficios; no toca los personajes.
	var materiales: Dictionary = {}
	for malla: MeshInstance3D in mundo.get_node("Elementos").find_children("*","MeshInstance3D",true,false):
		var original := malla.material_override as ShaderMaterial
		if original==null or original.shader.resource_path not in ["res://shaders/material_costero.gdshader","res://shaders/toon.gdshader"]:continue
		var color: Color = original.get_shader_parameter("color")
		var es_madera: bool = original.shader.resource_path=="res://shaders/material_costero.gdshader" and int(original.get_shader_parameter("acabado"))==0
		var clave := color.to_html()+str(es_madera)
		if not materiales.has(clave):
			var mat := StandardMaterial3D.new()
			mat.albedo_color = color
			mat.roughness = .9
			if es_madera:mat.albedo_texture = preload("res://mundo/junco_muestra/texturas/madera_color.png")
			mat.uv1_triplanar = true
			mat.uv1_scale = Vector3.ONE*.6
			materiales[clave] = mat
		malla.material_override = materiales[clave]
	var agua := MeshInstance3D.new()
	agua.name = "HorizonteMarino"
	var plano := PlaneMesh.new()
	plano.size = Vector2(6000,6000)
	agua.mesh = plano
	agua.position.y = -.09
	# Mismo shader también a distancia: evita una costura de color en el borde del plano cercano.
	agua.material_override = mundo.get_node("Agua").material_override.duplicate()
	add_child(agua)
	PERFIL.registrar(self,contiene,ambiente,420)
	var recibidos := preload("res://mundo/costa/recursos_costeros.gd").new()
	recibidos.name="RecursosRecibidos"
	add_child(recibidos)
	preparada = true
