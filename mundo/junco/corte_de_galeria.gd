extends Node
## Amplía el corte visual a la galería sin cambiar la interacción del interior existente.
var servicio: Node3D
var modelo: Node3D
var _jugador: Node3D
var _cubiertas: Array[Node3D] = []
func _ready() -> void:
	# Blender añade sufijos a los nombres de las piezas de una misma biblioteca.
	for cubierta: Node3D in modelo.find_children("*","MeshInstance3D",true,false):
		if str(cubierta.name).begins_with("Techo") or str(cubierta.name).begins_with("CubiertaGaleria"):_cubiertas.append(cubierta)
func _physics_process(_delta: float) -> void:
	if not is_instance_valid(_jugador):_jugador = get_tree().get_first_node_in_group("protagonista") as Node3D
	if not is_instance_valid(_jugador):return
	var p := servicio.to_local(_jugador.global_position)
	var planta: Vector2 = servicio.get("planta")
	var cerca := absf(p.x)<planta.x*.5+.25 and p.z> -planta.y*.5-2.6 and p.z<planta.y*.5 and p.y>-.1
	for cubierta in _cubiertas:cubierta.visible = not cerca
