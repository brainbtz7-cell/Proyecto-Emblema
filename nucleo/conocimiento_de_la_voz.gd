extends RefCounted
## El identificador interno permanece estable; el jugador conoce el nombre por el Bardo.
static func conocida() -> bool:
	var arbol:=Engine.get_main_loop() as SceneTree
	var guardado:=arbol.root.get_node_or_null("Guardado") if arbol!=null else null
	return guardado!=null and bool(guardado.voz_reconocida)
static func nombre_visible(desconocido: String="Voz en la cueva") -> String:
	return "La Voz" if conocida() else desconocido
static func texto_visible(texto: String,revelar:=false) -> String:
	if revelar or conocida():return texto
	var resultado:=texto.replace("La Voz","la voz de la cueva")
	if texto.begins_with("La Voz"):resultado="La voz de la cueva"+resultado.substr("la voz de la cueva".length())
	return resultado
