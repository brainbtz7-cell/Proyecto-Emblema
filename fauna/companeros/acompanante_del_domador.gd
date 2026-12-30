extends CharacterBody3D
## Sigue los puntos que ya transitó el jugador. No bloquea, recibe daño ni interactúa.
const ESPACIO:=preload("res://personajes/espacio_de_acompanantes.gd")
const FIGURA := preload("res://fauna/companeros/figura_whiskerwolf.gd")
## Separación en tierra firme; no altera la velocidad del protagonista.
@export var distancia_de_seguimiento := 1.65
## Separación máxima antes de reunirse después de un cambio de escenario.
@export var distancia_de_reencuentro := 12.0
## Máxima velocidad de alcance; selecciona carrera sin acelerar su clip.
@export var velocidad_maxima := 8.5
## Cantos pequeños que puede superar siguiendo al jugador.
@export var altura_de_escalon := .32
## Sitio inicial al costado y detrás, para no aparecer entre las piernas del jugador.
@export var sitio_de_reencuentro := Vector3(-1.0,0,.75)
## Aproximación gradual: evita alternar marcha/reposo cada vez que alcanza la distancia mínima.
@export var respuesta_seguimiento := 5.0
@export var aceleracion_seguimiento := 14.0
var jugador: CharacterBody3D
var figura: Node3D
var _rotulo: Label3D
var recorrido: Array[Vector3] = []
var ultima_posicion := Vector3.ZERO
var nadando := false
var reencuentros := 0
var _atasco := 0.0
var _colocacion_pendiente := true
var _siguiendo := false
## Margen para volver a caminar después de detenerse junto al jugador.
@export var margen_reanudacion := .6
## Radio de llegada a cada huella: evita órbitas alrededor de un punto pequeño.
@export var radio_de_huella := .55

func _ready() -> void:
	jugador = get_parent() as CharacterBody3D
	top_level = true
	collision_layer = 0
	collision_mask = Suelo.CAPA_DEL_MUNDO
	floor_snap_length = .4
	var colision := CollisionShape3D.new()
	var forma := CapsuleShape3D.new()
	forma.radius = .22
	forma.height = .70
	colision.shape = forma
	colision.position.y = forma.height*.5
	add_child(colision)
	figura = FIGURA.new()
	figura.name = "Whiskerwolf"
	add_child(figura)
	_rotulo = preload("res://interfaz/rotulo_de_acompanante.gd").crear()
	add_child(_rotulo)
	actualizar_nombre(jugador.nombre_whiskerwolf)
	add_to_group("acompanantes_domador")
	reunirse()

func actualizar_nombre(nombre_elegido: String) -> void:
	_rotulo.text = nombre_elegido
	_rotulo.visible = not nombre_elegido.is_empty()


func reunirse() -> void:
	reencuentros += 1
	global_position = jugador.global_position
	var agua: float = jugador._superficie_agua()
	if jugador.nadando and is_finite(agua) and global_position.y<agua+.15:global_position.y = agua
	else:
		for lado: float in [1.0,-1.0,1.7,-1.7,2.5,-2.5]:
			var local := sitio_de_reencuentro
			local.x *= lado
			var candidato: Vector3 = jugador.global_position+jugador.modelo.global_basis.orthonormalized()*local
			if not ESPACIO.sitio_libre(self,candidato):continue
			var consulta := PhysicsRayQueryParameters3D.create(jugador.global_position+Vector3.UP*.5,candidato+Vector3.UP*.5,Suelo.CAPA_DEL_MUNDO)
			consulta.exclude = [jugador.get_rid(),get_rid()]
			if not get_world_3d().direct_space_state.intersect_ray(consulta).is_empty():continue
			consulta.from = candidato+Vector3.UP*.4
			consulta.to = candidato-Vector3.UP*.5
			var piso := get_world_3d().direct_space_state.intersect_ray(consulta)
			if not piso.is_empty() and absf(float(piso.position.y)-jugador.global_position.y)<.35:
				global_position = Vector3(candidato.x,float(piso.position.y),candidato.z)
				break
	ultima_posicion = jugador.global_position
	recorrido.clear()
	velocity = Vector3.ZERO
	_atasco = 0.0
	_siguiendo = false
	reset_physics_interpolation()

