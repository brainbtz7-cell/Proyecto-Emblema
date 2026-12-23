extends RefCounted
## Orden de Maestro v66 §9.2. Los hitos concretos se definen en las escenas, no aquí.
const PASOS: PackedStringArray = ["armamento", "coliseo", "segunda_vision", "mision_antico", "cueva", "salvacion", "posada", "huida", "completado"]
const VERSION := 1
var iniciado := false
var paso := "armamento"
var hitos: Dictionary[String, bool] = {}

func iniciar() -> void:
	iniciado = true

func activo() -> bool:
	return iniciado and paso != "completado"

## Recibir dos veces la misma señal nunca permite saltar la siguiente escena.
func completar(esperado: String) -> bool:
	if not activo() or paso != esperado:return false
	paso = PASOS[PASOS.find(paso) + 1]
	return true

func registrar_hito(identificador: String) -> bool:
	if not activo() or identificador.is_empty() or hitos.has(identificador):return false
	hitos[identificador] = true
	return true

func a_diccionario() -> Dictionary:
	return {"version":VERSION,"iniciado":iniciado,"paso":paso,"hitos":hitos.duplicate()}

## Un campo ausente representa una partida anterior: no se inicia el prólogo al cargarla.
func desde_diccionario(datos: Dictionary) -> bool:
	if datos.is_empty():
		iniciado = false;paso = "armamento";hitos.clear();return true
	if datos.get("version") != VERSION or not datos.get("iniciado") is bool:return false
	if not datos.get("paso") is String or not PASOS.has(datos.paso):return false
	if not datos.get("hitos") is Dictionary:return false
	var recuperados: Dictionary[String, bool] = {}
	for clave: Variant in datos.hitos:
		if not clave is String or clave.is_empty() or datos.hitos[clave] != true:return false
		recuperados[clave] = true
	# La validación termina antes de sustituir un punto de recuperación válido.
	iniciado = datos.iniciado;paso = datos.paso;hitos = recuperados
	return true
