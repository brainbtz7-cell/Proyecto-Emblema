class_name MotorDeCombate
extends RefCounted
## No conoce escenas, animaciones ni reloj. El presentador avanza tras mostrar el resultado.

signal cambiado
signal victoria
signal derrota

enum Fase { JUGADOR, RIVAL, RESOLVIENDO, VICTORIA, DERROTA }

class Combatiente extends RefCounted:
	var datos: Dictionary
	var pv: int
	var turno := 0
	var guardia := 0
	var preparaciones_usadas := 0
	var disponibles: Dictionary = {}
	var preparados: Dictionary = {}
	var ventaja_ataque := 0
	var desventaja_ataque := 0
	var ventaja_defensa := 0
	var desventaja_defensa := 0
	var concentrado := false
	var reglas: ReglasDeCombate

	func _init(definicion: Dictionary, convenciones: ReglasDeCombate) -> void:
		datos = definicion.duplicate(true)
		reglas = convenciones
		pv = int(datos.hpInitial)

	func atributo(nombre: String) -> int:
		var valor := int(datos.attributes.get(nombre, 0))
		for bono: Dictionary in datos.get("permanentBonuses", []):
			if bono.attribute == nombre:
				valor += int(bono.amount)
		return valor

	func entrenamiento() -> int:
		return (int(datos.level) - 1) * reglas.entrenamiento_por_nivel

	func armadura() -> int:
		var total := 0
		for pieza: Dictionary in datos.armor:
			total += int(pieza.defense)
		return total

	func equipar(pieza: Dictionary) -> void:
		assert(int(pieza.defense) >= 0)
		for i in range(datos.armor.size() - 1, -1, -1):
			if datos.armor[i].id == pieza.id or datos.armor[i].slot == pieza.slot:
				datos.armor.remove_at(i)
		datos.armor.append(pieza.duplicate())

	func ataque() -> int:
		return atributo(datos.offensiveAttribute) + int(datos.weapon.accuracy) + entrenamiento()

	func defensa() -> int:
		return int(datos.defenseBase) + entrenamiento() + armadura() + guardia

	func bono_dano() -> int:
		return int(datos.weapon.flatDamage) + floori((atributo(datos.offensiveAttribute) - 10) / 2.0)

	func habilidad(casilla: int) -> Dictionary:
		for opcion: Dictionary in datos.abilities:
			if int(opcion.slot) == casilla:
				return opcion
		return {}

	func espera(casilla: int) -> int:
		return maxi(0, int(disponibles.get(casilla, 0)) - turno)

	func preparado(clave: String) -> int:
		var suma := 0
		for efecto: Dictionary in preparados.values():
			suma += int(efecto.get(clave, 0))
		return suma

	func iniciar_turno() -> void:
		turno += 1
		guardia = 0
		preparaciones_usadas = 0
		if not reglas.guardar_preparaciones:
			preparados.clear()

var reglas: ReglasDeCombate
var datos: Dictionary
var jugador: Combatiente
var rival: Combatiente
var fase: Fase
var historial: Array[Dictionary] = []
var ultimo_mensaje := ""
var tirar: Callable
var _siguiente_jugador := false

func _init(configuracion: ReglasDeCombate, definicion: Dictionary, dados := Callable()) -> void:
	reglas = configuracion
	datos = definicion.duplicate(true)
	tirar = dados if dados.is_valid() else func(caras: int) -> int: return randi_range(1, caras)
	reiniciar()

func reiniciar() -> void:
	jugador = Combatiente.new(datos.player, reglas)
	rival = Combatiente.new(datos.enemy, reglas)
	historial.clear()
	var primero := jugador.atributo("agilidad") > rival.atributo("agilidad")
	if jugador.atributo("agilidad") == rival.atributo("agilidad"):
		primero = reglas.empate_iniciativa_para_jugador
	_iniciar_turno(primero)
	ultimo_mensaje = "Tu turno" if primero else "Turno de %s" % rival.datos.get("species", "rival")
	cambiado.emit()

func terminado() -> bool:
	return fase in [Fase.VICTORIA, Fase.DERROTA]

func _iniciar_turno(propio: bool) -> void:
	fase = Fase.JUGADOR if propio else Fase.RIVAL
	(jugador if propio else rival).iniciar_turno()

