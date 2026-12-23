extends Node
## Lleva la cuenta de los encargos: cuáles están en curso y cuánto se avanzó.
##
## Es un autoload: cualquier script puede usar Encargos.aceptar(...),
## Encargos.contar(...) o Encargos.entregar(...).

## Se emite cada vez que un encargo cambia de estado o de avance.
signal cambiado
signal hito(encargo: Encargo, estado: int)
## Se emite solo al habilitar ofertas mediante una entrega; continuar no repite el aviso.
signal nuevas_ofertas(encargos: Array[Encargo])
## Lista editable de regiones del recorrido actual.
@export var catalogo: CatalogoDeCadenas = preload("res://encargos/cadenas/catalogo_salbruma.tres")

enum Estado {
	BLOQUEADO = -1,  ## No cumple los requisitos; no se guarda como misión iniciada.
	DISPONIBLE = 0,  ## Sin aceptar y con requisitos satisfechos.
	ACTIVO,  ## Aceptado y sin cumplir.
	CUMPLIDO,  ## Objetivo logrado; falta volver a entregarlo.
	COMPLETADO,  ## Entregado.
}

var _consultas: Array[StringName] = []

var _estados: Dictionary[StringName, Estado] = {}
var _avances: Dictionary[StringName, int] = {}
var _elementos_contados: Dictionary[StringName, Dictionary] = {}
var _en_curso: Array[Encargo] = []
var _historial: Array[Encargo] = []


func estado_de(encargo: Encargo) -> Estado:
	var guardado: int = _estados.get(encargo.id, Estado.DISPONIBLE)
	if guardado >= Estado.ACTIVO:
		return guardado as Estado
	return Estado.DISPONIBLE if requisitos_cumplidos(encargo) else Estado.BLOQUEADO


func avance_de(encargo: Encargo) -> int:
	return _avances.get(encargo.id, 0)

## Consulta por identidad estable, sin confundir objetivo cumplido con encargo entregado.
func entregado(id: StringName) -> bool:
	return _estados.get(id,Estado.DISPONIBLE)==Estado.COMPLETADO


## Encargos aceptados que todavía no se entregaron.
func en_curso() -> Array[Encargo]:
	return _en_curso


## Encargos aceptados en esta partida, en orden de aceptación.
func historial() -> Array[Encargo]:
	return _historial


## Aceptado, cumplido o entregado; no confunde un bloqueo con haber empezado.
func iniciada(encargo: Encargo) -> bool:
	return _estados.get(encargo.id, Estado.DISPONIBLE) >= Estado.ACTIVO


func entregados_de(cadena: CadenaDeEncargos) -> int:
	var total := 0
	if cadena != null:
		for id in cadena.encargos:
			total += int(_estados.get(id, Estado.DISPONIBLE) == Estado.COMPLETADO)
	return total

func cadena_completa(cadena: CadenaDeEncargos) -> bool:
	return cadena != null and not cadena.encargos.is_empty() and entregados_de(cadena) == cadena.encargos.size()

## Sólo ofertas habilitadas: el diario no revela títulos futuros bloqueados.
func ofertas_de(cadena: CadenaDeEncargos) -> Array[Encargo]:
	var ofertas: Array[Encargo] = []
	if cadena == null:return ofertas
	for id in cadena.encargos:
		var ruta := "res://encargos/%s.tres" % id
		if ResourceLoader.exists(ruta):
			var encargo := load(ruta) as Encargo
			if encargo != null and puede_aceptar(encargo):ofertas.append(encargo)
	return ofertas

func ofertas_habilitadas() -> Array[Encargo]:
	var ofertas: Array[Encargo] = []
	for cadena in catalogo.cadenas:
		for encargo in ofertas_de(cadena):
			if not ofertas.has(encargo):ofertas.append(encargo)
	return ofertas

func cadena_de(encargo: Encargo) -> CadenaDeEncargos:
	for cadena in catalogo.cadenas:
		if cadena.encargos.has(encargo.id):return cadena
	return null


