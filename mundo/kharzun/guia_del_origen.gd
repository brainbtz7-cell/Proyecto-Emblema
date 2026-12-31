extends RefCounted
## La ubicación adapta el mismo objetivo del origen, sin adelantar un destino no construido.
static func destino(estado: Node,p: Vector3,en_habitacion: bool,en_forja: bool,antico: Vector3,entrada_cueva:=Vector3(30,0,-53),forjador:=Vector3(2.8,-100,-3.8)) -> Dictionary:
	if en_habitacion:
		var relato: Node=estado.get_parent().get("continuacion") if estado.get_parent()!=null else null
		if is_instance_valid(relato) and relato.requiere_intervencion():return {"posicion":Vector2(relato.ajustes.posicion_veterano.x,relato.ajustes.posicion_veterano.z),"nombre":"Veterano de Guerra" if not estado.origen.hitos.has("veterano_aviso") else "Continuar la historia"}
		return {"posicion":Vector2(0,4.5),"nombre":"Salida / Salbruma (prueba)" if estado.origen.paso=="posada" else "Salida"}
	var id: String=estado.destino_actual()
	if en_forja:
		return {"posicion":Vector2(forjador.x,forjador.z),"nombre":"Forjador"} if id in ["forjador","forjar"] else {"posicion":Vector2(0,4.5),"nombre":"Salida"}
	match id:
		"forjador","forjar":return {"posicion":Vector2(-45,39),"nombre":"Forja"}
		"aspirante_0","aspirante_1":
			var primero:=id=="aspirante_0"
			var centro:=Vector2(-4 if primero else 13,13)
			var entrada:=centro+Vector2(0,4.9)
			var lugar:=Vector2(p.x,p.z)
			var dentro:=lugar.distance_to(centro)<4.8 or lugar.distance_to(entrada)<1.35
			return {"posicion":centro if dentro else entrada,"nombre":("Primer aspirante" if primero else "Segundo aspirante") if dentro else ("Entrada a la primera prueba" if primero else "Entrada a la segunda prueba")}
		"veterano","vision":
			if Vector2(p.x,p.z).distance_to(Vector2(64,18))>11:return {"posicion":Vector2(46,18),"nombre":"Entrada al coliseo"}
			return {"posicion":Vector2(64,18),"nombre":"Veterano" if id=="veterano" else "Visión"}
		"cueva":return {"posicion":Vector2(entrada_cueva.x,entrada_cueva.z),"nombre":"Cueva prohibida"}
		"posada":return {"posicion":Vector2(-72,13.5),"nombre":"Posada"}
		"antico":return {"posicion":Vector2(antico.x,antico.z),"nombre":"Antico"}
	return {}
