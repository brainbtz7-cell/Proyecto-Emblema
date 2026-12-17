extends RefCounted
## Sigue huellas transitadas, con llegada amortiguada y reposo estable.
var distancia := 2.2
var retiro := Vector3(-1.2,0,1.4)
var puntos: Array[Vector3]=[]
var ultima := Vector3.INF
var activo := false
var andando := false
var atasco := 0.0
var rapidez := 0.0
func detener(actor: Node3D) -> void:
	puntos.clear()
	activo=false
	andando=false
	rapidez=0
	if actor is CharacterBody3D:actor.velocity=Vector3.ZERO
func reunirse(actor: Node3D,jugador: Node3D) -> void:
	puntos.clear()
	ultima=jugador.global_position
	var centro:=jugador.global_position
	for signo: float in [1.0,-1.0]:
		var candidato:=centro+Vector3(retiro.x*signo,0,retiro.z)
		var rayo:=PhysicsRayQueryParameters3D.create(centro+Vector3.UP*.8,candidato+Vector3.UP*.8,Suelo.CAPA_DEL_MUNDO)
		rayo.exclude=[actor.get_rid(),jugador.get_rid()]
		if not actor.get_world_3d().direct_space_state.intersect_ray(rayo).is_empty():continue
		var suelo:=Suelo.altura_en(actor,candidato.x,candidato.z,[actor.get_rid(),jugador.get_rid()])
		if is_nan(suelo) or absf(suelo-centro.y)>.6:continue
		actor.global_position=Vector3(candidato.x,suelo,candidato.z)
		actor.reset_physics_interpolation()
		break
	activo=true
	andando=false
	atasco=0
	rapidez=0
func avanzar(actor: Node3D,jugador: Node3D,delta: float) -> void:
	if not activo or ultima.distance_to(jugador.global_position)>10 or actor.global_position.distance_to(jugador.global_position)>16:reunirse(actor,jugador)
	if Interfaz.ocupada() or Interfaz.en_secuencia:return
	if ultima.distance_to(jugador.global_position)>.4:
		puntos.append(jugador.global_position)
		ultima=jugador.global_position
		if puntos.size()>100:puntos.pop_front()
	while puntos.size()>1 and plano(actor.global_position,puntos[0])<.55:puntos.pop_front()
	var largo:=0.0
	var anterior:=actor.global_position
	for p: Vector3 in puntos:
		largo+=plano(anterior,p)
		anterior=p
	largo+=plano(anterior,jugador.global_position)
	if plano(actor.global_position,jugador.global_position)<distancia and jugador.get_real_velocity().length()<.15:
		puntos.clear();andando=false;largo=0
	if not andando and largo>distancia+.6:andando=true
	if largo<=distancia:andando=false
	if not andando or puntos.is_empty():rapidez=0;return
	var hacia:=puntos[0]-actor.global_position
	hacia.y=0
	rapidez=minf(6.0,minf(maxf(0,largo-distancia)*4,hacia.length()/maxf(.001,delta)))
	var paso:=hacia.normalized()*rapidez*delta
	var consulta:=PhysicsShapeQueryParameters3D.new()
	var esfera:=SphereShape3D.new();esfera.radius=.24
	consulta.shape=esfera
	consulta.transform=Transform3D(Basis.IDENTITY,actor.global_position+Vector3.UP*.8)
	consulta.motion=paso
	consulta.collision_mask=Suelo.CAPA_DEL_MUNDO
	consulta.exclude=[actor.get_rid(),jugador.get_rid()]
	var espacio:=actor.get_world_3d().direct_space_state
	var fracciones:=espacio.cast_motion(consulta)
	var destino:=actor.global_position+paso*(fracciones[0] if fracciones.size()>0 else 0.0)
	var suelo:=Suelo.altura_en(actor,destino.x,destino.z,[actor.get_rid(),jugador.get_rid()])
	var antes:=actor.global_position
	if not is_nan(suelo) and absf(suelo-antes.y)<.4:
		destino.y=suelo
		actor.global_position=destino
		var modelo:=actor.get_node("Modelo") as Node3D
		modelo.global_rotation.y=lerp_angle(modelo.global_rotation.y,atan2(-hacia.x,-hacia.z),1-exp(-8*delta))
	atasco=atasco+delta if plano(antes,actor.global_position)<.001 else 0
	if atasco>1.5:
		puntos.clear();andando=false;rapidez=0;atasco=0
static func plano(a: Vector3,b: Vector3) -> float:return Vector2(a.x-b.x,a.z-b.z).length()
