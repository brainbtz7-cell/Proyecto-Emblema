class_name PuntoDeDescanso
extends Node3D
## Servicio gratuito provisional aprobado. No añade economía ni penalización por descansar.
@export var nombre := "Posada de Puerto Junco"
## Utiliza el mismo rótulo cercano que los habitantes.
@export var mostrar_nombre := true
## Apoya la escena sobre el relieve al iniciar.
@export var apoyar_en_suelo := true

func _ready() -> void:
	add_to_group("puntos_descanso")
	add_to_group("personajes_con_nombre")
	$Interactuable.usado.connect(_descansar)
	if apoyar_en_suelo:
		var terreno := get_parent().get_node_or_null("Terreno")
		if terreno != null:
			position.y = terreno.altura_en(global_position.x, global_position.z) - get_parent().global_position.y

func _descansar(jugador: Jugador) -> void:
	if jugador.pv_actuales >= jugador.salud_maxima():
		await Interfaz.dialogo.decir(nombre, "Ya tenés toda tu vida recuperada.")
		Interfaz.dialogo.cerrar()
		return
	var opcion: int = await Interfaz.dialogo.preguntar(nombre, "Podés descansar y recuperar toda tu vida. No tiene coste.", PackedStringArray(["Descansar", "Ahora no"]), 1)
	if opcion != 0 or not is_instance_valid(jugador):
		Interfaz.dialogo.cerrar()
		return
	var recuperados := jugador.recuperar_vida()
	await Interfaz.dialogo.decir(nombre, "Recuperaste %d PV. Ya podés volver al camino." % recuperados)
	Interfaz.dialogo.cerrar()