func puede_preparar(casilla: int) -> bool:
	if fase != Fase.JUGADOR or jugador.preparaciones_usadas >= int(datos.rules.preparationLimitPerOwnTurn):
		return false
	var opcion := jugador.habilidad(casilla)
	if opcion.is_empty() or opcion.actionType != "preparation":
		return false
	if jugador.espera(casilla) > 0 or jugador.preparados.has(casilla):
		return false
	return reglas.combinar_preparaciones or jugador.preparados.is_empty()

func preparar(casilla: int) -> bool:
	if not puede_preparar(casilla):
		return false
	var opcion := jugador.habilidad(casilla)
	jugador.preparados[casilla] = opcion.get("nextBasic", {}).duplicate()
	jugador.disponibles[casilla] = jugador.turno + int(opcion.cooldownOwnTurns) + 1
	jugador.preparaciones_usadas += 1
	ultimo_mensaje = "%s preparada. Elegí Atacar o Guardia." % opcion.label
	cambiado.emit()
	return true

func atacar() -> bool:
	if fase != Fase.JUGADOR:
		return false
	fase = Fase.RESOLVIENDO
	_siguiente_jugador = false
	_resolver_ataque(jugador, rival)
	cambiado.emit()
	return true

func cubrirse() -> bool:
	if fase != Fase.JUGADOR:
		return false
	fase = Fase.RESOLVIENDO
	jugador.guardia = int(datos.rules.guard.defenseBonus)
	_siguiente_jugador = false
	ultimo_mensaje = "Guardia · Defensa reforzada"
	cambiado.emit()
	return true

func responder() -> bool:
	if fase != Fase.RIVAL:
		return false
	fase = Fase.RESOLVIENDO
	_siguiente_jugador = true
	_resolver_ataque(rival, jugador)
	cambiado.emit()
	return true

func avanzar() -> bool:
	if fase != Fase.RESOLVIENDO:
		return false
	_iniciar_turno(_siguiente_jugador)
	cambiado.emit()
	return true

func _dado(caras: int) -> int:
	var resultado: int = int(tirar.call(caras))
	assert(resultado >= 1 and resultado <= caras, "Dado fuera de rango.")
	return resultado

func _d20(ventaja: int, desventaja: int) -> int:
	var primero := _dado(20)
	if (ventaja > 0) == (desventaja > 0):
		return primero
	var segundo := _dado(20)
	return maxi(primero, segundo) if ventaja > 0 else mini(primero, segundo)

func _resolver_ataque(atacante: Combatiente, defensor: Combatiente) -> void:
	var ofensivo := _d20(atacante.ventaja_ataque, atacante.desventaja_ataque)
	var defensivo := _d20(defensor.ventaja_defensa, defensor.desventaja_defensa)
	var ataque := ofensivo + atacante.ataque() + atacante.preparado("attackBonus")
	var defensa := defensivo + defensor.defensa()
	var critico := reglas.veinte_critico and ofensivo == 20
	var impacto := ataque > defensa if reglas.empate_para_defensor else ataque >= defensa
	if critico:
		impacto = true
	if reglas.uno_falla and ofensivo == 1:
		impacto = false
		critico = false
	var dano := 0
	if impacto:
		var dado: Dictionary = atacante.datos.weapon.damageDice
		for i in int(dado.count):
			dano += int(dado.sides) if critico else _dado(int(dado.sides))
		dano = maxi(1, dano + atacante.bono_dano() + atacante.preparado("flatDamage"))
		defensor.pv = maxi(0, defensor.pv - dano)
		if critico:
			defensor.concentrado = false
	atacante.preparados.clear()
	var resultado := "Crítico" if critico else ("Impacto" if impacto else "Fallo")
	historial.append({"ofensivo": ofensivo, "defensivo": defensivo, "ataque": ataque, "defensa": defensa, "dano": dano, "resultado": resultado})
	ultimo_mensaje = resultado + (" · %d de daño" % dano if impacto else "")
	if rival.pv <= 0:
		fase = Fase.VICTORIA
		victoria.emit()
	elif jugador.pv <= 0:
		fase = Fase.DERROTA
		derrota.emit()

