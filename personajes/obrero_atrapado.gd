extends "res://personajes/habitante_de_riscabruna.gd"
## El propio encargo guarda la identidad de cada obrero auxiliado.
const RESCATE := preload("res://encargos/riscabruna_ecos.tres")
@export var clave: StringName
var _hablando := false

func _actualizar() -> void:
	var presente := Encargos.iniciada(RESCATE) and not Encargos.contado(RESCATE,clave)
	visible = presente
	set_deferred("collision_layer",1 if presente else 0)
	_zona.disponible = presente
	_zona.accion = "Auxiliar · "+nombre
	mostrar_conversacion(presente)

func _al_hablar(jugador: Jugador) -> void:
	if _hablando or not _zona.disponible or Interfaz.ocupada():return
	_hablando = true
	_mirar_a(jugador.global_position)
	await Interfaz.dialogo.decir(nombre,"Gracias. Ya puedo moverme. Señalame el paso firme hasta la boca de la mina.")
	Interfaz.dialogo.cerrar()
	Encargos.contar(RESCATE.clave_de_conteo,clave)
	Guardado.solicitar_guardado()
	_hablando = false
