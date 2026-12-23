extends RefCounted
## Un trabajador único evita la retención reproducida en la precarga interna de esta versión.
var ruta: String
var solicitada:=false
var recurso: PackedScene
var _hilo: Thread
var _estado:=ResourceLoader.THREAD_LOAD_INVALID_RESOURCE
func _init(destino: String) -> void:ruta=destino
static func _cargar_archivo(destino: String) -> Resource:
	return ResourceLoader.load(destino,"PackedScene",ResourceLoader.CACHE_MODE_REUSE)
func iniciar() -> Error:
	if recurso!=null or solicitada:return OK
	if ResourceLoader.has_cached(ruta):
		recurso=ResourceLoader.get_cached_ref(ruta) as PackedScene
		if recurso!=null:_estado=ResourceLoader.THREAD_LOAD_LOADED;return OK
	_hilo=Thread.new()
	var error:=_hilo.start(_cargar_archivo.bind(ruta))
	solicitada=error==OK;_estado=ResourceLoader.THREAD_LOAD_IN_PROGRESS if solicitada else ResourceLoader.THREAD_LOAD_FAILED
	if error!=OK:_hilo=null
	return error
func estado() -> int:
	if recurso!=null:return ResourceLoader.THREAD_LOAD_LOADED
	if _hilo!=null:
		if _hilo.is_alive():return ResourceLoader.THREAD_LOAD_IN_PROGRESS
		recurso=_hilo.wait_to_finish() as PackedScene;_hilo=null
		_estado=ResourceLoader.THREAD_LOAD_LOADED if recurso!=null else ResourceLoader.THREAD_LOAD_FAILED
		if recurso==null:solicitada=false
	return _estado
func progreso() -> float:
	# Esta ruta informa finalización real; no inventa un porcentaje de lectura intermedio.
	return 1.0 if estado()==ResourceLoader.THREAD_LOAD_LOADED else 0.0
func recoger() -> PackedScene:
	return recurso if estado()==ResourceLoader.THREAD_LOAD_LOADED else null
func _notification(aviso: int) -> void:
	if aviso==NOTIFICATION_PREDELETE and _hilo!=null:
		_hilo.wait_to_finish();_hilo=null