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
	return {"clase": CLASE, "estilo": _estilo, "arma": _arma}

func restaurar(datos: Dictionary) -> void:
	_estilo = "especialista"
	_arma = "war_spear"
	if datos.get("clase", CLASE) != CLASE:
		return
	var guardado: Variant = datos.get("estilo", "especialista")
	if guardado is String and ESTILOS.has(guardado):
		_estilo = guardado
		_arma = INICIALES[_estilo]
	var equipo: Variant = datos.get("arma", _arma)
	if equipo is String:
		equipar(equipo)

func aplicar_al_duelo(datos: Dictionary) -> void:
	datos.player.variant = ESTILOS[_estilo]
	datos.player.weapon.id = _arma
	datos.player.weapon.displayName = ArmaDelGuerrero.ARMAS[_arma]
	# Se conservan las magnitudes de prueba existentes hasta contar con balance por arma.
	if _estilo == "barbaro":
		datos.player.abilities = []