func requisitos_cumplidos(encargo: Encargo) -> bool:
	if encargo.encargo_del_hito!=&"" and _estados.get(encargo.encargo_del_hito,Estado.DISPONIBLE)!=Estado.COMPLETADO:
		var elementos: Dictionary = _elementos_contados.get(encargo.encargo_del_hito,{})
		if encargo.elemento_del_hito==&"" or not elementos.has(encargo.elemento_del_hito): return false
	for requisito in encargo.requisitos:
		if _estados.get(requisito, Estado.DISPONIBLE) != Estado.COMPLETADO:
			return false
	if encargo.cadena_previa != null:
		if encargo.cadena_previa.encargos.is_empty():
			return false
		for requisito in encargo.cadena_previa.encargos:
			if _estados.get(requisito, Estado.DISPONIBLE) != Estado.COMPLETADO:
				return false
	return true


func puede_aceptar(encargo: Encargo) -> bool:
	return estado_de(encargo) == Estado.DISPONIBLE


func aceptar(encargo: Encargo) -> void:
	if not puede_aceptar(encargo):
		return
	_consultas.erase(encargo.id)
	_estados[encargo.id] = Estado.ACTIVO
	_avances[encargo.id] = 0
	_en_curso.append(encargo)
	_historial.append(encargo)
	cambiado.emit()
	hito.emit(encargo, Estado.ACTIVO)


## Indica si algún encargo activo todavía necesita lo que cuenta esta clave.
## Sirve para los objetos de misión, que solo aparecen mientras hacen falta.
func hace_falta(clave: StringName) -> bool:
	for encargo in _en_curso:
		if encargo.clave_de_conteo == clave and estado_de(encargo) == Estado.ACTIVO:
			return true
	return false


## Indica si un punto de un encargo ya aportó al contador.
func contado(encargo: Encargo, elemento: StringName) -> bool:
	return _elementos_contados.has(encargo.id) and _elementos_contados[encargo.id].has(elemento)


## Suma uno a cada encargo activo que cuente esta clave. Si se indica un
## elemento, se cuenta una vez aunque se vuelva a cargar la escena.
func contar(clave: StringName, elemento: StringName = &"") -> void:
	var hubo_cambios := false
	var cumplidos: Array[Encargo] = []
	for encargo in _en_curso:
		if encargo.clave_de_conteo != clave or estado_de(encargo) != Estado.ACTIVO:
			continue
		if elemento != &"":
			if contado(encargo, elemento):
				continue
			var elementos: Dictionary = _elementos_contados.get_or_add(encargo.id, {})
			elementos[elemento] = true
		_avances[encargo.id] = avance_de(encargo) + 1
		if _avances[encargo.id] >= encargo.cantidad:
			_estados[encargo.id] = Estado.CUMPLIDO
			cumplidos.append(encargo)
		hubo_cambios = true
	if hubo_cambios:
		cambiado.emit()
	for encargo in cumplidos:
		hito.emit(encargo, Estado.CUMPLIDO)


func entregar(encargo: Encargo) -> void:
	if estado_de(encargo) != Estado.CUMPLIDO:
		return
	var anteriores := ofertas_habilitadas()
	_estados[encargo.id] = Estado.COMPLETADO
	_en_curso.erase(encargo)
	cambiado.emit()
	hito.emit(encargo, Estado.COMPLETADO)
	var nuevas: Array[Encargo] = []
	for oferta in ofertas_habilitadas():
		if not anteriores.has(oferta):nuevas.append(oferta)
	if not nuevas.is_empty():nuevas_ofertas.emit(nuevas)


## Estado público de los encargos, con recursos identificados por su ID.
func a_diccionario() -> Dictionary:
	var registros: Array[Dictionary] = []
	for encargo in _historial:
		var elementos: Dictionary = _elementos_contados.get(encargo.id, {})
		registros.append({"id": String(encargo.id), "estado": estado_de(encargo),
			"avance": avance_de(encargo), "elementos": elementos.keys()})
	return {"encargos": registros,"consultas":_consultas.duplicate()}


