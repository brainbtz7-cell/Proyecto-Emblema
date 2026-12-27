class_name GestosDuelista
extends Node
## Un impacto mecánico, espada y daga en agarres independientes.
## Velocidad visual al cerrar la distancia en la arena, en metros por segundo.
@export var velocidad_acercamiento := 12.0
## Distancia del gesto final; nunca retrocede si el rival ya está al alcance.
@export var paso_de_ataque := .17
## Duración mínima de la preparación visual.
@export var tiempo_carga := .16
## Duración del gesto de contacto.
@export var tiempo_golpe := .12
## Duración mínima de la recuperación visual.
@export var tiempo_regreso := .24

func atacar(arma: ArmaDelGuerrero, actor: Node3D, rival: Node3D, dano: int, gestos: GestosDeCombate) -> void:
	var origen:=actor.position
	var contacto := GestosDeCombate.posicion_de_contacto(actor,rival,arma.alcance())
	var recorrido := origen.distance_to(contacto)
	var preparacion := contacto-origen.direction_to(contacto)*minf(paso_de_ataque,recorrido)
	var carga := maxf(tiempo_carga,origen.distance_to(preparacion)/maxf(.1,velocidad_acercamiento))
	if actor.has_method("animar_accion_equipo"):actor.animar_accion_equipo(arma.id,carga+tiempo_golpe+.20+maxf(tiempo_regreso,recorrido/maxf(.1,velocidad_acercamiento)))
	arma.colocar(ArmaDelGuerrero.Postura.CARGA,carga)
	var acercamiento := create_tween()
	acercamiento.tween_property(actor,"position",preparacion,carga).set_trans(Tween.TRANS_SINE)
	await acercamiento.finished
	arma.colocar(ArmaDelGuerrero.Postura.ESTOCADA,tiempo_golpe)
	var avance:=create_tween()
	avance.tween_property(actor,"position",contacto,tiempo_golpe)
	await avance.finished
	gestos.impacto_del_arma(actor,rival,dano)
	if arma.id=="dual_daggers":
		# Segundo gesto visual, sin volver a tirar o aplicar daño.
		arma.colocar(ArmaDelGuerrero.Postura.ESTOCADA_BAJA,.14)
		await get_tree().create_timer(.14).timeout
	else:await get_tree().create_timer(.20).timeout
	var duracion_regreso := maxf(tiempo_regreso,recorrido/maxf(.1,velocidad_acercamiento))
	arma.colocar(arma.reposo(),duracion_regreso)
	var regreso:=create_tween()
	regreso.tween_property(actor,"position",origen,duracion_regreso).set_trans(Tween.TRANS_SINE)
	await regreso.finished
