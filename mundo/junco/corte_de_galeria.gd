extends Node
## Reserva el recorte al cuarto ocupado; desde la galería la fachada permanece completa.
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
	var dentro: bool = servicio.contiene(_jugador.global_position)
	for cubierta in _cubiertas:cubierta.visible = not dentro
