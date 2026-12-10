extends DadorDeEncargos
## Conserva el contrato de los habitantes. Los oficios sin economía definida solo conversan.
## Texto ambiental provisional; no concede recompensas ni adelanta la crisis minera.
@export_multiline var conversacion := "Bienvenido a Riscabruna."

func _actualizar() -> void:
	if _encargo_actual()!=null:
		super._actualizar()
		return
	_zona.disponible = is_visible_in_tree()
	_zona.accion = "Hablar · "+nombre
	mostrar_conversacion(true)

func _al_hablar(jugador: Jugador) -> void:
	if _encargo_actual()!=null:
		await super._al_hablar(jugador)
		return
	if Interfaz.ocupada(): return
	if girar_al_hablar: _mirar_a(jugador.global_position)
	await Interfaz.dialogo.decir(nombre,reaccion_actual() if not reaccion_actual().is_empty() else conversacion)
	Interfaz.dialogo.cerrar()
