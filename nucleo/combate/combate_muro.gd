class_name CombateMuro
extends RefCounted
## Estado por encuentro. Reutiliza dados, daño, victoria y turnos del motor común.
var kit: KitMuro = preload("res://nucleo/combate/kit_muro_prueba.tres")
var activa := false
var edad := 0
var almacenado := 0.0
var bloqueos := 0
var basico_disponible_en := 0
var siguiente_reforzado := false
var primer_acierto := false
var defensa_siguiente := 0
var defensa_magica := 0
var respuesta := 0.0
var usados: Dictionary = {}
var reduccion_defensa_hasta := 0
var ataco_turno := false
var turno_sin_atacar := false
var peso_listo := false

static func corresponde(actor) -> bool:
	return actor.datos.get("class", "") == "Clérigo" and actor.datos.get("variant", "") == "Muro"

func pasiva(actor, id: String) -> bool:
	for opcion: Dictionary in actor.datos.get("passives",[]):
		if opcion.get("id") == id:return true
	return false

func iniciar_turno(actor) -> void:
	turno_sin_atacar = actor.turno > 1 and not ataco_turno
	if turno_sin_atacar:peso_listo = true
	ataco_turno = false
	respuesta = 0
	if activa:edad += 1

func defensa(actor) -> int:
	return (edad if activa and pasiva(actor,"guardia_paciente") else 0) + defensa_siguiente

func puede_basico(actor) -> bool:
	return not activa and actor.turno >= basico_disponible_en

func puede(actor, opcion: Dictionary) -> bool:
	var id: String = opcion.id
	if usados.has(id):return false
	if id == "represalia":return not activa
	return activa if opcion.get("escudo_muro",false) else not activa

func activar(motor, opcion: Dictionary) -> void:
	var actor = motor.jugador
	var id: String = opcion.id
	match id:
		"represalia":
			activa = true
			edad = 1
			almacenado = 0
			bloqueos = 0
			motor.ultimo_mensaje = "Represalia · Preparación 1/%d" % kit.turnos_represalia
		"guardia_baluarte":
			defensa_siguiente = 2
			motor.ultimo_mensaje = "Guardia de Baluarte · Próximo ataque: Defensa +2"
		"rebote_escudo", "contragolpe_baluarte":
			respuesta = .5 if id == "rebote_escudo" else .75
			motor.ultimo_mensaje = str(opcion.label) + " · Respuesta preparada"
		"escudo_resonancia":
			defensa_magica = 2
			motor.ultimo_mensaje = "Escudo de Resonancia · Próximo ataque mágico: Defensa +2"
		_:
			ataco_turno = true
			var vulnerable: bool = motor.rival.concentrado
			var factor := .75 if id == "golpe_campana" else 1.5 if id == "aplastamiento" else 1.0
			motor._resolver_ataque(actor,motor.rival,false,{"factor":factor,"interrumpe":id in ["golpe_campana","derribo_maza"]})
			var acerto: bool = motor.historial.back().resultado != "Fallo"
			if acerto and id == "quebrantaguardia":
				reduccion_defensa_hasta = actor.turno+1
				motor.rival.debilidad_defensa = 1
			if id == "derribo_maza":
				usados[id] = true
				if acerto and vulnerable:motor.rival.acciones_anuladas += 1

func ajustes_basico(actor, basico: bool) -> float:
	var factor := 1.0
	if basico:
		if siguiente_reforzado:factor += kit.bono_basico_tras_represalia
		if peso_listo and pasiva(actor,"peso_maza"):factor += kit.bono_peso_maza
	return factor

func despues_basico(actor, defensor, acierto: bool) -> void:
	ataco_turno = true
	basico_disponible_en = actor.turno+kit.enfriamiento_basico+1
	siguiente_reforzado = false
	if acierto:
		peso_listo = false
		if not primer_acierto and kit.primer_basico_aturde:defensor.acciones_anuladas += 1
		primer_acierto = true

func referencia_basico(actor) -> float:
	var dado: Dictionary = actor.datos.weapon.damageDice
	return maxf(1,float(dado.count)*(float(dado.sides)+1)/2.0+actor.bono_dano())

func recibir(motor, dano: int, bloqueo: bool) -> void:
	var actor = motor.jugador
	if activa:
		almacenado += dano*kit.coeficiente(kit.almacenado_por_nivel,int(actor.datos.level))
		if bloqueo:
			bloqueos += 1
			almacenado += referencia_basico(actor)*kit.coeficiente(kit.bloqueo_por_nivel,int(actor.datos.level))
	defensa_siguiente = 0
	if bloqueo and respuesta > 0 and not motor.terminado():
		var factor := respuesta
		respuesta = 0
		motor._resolver_ataque(actor,motor.rival,false,{"factor":factor,"evento":"Escudo"})

func despues_rival(motor) -> void:
	if not activa or edad < kit.turnos_represalia or motor.terminado():return
	var actor = motor.jugador
	activa = false
	siguiente_reforzado = true
	actor.disponibles[1] = actor.turno+kit.enfriamiento_represalia+1
	ataco_turno = true
	var dano := maxi(1,roundi(almacenado+kit.base_descarga*referencia_basico(actor)))
	almacenado = 0
	motor._resolver_ataque(actor,motor.rival,false,{"dano_fijo":dano,"bono_ataque":kit.precision_descarga,"evento":"Represalia"})
	motor.ultimo_mensaje = "Represalia · " + motor.ultimo_mensaje

func resumen() -> String:
	if activa:return "Represalia %d/%d · Acumulado %.1f · Bloqueos %d"%[edad,kit.turnos_represalia,almacenado,bloqueos]
	return "Próximo básico reforzado" if siguiente_reforzado and kit.bono_basico_tras_represalia > 0 else ""
