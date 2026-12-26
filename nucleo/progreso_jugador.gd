class_name ProgresoJugador
extends RefCounted
## Una barra de 100 puntos porcentuales. El excedente y las cacerías se guardan.
signal cambiado
var reglas: ReglasExperiencia = preload("res://nucleo/reglas_experiencia.tres")
var nivel := 2
var porcentaje := 0.0
var ultimo_aviso := ""
var victorias: Dictionary = {}
var hitos_unicos: Dictionary = {}

func sumar(cantidad: float, motivo: String) -> float:
	if not is_finite(cantidad) or cantidad <= 0 or nivel >= reglas.nivel_maximo:
		return 0.0
	porcentaje += cantidad
	while porcentaje >= 100.0 and nivel < reglas.nivel_maximo:
		porcentaje -= 100.0
		nivel += 1
	if nivel >= reglas.nivel_maximo:
		porcentaje = 0.0
	ultimo_aviso = "%s · +%s %% EXP" % [motivo, String.num(cantidad, 10)]
	cambiado.emit()
	return cantidad

func por_combate(nivel_rival: int, repetible: bool, anomalo: bool, clave: String, incluido_en_hito := false) -> float:
	var repetido: bool = victorias.has(clave)
	victorias[clave] = true
	if incluido_en_hito:
		cambiado.emit()
		return 0.0
	var cantidad := reglas.combate * pow(reglas.reduccion_por_nivel, maxi(0, nivel - nivel_rival))
	if repetible or repetido:
		cantidad *= reglas.repeticion
	if anomalo:
		cantidad *= reglas.anomalo
	return sumar(cantidad, "Victoria")

func por_hito_unico(clave: String,cantidad: float,motivo: String) -> float:
	if clave.is_empty() or hitos_unicos.has(clave) or not is_finite(cantidad) or cantidad<=0:return 0.0
	hitos_unicos[clave]=cantidad
	return sumar(cantidad,motivo)

func por_encargo(nivel_objetivo: int, titulo: String, peso := 1.0) -> float:
	return sumar((reglas.encargo_atrasado if nivel >= nivel_objetivo else reglas.encargo_vigente)*maxf(0,peso), titulo)

func a_diccionario() -> Dictionary:
	var datos: Dictionary={"nivel":nivel, "porcentaje":porcentaje, "victorias":victorias.duplicate()}
	if not hitos_unicos.is_empty():datos["hitos_unicos"]=hitos_unicos.duplicate()
	return datos

func restaurar(datos: Dictionary, nivel_anterior := 2) -> void:
	nivel = clampi(int(datos.get("nivel", nivel_anterior)), 1, reglas.nivel_maximo)
	var valor: Variant = datos.get("porcentaje", 0.0)
	porcentaje = clampf(float(valor), 0.0, 99.999999999) if (valor is float or valor is int) and is_finite(float(valor)) else 0.0
	if nivel == reglas.nivel_maximo:
		porcentaje = 0.0
	victorias.clear()
	var registro: Variant = datos.get("victorias", {})
	if registro is Dictionary:
		for clave: Variant in registro:
			if clave is String and registro[clave] == true:
				victorias[clave] = true
	hitos_unicos.clear()
	var premios: Variant=datos.get("hitos_unicos",{})
	if premios is Dictionary:
		for clave: Variant in premios:
			var cantidad: Variant=premios[clave]
			if clave is String and (cantidad is float or cantidad is int) and is_finite(float(cantidad)) and float(cantidad)>0:hitos_unicos[clave]=float(cantidad)
	ultimo_aviso = ""
	cambiado.emit()
