extends RefCounted
## Premios ligados a hitos confirmados, no a cada ataque, diálogo o reintento.
static func aplicar(jugador: Node,accion: String,reglas: Resource) -> void:
	var progreso: Variant=jugador.get("progreso")
	if progreso==null or not progreso.has_method("por_hito_unico") or not reglas.experiencia.has(accion):return
	progreso.por_hito_unico("origen:kharzun:"+accion,reglas.experiencia[accion],"Prólogo de Kharzun")
static func llegada(datos: Dictionary) -> Dictionary:
	var reglas: Resource=preload("res://mundo/kharzun/vida/ajustes.tres")
	var salida:=datos.duplicate(true);var nivel:=maxi(1,int(salida.get("nivel",1)))
	var progreso:=ProgresoJugador.new();var previo: Variant=salida.get("progreso",{})
	progreso.restaurar(previo if previo is Dictionary else {},nivel)
	if nivel>=2 or progreso.nivel>=2:return salida
	# También corrige una llegada vieja N1 sin repetir premios de una partida N2 o superior.
	if progreso.nivel<2:
		var clave:="origen:kharzun:huida_kharzun"
		if progreso.hitos_unicos.has(clave):clave="origen:kharzun:correccion_llegada_v2"
		progreso.por_hito_unico(clave,maxf(float(reglas.experiencia.get("huida_kharzun",20)),100.0-progreso.porcentaje),"Llegada a Salbruma")
	salida["nivel"]=maxi(2,progreso.nivel);salida["progreso"]=progreso.a_diccionario()
	var estilo: Variant=salida.get("equipo_guerrero",{})
	if estilo is Dictionary and estilo.get("clase")=="Explorador" and estilo.get("estilo")=="domador":
		var cacerias: Dictionary=estilo.get("cacerias",{});var vencidos: Array=cacerias.get("objetivos_vencidos",[])
		salida["whiskerwolf_reclutado"]=false
		if "uscita_especial_bajios" in vencidos:salida["whiskerwolf_reclutado"]=true
	return salida
