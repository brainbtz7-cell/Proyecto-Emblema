class_name EstiloDelClerigo
extends EstiloDelGuerrero
## Elecciones, vida y persistencia comunes a las dos variantes del Clérigo.
var kit: KitDeClerigo = preload("res://nucleo/combate/kit_muro_prueba.tres")
var elecciones: Dictionary = {}
var pasiva := ""
var atributo_nivel_4 := ""

func _init(variante := "muro") -> void:
	_estilo = "asedio" if variante=="asedio" else "muro"
	if _estilo=="asedio":kit=load("res://nucleo/combate/kit_asedio_prueba.tres")
	_arma = kit.arma().id

func nombre_clase() -> String: return "Clérigo"
func nombre_estilo() -> String: return kit.nombre_variante()
func armas_del_estilo() -> Dictionary: return {_arma:_estilo}
func nombre_de_arma(_id: String) -> String: return kit.arma().displayName
func nombre_de_rol(_id: String) -> String: return nombre_estilo()
func nombre_tecnica(id: String) -> String: return str(kit.nombres().get(id,"Pendiente de elegir"))
func salud_maxima(nivel: int) -> int: return kit.vida_inicial + kit.vida_por_nivel * (nivel-1)
func posturas_disponibles(_nivel: int) -> Array[String]: return []
func postura_equipada(_nivel: int) -> String: return ""
func equipar_postura(_id: String, _nivel: int) -> bool: return false
func admite(id: String) -> bool: return id == _arma
func equipar(id: String) -> bool: return admite(id)
func aprendido(id: String) -> bool: return id == _estilo
func entrenar(_id: String) -> bool: return false
func tecnica_confirmada(id: String) -> bool: return id == _estilo and elecciones.has("2")
func tecnica_de(_id: String) -> String: return str(elecciones.get("2",""))
func motivo_bloqueo(id: String) -> String: return "" if admite(id) else "Arma incompatible con la clase Clérigo."
func pasiva_elegida() -> String: return pasiva
func elegir_tecnica(id: String) -> bool: return elegir_activa(id,2,2)

func elegir_activa(id: String, hito: int, nivel: int) -> bool:
	if nivel < hito or not kit.activas().has(hito) or not id in kit.activas()[hito] or elecciones.has(str(hito)):return false
	elecciones[str(hito)] = id
	return true

func elegir_pasiva(id: String, nivel: int) -> bool:
	if nivel < 3 or not pasiva.is_empty() or not id in kit.pasivas():return false
	pasiva = id
	return true

func elegir_atributo(id: String, nivel: int) -> bool:
	if nivel < 4 or not atributo_nivel_4.is_empty() or not kit.atributos.has(id):return false
	atributo_nivel_4 = id
	return true

func a_diccionario() -> Dictionary:
	return {"clase":clase,"estilo":_estilo,"arma":_arma,"activas":elecciones.duplicate(),"pasiva":pasiva,"atributo_nivel_4":atributo_nivel_4}

func restaurar(datos: Dictionary) -> void:
	elecciones.clear()
	pasiva = ""
	atributo_nivel_4 = ""
	if datos.get("clase","") != clase:return
	var activas: Variant = datos.get("activas",{})
	if activas is Dictionary:
		for hito: int in kit.activas():
			var id := str(activas.get(str(hito),""))
			elegir_activa(id,hito,hito)
	elegir_pasiva(str(datos.get("pasiva","")),3)
	elegir_atributo(str(datos.get("atributo_nivel_4","")),4)

func aplicar_al_duelo(datos: Dictionary, nivel := 2) -> void:
	datos.player["class"] = clase
	datos.player.variant = nombre_estilo()
	datos.player.level = nivel
	datos.player.hpMax = salud_maxima(nivel)
	datos.player.hpInitial = mini(int(datos.player.hpInitial),int(datos.player.hpMax))
	datos.player.attributes = kit.atributos.duplicate()
	if nivel >= 4 and not atributo_nivel_4.is_empty():datos.player.attributes[atributo_nivel_4] += 1
	datos.player.offensiveAttribute = kit.atributo_ofensivo()
	datos.player.weapon = kit.arma()
	datos.player["defensa_escudo"] = kit.defensa_escudo
	datos.player["postura"] = ""
	datos.player.passives = [{"id":pasiva,"label":kit.nombres()[pasiva],"descripcion":kit.descripcion(pasiva)}] if nivel >= 3 and not pasiva.is_empty() else []
	datos.player.abilities = [kit.habilidad(kit.insignia(),1)]
	for hito: int in kit.activas():
		if nivel >= hito and elecciones.has(str(hito)):
			datos.player.abilities.append(kit.habilidad(elecciones[str(hito)],2 if hito==2 else 3))
