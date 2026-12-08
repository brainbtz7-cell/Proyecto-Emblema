class_name GestosDuelista
extends Node
## Un impacto mecánico, espada y daga en agarres independientes.
func atacar(arma: ArmaDelGuerrero, actor: Node3D, rival: Node3D, dano: int, gestos: GestosDeCombate) -> void:
	var origen:=actor.position
	var direccion:=actor.position.direction_to(rival.position)
	direccion.y=0
	arma.colocar(ArmaDelGuerrero.Postura.CARGA,.16)
	await get_tree().create_timer(.16).timeout
	arma.colocar(ArmaDelGuerrero.Postura.ESTOCADA,.12)
	var avance:=create_tween()
	avance.tween_property(actor,"position",origen+direccion*.17,.12)
	await avance.finished
	gestos.impacto_del_arma(actor,rival,dano)
	if arma.id=="dual_daggers":
		# Segundo gesto visual, sin volver a tirar o aplicar daño.
		arma.colocar(ArmaDelGuerrero.Postura.ESTOCADA_BAJA,.14)
		await get_tree().create_timer(.14).timeout
	else:await get_tree().create_timer(.20).timeout
	arma.colocar(arma.reposo(),.24)
	var regreso:=create_tween()
	regreso.tween_property(actor,"position",origen,.24)
	await regreso.finished
