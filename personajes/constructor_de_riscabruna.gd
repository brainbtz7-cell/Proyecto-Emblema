extends "res://personajes/habitante_de_riscabruna.gd"
## Figura narrativa. Su oficio no le concede un kit de combate no definido.
var obra: Node3D

func _actualizar() -> void:
	super._actualizar()
	if obra!=null:
		_zona.disponible = is_visible_in_tree()
		if obra.puede_resolver_maniobra() or obra.puede_decidir_respaldo():mostrar_conversacion(true)

func _al_hablar(jugador: Jugador) -> void:
	if Interfaz.ocupada():return
	_mirar_a(jugador.global_position)
	if not obra.escenas.has("llegada"):
		await obra._escena("llegada")
	elif obra.entregada("verdad") and not obra.escenas.has("cierre"):
		await obra._escena("cierre")
	elif obra.puede_resolver_maniobra():
		await obra.resolver_maniobra()
	elif obra.puede_decidir_respaldo():
		await obra.decidir_respaldo()
	elif obra.vinculo_roto and obra.entregada("verdad"):
		await Interfaz.dialogo.decir(nombre,"Te advertí lo que significaba atacar al remanente. La reconstrucción sigue, pero no voy a acompañarte durante este acto.")
		Interfaz.dialogo.cerrar()
	elif obra.puede_invitar():
		await obra.invitar()
	else:
		await super._al_hablar(jugador)
