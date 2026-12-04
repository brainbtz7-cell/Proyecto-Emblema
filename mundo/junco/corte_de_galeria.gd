extends Node
## Amplía el corte visual a la galería sin cambiar la interacción del interior existente.
var servicio: Node3D
var modelo: Node3D
var _jugador: Node3D
func _physics_process(_delta: float) -> void:
	if not is_instance_valid(_jugador):_jugador = get_tree().get_first_node_in_group("protagonista") as Node3D
	if not is_instance_valid(_jugador):return
	var p := servicio.to_local(_jugador.global_position)
	var planta: Vector2 = servicio.get("planta")
	var cerca := absf(p.x)<planta.x*.5+.25 and p.z> -planta.y*.5-2.6 and p.z<planta.y*.5 and p.y>-.1
	for nombre in ["Techo","CubiertaGaleria"]:
		var cubierta := modelo.find_child(nombre,true,false) as Node3D
		if cubierta:cubierta.visible = not cerca
