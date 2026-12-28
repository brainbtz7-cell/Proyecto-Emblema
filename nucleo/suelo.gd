class_name Suelo
## Utilidad para saber a qué altura está el suelo en un punto del mundo.

## Capa de física del terreno y las rocas (la número 1, "mundo").
const CAPA_DEL_MUNDO := 1

## Elige el recorte físico actual, sin cambiar el padre ni el guardado del protagonista.
static func region_en(nodo: Node3D, punto: Vector3) -> Node3D:
	for region: Node3D in nodo.get_tree().get_nodes_in_group("regiones_de_ambiente"):
		if region.contiene(punto): return region
	var actual: Node = nodo
	while actual != null:
		if actual is Node3D and actual.has_node("Terreno"): return actual as Node3D
		actual = actual.get_parent()
	return nodo.get_tree().current_scene as Node3D


## Devuelve el apoyo inmediato bajo un pie o un tramo de paseo.
static func apoyo_cercano(nodo: Node3D, punto: Vector3, arriba: float, abajo: float) -> Dictionary:
	var consulta := PhysicsRayQueryParameters3D.create(
		punto+Vector3.UP*arriba,punto-Vector3.UP*abajo,CAPA_DEL_MUNDO)
	var golpe := nodo.get_world_3d().direct_space_state.intersect_ray(consulta)
	if golpe.is_empty():return {}
	var cuerpo := golpe.get("collider") as Node
	if cuerpo!=null and cuerpo.is_in_group(&"sin_superficie_de_apoyo"):return {}
	return golpe

## Altura del suelo bajo el punto (x, z), o NAN si ahí no hay suelo.
## Necesita un nodo del mundo 3D para poder consultar la física. En "excluir"
## van los cuerpos que no deben contar como suelo (por ejemplo, uno mismo).
static func altura_en(nodo: Node3D, x: float, z: float, excluir: Array[RID] = []) -> float:
	var espacio := nodo.get_world_3d().direct_space_state
	var consulta := PhysicsRayQueryParameters3D.create(
		Vector3(x, 200.0, z), Vector3(x, -200.0, z), CAPA_DEL_MUNDO)
	# El volumen técnico de admisión frena al jugador, pero no es un piso para los vecinos.
	var omitidos: Array[RID] = excluir.duplicate()
	for cuerpo: Node in nodo.get_tree().get_nodes_in_group(&"sin_superficie_de_apoyo"):
		if cuerpo is CollisionObject3D:omitidos.append((cuerpo as CollisionObject3D).get_rid())
	consulta.exclude = omitidos
	var golpe := espacio.intersect_ray(consulta)
	if golpe.is_empty():
		return NAN
	return golpe.position.y
