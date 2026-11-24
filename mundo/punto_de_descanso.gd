class_name PuntoDeDescanso
extends Node3D
## Servicio gratuito provisional aprobado. No añade economía ni penalización por descansar.
@export var nombre := "Posada de Puerto Junco"
## Habitante opcional que atiende el servicio de descanso.
@export var modelo_visual: PackedScene
## Posición y orientación del habitante dentro del servicio.
@export var posicion_del_habitante := Vector3(1.25,0,-.15)
@export var giro_del_habitante := PI
## Utiliza el mismo rótulo cercano que los habitantes.
@export var mostrar_nombre := true
## Apoya la escena sobre el relieve al iniciar.
@export var apoyar_en_suelo := true

func _ready() -> void:
	if modelo_visual != null:
		var visual := modelo_visual.instantiate() as Node3D
		visual.name = "Tabernera"
		visual.position = posicion_del_habitante
		visual.rotation.y = giro_del_habitante
		add_child(visual)
		var cuerpo := StaticBody3D.new()
		cuerpo.name = "CuerpoDelHabitante"
		cuerpo.position = visual.position
		add_child(cuerpo)
		var forma := CollisionShape3D.new()
		var capsula := CapsuleShape3D.new()
		capsula.radius = .28
		capsula.height = 1.65
		forma.shape = capsula
		forma.position.y = .825
		cuerpo.add_child(forma)
	add_to_group("puntos_descanso")
	add_to_group("personajes_con_nombre")
	$Interactuable.usado.connect(_descansar)
	if apoyar_en_suelo:
		var terreno := get_parent().get_node_or_null("Terreno")
		if terreno != null:
			position.y = terreno.altura_en(global_position.x, global_position.z) - get_parent().global_position.y

func _descansar(jugador: Jugador) -> void:
	if Interfaz.combate.visible or not _puede_descansar(jugador):
		return
	var opcion: int = await Interfaz.dialogo.preguntar(nombre, "Podés descansar y recuperar toda tu vida. La fauna y los enemigos comunes volverán a aparecer. No tiene coste.", PackedStringArray(["Descansar", "Ahora no"]), 1)
	if opcion != 0 or not is_instance_valid(jugador) or Interfaz.combate.visible:
		Interfaz.dialogo.cerrar()
		return
	var recuperados := jugador.recuperar_vida()
	get_tree().call_group("manadas", "reponer_tras_descanso")
	Guardado.solicitar_guardado()
	await Interfaz.dialogo.decir(nombre, ("Recuperaste %d PV. Ya podés volver al camino." % recuperados) if recuperados > 0 else "Descansaste con la vida completa. Ya podés volver al camino.")
	Interfaz.dialogo.cerrar()

func _puede_descansar(_jugador: Jugador) -> bool:
	return true

func punto_de_atencion() -> Vector3:
	return global_position+Vector3(0,.15,-1.5)
