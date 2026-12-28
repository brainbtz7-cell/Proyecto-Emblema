extends Node
## Puente temporal autorizado: conserva la fase y los hitos, sin completar la huida.
var ciudad: Node3D
var crear_preparacion: Callable
var ocupado:=false
var _cambiando:=false
var _preparacion: RefCounted
var _capa: CanvasLayer
var _espera: Control
var _inicio_preparacion := 0
const DESTINO_SALBRUMA := "res://mundo/salbruma/salbruma.tscn"
@export_multiline var aviso:="El resto del prólogo está en preparación. Podés continuar las pruebas desde Bajíos conservando clase, equipo y progreso. La cueva y la huida seguirán pendientes."
func disponible() -> bool:
	return is_instance_valid(ciudad) and ciudad.estado.permite_salida_provisional()
@export_multiline var aviso_posada:="Despertaste en la posada. Podés continuar las pruebas desde Bajíos conservando clase, equipo y progreso. La salvación queda registrada; la denuncia de Antico y la huida siguen pendientes."
func ofrecer(actor: Node3D,al_salir_a_kharzun: Callable=Callable()) -> void:
	if ocupado or not disponible() or not is_instance_valid(actor) or not actor.has_method("a_diccionario") or Interfaz.ocupada():return
	ocupado=true;ciudad.conversando=true;Interfaz.en_secuencia=true
	var en_posada: bool=ciudad.estado.origen.paso=="posada"
	var texto: String=aviso_posada if en_posada else ciudad.ajustes_antico.recordatorio+"\n\n"+aviso
	var opciones: Array=["Continuar a Salbruma (prueba)","Salir a Kharzun","Quedarme en la posada"] if en_posada and al_salir_a_kharzun.is_valid() else ["Continuar a Salbruma (prueba)","Seguir en Kharzun"]
	var respuesta: int=await Interfaz.dialogo.preguntar("Continuar pruebas",texto,opciones,opciones.size()-1)
	Interfaz.dialogo.cerrar()
	if respuesta!=0:
		_liberar()
		if respuesta==1 and en_posada and al_salir_a_kharzun.is_valid():al_salir_a_kharzun.call(actor)
		return
	var datos: Dictionary=actor.a_diccionario()
	await _viajar(datos)
## Solo prepara recursos. El cambio de escena sigue esperando el final de la huida y su guardado.
func preparar_destino() -> Error:
	if _preparacion==null:
		_preparacion=crear_preparacion.call(DESTINO_SALBRUMA) if crear_preparacion.is_valid() else preload("res://interfaz/menu/preparacion_de_escena.gd").new(DESTINO_SALBRUMA)
		_inicio_preparacion=Time.get_ticks_msec()
		return _preparacion.iniciar()
	var estado: int=_preparacion.estado()
	if estado==ResourceLoader.THREAD_LOAD_IN_PROGRESS or estado==ResourceLoader.THREAD_LOAD_LOADED:return OK
	return _preparacion.iniciar()

func _viajar(datos: Dictionary) -> void:
	var inicio_espera:=Time.get_ticks_msec()
	var error:=preparar_destino()
	_capa=CanvasLayer.new();_capa.name="EsperaSalidaDePrueba";_capa.layer=150;Interfaz.add_child(_capa)
	_espera=preload("res://interfaz/menu/espera_de_escena.gd").new();_capa.add_child(_espera);await _espera.mostrar("Salbruma")
	var arbol:=get_tree()
	while error==OK and _preparacion.estado()==ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await arbol.process_frame
		if not is_inside_tree():return
	var escena: PackedScene=_preparacion.recoger() if error==OK else null
	if escena==null:_fallar("No se pudo preparar Salbruma. Podés volver a intentarlo.");return
	if not _guardar_llegada(datos):_fallar(Guardado.ultimo_mensaje);return
	Interfaz.reiniciar_avisos_de_encargos()
	_espera.entrando();await arbol.process_frame
	if not is_inside_tree():return
	var medicion:=OS.get_cmdline_user_args().has("--medir-carga")
	var inicio_cambio:=Time.get_ticks_msec()
	if medicion:print("KHARZUN_TRASLADO desde_precarga_ms=", inicio_cambio-_inicio_preparacion," espera_final_ms=",inicio_cambio-inicio_espera)
	var cierre:=terminar_traslado.bind(_capa,inicio_cambio if medicion else -1)
	arbol.scene_changed.connect(cierre,CONNECT_ONE_SHOT);_cambiando=true
	error=arbol.change_scene_to_packed(escena)
	if error!=OK:
		_cambiando=false
		if arbol.scene_changed.is_connected(cierre):arbol.scene_changed.disconnect(cierre)
		_fallar("El traslado quedó guardado, pero no se pudo abrir la escena. Podés reintentar o usar Continuar.")
static func terminar_traslado(capa: CanvasLayer,inicio_cambio: int=-1) -> void:
	if inicio_cambio>=0:print("KHARZUN_TRASLADO cambio_de_escena_ms=",Time.get_ticks_msec()-inicio_cambio)
	Interfaz.en_secuencia=false
	if is_instance_valid(capa):capa.queue_free()
func _fallar(texto: String) -> void:
	_liberar();Interfaz.mostrar_aviso_contextual("No se pudo continuar",texto)
func _liberar() -> void:
	ocupado=false
	if is_instance_valid(ciudad):ciudad.conversando=false
	if is_instance_valid(Interfaz):Interfaz.en_secuencia=false
	if is_instance_valid(_capa):_capa.queue_free()
	_capa=null;_espera=null;_preparacion=null
func _exit_tree() -> void:
	if not _cambiando and ocupado:_liberar()

func _guardar_llegada(datos: Dictionary) -> bool:return Guardado.guardar_salida_provisional_del_origen(datos)
