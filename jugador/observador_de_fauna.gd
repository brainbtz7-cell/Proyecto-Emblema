extends Node
## Solo registra fauna cercana que esté dentro de la cámara y sin obstáculos delante.
## Radio de avistamiento, separado del alcance de combate y de interacción.
@export var radio := 16.0
## Intervalo entre consultas; no recorre todas las criaturas en cada cuadro.
@export var intervalo := .35
var _espera := 0.0
var jugador: CharacterBody3D

func _ready() -> void:jugador=get_parent() as CharacterBody3D

func _physics_process(delta: float) -> void:
	if not jugador.estilo_de_pelea is EstiloDelExplorador or Interfaz.ocupada():return
	_espera-=delta
	if _espera>0:return
	_espera=intervalo
	var camara := jugador.get_viewport().get_camera_3d()
	if camara==null:return
	for criatura: Node3D in get_tree().get_nodes_in_group("criaturas_de_caza"):
		if not criatura.is_visible_in_tree() or criatura._en_combate or jugador.global_position.distance_squared_to(criatura.global_position)>radio*radio:continue
		var especie := CaceriasDelExplorador.identificar(criatura.nombre_de_combate)
		if especie.is_empty() or especie in jugador.estilo_de_pelea.cacerias.avistadas:continue
		var punto: Vector3=criatura.global_position+Vector3.UP*.65
		if not camara.is_position_in_frustum(punto):continue
		var consulta := PhysicsRayQueryParameters3D.create(camara.global_position,punto,1,[jugador.get_rid()])
		var resultado := jugador.get_world_3d().direct_space_state.intersect_ray(consulta)
		if resultado.is_empty() or resultado.collider==criatura:jugador.avistar_fauna(criatura.nombre_de_combate)
