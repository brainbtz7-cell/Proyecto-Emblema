class_name CaceriasDelExplorador
extends RefCounted
## Progreso de clase separado de los encargos regionales; no otorga EXP adicional.
signal cambiado
signal vinculo_obtenido
const ESPECIES := {"uscita":"Uscita","escarion":"Escarión","krabchio":"Krabchio","desgarracarnes":"Desgarracarnes"}
var kit: KitDomador=preload("res://nucleo/combate/kit_domador_prueba.tres")
var avistadas: Array[String]=[]
var objetivos_vencidos: Array[String]=[]
var vinculo: bool:
	get:return str(kit.clave_primera_caceria) in objetivos_vencidos

static func identificar(nombre: String) -> String:
	var base := nombre.trim_suffix(" Anómalo").trim_suffix(" especial").strip_edges()
	for id: String in ESPECIES:
		if base.nocasecmp_to(ESPECIES[id])==0:return id
	return ""

func avistar(id: String) -> bool:
	if not ESPECIES.has(id) or id in avistadas:return false
	avistadas.append(id)
	cambiado.emit()
	return true

func disponible(nivel: int) -> bool:
	return nivel>=kit.nivel_primera_caceria and "uscita" in avistadas

## El presentador llama una vez por victoria confirmada, con su protección contra duplicados.
func registrar_victoria(id: String,nivel: int,objetivo := "") -> bool:
	# Un ejemplar especial, según la corrección del creador; las bajas comunes no progresan.
	if id!="uscita" or objetivo!=str(kit.clave_primera_caceria) or vinculo or not disponible(nivel):return false
	objetivos_vencidos.append(objetivo)
	cambiado.emit()
	vinculo_obtenido.emit()
	return true

func resumen(nivel: int) -> String:
	if vinculo:return "Rastros de Salbruma · Completada\nVínculo de Persecución aprendido."
	if not "uscita" in avistadas:return "Rastros de Salbruma · Encontrá Uscita en los Bajíos."
	if nivel<kit.nivel_primera_caceria:return "Rastros de Salbruma · Se habilita en nivel %d."%kit.nivel_primera_caceria
	return "Rastros de Salbruma · Derrotá al Uscita especial (0/1).\n%s\nPremio: Vínculo de Persecución. No requiere entrega."%kit.lugar_primera_caceria

func a_diccionario() -> Dictionary:
	return {"version":2,"avistadas":avistadas.duplicate(),"objetivos_vencidos":objetivos_vencidos.duplicate()}

func restaurar(datos: Dictionary) -> void:
	avistadas.clear()
	var vistas: Variant=datos.get("avistadas",[])
	if vistas is Array:
		for id: Variant in vistas:
			if id is String and ESPECIES.has(id) and not id in avistadas:avistadas.append(id)
	objetivos_vencidos.clear()
	var vencidos: Variant=datos.get("objetivos_vencidos",[])
	if vencidos is Array and "uscita" in avistadas:
		if str(kit.clave_primera_caceria) in vencidos:objetivos_vencidos.append(str(kit.clave_primera_caceria))
	cambiado.emit()
