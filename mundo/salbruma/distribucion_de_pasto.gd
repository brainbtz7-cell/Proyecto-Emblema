@tool
extends Resource
## Recurso precalculado y formato del respaldo local para la siembra de Salbruma.
@export var contenido := PackedByteArray()

const LONGITUD_DE_HUELLA := 64
const CABECERA := LONGITUD_DE_HUELLA * 2
const MAXIMO_BYTES := 24 * 1024 * 1024


static func codificar(firma: String, lotes: Array) -> PackedByteArray:
	var datos := var_to_bytes(lotes)
	var archivo := (firma + _huella(datos)).to_ascii_buffer()
	archivo.append_array(datos)
	return archivo


static func leer(archivo: PackedByteArray, firma: String) -> Array:
	if archivo.size() <= CABECERA or archivo.size() > MAXIMO_BYTES:
		return []
	if archivo.slice(0, LONGITUD_DE_HUELLA).get_string_from_ascii() != firma:
		return []
	var datos := archivo.slice(CABECERA)
	if archivo.slice(LONGITUD_DE_HUELLA, CABECERA).get_string_from_ascii() != _huella(datos):
		return []
	var lotes: Variant = bytes_to_var(datos)
	return lotes if lotes is Array else []


static func leer_archivo(ruta: String, firma: String) -> Array:
	var archivo := FileAccess.open(ruta, FileAccess.READ)
	if archivo == null or archivo.get_length() > MAXIMO_BYTES:
		return []
	return leer(archivo.get_buffer(archivo.get_length()), firma)


static func guardar_archivo(ruta: String, datos: PackedByteArray) -> void:
	if datos.size() > MAXIMO_BYTES:
		return
	var temporal := "%s.%d.%d.tmp" % [ruta, OS.get_process_id(), Time.get_ticks_usec()]
	var archivo := FileAccess.open(temporal, FileAccess.WRITE)
	if archivo == null:
		return
	var escrito := archivo.store_buffer(datos)
	archivo.close()
	if escrito and DirAccess.rename_absolute(temporal, ruta) == OK:
		return
	DirAccess.remove_absolute(temporal)


static func _huella(datos: PackedByteArray) -> String:
	var contexto := HashingContext.new()
	contexto.start(HashingContext.HASH_SHA256)
	contexto.update(datos)
	return contexto.finish().hex_encode()
