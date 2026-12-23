extends Node
signal cambiado
const PROGRESO = preload("res://mundo/kharzun/progreso_del_origen.gd")
var origen := PROGRESO.new()
var ajustes_antico: Resource = preload("res://mundo/kharzun/ajustes_antico.tres")
func _ready() -> void:
	add_to_group("persistentes");origen.iniciar()
func a_diccionario() -> Dictionary:return origen.a_diccionario()
func desde_diccionario(datos: Dictionary) -> void:
	var candidato := PROGRESO.new()
	if candidato.desde_diccionario(datos) and candidato.iniciado:
		origen=candidato;cambiado.emit()
func puede_duelo(indice: int) -> bool:
	if indice==2:return origen.paso=="coliseo" and origen.hitos.has("arma_forjada")
	return indice in [0,1] and origen.paso=="armamento" and origen.hitos.has("encargo_forja") and not origen.hitos.has("duelo_"+str(indice)) and (indice==0 or origen.hitos.has("duelo_0"))
func aplicar(accion: String) -> bool:
	match accion:
		"encargo_forja":return origen.registrar_hito(accion)
		"duelo_0","duelo_1":return origen.registrar_hito(accion) if puede_duelo(int(accion.right(1))) else false
		"forjar":
			if origen.paso!="armamento" or not origen.hitos.has_all(["duelo_0","duelo_1"]):return false
			origen.registrar_hito("arma_forjada");return origen.completar("armamento")
		"marca_reconocida":
			return origen.registrar_hito(accion) if origen.paso=="mision_antico" else false
		"encargo_antico":
			if origen.paso!="mision_antico" or not origen.hitos.has("marca_reconocida"):return false
			origen.registrar_hito(accion);return origen.completar("mision_antico")
		"segunda_vision":return origen.completar("segunda_vision")
		"coliseo":return origen.completar("coliseo") if puede_duelo(2) else false
	return false
func objetivo() -> String:
	if origen.paso=="segunda_vision":return "Escuchá el nuevo llamado desde la cueva."
	if origen.paso=="mision_antico":return ajustes_antico.objetivo_consejero
	if origen.paso=="cueva":return ajustes_antico.objetivo_patrulla+"\n"+ajustes_antico.aviso_continuacion
	if origen.paso=="coliseo":return "Presentate en el coliseo y superá la prueba del veterano."
	if not origen.hitos.has("encargo_forja"):return "Entrá en la forja y hablá con el forjador."
	if not origen.hitos.has("duelo_0"):return "Completá el primer duelo de instrucción."
	if not origen.hitos.has("duelo_1"):return "Completá el segundo duelo de instrucción."
	return "Regresá al forjador con los dos materiales de práctica."
