class_name EstiloDelClerigo
extends EstiloDelGuerrero
## Primera variante integrada. Asedio se incorporará conservando la clase Clérigo.
var kit: KitMuro = preload("res://nucleo/combate/kit_muro_prueba.tres")
var elecciones: Dictionary = {}
var pasiva := ""
var atributo_nivel_4 := ""

func _init() -> void:
	_estilo = "muro"
	_arma = "mace_shield"

func nombre_clase() -> String: return "Clérigo"
func nombre_estilo() -> String: return "Muro"
func armas_del_estilo() -> Dictionary: return {"mace_shield":"muro"}
func nombre_de_arma(_id: String) -> String: return "Maza y escudo grande"
func nombre_de_rol(_id: String) -> String: return "Muro"
func nombre_tecnica(id: String) -> String: return str(KitMuro.NOMBRES.get(id,"Pendiente de elegir"))
func salud_maxima(nivel: int) -> int: return kit.vida_inicial + kit.vida_por_nivel * (nivel-1)
func posturas_disponibles(_nivel: int) -> Array[String]: return []
func postura_equipada(_nivel: int) -> String: return ""
func equipar_postura(_id: String, _nivel: int) -> bool: return false
func admite(id: String) -> bool: return id == _arma
func equipar(id: String) -> bool: return admite(id)
func aprendido(id: String) -> bool: return id == "muro"
func entrenar(_id: String) -> bool: return false
func tecnica_confirmada(id: String) -> bool: return id == "muro" and elecciones.has("2")
func tecnica_de(_id: String) -> String: return str(elecciones.get("2",""))
func motivo_bloqueo(id: String) -> String: return "" if admite(id) else "Arma incompatible con la clase Clérigo."
func pasiva_elegida() -> String: return pasiva
func elegir_tecnica(id: String) -> bool: return elegir_activa(id,2,2)

func elegir_activa(id: String, hito: int, nivel: int) -> bool:
	if nivel < hito or not KitMuro.ACTIVAS.has(hito) or not id in KitMuro.ACTIVAS[hito] or elecciones.has(str(hito)):return false
	elecciones[str(hito)] = id
	return true

func elegir_pasiva(id: String, nivel: int) -> bool:
	if nivel < 3 or not pasiva.is_empty() or not id in KitMuro.PASIVAS:return false
	pasiva = id
	return true

func elegir_atributo(id: String, nivel: int) -> bool:
	if nivel < 4 or not atributo_nivel_4.is_empty() or not kit.atributos.has(id):return false
	atributo_nivel_4 = id
	return true

func a_diccionario() -> Dictionary:
	return {"clase":clase,"estilo":"muro","arma":_arma,"activas":elecciones.duplicate(),"pasiva":pasiva,"atributo_nivel_4":atributo_nivel_4}

func restaurar(datos: Dictionary) -> void:
	elecciones.clear()
	pasiva = ""
	atributo_nivel_4 = ""
	if datos.get("clase","") != clase:return
	var activas: Variant = datos.get("activas",{})
	if activas is Dictionary:
		for hito: int in KitMuro.ACTIVAS:
			var id := str(activas.get(str(hito),""))
			elegir_activa(id,hito,hito)
	elegir_pasiva(str(datos.get("pasiva","")),3)
	elegir_atributo(str(datos.get("atributo_nivel_4","")),4)

func aplicar_al_duelo(datos: Dictionary, nivel := 2) -> void:
	datos.player["class"] = clase
	datos.player.variant = "Muro"
	datos.player.level = nivel
	datos.player.hpMax = salud_maxima(nivel)
	datos.player.hpInitial = mini(int(datos.player.hpInitial),int(datos.player.hpMax))
	datos.player.attributes = kit.atributos.duplicate()
	if nivel >= 4 and not atributo_nivel_4.is_empty():datos.player.attributes[atributo_nivel_4] += 1
	datos.player.offensiveAttribute = "fuerza"
	datos.player.weapon = {"id":_arma,"displayName":nombre_de_arma(_arma),"hands":1,"accuracy":kit.precision_maza,
		"damageDice":{"count":1,"sides":kit.caras_maza},"flatDamage":kit.dano_fijo_maza}
	datos.player["defensa_escudo"] = kit.defensa_escudo
	datos.player["postura"] = ""
	datos.player.passives = [{"id":pasiva,"label":KitMuro.NOMBRES[pasiva],"descripcion":kit.descripcion(pasiva)}] if nivel >= 3 and not pasiva.is_empty() else []
	datos.player.abilities = [kit.habilidad("represalia",1)]
	for hito: int in KitMuro.ACTIVAS:
		if nivel >= hito and elecciones.has(str(hito)):
			datos.player.abilities.append(kit.habilidad(elecciones[str(hito)],2 if hito==2 else 3))
