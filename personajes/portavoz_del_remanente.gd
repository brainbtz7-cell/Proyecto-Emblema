extends "res://personajes/habitante_de_riscabruna.gd"
## Dador local. La respuesta y sus consecuencias pertenecen a CrisisMinera.
const ENCARGO := preload("res://encargos/riscabruna_remanente.tres")
var crisis: Node3D

func _ready() -> void:
	super._ready()
	if crisis!=null:crisis.cambiado.connect(_actualizar)

func _actualizar() -> void:
	if crisis!=null and crisis.hostil:
		_zona.disponible = false
		_globo.hide()
		return
	super._actualizar()

func _al_hablar(jugador: Jugador) -> void:
	if crisis==null or crisis.hostil or Interfaz.ocupada():return
	if Encargos.estado_de(ENCARGO) in [Encargos.Estado.DISPONIBLE,Encargos.Estado.BLOQUEADO]:
		await super._al_hablar(jugador)
		return
	if Encargos.estado_de(ENCARGO)==Encargos.Estado.ACTIVO:
		await Interfaz.dialogo.decir(nombre,"También quedamos atrapados. Las sujeciones de la mina avanzan hacia la Veta. Examiná el anclaje roto y las marcas de excavación.")
		Interfaz.dialogo.cerrar()
		crisis.escuchar()
		Interfaz.mostrar_aviso_contextual("Auxilio al remanente","El desprendimiento bloquea parte del refugio. Acercate a la roca y despejá el paso con E.")
		return
	await Interfaz.dialogo.decir(nombre,"Gracias por considerar nuestras pruebas." + (" Tu título es "+crisis.titulo+"." if not crisis.titulo.is_empty() else ""))
	Interfaz.dialogo.cerrar()
