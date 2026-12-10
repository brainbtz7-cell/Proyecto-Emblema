extends "res://personajes/habitante_de_riscabruna.gd"
## Dador local. La respuesta y sus consecuencias pertenecen a CrisisMinera.
const ENCARGO := preload("res://encargos/riscabruna_remanente.tres")
var crisis: Node3D

func _ready() -> void:
	super._ready()
	if crisis!=null:crisis.cambiado.connect(_actualizar)

func _actualizar() -> void:
	if crisis!=null and crisis.hostil:
		visible=not crisis.defensor_vencido
		set_deferred("collision_layer",1 if visible else 0)
		_zona.disponible=visible
		_zona.accion="Enfrentar al defensor del remanente"
		_globo.texture=preload("res://personajes/globo_de_encargo.svg")
		_globo.modulate=Color("f3d15f")
		_globo.visible=visible and Encargos.estado_de(ENCARGO)==Encargos.Estado.ACTIVO
		return
	super._actualizar()

func _al_hablar(jugador: Jugador) -> void:
	if crisis==null or Interfaz.ocupada():return
	if crisis.hostil:
		await crisis.solicitar_agresion(jugador)
		return
	if Encargos.estado_de(ENCARGO) in [Encargos.Estado.DISPONIBLE,Encargos.Estado.BLOQUEADO]:
		await super._al_hablar(jugador)
		return
	var opcion: int=await Interfaz.dialogo.preguntar(nombre,"Podemos explicarte lo que vimos en la mina. ¿Querés escucharnos?",["Escuchar al remanente","Atacar al remanente","Ahora no"],2)
	if opcion==1:
		Interfaz.dialogo.cerrar()
		# El aviso y la confirmación pertenecen a la misma secuencia, sin permitir otra acción.
		while Interfaz.ocupada():await get_tree().process_frame
		await crisis.solicitar_agresion(jugador)
		return
	if opcion!=0:
		Interfaz.dialogo.cerrar()
		return
	if Encargos.estado_de(ENCARGO)==Encargos.Estado.ACTIVO:
		await Interfaz.dialogo.decir(nombre,"También quedamos atrapados. Las sujeciones de la mina avanzan hacia la Veta. Examiná el anclaje roto y las marcas de excavación.")
		Interfaz.dialogo.cerrar()
		crisis.escuchar()
		Interfaz.mostrar_aviso_contextual("Auxilio al remanente","El desprendimiento bloquea parte del refugio. Acercate a la roca y despejá el paso con E.")
		return
	await Interfaz.dialogo.decir(nombre,"Gracias por considerar nuestras pruebas." + (" Tu título es "+crisis.titulo+"." if not crisis.titulo.is_empty() else ""))
	Interfaz.dialogo.cerrar()
