@tool
extends Node3D
## La galería es transitable. La casa principal tiene un frente abierto y colisiones segmentadas.
## Planta del modelo asociado, en metros; controla las colisiones segmentadas.
@export var planta := Vector2(12,6)
## Frente abierto con mostrador o puerta cerrada decorativa.
@export var abierta := true
var _jugador: CharacterBody3D
var _techo: Node3D
var _cubierta: Node3D
var _dentro_anterior := false

func _ready() -> void:
	_techo = find_child("Techo",true,false)
	_cubierta = find_child("CubiertaGaleria",true,false)
	var w := planta.x
	var d := planta.y
	_caja("Galeria",Vector3(0,.72,1.05),Vector3(w+.8,.16,d+2.7))
	_caja("ParedTrasera",Vector3(0,2.2,-d/2),Vector3(w,.0+2.8,.16))
	for s in [-1,1]:
		_caja("Lateral",Vector3(s*w/2,2.2,0),Vector3(.16,2.8,d))
		_caja("Frente",Vector3(s*(w/4+.65),2.2,d/2),Vector3(w/2-1.3,2.8,.16))
	if not abierta:_caja("PuertaCerrada",Vector3(0,2.1,d/2),Vector3(2.6,2.6,.16))
	else:_caja("Mostrador",Vector3(0,1.20,d/2-.55),Vector3(2.5,.8,.75))
	# La rampa coincide con los peldaños: se suben caminando, sin cambiar el controlador.
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "RampaDeEscalera"
	var forma := CollisionShape3D.new()
	var rampa := ConvexPolygonShape3D.new()
	var puntos := PackedVector3Array()
	for x in [-1.32,1.32]:
		puntos.append(Vector3(x,.00,d/2+3.82))
		puntos.append(Vector3(x,.82,d/2+2.55))
		puntos.append(Vector3(x,.82,d/2+2.13))
		puntos.append(Vector3(x,.00,d/2+2.13))
	rampa.points = puntos
	forma.shape = rampa
	add_child(cuerpo)
	cuerpo.add_child(forma)

func _caja(nombre: String,p: Vector3,t: Vector3) -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = nombre
	cuerpo.position = p
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = t
	forma.shape = caja
	add_child(cuerpo)
	cuerpo.add_child(forma)

func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint() or not abierta:return
	if not is_instance_valid(_jugador):_jugador = get_tree().get_first_node_in_group("protagonista")
	if not is_instance_valid(_jugador):return
	var p := to_local(_jugador.global_position)
	# Solo se retiran las cubiertas de este edificio al acceder a su galería.
	var dentro := absf(p.x)<planta.x/2+.2 and p.z> -planta.y/2 and p.z<planta.y/2+2.5 and p.y>.45
	if _techo:_techo.visible = not dentro
	if _cubierta:_cubierta.visible = not dentro
	if dentro != _dentro_anterior:
		if dentro:_jugador.camara.entrar_en_edificio(self,11,-55)
		else:_jugador.camara.salir_de_edificio(self)
		_dentro_anterior = dentro
