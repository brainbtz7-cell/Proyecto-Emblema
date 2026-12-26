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
		"derrota_marcado":
			if origen.paso!="cueva" or not origen.hitos.has("encargo_antico"):return false
			origen.registrar_hito(accion);return origen.completar("cueva")
		"salvacion_marca":
			if origen.paso!="salvacion" or not origen.hitos.has("derrota_marcado"):return false
			origen.registrar_hito(accion);return origen.completar("salvacion")
		"segunda_vision":return origen.completar("segunda_vision")
		"coliseo":return origen.completar("coliseo") if puede_duelo(2) else false
	return false
func destino_actual() -> String:
	if origen.paso=="segunda_vision":return "vision"
	if origen.paso=="mision_antico":return "antico"
	if origen.paso=="cueva":return "cueva"
	if origen.paso in ["salvacion","posada"]:return origen.paso
	if origen.paso=="coliseo":return "veterano"
	if not origen.hitos.has("encargo_forja"):return "forjador"
	if not origen.hitos.has("duelo_0"):return "aspirante_0"
	if not origen.hitos.has("duelo_1"):return "aspirante_1"
	return "forjar"
## El puente de prueba no completa ninguna fase narrativa.
func permite_salida_provisional() -> bool:
	if not origen.iniciado or not origen.hitos.has("encargo_antico"):return false
	return origen.paso=="cueva" or (origen.paso=="posada" and origen.hitos.has_all(["derrota_marcado","salvacion_marca"]))
func objetivo() -> String:
	match destino_actual():
		"salvacion":return "La Marca resplandece. La salvación está en curso."
		"posada":return "Despertaste en la posada. Acercate a la puerta y pulsá E para continuar a Salbruma (prueba). La denuncia de Antico y la huida siguen pendientes."
		"vision":return "Escuchá el nuevo llamado desde la cueva."
		"antico":return ajustes_antico.objetivo_consejero
		"cueva":return ajustes_antico.objetivo_patrulla+"\n"+ajustes_antico.aviso_continuacion
		"veterano":return "Presentate en el coliseo y superá la prueba del veterano."
		"forjador":return "Entrá en la forja y hablá con el forjador."
		"aspirante_0":return "Completá el primer duelo de instrucción."
		"aspirante_1":return "Completá el segundo duelo de instrucción."
	return "Regresá al forjador con los dos materiales de práctica."
