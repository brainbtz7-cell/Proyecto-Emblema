extends RefCounted
## Carga recursos en un trabajador; la escena sólo se incorpora desde el hilo principal.
var ruta: String
var solicitada:=false
var recurso: PackedScene
func _init(destino: String) -> void:ruta=destino
func iniciar() -> Error:
	if recurso!=null or solicitada:return OK
	if ResourceLoader.has_cached(ruta):
		recurso=ResourceLoader.get_cached_ref(ruta) as PackedScene
		if recurso!=null:return OK
	var error:=ResourceLoader.load_threaded_request(ruta,"PackedScene",false)
	solicitada=error==OK
	return error
func estado() -> int:
	if recurso!=null:return ResourceLoader.THREAD_LOAD_LOADED
	return ResourceLoader.load_threaded_get_status(ruta) if solicitada else ResourceLoader.THREAD_LOAD_INVALID_RESOURCE
func progreso() -> float:
	if recurso!=null:return 1.0
	var avance: Array=[]
	if solicitada:ResourceLoader.load_threaded_get_status(ruta,avance)
	return float(avance[0]) if not avance.is_empty() else 0.0
func recoger() -> PackedScene:
	var actual:=estado()
	if actual==ResourceLoader.THREAD_LOAD_FAILED:
		ResourceLoader.load_threaded_get(ruta)
		solicitada=false
		return null
	if actual!=ResourceLoader.THREAD_LOAD_LOADED:return null
	if recurso==null:recurso=ResourceLoader.load_threaded_get(ruta) as PackedScene
	return recurso
