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
var _aprendidos: Array[String] = ["especialista"]
var _confirmados: Array[String] = []
var _tecnica_heredada := ""
var _postura := "escorpion"
var _tecnicas_n4 := {"especialista":"","barbaro":""}
var _atributo_n4 := ""

func _init(estilo_inicial := "especialista") -> void:
	if ESTILOS.has(estilo_inicial):
		_estilo=estilo_inicial
		_arma=INICIALES[_estilo]
		_aprendidos=[_estilo]

## Registro separado de las técnicas. Agregar aquí posturas al implementar sus efectos.
const POSTURAS := {"escorpion": {"nombre": "Postura Escorpión", "nivel": 2},"buey":{"nombre":"Postura Buey","nivel":4}}

func posturas_disponibles(nivel: int) -> Array[String]:
	var disponibles: Array[String] = []
	for id: String in POSTURAS:
		if nivel >= int(POSTURAS[id].nivel): disponibles.append(id)
	return disponibles

func postura_equipada(nivel: int) -> String:
	return _postura if _postura in posturas_disponibles(nivel) else ""

func equipar_postura(id: String, nivel: int) -> bool:
	if not id in posturas_disponibles(nivel): return false
	_postura = id
	return true
var estilo: String:
	get: return _estilo
var arma: String:
	get: return _arma
var clase: String:
	get: return nombre_clase()

func nombre_clase() -> String: return CLASE
func nombre_estilo() -> String: return ESTILOS[_estilo]
func armas_del_estilo() -> Dictionary: return ARMAS
func nombre_de_arma(id: String) -> String: return str(ArmaDelGuerrero.ARMAS.get(id, id))
func nombre_de_rol(id: String) -> String: return str(ESTILOS.get(id, id))
func nombre_tecnica(id: String) -> String: return str(KitGuerrero.NOMBRES.get(id, "Pendiente de elegir"))
func salud_maxima(nivel: int) -> int: return 18 + 9 * (nivel - 1)

func admite(id: String) -> bool:
	return ARMAS.get(id, "") == _estilo

func equipar(id: String) -> bool:
	if not motivo_bloqueo(id).is_empty():
		return false
	_estilo = str(ARMAS[id])
	_arma = id
	return true

func aprendido(estilo_id: String) -> bool:
	return estilo_id in _aprendidos

func tecnica_confirmada(estilo_id: String) -> bool:
	return estilo_id in _confirmados

func tecnica_de(estilo_id: String) -> String:
	return str(_tecnicas.get(estilo_id,"")) if tecnica_confirmada(estilo_id) else ""

func motivo_bloqueo(id: String) -> String:
	if not ARMAS.has(id):return "Arma incompatible con la clase Guerrero."
	var estilo_id: String = ARMAS[id]
	if not aprendido(estilo_id):return "Aprendé el estilo %s con un instructor." % ESTILOS[estilo_id]
	if not tecnica_confirmada(estilo_id):return "Elegí y confirmá una técnica de %s con el instructor." % ESTILOS[estilo_id]
	return ""

func entrenar(estilo_nuevo: String) -> bool:
	if not ESTILOS.has(estilo_nuevo):
		return false
	_estilo = estilo_nuevo
	if not _aprendidos.has(estilo_nuevo):_aprendidos.append(estilo_nuevo)
	if not admite(_arma):
		_arma = INICIALES[_estilo]
	return true

func tecnica_n4() -> String:return str(_tecnicas_n4[_estilo])
func atributo_n4() -> String:return _atributo_n4
func elegir_tecnica_n4(id: String, nivel: int) -> bool:
	if nivel<4 or not tecnica_n4().is_empty() or id not in KitGuerrero.ALTERNATIVAS_N4[_estilo]:return false
	_tecnicas_n4[_estilo]=id
	return true
func elegir_atributo_n4(id: String, nivel: int) -> bool:
	if nivel<4 or not _atributo_n4.is_empty() or id not in ["fuerza","agilidad","arcana","resonancia","elocuencia"]:return false
	_atributo_n4=id
	return true
func a_diccionario() -> Dictionary:
	return {"clase": CLASE, "estilo": _estilo, "arma": _arma, "postura": _postura, "tecnicas": _tecnicas.duplicate(), "pasivas": _pasivas.duplicate(),"aprendidos":_aprendidos.duplicate(),"confirmados":_confirmados.duplicate(),"tecnica_heredada":_tecnica_heredada,"tecnicas_n4":_tecnicas_n4.duplicate(),"atributo_n4":_atributo_n4}

