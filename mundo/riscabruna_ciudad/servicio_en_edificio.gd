extends Node
## La arquitectura controla el recorte; el servicio conserva descanso, señales y recompensas.
var servicio: TabernaCostera
var edificio: Node3D

func configurar(original: TabernaCostera,casa: Node3D,terreno: Terreno) -> void:
	servicio = original
	edificio = casa
	servicio.set_physics_process(false)
	for hijo: Node in servicio.get_children():
		if hijo.name in ["Tabernera","CuerpoDelHabitante","Interactuable"]:continue
		if hijo.name in ["Exterior","MurosRecortados"]:
			for parte: Node in hijo.get_children():parte.free()
			(hijo as Node3D).hide()
		else:hijo.free()
	servicio.global_transform = edificio.global_transform
	servicio.rotate_y(PI)
	servicio.planta = Vector2(edificio.w,edificio.d)
	servicio.terreno_local = terreno
	servicio.retiro_de_acceso = 5.5
	servicio.posicion_de_atencion = Vector3(0,.4,-1.4)
	servicio.posicion_del_habitante = Vector3(0,.38,1.4)
	servicio.get_node("Tabernera").position = servicio.posicion_del_habitante
	servicio.get_node("Tabernera").rotation.y = PI
	servicio.get_node("CuerpoDelHabitante").position = servicio.posicion_del_habitante
	servicio.get_node("Interactuable").position = Vector3(0,1.1,-.8)

func _physics_process(_delta: float) -> void:
	var jugador := get_tree().get_first_node_in_group("protagonista") as Node3D
	if jugador==null:return
	var dentro: bool = edificio.contiene(jugador.global_position)
	servicio.en_interior = dentro
	servicio.mostrar_nombre = dentro
	servicio.get_node("Interactuable").disponible = dentro