## Restaura solamente encargos conocidos; no carga recursos desde el archivo.
func desde_diccionario(datos: Dictionary) -> void:
	var recursos_conocidos: Dictionary[String, Encargo] = {}
	for archivo in DirAccess.get_files_at("res://encargos"):
		if archivo.ends_with(".tres") or archivo.ends_with(".tres.remap"):
			var ruta := "res://encargos/" + archivo.trim_suffix(".remap")
			var encargo := load(ruta) as Encargo
			if encargo:
				recursos_conocidos[String(encargo.id)] = encargo
	_consultas.clear()
	_estados.clear()
	_avances.clear()
	_elementos_contados.clear()
	_en_curso.clear()
	_historial.clear()
	var registros: Variant = datos.get("encargos", [])
	if registros is Array:
		for registro: Variant in registros:
			if not registro is Dictionary:
				continue
			var encargo: Encargo = recursos_conocidos.get(str(registro.get("id", "")))
			if encargo == null or _estados.has(encargo.id):
				continue
			var estado := clampi(int(registro.get("estado", 0)), Estado.DISPONIBLE, Estado.COMPLETADO)
			if estado == Estado.DISPONIBLE:
				continue
			var avance := clampi(int(registro.get("avance", 0)), 0, encargo.cantidad)
			if estado >= Estado.CUMPLIDO:
				avance = encargo.cantidad
			elif avance == encargo.cantidad:
				estado = Estado.CUMPLIDO
			_estados[encargo.id] = estado as Estado
			_avances[encargo.id] = avance
			var elementos: Variant = registro.get("elementos", [])
			if elementos is Array:
				var contados: Dictionary = {}
				for elemento: Variant in elementos:
					if elemento is String and not elemento.is_empty():
						contados[StringName(elemento)] = true
				_elementos_contados[encargo.id] = contados
			_historial.append(encargo)
			if estado != Estado.COMPLETADO:
				_en_curso.append(encargo)
	var consultas: Variant = datos.get("consultas",[])
	if consultas is Array:
		for id: Variant in consultas:
			var encargo: Encargo = recursos_conocidos.get(str(id))
			if encargo!=null and puede_aceptar(encargo) and not encargo.contacto_previo.is_empty() and not _consultas.has(encargo.id):_consultas.append(encargo.id)
	cambiado.emit()

func solicitar_contacto(encargo: Encargo) -> bool:
	if not puede_aceptar(encargo) or encargo.contacto_previo.is_empty() or encargo.inicio_en_evento:return false
	if not _consultas.has(encargo.id):
		_consultas.append(encargo.id)
		cambiado.emit()
	return true

func consulta_pendiente(encargo: Encargo) -> bool:
	return _consultas.has(encargo.id) and puede_aceptar(encargo)

## No confunde el objetivo (lo que contamos) con la próxima acción narrativa.
func siguiente_paso(encargo: Encargo) -> String:
	if consulta_pendiente(encargo):return "Hablá con %s."%encargo.contacto_previo
	if estado_de(encargo)==Estado.CUMPLIDO:return encargo.texto_de_entrega()
	return encargo.indicacion_para(avance_de(encargo))

func region_de(encargo: Encargo) -> String:
	if encargo.de_la_voz:return preload("res://nucleo/conocimiento_de_la_voz.gd").nombre_visible()
	var cadena := cadena_de(encargo)
	return cadena.nombre if cadena!=null else "Salbruma"

## En el HUD alcanza la acción inmediata; el diario conserva la explicación completa.
func siguiente_paso_hud(encargo: Encargo) -> String:
	var texto := siguiente_paso(encargo)
	var frases := texto.split(". ")
	return frases[0]+"." if frases.size()>1 else texto
