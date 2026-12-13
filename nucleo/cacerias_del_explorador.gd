class_name CaceriasDelExplorador
extends RefCounted
## Progreso de clase separado de los encargos regionales; no otorga EXP adicional.
signal cambiado
signal vinculo_obtenido
signal recompensa_obtenida(id: String)
const ESPECIES := {"uscita":"Uscita","escarion":"Escarión","krabchio":"Krabchio","desgarracarnes":"Desgarracarnes"}
var kit: Resource=preload("res://nucleo/combate/kit_domador_prueba.tres")
var avistadas: Array[String]=[]
var objetivos_vencidos: Array[String]=[]
var vinculo: bool:
	get:return kit.recompensa_inicial=="vinculo_persecucion" and str(kit.clave_primera_caceria) in objetivos_vencidos

func _init(configuracion: Resource = null) -> void:
	if configuracion!=null:kit=configuracion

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
	return habilitada(str(kit.clave_primera_caceria),nivel)

func definicion(clave: String) -> Resource:
	for ficha: Resource in kit.definiciones_de_caceria:
		if str(ficha.clave)==clave:return ficha
	return null

func completada(clave: String) -> bool:return clave in objetivos_vencidos

func habilitada(clave: String,nivel: int) -> bool:
	var ficha := definicion(clave)
	return ficha!=null and nivel>=int(ficha.nivel_minimo) and str(ficha.especie) in avistadas and (ficha.requisito==&"" or completada(str(ficha.requisito)))

func pendiente(clave: String,nivel: int) -> bool:return habilitada(clave,nivel) and not completada(clave)

func recompensas_aprendidas(nivel: int) -> Array[String]:
	var ordenes: Array[String]=[]
	for ficha: Resource in kit.definiciones_de_caceria:
		var clave: String=str(ficha.clave)
		if completada(clave) and habilitada(clave,nivel):ordenes.append(str(ficha.recompensa))
	return ordenes

func ordenes_aprendidas(nivel: int) -> Array[String]:
	var ordenes: Array[String]=[]
	for id: String in recompensas_aprendidas(nivel):
		if id.begins_with("orden_"):ordenes.append(id)
	return ordenes

## El presentador llama una vez por victoria confirmada, con su protección contra duplicados.
func registrar_victoria(id: String,nivel: int,objetivo := "") -> bool:
	# Un ejemplar especial, según la corrección del creador; las bajas comunes no progresan.
	var ficha := definicion(objetivo)
	if ficha==null or str(ficha.especie)!=id or not pendiente(objetivo,nivel):return false
	objetivos_vencidos.append(objetivo)
	cambiado.emit()
	if str(ficha.recompensa)=="vinculo_persecucion":vinculo_obtenido.emit()
	recompensa_obtenida.emit(str(ficha.recompensa))
	return true

func resumen(nivel: int) -> String:
	var lineas := PackedStringArray()
	for ficha: Resource in kit.definiciones_de_caceria:
		if str(ficha.especie) in avistadas or ficha.clave==kit.clave_primera_caceria:lineas.append(resumen_de(ficha,nivel))
	return "\n\n".join(lineas)

func resumen_de(ficha: Resource,nivel: int) -> String:
	var recompensa: String=str(kit.nombres().get(str(ficha.recompensa),ficha.recompensa))
	if completada(str(ficha.clave)):return "%s · Completada\nRecompensa aprendida: %s."%[ficha.titulo,recompensa]
	if not str(ficha.especie) in avistadas:return "%s · Encontrá %s."%[ficha.titulo,ESPECIES[ficha.especie]]
	if nivel<int(ficha.nivel_minimo):return "%s · Se habilita en nivel %d."%[ficha.titulo,ficha.nivel_minimo]
	if ficha.requisito!=&"" and not completada(str(ficha.requisito)):return "%s · Primero completá %s."%[ficha.titulo,definicion(str(ficha.requisito)).titulo]
	return "%s · Derrotá al %s especial (0/1).\n%s\nPremio: %s. No requiere entrega."%[ficha.titulo,ESPECIES[ficha.especie],ficha.lugar,recompensa]

func a_diccionario() -> Dictionary:
	return {"version":4,"variante":kit.nombre_variante(),"avistadas":avistadas.duplicate(),"objetivos_vencidos":objetivos_vencidos.duplicate()}

func restaurar(datos: Dictionary) -> void:
	avistadas.clear()
	objetivos_vencidos.clear()
	# Solo existía Domador antes de v4; no convertir sus recibos en premios de otra variante.
	if datos.get("variante","Domador de bestias")!=kit.nombre_variante():
		cambiado.emit()
		return
	var vistas: Variant=datos.get("avistadas",[])
	if vistas is Array:
		for id: Variant in vistas:
			if id is String and ESPECIES.has(id) and not id in avistadas:avistadas.append(id)
	objetivos_vencidos.clear()
	var vencidos: Variant=datos.get("objetivos_vencidos",[])
	if vencidos is Array:
		# Resolver requisitos sin depender del orden editable de las fichas.
		for paso in kit.definiciones_de_caceria.size():
			var antes := objetivos_vencidos.size()
			for ficha: Resource in kit.definiciones_de_caceria:
				var clave: String=str(ficha.clave)
				if not completada(clave) and clave in vencidos and str(ficha.especie) in avistadas and (ficha.requisito==&"" or completada(str(ficha.requisito))):objetivos_vencidos.append(clave)
			if antes==objetivos_vencidos.size():break
	cambiado.emit()
