class_name EstiloDelGuerrero
extends RefCounted
## La clase queda fijada. El instructor cambia el estilo activo y las armas admitidas.
const CLASE := "Guerrero"
const ESTILOS := {"especialista": "Especialista", "barbaro": "Bárbaro"}
const ARMAS := {
	"war_spear": "especialista", "trident": "especialista",
	"greatsword": "barbaro", "war_axe": "barbaro",
}
const INICIALES := {"especialista": "war_spear", "barbaro": "greatsword"}

var _estilo := "especialista"
var _arma := "war_spear"
var _pasivas := {"especialista": "", "barbaro": ""}
var _tecnicas := {"especialista": "punta_palanca", "barbaro": "rompeguardia"}
var estilo: String:
	get: return _estilo
var arma: String:
	get: return _arma
var clase: String:
	get: return CLASE

func admite(id: String) -> bool:
	return ARMAS.get(id, "") == _estilo

func equipar(id: String) -> bool:
	if not admite(id):
		return false
	_arma = id
	return true

func entrenar(estilo_nuevo: String) -> bool:
	if not ESTILOS.has(estilo_nuevo):
		return false
	_estilo = estilo_nuevo
	if not admite(_arma):
		_arma = INICIALES[_estilo]
	return true

func a_diccionario() -> Dictionary:
	return {"clase": CLASE, "estilo": _estilo, "arma": _arma, "tecnicas": _tecnicas.duplicate(), "pasivas": _pasivas.duplicate()}

func restaurar(datos: Dictionary) -> void:
	_estilo = "especialista"
	_arma = "war_spear"
	_tecnicas = {"especialista": "punta_palanca", "barbaro": "rompeguardia"}
	_pasivas = {"especialista": "", "barbaro": ""}
	if datos.get("clase", CLASE) != CLASE:
		return
	var guardado: Variant = datos.get("estilo", "especialista")
	if guardado is String and ESTILOS.has(guardado):
		_estilo = guardado
		_arma = INICIALES[_estilo]
	var equipo: Variant = datos.get("arma", _arma)
	if equipo is String:
		equipar(equipo)

	var tecnicas: Variant = datos.get("tecnicas", {})
	if tecnicas is Dictionary:
		for estilo_id: String in _tecnicas:
			var id: Variant = tecnicas.get(estilo_id)
			if id is String and id in KitGuerrero.ALTERNATIVAS[estilo_id]:
				_tecnicas[estilo_id] = id
	var pasivas: Variant = datos.get("pasivas", {})
	if pasivas is Dictionary:
		for estilo_id: String in _pasivas:
			var id: Variant = pasivas.get(estilo_id, "")
			if id is String and id in PasivasGuerrero.ALTERNATIVAS[estilo_id]:
				_pasivas[estilo_id] = id


## Una elección por estilo; sustituirla se reserva al sistema de respec.
func elegir_pasiva(id: String, nivel: int) -> bool:
	if nivel < 3 or not pasiva_elegida().is_empty() or not PasivasGuerrero.ALTERNATIVAS[_estilo].has(id):
		return false
	_pasivas[_estilo] = id
	return true

func pasiva_elegida() -> String:
	return str(_pasivas[_estilo])

func elegir_tecnica(id: String) -> bool:
	if not id in KitGuerrero.ALTERNATIVAS[_estilo]:
		return false
	_tecnicas[_estilo] = id
	return true

func aplicar_al_duelo(datos: Dictionary, nivel := 2) -> void:
	datos.player.level = nivel
	datos.player.hpMax = 18 + 9 * (nivel - 1)
	datos.player.hpInitial = mini(int(datos.player.hpInitial), int(datos.player.hpMax))
	datos.player.variant = ESTILOS[_estilo]
	datos.player.weapon.id = _arma
	datos.player.weapon.displayName = ArmaDelGuerrero.ARMAS[_arma]
	# Se conservan las magnitudes de prueba existentes hasta contar con balance por arma.
	var kit: KitGuerrero = preload("res://nucleo/combate/kit_guerrero_prueba.tres")
	var insignia := "barbarian_signature" if _estilo == "barbaro" else "specialist_signature"
	datos.player.passives = []
	if nivel >= 3 and not pasiva_elegida().is_empty():
		var configuracion: PasivasGuerrero = preload("res://nucleo/combate/pasivas_guerrero_nivel_3.tres")
		datos.player.passives = [configuracion.definicion(pasiva_elegida())]
	datos.player.abilities = [kit.habilidad(insignia, 1)]
	if nivel >= 2:
		datos.player.abilities.append(kit.habilidad(_tecnicas[_estilo], 2))
