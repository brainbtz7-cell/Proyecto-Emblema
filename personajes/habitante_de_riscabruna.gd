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
	_mostrar_charla_pendiente(_texto_ambiental())

func _al_hablar(jugador: Jugador) -> void:
	if _encargo_actual()!=null:
		await super._al_hablar(jugador)
		return
	if Interfaz.ocupada():return
	await _conversar_sin_encargo(jugador,_texto_ambiental())


func _texto_ambiental() -> String:
	var reaccion:=reaccion_actual()
	return conversacion if reaccion.is_empty() else reaccion
