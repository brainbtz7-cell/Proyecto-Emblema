extends Node
## Retira solo cubiertas que cruzan la visual del jugador; restaura al apartar la cámara.
var modelo: Node3D
var _cubiertas: Array[MeshInstance3D] = []
var _jugador: Node3D
func _ready() -> void:
	for cubierta: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
		if str(cubierta.name).begins_with("Techo") or str(cubierta.name).begins_with("CubiertaGaleria"):_cubiertas.append(cubierta)
func _physics_process(_delta: float) -> void:
	if not is_instance_valid(_jugador):_jugador = get_tree().get_first_node_in_group("protagonista") as Node3D
	if not is_instance_valid(_jugador):return
	var camara := get_viewport().get_camera_3d()
	if camara==null:return
	for cubierta in _cubiertas:
		var caja := cubierta.get_aabb().grow(.15)
		var inicio := cubierta.to_local(camara.global_position)
		var fin := cubierta.to_local(_jugador.global_position+Vector3.UP*1.2)
		cubierta.visible = not cruza(caja,inicio,fin)
static func cruza(caja: AABB,inicio: Vector3,fin: Vector3) -> bool:
	var desde := 0.0
	var hasta := 1.0
	var direccion := fin-inicio
	for eje in 3:
		if absf(direccion[eje])<.00001:
			if inicio[eje]<caja.position[eje] or inicio[eje]>caja.end[eje]:return false
		else:
			var a := (caja.position[eje]-inicio[eje])/direccion[eje]
			var b := (caja.end[eje]-inicio[eje])/direccion[eje]
			desde = maxf(desde,minf(a,b))
			hasta = minf(hasta,maxf(a,b))
			if desde>hasta:return false
	return true
