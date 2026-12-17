extends RefCounted
## Evasión compartida por personas y Whiskerwolf; no bloquea al protagonista.
const MARGEN := .08
const HORIZONTE := .45
static func radio(actor: Node3D) -> float:
	return float(actor.get_meta("radio_de_compania",.70 if actor.is_in_group("acompanantes_domador") else .38))
static func vecinos(actor: Node3D) -> Array[Node]:
	var lista: Array[Node]=[]
	for grupo: String in ["seguidores_visibles","acompanantes_domador"]:
		for otro: Node in actor.get_tree().get_nodes_in_group(grupo):
			if otro!=actor and otro.is_visible_in_tree() and absf(otro.global_position.y-actor.global_position.y)<.8 and not lista.has(otro):lista.append(otro)
	return lista
static func libre(actor: Node3D,desde: Vector3,hasta: Vector3) -> bool:
	var a:=Vector2(desde.x,desde.z)
	var b:=Vector2(hasta.x,hasta.z)
	for otro: Node3D in vecinos(actor):
		var p:=Vector2(otro.global_position.x,otro.global_position.z)
		var minimo:=radio(actor)+radio(otro)+MARGEN
		var inicial:=a.distance_to(p)
		# Permite salir de una superposición histórica sin volver a acercarse.
		if inicial<minimo-.015:
			if b.distance_to(p)<inicial-.0001:return false
			continue
		if Geometry2D.get_closest_point_to_segment(p,a,b).distance_to(p)<minimo-.01:return false
	return true
static func sitio_libre(actor: Node3D,p: Vector3) -> bool:
	for otro: Node3D in vecinos(actor):
		if Vector2(p.x-otro.global_position.x,p.z-otro.global_position.z).length()<radio(actor)+radio(otro)+MARGEN:return false
	return true
static func distancia_en_fila(actor: Node3D,base: float) -> float:
	var distancia:=base
	for otro: Node3D in vecinos(actor):
		if otro.is_in_group("acompanantes_domador"):distancia=maxf(distancia,3.1)
	for otro: Node3D in vecinos(actor):
		if otro.is_in_group("seguidores_visibles") and bool(otro.get_meta("siguiendo_ahora",false)) and otro.get_instance_id()<actor.get_instance_id():distancia+=1.15
	return distancia
static func guiar(actor: Node3D,deseada: Vector3,delta: float) -> Vector3:
	var horizontal:=Vector3(deseada.x,0,deseada.z)
	if horizontal.length_squared()<.000001:return Vector3.ZERO
	var lado:=1.0 if actor.is_in_group("acompanantes_domador") else -1.0
	for factor: float in [1.0,.55]:
		for grados: float in [0,lado*25,lado*50,lado*80,lado*110,-lado*25,-lado*50,-lado*80,-lado*110]:
			var propuesta:=horizontal.rotated(Vector3.UP,deg_to_rad(grados))*factor
			if not libre(actor,actor.global_position,actor.global_position+propuesta*delta):continue
			var segura:=true
			for otro: Node3D in vecinos(actor):
				var posicion:=Vector2(actor.global_position.x-otro.global_position.x,actor.global_position.z-otro.global_position.z)
				var velocidad: Vector3=otro.get_meta("velocidad_de_compania",Vector3.ZERO)
				var relativa:=Vector2(propuesta.x-velocidad.x,propuesta.z-velocidad.z)
				var t:=clampf(-posicion.dot(relativa)/maxf(.0001,relativa.length_squared()),0,HORIZONTE)
				var minimo:=radio(actor)+radio(otro)+MARGEN
				if posicion.length()>=minimo and (posicion+relativa*t).length()<minimo-.02:segura=false;break
			if not segura:continue
			var consulta:=PhysicsShapeQueryParameters3D.new()
			var esfera:=SphereShape3D.new();esfera.radius=.30 if actor.is_in_group("acompanantes_domador") else .36
			consulta.shape=esfera
			consulta.transform=Transform3D(Basis.IDENTITY,actor.global_position+Vector3.UP*.7)
			consulta.motion=propuesta*minf(.25,HORIZONTE)
			consulta.collision_mask=Suelo.CAPA_DEL_MUNDO
			consulta.exclude=[actor.get_rid()]
			var jugador:=actor.get_tree().get_first_node_in_group("protagonista")
			if jugador is CollisionObject3D:consulta.exclude.append(jugador.get_rid())
			var resultado:=actor.get_world_3d().direct_space_state.cast_motion(consulta)
			if resultado.size()<2 or resultado[0]<.95:continue
			return propuesta
	return Vector3.ZERO
static func registrar(actor: Node3D,desde: Vector3,delta: float) -> void:
	actor.set_meta("velocidad_de_compania",(actor.global_position-desde)/maxf(.001,delta))
