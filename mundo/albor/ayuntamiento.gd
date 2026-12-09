extends Node3D
## El patio cívico existente recibe una cubierta de paja de la biblioteca aprobada.
var intriga: Node3D
var distribucion: Resource
var terreno: Terreno
var techo: Node3D
var medio := Vector2.ZERO
var _jugador: Node3D
var _dentro := false

func _ready() -> void:
	medio = intriga.MEDIO_PATIO*distribucion.separacion
	var centro: Vector2 = intriga.PATIO
	var cima := -INF
	for x: float in [-intriga.MEDIO_PATIO.x,intriga.MEDIO_PATIO.x]:
		for z: float in [-intriga.MEDIO_PATIO.y,intriga.MEDIO_PATIO.y]:
			cima = maxf(cima,terreno.altura_en(centro.x+x,centro.y+z)+intriga.ALTO_DEL_MURO)
	position = distribucion.distribuir(Vector3(centro.x,cima-3.465,centro.y))
	var modelo := preload("res://mundo/junco_muestra/modelos/CasaPrincipal.glb").instantiate() as Node3D
	techo = modelo.find_child("Techo",true,false).duplicate() as Node3D
	techo.name = "CubiertaCompleta"
	modelo.free()
	techo.scale = Vector3((medio.x*2+2)/14.0,1,(medio.y*2+2)/8.0)
	add_child(techo)
	add_to_group("interiores")

func contiene(p: Vector3) -> bool:
	var q := to_local(p)
	return absf(q.x)<medio.x-.4 and absf(q.z)<medio.y-.4 and absf(q.y)<8

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(_jugador):_jugador = get_tree().get_first_node_in_group("protagonista") as Node3D
	if _jugador==null:return
	var dentro := contiene(_jugador.global_position)
	if dentro==_dentro:return
	_dentro = dentro
	techo.visible = not dentro
	if dentro:_jugador.get_node("Camara").entrar_en_edificio(self,13.0,-35.0)
	else:_jugador.get_node("Camara").salir_de_edificio(self)

func _exit_tree() -> void:
	if is_instance_valid(_jugador):_jugador.get_node("Camara").salir_de_edificio(self)
