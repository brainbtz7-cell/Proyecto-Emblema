extends BoteDeViaje
## La puerta existente conserva su viaje; tras la salvación ofrece el puente de pruebas.
var ciudad: Node3D
func _ready() -> void:
	super._ready();ciudad.estado.cambiado.connect(_actualizar_rotulo);_actualizar_rotulo()
func _actualizar_rotulo() -> void:
	if is_instance_valid(ciudad.continuacion) and ciudad.continuacion.requiere_intervencion():
		_zona.accion=ciudad.continuacion.texto_interaccion();return
	_zona.accion="Salir / Salbruma (prueba)" if ciudad.estado.origen.paso=="posada" else accion
func _al_usar(actor: Jugador) -> void:
	if is_instance_valid(ciudad.continuacion) and ciudad.continuacion.requiere_intervencion():ciudad.continuacion.comenzar();return
	if ciudad.estado.origen.paso=="posada" and is_instance_valid(ciudad.salida_de_prueba) and ciudad.salida_de_prueba.disponible():
		await ciudad.salida_de_prueba.ofrecer(actor,_salir_a_kharzun)
	else:await super._al_usar(actor)
func _salir_a_kharzun(actor: Jugador) -> void:
	# Respeta el margen de cierre del diálogo antes del viaje normal.
	await get_tree().create_timer(.3).timeout
	if is_inside_tree() and is_instance_valid(actor):await super._al_usar(actor)
