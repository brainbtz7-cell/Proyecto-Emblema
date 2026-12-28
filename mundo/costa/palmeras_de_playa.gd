extends RefCounted
## Ancla los modelos por la raíz del tronco y comparte las mallas y las texturas.
const MODELOS := [
	preload("res://mundo/costa/recibidos/palmera_1.scn"),
	preload("res://mundo/costa/recibidos/palmera_2.scn"),
]


static func crear(variante: int, escala: float, solida := true) -> StaticBody3D:
	var tronco := StaticBody3D.new()
	tronco.name = "PalmeraDePlaya"
	tronco.collision_layer = 16 if solida else 0
	tronco.collision_mask = 0
	tronco.add_to_group("palmeras_de_playa")
	tronco.add_to_group("sin_superficie_de_apoyo")

	var modelo := MODELOS[posmod(variante, MODELOS.size())].instantiate() as Node3D
	var limites: AABB = modelo.get_meta("limites_recibidos")
	var base: AABB = modelo.get_meta("base_del_tronco")
	var centro := base.get_center()
	var factor := escala * 4.6 / limites.size.y
	modelo.scale = Vector3.ONE * factor
	modelo.position = -Vector3(centro.x, limites.position.y, centro.z) * factor
	for pieza: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		pieza.visibility_range_end = 42.0 if solida else 72.0
		pieza.visibility_range_end_margin = 6.0
		pieza.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	tronco.add_child(modelo)

	if solida:
		# Misma capa y un radio que respeta el paso libre del árbol anterior.
		var forma := CylinderShape3D.new()
		forma.radius = clampf(maxf(base.size.x, base.size.z) * factor * 0.35, 0.16, 0.25)
		forma.height = minf(2.6, escala * 2.6)
		var colision := CollisionShape3D.new()
		colision.shape = forma
		colision.position.y = forma.height * 0.5 - 0.05
		tronco.add_child(colision)
	return tronco


static func despejar_puestos(mundo: Node3D) -> void:
	var puestos: Array[Vector3] = []
	for zona: Area3D in mundo.find_children("Interactuable", "Area3D", true, false):
		puestos.append(zona.global_position)
	for nodo: Node in mundo.get_tree().get_nodes_in_group("palmeras_de_playa"):
		var palmera := nodo as StaticBody3D
		if palmera == null or not mundo.is_ancestor_of(palmera) or palmera.collision_layer == 0:
			continue
		var p := palmera.global_position
		for puesto: Vector3 in puestos:
			if absf(p.y - puesto.y) > 3.0:
				continue
			if Vector2(p.x - puesto.x, p.z - puesto.z).length_squared() < 1.44:
				palmera.get_parent().remove_child(palmera)
				palmera.queue_free()
				break
