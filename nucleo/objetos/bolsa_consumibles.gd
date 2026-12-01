class_name BolsaConsumibles
extends RefCounted
## El registro del origen permanece después de usar el objeto para impedir otra entrega.
signal cambiado
var catalogo: Dictionary[String, Consumible] = {}
var propiedad: Dictionary[String, int] = {}
var origenes_recogidos: Dictionary[String, bool] = {}

func _init() -> void:
	for archivo in DirAccess.get_files_at("res://objetos/consumibles"):
		if archivo.ends_with(".tres") or archivo.ends_with(".tres.remap"):
			var ficha := load("res://objetos/consumibles/"+archivo.trim_suffix(".remap")) as Consumible
			if ficha!=null and not ficha.id.is_empty():catalogo[ficha.id] = ficha

func cantidad(id: String) -> int:
	return propiedad.get(id,0)

func recogido(origen: String) -> bool:
	return origenes_recogidos.get(origen,false)

func reclamar(origen: String, id: String, unidades: int) -> bool:
	if origen.is_empty() or recogido(origen) or not puede_recibir(id,unidades):
		return false
	propiedad[id] = cantidad(id)+unidades
	origenes_recogidos[origen] = true
	cambiado.emit()
	return true

func consumir(id: String) -> bool:
	return retirar(id)

func puede_recibir(id: String, unidades: int) -> bool:
	return catalogo.has(id) and unidades>0 and unidades<=2147483647-cantidad(id)

func recibir(id: String, unidades := 1, notificar := true) -> bool:
	if not puede_recibir(id,unidades):return false
	propiedad[id] = cantidad(id)+unidades
	if notificar:cambiado.emit()
	return true

func retirar(id: String, unidades := 1, notificar := true) -> bool:
	if unidades<=0 or cantidad(id)<unidades:return false
	propiedad[id] -= unidades
	if propiedad[id]==0:propiedad.erase(id)
	if notificar:cambiado.emit()
	return true

func a_diccionario() -> Dictionary:
	return {"propiedad":propiedad.duplicate(),"origenes":origenes_recogidos.keys()}

func restaurar(datos: Dictionary) -> void:
	propiedad.clear()
	origenes_recogidos.clear()
	var objetos: Variant = datos.get("propiedad",{})
	if objetos is Dictionary:
		for id: Variant in objetos:
			var unidades: Variant = objetos[id]
			if id is String and catalogo.has(id) and (unidades is int or unidades is float) and is_finite(float(unidades)) and unidades>=1 and unidades<=2147483647 and unidades==int(unidades):
				propiedad[id] = int(unidades)
	var origenes: Variant = datos.get("origenes",[])
	if origenes is Array:
		for origen: Variant in origenes:
			if origen is String and not origen.is_empty():origenes_recogidos[origen] = true
	cambiado.emit()
