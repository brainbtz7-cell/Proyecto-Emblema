extends SceneTree
## Revisa el contrato visual y la separación entre copias, sin nuevas reglas.
var fallos: Array[String] = []
func _initialize() -> void:
	call_deferred("_correr")
func comprobar(valor: bool, texto: String) -> void:
	print("KLAIMYR: ",texto," = ",valor)
	if not valor:
		fallos.append(texto)
func _correr() -> void:
	var escena: PackedScene = load("res://jugador/jugador.tscn")
	var jugador: CharacterBody3D = escena.instantiate()
	root.add_child(jugador)
	jugador.set_physics_process(false)
	var modelo: Node3D = jugador.get_node("Modelo")
	var forma: CapsuleShape3D = jugador.get_node("Colision").shape
	comprobar(modelo.get_script().get_global_name() == "FiguraKlaimyr", "modelo activo y contrato Figura")
	comprobar(is_equal_approx(forma.radius,.3) and is_equal_approx(forma.height,1.5), "colisión original conservada")
	comprobar(modelo.find_child("Tridente",true,false) != null, "tridente visual")
	comprobar(modelo.find_child("*Pierna*",true,false) == null and modelo.find_child("*Pie",true,false) == null, "cola sin piernas ni pies")
	var cola: MeshInstance3D = modelo.get_node("Inclinacion/Giro/Falda/Cola")
	var vertices: PackedVector3Array = cola.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var finitos := true
	for v in vertices:
		finitos = finitos and v.is_finite()
	comprobar(finitos and vertices.size() > 700, "cola continua con aletas y vértices finitos")
	var copia := modelo.duplicate() as Node3D
	root.add_child(copia)
	var cola_copia: MeshInstance3D = copia.get_node("Inclinacion/Giro/Falda/Cola")
	comprobar(cola.material_override != cola_copia.material_override, "material privado en copia de combate")
	var original: float = cola.material_override.get_shader_parameter("amplitud")
	cola_copia.material_override.set_shader_parameter("amplitud",.34)
	comprobar(is_equal_approx(cola.material_override.get_shader_parameter("amplitud"),original), "animación de copia no altera original")
	copia.golpe_de_combate = 1.6
	copia.guardia_de_combate = 1.3
	await process_frame
	await process_frame
	var brazo: Node3D = copia.get_node("Inclinacion/Giro/Torso/BrazoDerecho")
	comprobar(brazo.rotation.x > 1.3, "gestos de ataque y guardia alcanzan el arma")
	var fase: float = cola.material_override.get_shader_parameter("fase")
	for i in 4:
		await process_frame
	comprobar(cola.material_override.get_shader_parameter("fase") != fase, "reposo animado")
	comprobar(jugador.collision_layer == 2 and jugador.collision_mask == 25, "capas físicas intactas")
	copia.queue_free()
	jugador.queue_free()
	await process_frame
	print("KLAIMYR_FINAL: ",fallos.size()," fallos")
	quit(0 if fallos.is_empty() else 1)