func restaurar(datos: Dictionary) -> void:
	_estilo = "especialista"
	_arma = "war_spear"
	_tecnicas = {"especialista": "punta_palanca", "barbaro": "rompeguardia"}
	_pasivas = {"especialista": "", "barbaro": ""}
	_aprendidos = ["especialista"]
	_confirmados = []
	_tecnica_heredada = ""
	_tecnicas_n4={"especialista":"","barbaro":""}
	_atributo_n4=""
	_postura = str(datos.get("postura", "escorpion"))
	if not POSTURAS.has(_postura): _postura = "escorpion"
	if datos.get("clase", CLASE) != CLASE:
		return
	var guardado: Variant = datos.get("estilo", "especialista")
	if guardado is String and ESTILOS.has(guardado):
		_estilo = guardado
		_arma = INICIALES[_estilo]
		if not _aprendidos.has(_estilo):_aprendidos.append(_estilo)
	var aprendidos: Variant = datos.get("aprendidos",[])
	if aprendidos is Array:
		if datos.has("aprendidos"):_aprendidos=[_estilo]
		for id: Variant in aprendidos:
			if id is String and ESTILOS.has(id) and not _aprendidos.has(id):_aprendidos.append(id)
	var equipo: Variant = datos.get("arma", _arma)
	if equipo is String and admite(equipo):
		_arma = equipo # La partida anterior conserva su arma; los cambios nuevos requieren confirmación.

	var tecnicas: Variant = datos.get("tecnicas", {})
	if tecnicas is Dictionary:
		for estilo_id: String in _tecnicas:
			var id: Variant = tecnicas.get(estilo_id)
			if id is String and id in KitGuerrero.ALTERNATIVAS[estilo_id]:
				_tecnicas[estilo_id] = id
				if estilo_id == _estilo and not datos.has("confirmados"):
					# Conserva la casilla histórica sin inventar una confirmación de aprendizaje.
					_tecnica_heredada = _estilo
	var confirmados: Variant = datos.get("confirmados",[])
	if confirmados is Array:
		for id: Variant in confirmados:
			if id is String and aprendido(id) and not _confirmados.has(id):_confirmados.append(id)
	# La elección histórica de Escorpión ahora libera la técnica para elegir en el instructor.
	if tecnicas is Dictionary:
		for id: String in _tecnicas:
			if tecnicas.get(id) == "escorpion":
				_confirmados.erase(id)
	var heredada: Variant = datos.get("tecnica_heredada","")
	if heredada is String and aprendido(heredada) and not tecnica_confirmada(heredada):
		_tecnica_heredada = heredada
	if tecnicas is Dictionary and tecnicas.get(_tecnica_heredada) == "escorpion":
		_tecnica_heredada = ""
	var pasivas: Variant = datos.get("pasivas", {})
	if pasivas is Dictionary:
		for estilo_id: String in _pasivas:
			var id: Variant = pasivas.get(estilo_id, "")
			if id is String and id in PasivasGuerrero.ALTERNATIVAS[estilo_id]:
				_pasivas[estilo_id] = id
	var nivel_cuatro: Variant=datos.get("tecnicas_n4",{})
	if nivel_cuatro is Dictionary:
		for estilo_id: String in _tecnicas_n4:
			var id: String=str(nivel_cuatro.get(estilo_id,""))
			if id in KitGuerrero.ALTERNATIVAS_N4[estilo_id]:_tecnicas_n4[estilo_id]=id
	elegir_atributo_n4(str(datos.get("atributo_n4","")),4)


## Una elección por estilo; sustituirla se reserva al sistema de respec.
func elegir_pasiva(id: String, nivel: int) -> bool:
	if nivel < 3 or not pasiva_elegida().is_empty() or not PasivasGuerrero.ALTERNATIVAS[_estilo].has(id):
		return false
	_pasivas[_estilo] = id
	return true

func pasiva_elegida() -> String:
	return str(_pasivas[_estilo])

func tiene_pasiva_pendiente(nivel: int) -> bool:
	return nivel>=3 and pasiva_elegida().is_empty()

func elegir_tecnica(id: String) -> bool:
	if not id in KitGuerrero.ALTERNATIVAS[_estilo]:
		return false
	_tecnicas[_estilo] = id
	if not _confirmados.has(_estilo):_confirmados.append(_estilo)
	if _tecnica_heredada == _estilo:_tecnica_heredada = ""
	return true

func aplicar_al_duelo(datos: Dictionary, nivel := 2) -> void:
	datos.player.level = nivel
	datos.player["class"] = clase
	datos.player.hpMax = salud_maxima(nivel)
	datos.player.hpInitial = mini(int(datos.player.hpInitial), int(datos.player.hpMax))
	datos.player.variant = ESTILOS[_estilo]
	datos.player.weapon.id = _arma
	datos.player.weapon.displayName = ArmaDelGuerrero.ARMAS[_arma]
	# La calibración por estilo vive en el recurso de prueba compartido.
	var kit: KitGuerrero = preload("res://nucleo/combate/kit_guerrero_prueba.tres")
	datos.player.weapon.flatDamage = kit.dano_fijo_barbaro if _estilo == "barbaro" else kit.dano_fijo_especialista
	var insignia := "barbarian_signature" if _estilo == "barbaro" else "specialist_signature"
	datos.player.passives = []
	if nivel >= 3 and not pasiva_elegida().is_empty():
		var configuracion: PasivasGuerrero = preload("res://nucleo/combate/pasivas_guerrero_nivel_3.tres")
		datos.player.passives = [configuracion.definicion(pasiva_elegida())]
	datos.player.abilities = [kit.habilidad(insignia, 1)]
	datos.player["postura"] = postura_equipada(nivel)
	if nivel >= 2 and (tecnica_confirmada(_estilo) or _tecnica_heredada == _estilo):
		datos.player.abilities.append(kit.habilidad(_tecnicas[_estilo], 2))
	if nivel>=4 and not tecnica_n4().is_empty():datos.player.abilities.append(kit.habilidad(tecnica_n4(),3))
	# Aplicar dos veces sobre la misma definición no duplica el atributo elegido.
	var bonos: Array=datos.player.get("permanentBonuses",[])
	for i in range(bonos.size()-1,-1,-1):
		if bonos[i].get("id","")=="atributo_guerrero_n4":bonos.remove_at(i)
	if nivel>=4 and not _atributo_n4.is_empty():bonos.append({"id":"atributo_guerrero_n4","attribute":_atributo_n4,"amount":1})
	datos.player["permanentBonuses"]=bonos
