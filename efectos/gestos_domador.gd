class_name GestosDomador
extends Node
## Latigazo visual; las tiradas y los daños ya fueron resueltos por el motor.
## Velocidad visual al cerrar la distancia en la arena, en metros por segundo.
@export var velocidad_acercamiento := 12.0
## Duración mínima de la preparación visual.
@export var tiempo_carga := .16
## Duración mínima de la recuperación visual.
@export var tiempo_regreso := .22

func atacar(arma: ArmaDelGuerrero,actor: Node3D,rival: Node3D,dano: int,gestos: GestosDeCombate) -> void:
	if actor.has_method("puede_animar_latigo") and actor.puede_animar_latigo():
		await actor.ejecutar_latigazo(arma,rival,func() -> void:gestos.impacto_del_arma(actor,rival,dano))
		return
	var origen := actor.position
	var contacto := GestosDeCombate.posicion_de_contacto(actor,rival,arma.alcance())
	var recorrido := origen.distance_to(contacto)
	var carga := maxf(tiempo_carga,recorrido/maxf(.1,velocidad_acercamiento))
	arma.colocar(ArmaDelGuerrero.Postura.CARGA,carga)
	var acercamiento := create_tween()
	acercamiento.tween_property(actor,"position",contacto,carga).set_trans(Tween.TRANS_SINE)
	await acercamiento.finished
	arma.colocar(ArmaDelGuerrero.Postura.ESTOCADA,.12)
	if is_instance_valid(arma.latigo):
		var salida := create_tween()
		salida.tween_property(arma.latigo,"tension",1.0,.12)
		await salida.finished
	gestos.impacto_del_arma(actor,rival,dano)
	await get_tree().create_timer(.12).timeout
	var duracion_regreso := maxf(tiempo_regreso,recorrido/maxf(.1,velocidad_acercamiento))
	arma.colocar(arma.reposo(),duracion_regreso)
	var regreso := create_tween().set_parallel()
	regreso.tween_property(actor,"position",origen,duracion_regreso).set_trans(Tween.TRANS_SINE)
	if is_instance_valid(arma.latigo):
		regreso.tween_property(arma.latigo,"tension",0.0,duracion_regreso)
	await regreso.finished

func acosar(actor: Node3D,rival: Node3D,dano: int,gestos: GestosDeCombate,companero: Node3D = null,orden := "") -> void:
	if not is_instance_valid(companero):
		await gestos.alistar(rival,0,"Acoso",Color("dfba71"))
		gestos.impacto_del_arma(actor,rival,dano)
		return
	var origen := companero.position
	var contacto := GestosDeCombate.posicion_de_contacto(companero,rival,.95)
	var tiempo := maxf(.16,origen.distance_to(contacto)/velocidad_acercamiento)
	companero.look_at(Vector3(rival.global_position.x,companero.global_position.y,rival.global_position.z))
	companero.locomocion(7.0,false)
	var acercamiento := create_tween()
	acercamiento.tween_property(companero,"position",contacto,tiempo)
	await acercamiento.finished
	var duracion: float = companero.atacar(orden)
	var fraccion: float = companero.fraccion_de_contacto(orden)
	await get_tree().create_timer(duracion*fraccion).timeout
	gestos.impacto_del_arma(companero,rival,dano)
	await get_tree().create_timer(duracion*(1.0-fraccion)).timeout
	companero.locomocion(7.0,false)
	companero.look_at(Vector3(companero.get_parent().to_global(origen).x,companero.global_position.y,companero.get_parent().to_global(origen).z))
	var regreso := create_tween()
	regreso.tween_property(companero,"position",origen,tiempo)
	await regreso.finished
	companero.look_at(Vector3(rival.global_position.x,companero.global_position.y,rival.global_position.z))
	companero.locomocion(0.0,false)