func _physics_process(delta: float) -> void:
	visible = jugador.visible and not Interfaz.combate.visible and not Interfaz.en_travesia and not Interfaz._en_menu_principal
	if not visible:return
	if _colocacion_pendiente:
		reunirse()
		_colocacion_pendiente = false
	if ultima_posicion.distance_to(jugador.global_position)>distancia_de_reencuentro or global_position.distance_to(jugador.global_position)>distancia_de_reencuentro:
		reunirse()
	if ultima_posicion.distance_to(jugador.global_position)>.35:
		recorrido.append(jugador.global_position)
		ultima_posicion = jugador.global_position
		if recorrido.size()>80:recorrido.pop_front()
	var distancia := Vector2(global_position.x-jugador.global_position.x,global_position.z-jugador.global_position.z).length()
	var direccion := Vector3.ZERO
	while recorrido.size()>1 and Vector2(recorrido[0].x-global_position.x,recorrido[0].z-global_position.z).length()<radio_de_huella:recorrido.pop_front()
	var largo_recorrido := 0.0
	var anterior := global_position
	for punto: Vector3 in recorrido:
		largo_recorrido += Vector2(punto.x-anterior.x,punto.z-anterior.z).length()
		anterior = punto
	largo_recorrido += Vector2(jugador.global_position.x-anterior.x,jugador.global_position.z-anterior.z).length()
	if distancia<=distancia_de_seguimiento and jugador.get_real_velocity().length()<.15:
		recorrido.clear()
		_siguiendo=false
		largo_recorrido=0
	if not _siguiendo and largo_recorrido>distancia_de_seguimiento+margen_reanudacion:_siguiendo=true
	if largo_recorrido<=distancia_de_seguimiento:_siguiendo=false
	if not Interfaz.ocupada() and not recorrido.is_empty() and _siguiendo:
		direccion = recorrido[0]-global_position
		direccion.y = 0.0
		direccion = direccion.normalized()
	var nivel: float = jugador._superficie_agua()
	var fondo := -INF
	if is_finite(nivel):
		var consulta := PhysicsRayQueryParameters3D.create(Vector3(global_position.x,maxf(nivel+.1,global_position.y+.15),global_position.z),global_position-Vector3.UP*100,Suelo.CAPA_DEL_MUNDO)
		consulta.exclude = [get_rid(),jugador.get_rid()]
		var apoyo := get_world_3d().direct_space_state.intersect_ray(consulta)
		if not apoyo.is_empty():fondo = float(apoyo.position.y)
	var estaba_nadando := nadando
	nadando = is_finite(nivel) and is_finite(fondo) and nivel-fondo>(.40 if nadando else .60) and global_position.y<nivel+.15
	if nadando and not estaba_nadando:
		global_position.y = nivel
		velocity.y = 0.0
	var rapidez := minf(velocidad_maxima,maxf(0,largo_recorrido-distancia_de_seguimiento)*respuesta_seguimiento)
	if not recorrido.is_empty():rapidez=minf(rapidez,Vector2(recorrido[0].x-global_position.x,recorrido[0].z-global_position.z).length()/maxf(delta,.001))
	if nadando:rapidez = minf(rapidez,jugador.velocidad_de_nado+.4)
	var horizontal := Vector3(velocity.x,0,velocity.z).move_toward(direccion*rapidez,aceleracion_seguimiento*delta)
	horizontal=ESPACIO.guiar(self,horizontal,delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	# El clip de nado ya sumerge el cuerpo: su origen se coloca en la superficie.
	velocity.y = clampf((nivel-global_position.y)*8,-3,4) if nadando else maxf(-15.0,velocity.y-22.0*delta)
	if is_on_floor() and not nadando:_subir_canto(direccion*rapidez*delta)
	var antes := global_position
	move_and_slide()
	if not ESPACIO.libre(self,antes,global_position):
		global_position=antes
		velocity.x=0
		velocity.z=0
	ESPACIO.registrar(self,antes,delta)
	if direccion.length_squared()>.01:
		rotation.y = lerp_angle(rotation.y,atan2(-direccion.x,-direccion.z),1.0-exp(-10.0*delta))
		_atasco = _atasco+delta if global_position.distance_to(antes)<.0005 else 0.0
		if _atasco>1.5:
			if distancia>5.0:reunirse()
			else:
				recorrido.clear()
				_siguiendo=false
				velocity.x=0
				velocity.z=0
	else:_atasco = 0.0
	var real := (global_position-antes)/maxf(.001,delta)
	figura.locomocion(Vector2(real.x,real.z).length(),nadando)

func _subir_canto(movimiento: Vector3) -> void:
	if movimiento.length_squared()<.00001 or not test_move(global_transform,movimiento):return
	var elevado := global_transform
	if test_move(elevado,Vector3.UP*altura_de_escalon):return
	elevado.origin.y += altura_de_escalon
	var avance := movimiento.normalized()*maxf(.18,movimiento.length())
	if test_move(elevado,avance):return
	elevado.origin += avance
	var apoyo := KinematicCollision3D.new()
	if not test_move(elevado,Vector3.DOWN*(altura_de_escalon+.05),apoyo) or apoyo.get_normal().y<.7:return
	var subida := altura_de_escalon+apoyo.get_travel().y
	if subida>.015 and subida<=altura_de_escalon:
		global_position.y += subida+.002
		velocity.y = 0.0
