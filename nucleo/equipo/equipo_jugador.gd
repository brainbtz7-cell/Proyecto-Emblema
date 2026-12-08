class_name EquipoJugador
extends RefCounted
## La propiedad cuenta también las piezas equipadas: cambiar ranura no crea ni destruye objetos.
signal cambiado
const RANURAS := {"cabeza":"Cabeza", "torso":"Torso", "brazos":"Brazos", "cola":"Cola"}
var catalogo: Dictionary[String, PiezaArmadura] = {}
var propiedad: Dictionary = {"tutorial_piece":1}
var equipados: Dictionary = {"torso":"tutorial_piece"}
var origenes_recogidos: Dictionary[String, bool] = {}

func _init() -> void:
	for archivo in DirAccess.get_files_at("res://objetos/armaduras"):
		if archivo.ends_with(".tres") or archivo.ends_with(".tres.remap"):
			var pieza := load("res://objetos/armaduras/" + archivo.trim_suffix(".remap")) as PiezaArmadura
			if pieza != null and not pieza.id.is_empty() and RANURAS.has(pieza.ranura):
				catalogo[pieza.id] = pieza

func recibir(id: String, cantidad := 1, origen := "") -> bool:
	if not catalogo.has(id) or cantidad <= 0 or (not origen.is_empty() and recogido(origen)):
		return false
	propiedad[id] = int(propiedad.get(id, 0)) + cantidad
	if not origen.is_empty():origenes_recogidos[origen] = true
	cambiado.emit()
	return true

func recogido(origen: String) -> bool:
	return origenes_recogidos.get(origen,false)

func puede_equipar(id: String, nivel: int, clase := "Guerrero") -> bool:
	if not catalogo.has(id) or int(propiedad.get(id, 0)) <= 0:
		return false
	var pieza: PiezaArmadura = catalogo[id]
	return nivel >= pieza.nivel_minimo and (pieza.clases_permitidas.is_empty() or clase in pieza.clases_permitidas)

func equipar(id: String, nivel: int, clase := "Guerrero") -> bool:
	if not puede_equipar(id, nivel, clase):
		return false
	equipados[catalogo[id].ranura] = id
	cambiado.emit()
	return true

func retirar(ranura: String) -> void:
	if equipados.erase(ranura):
		cambiado.emit()

func defensa_total() -> int:
	var defensa := 0
	for id: String in equipados.values():
		defensa += catalogo[id].defensa
	return defensa

func para_combate() -> Array:
	var piezas: Array = []
	for ranura: String in RANURAS:
		if equipados.has(ranura):
			piezas.append(catalogo[equipados[ranura]].para_combate())
	return piezas

func a_diccionario() -> Dictionary:
	return {"propiedad":propiedad.duplicate(), "equipados":equipados.duplicate(), "origenes":origenes_recogidos.keys()}

func restaurar(datos: Dictionary, nivel: int, clase := "Guerrero") -> void:
	origenes_recogidos.clear()
	var origenes: Variant = datos.get("origenes",[])
	if origenes is Array:
		for origen: Variant in origenes:
			if origen is String and not origen.is_empty():origenes_recogidos[origen] = true
	# Las partidas anteriores reciben solamente la protección que ya tenían en el JSON.
	propiedad = {"tutorial_piece":1}
	equipados = {"torso":"tutorial_piece"}
	if datos.has("propiedad") and datos.propiedad is Dictionary:
		propiedad.clear()
		for id: Variant in datos.propiedad:
			var cantidad: Variant = datos.propiedad[id]
			if id is String and catalogo.has(id) and (cantidad is int or cantidad is float) and is_finite(float(cantidad)) and cantidad > 0:
				propiedad[id] = clampi(int(cantidad), 1, 9999)
		equipados.clear()
		var guardados: Variant = datos.get("equipados", {})
		if guardados is Dictionary:
			for ranura: Variant in guardados:
				var id: Variant = guardados[ranura]
				if ranura is String and id is String and puede_equipar(id, nivel, clase) and catalogo[id].ranura == ranura:
					equipados[ranura] = id
	cambiado.emit()
