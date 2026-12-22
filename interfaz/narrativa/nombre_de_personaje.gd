extends RefCounted
## Una única validación para el campo, el guardado y la recuperación del nombre.
const MAXIMO := 24
static func normalizar(texto: String) -> String:
	var palabras:=texto.replace("\t"," ").replace("\n"," ").replace("\r"," ").split(" ",false)
	return " ".join(palabras).strip_edges()
static func es_valido(texto: String) -> bool:
	if texto.is_empty() or texto.length()>MAXIMO or texto!=normalizar(texto):return false
	var patron:=RegEx.new()
	patron.compile("^[\\p{L}][\\p{L}\\p{M}\\p{N} '\\-]*$")
	return patron.search(texto)!=null
