extends RefCounted
## Sigue huellas transitadas, con llegada amortiguada y evasión entre compañeros.
const ESPACIO:=preload("res://personajes/espacio_de_acompanantes.gd")
var distancia := 2.2
var retiro := Vector3(-1.2,0,1.4)
var puntos: Array[Vector3]=[]
var ultima := Vector3.INF
var activo := false
var andando := false
var atasco := 0.0
var rapidez := 0.0
## Separación visual en reposo; los seguidores siguen sin bloquear al jugador.
var espacio_personal := .95
## Formación abierta solo donde el suelo y las paredes permiten caminar al costado.
var separacion_lateral := 1.25
var ultimo_rumbo:=Vector3.FORWARD
func detener(actor: Node3D) -> void:
	puntos.clear()
	actor.set_meta("siguiendo_ahora",false)
	actor.set_meta("velocidad_de_compania",Vector3.ZERO)
	activo=false
	andando=false
	rapidez=0
	if actor is CharacterBody3D:actor.velocity=Vector3.ZERO
func reunirse(actor: Node3D,jugador: Node3D) -> void:
	puntos.clear()
	actor.add_to_group("seguidores_visibles")
	ultima=jugador.global_position
	var centro:=jugador.global_position
	for sitio: Vector3 in [retiro,Vector3(-retiro.x,0,retiro.z),retiro*1.7,Vector3(-retiro.x*1.7,0,retiro.z*1.7),Vector3(0,0,3.3),Vector3(0,0,4.5)]:
		var candidato:=centro+sitio
		if not ESPACIO.sitio_libre(actor,candidato):continue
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
	actor.set_meta("siguiendo_ahora",true)
	actor.set_meta("velocidad_de_compania",Vector3.ZERO)
	if Interfaz.ocupada() or Interfaz.en_secuencia:return
	var separacion:=ESPACIO.distancia_en_fila(actor,distancia)
	if ultima.distance_to(jugador.global_position)>.4:
		ultimo_rumbo=(jugador.global_position-ultima).slide(Vector3.UP).normalized()
		puntos.append(jugador.global_position)
		ultima=jugador.global_position
		if puntos.size()>100:puntos.pop_front()
	while puntos.size()>1 and plano(actor.global_position,_punto_de_marcha(actor,jugador))<.55:puntos.pop_front()
	var largo:=0.0
	var anterior:=actor.global_position
	for p: Vector3 in puntos:
		largo+=plano(anterior,p)
		anterior=p
	largo+=plano(anterior,jugador.global_position)
	if plano(actor.global_position,jugador.global_position)<separacion+espacio_personal and jugador.get_real_velocity().length()<.15:
		puntos.clear();andando=false;largo=0
	if not andando and largo>separacion+.6:andando=true
	if largo<=separacion:andando=false
	if not andando or puntos.is_empty():
		rapidez=0
		_separar_en_reposo(actor,jugador,delta)
		return
	var hacia:=_punto_de_marcha(actor,jugador)-actor.global_position
	hacia.y=0
	rapidez=minf(6.0,minf(maxf(0,largo-separacion)*4,hacia.length()/maxf(.001,delta)))
	var velocidad:=ESPACIO.guiar(actor,hacia.normalized()*rapidez,delta)
	var paso:=velocidad*delta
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
	if not is_nan(suelo) and absf(suelo-antes.y)<.4 and ESPACIO.libre(actor,antes,destino):
		destino.y=suelo
		actor.global_position=destino
		var modelo:=actor.get_node("Modelo") as Node3D
		modelo.global_rotation.y=lerp_angle(modelo.global_rotation.y,atan2(-hacia.x,-hacia.z),1-exp(-8*delta))
	ESPACIO.registrar(actor,antes,delta)
	atasco=atasco+delta if plano(antes,actor.global_position)<.001 else 0
	if atasco>1.5:
		puntos.clear();andando=false;rapidez=0;atasco=0
static func plano(a: Vector3,b: Vector3) -> float:return Vector2(a.x-b.x,a.z-b.z).length()

func _separar_en_reposo(actor: Node3D,jugador: Node3D,delta: float) -> void:
	var vecinos:=actor.get_tree().get_nodes_in_group("seguidores_visibles")+actor.get_tree().get_nodes_in_group("acompanantes_domador")
	for otro: Node3D in vecinos:
		if otro==actor or not otro.is_visible_in_tree():continue
		# Un orden estable evita que dos personas se empujen mutuamente.
		if not otro.is_in_group("acompanantes_domador") and actor.get_instance_id()<otro.get_instance_id():continue
		var fuera:=actor.global_position-otro.global_position;fuera.y=0
		var separacion:=fuera.length()
		if separacion>=espacio_personal-.015 or absf(actor.global_position.y-otro.global_position.y)>.5:continue
		if fuera.length()<.001:fuera=Vector3(signf(retiro.x),0,0)
		var candidato:=actor.global_position+fuera.normalized()*minf(delta*.8,espacio_personal-separacion)
		var consulta:=PhysicsShapeQueryParameters3D.new()
		var esfera:=SphereShape3D.new();esfera.radius=.28
		consulta.shape=esfera
		consulta.transform=Transform3D(Basis.IDENTITY,actor.global_position+Vector3.UP*.7)
		consulta.motion=candidato-actor.global_position
		consulta.collision_mask=Suelo.CAPA_DEL_MUNDO
		consulta.exclude=[actor.get_rid(),jugador.get_rid()]
		var paso:=actor.get_world_3d().direct_space_state.cast_motion(consulta)
		if paso.size()<2 or paso[0]<.99:continue
		var suelo:=Suelo.altura_en(actor,candidato.x,candidato.z,[actor.get_rid(),jugador.get_rid()])
		if is_nan(suelo) or absf(suelo-actor.global_position.y)>.2:continue
		candidato.y=suelo
		if ESPACIO.libre(actor,actor.global_position,candidato):actor.global_position=candidato

func _punto_de_marcha(actor: Node3D,jugador: Node3D) -> Vector3:
	var centro:=puntos[0]
	var rumbo: Vector3=(puntos[1]-centro).slide(Vector3.UP).normalized() if puntos.size()>1 else ultimo_rumbo
	if rumbo.length_squared()<.01:return centro
	var lado:=Vector3(-rumbo.z,0,rumbo.x)*signf(retiro.x)
	var destino:=centro+lado*separacion_lateral
	var consulta:=PhysicsShapeQueryParameters3D.new()
	var esfera:=SphereShape3D.new();esfera.radius=.36
	consulta.shape=esfera
	consulta.transform=Transform3D(Basis.IDENTITY,centro+Vector3.UP*.8)
	consulta.motion=destino-centro
	consulta.collision_mask=Suelo.CAPA_DEL_MUNDO
	consulta.exclude=[actor.get_rid(),jugador.get_rid()]
	var resultado:=actor.get_world_3d().direct_space_state.cast_motion(consulta)
	if resultado.size()<2 or resultado[0]<.99:return centro
	var altura:=Suelo.altura_en(actor,destino.x,destino.z,[actor.get_rid(),jugador.get_rid()])
	if is_nan(altura) or absf(altura-centro.y)>.4:return centro
	destino.y=altura
	return destino
