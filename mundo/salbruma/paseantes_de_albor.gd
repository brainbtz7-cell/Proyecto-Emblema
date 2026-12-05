extends Node3D
## Vecinos que pasean por Puerto Albor buscando el camino solos.
##
## Usa la navegación de Godot, que por dentro es Recast/Detour (uno de los repos
## del reel: recastnavigation). La malla de navegación se genera al cargar, solo
## en un recuadro alrededor del pueblo, con las colisiones del terreno, las casas
## y el patio del líder.
##
## PROVISIONAL: cantidad, recorridos y modelos (aldeanos genéricos sin nombre).

const ALDEANO := preload("res://personajes/aldeano.tscn")
## Grupo de los nodos cuyas colisiones forman el suelo y los obstáculos.
const GRUPO := &"navegable_albor"

## Cantidad de vecinos que pasean.
@export_range(0, 12) var cantidad := 3
## Velocidad al caminar, en metros por segundo.
@export_range(0.3, 4.0, 0.1) var velocidad := 1.2
## Centro y medio tamaño, en metros, del recuadro donde se genera la malla.
@export var centro := Vector2(80, -161)
@export var medio_tamano := Vector2(30, 18)

## Se emite cuando la malla de navegación quedó lista.
signal malla_lista

var _region: NavigationRegion3D
var _vecinos: Array[Node3D] = []
var _esperas: Array[float] = []
var _listo := false


func _ready() -> void:
	var mundo := get_parent()
	for nombre in ["Terreno", "Elementos", "IntrigaAlbor"]:
		var nodo := mundo.get_node_or_null(NodePath(nombre))
		if nodo:
			nodo.add_to_group(GRUPO)
	_region = NavigationRegion3D.new()
	_region.name = "MallaDeAlbor"
	var malla := NavigationMesh.new()
	malla.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	malla.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_GROUPS_WITH_CHILDREN
	malla.geometry_source_group_name = GRUPO
	malla.geometry_collision_mask = 1
	malla.filter_baking_aabb = AABB(
		Vector3(centro.x - medio_tamano.x, -6.0, centro.y - medio_tamano.y),
		Vector3(medio_tamano.x * 2.0, 30.0, medio_tamano.y * 2.0))
	malla.agent_radius = 0.4
	malla.agent_height = 1.6
	malla.agent_max_climb = 0.35
	malla.agent_max_slope = 35.0
	_region.navigation_mesh = malla
	add_child(_region)
	_region.bake_finished.connect(_al_terminar_la_malla)
	# Espera a que el terreno, las casas y el patio tengan sus colisiones.
	for i in 4:
		await get_tree().physics_frame
	_region.bake_navigation_mesh(true)


func _al_terminar_la_malla() -> void:
	for i in cantidad:
		_vecinos.append(_crear_vecino(i))
		_esperas.append(randf_range(0.0, 2.0))
	_listo = true
	malla_lista.emit()


func _physics_process(delta: float) -> void:
	if not _listo:
		return
	for i in _vecinos.size():
		var vecino := _vecinos[i]
		var agente := vecino.get_node("Agente") as NavigationAgent3D
		if _esperas[i] > 0.0:
			_esperas[i] -= delta
			if _esperas[i] <= 0.0:
				agente.target_position = NavigationServer3D.region_get_random_point(_region.get_rid(), 1, false)
			continue
		if agente.is_navigation_finished():
			_esperas[i] = randf_range(2.0, 5.0)
			continue
		var siguiente := agente.get_next_path_position()
		var hacia := siguiente - vecino.global_position
		var plano := Vector2(hacia.x, hacia.z)
		if plano.length() > 0.05:
			vecino.get_node("Modelo").rotation.y = atan2(-hacia.x, -hacia.z)
		vecino.global_position = vecino.global_position.move_toward(siguiente, velocidad * delta)


## Cantidad de polígonos de la malla generada (0 si todavía no está).
func poligonos() -> int:
	return _region.navigation_mesh.get_polygon_count() if _listo else 0


func vecinos() -> Array[Node3D]:
	return _vecinos


func _crear_vecino(indice: int) -> Node3D:
	var vecino := Node3D.new()
	vecino.name = "Vecino%d" % indice
	var referencia := ALDEANO.instantiate()
	var modelo := referencia.get_node("Modelo").duplicate() as Node3D
	referencia.free()
	modelo.name = "Modelo"
	vecino.add_child(modelo)
	var agente := NavigationAgent3D.new()
	agente.name = "Agente"
	agente.path_desired_distance = 0.4
	agente.target_desired_distance = 0.6
	agente.radius = 0.4
	vecino.add_child(agente)
	add_child(vecino)
	vecino.global_position = NavigationServer3D.region_get_random_point(_region.get_rid(), 1, false)
	return vecino
