extends Node
## Presentación de una sola flecha; nunca vuelve a calcular impactos ni recompensas.
## Tiempos visuales de ensayo, separados de turnos y enfriamientos.
@export var tiempo_tensar := .22
## Duración del vuelo visual dentro de la arena.
@export var tiempo_vuelo := .18
## Duración del regreso al agarre de exploración.
@export var tiempo_reposo := .18
const Arco = preload("res://efectos/arco_del_cazador.gd")

func disparar(arma: ArmaDelGuerrero,actor: Node3D,rival: Node3D,dano: int,gestos: GestosDeCombate) -> void:
	if arma==null or not is_instance_valid(arma.arco):return
	if actor.has_method("animar_accion_equipo"):actor.animar_accion_equipo(arma.id,tiempo_tensar+tiempo_vuelo+tiempo_reposo)
	arma.colocar(ArmaDelGuerrero.Postura.CARGA,tiempo_tensar)
	var tensar:=create_tween()
	tensar.tween_property(arma.arco,"tension",1.0,tiempo_tensar)
	await tensar.finished
	arma.arco.actualizar()
	var flecha:=Arco.crear_flecha()
	flecha.name="FlechaEnVuelo"
	actor.get_parent().add_child(flecha)
	flecha.global_position=arma.arco.to_global(arma.arco.punto_de_tiro)
	var destino:=rival.global_position+Vector3.UP*.8
	if dano<=0:destino+=rival.global_basis.x*.5
	flecha.look_at(destino)
	arma.arco.tension=0.0
	arma.colocar(ArmaDelGuerrero.Postura.ESTOCADA,.08)
	var vuelo:=create_tween()
	vuelo.tween_property(flecha,"global_position",destino,tiempo_vuelo)
	await vuelo.finished
	gestos.impacto_del_arma(actor,rival,dano)
	flecha.queue_free()
	arma.colocar(arma.reposo(),tiempo_reposo)
	await get_tree().create_timer(tiempo_reposo).timeout
