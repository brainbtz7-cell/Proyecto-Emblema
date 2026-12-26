extends MotorDeCombate
## Encuentro imposible de ganar: ambas acciones y los pasivos preceden al cierre narrativo.
var rondas_previstas:=3
func _init(configuracion: ReglasDeCombate,definicion: Dictionary,dados:=Callable()) -> void:
	super(configuracion,definicion,dados)
func _cerrar_accion(propia: bool) -> void:
	super._cerrar_accion(propia)
	if ronda>rondas_previstas and not terminado():
		fase=Fase.DERROTA;ultimo_mensaje="Tus fuerzas ceden. La Marca comienza a resplandecer."
		derrota.emit();cambiado.emit()
func _aplicar_dano(atacante: Combatiente,defensor: Combatiente,dano: int,magico: bool,aplicar_ritmo:=true,permitir_respuesta:=true) -> Dictionary:
	var antes:=defensor.pv
	var aplicacion:=super._aplicar_dano(atacante,defensor,dano,magico,aplicar_ritmo,permitir_respuesta)
	defensor.pv=maxi(1,defensor.pv)
	aplicacion.efectivo=maxi(0,antes-defensor.pv)
	aplicacion.dano=mini(int(aplicacion.dano),int(aplicacion.efectivo))
	return aplicacion
func _infligir_estado(fuente: Combatiente,objetivo: Combatiente,dano: int,nombre: String,tipo: String) -> void:
	super._infligir_estado(fuente,objetivo,mini(dano,maxi(0,objetivo.pv-1)),nombre,tipo)
func _comprobar_final() -> void:
	# No hay bajas prematuras ni premios. La derrota se confirma al cierre de la tercera ronda.
	jugador.pv=maxi(1,jugador.pv);rival.pv=maxi(1,rival.pv)
func resumen_narrativo() -> String:
	return "Ronda %d / %d"%[mini(ronda,rondas_previstas),rondas_previstas]
