class_name LlavesJugador
extends RefCounted
## Las llaves son únicas y se conservan al usarlas; no se apilan ni otorgan varias veces.
signal cambiado
var catalogo: Dictionary[String, Llave] = {}
var propiedad: Dictionary[String, bool] = {}

func _init() -> void:
	for archivo in DirAccess.get_files_at("res://objetos/llaves"):
		if archivo.ends_with(".tres") or archivo.ends_with(".tres.remap"):
			var ficha := load("res://objetos/llaves/"+archivo.trim_suffix(".remap")) as Llave
			if ficha!=null and not ficha.id.is_empty():catalogo[ficha.id] = ficha

func tiene(id: String) -> bool:
	return propiedad.get(id,false)

func recibir(id: String) -> bool:
	if not catalogo.has(id) or tiene(id):return false
	propiedad[id] = true
	cambiado.emit()
	return true

func a_diccionario() -> Array:
	return propiedad.keys()

func restaurar(datos: Array) -> void:
	propiedad.clear()
	for id: Variant in datos:
		if id is String and catalogo.has(id):propiedad[id] = true
	cambiado.emit()
