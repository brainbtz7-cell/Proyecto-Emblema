extends Node
## Coordina sistemas serializables. El archivo se reemplaza solo tras escribirlo entero.

signal cambiado
signal resultado(correcto: bool, mensaje: String)

const VERSION := 1
const RUTA := "user://partida.json"
const MENU_PRINCIPAL := "res://interfaz/menu_principal.tscn"

## Las herramientas usan un archivo temporal y desactivan el guardado automático.
var ruta := RUTA
var automatico := true
## Segundos de partida entre autoguardados; guardar manualmente o al cerrar sigue siendo inmediato.
@export_range(10.0,600.0,1.0) var intervalo_autoguardado := 120.0
var _tiempo_desde_guardado := 0.0
var ultimo_mensaje := "Todavía no hay una partida guardada."
var fecha := ""

var _datos: Dictionary = {}
var _restaurando := false
var _pendiente := false
var _bloqueado := false
## Se decide antes de crear la aventura. Las partidas cargadas restauran su propia clase.
var clase_inicial := "Guerrero"
var subclase_inicial := "especialista"
## Identidad elegida después de la clase; las partidas antiguas no requieren renombrarse.
var nombre_protagonista := ""
var primera_vision_completada := false
## El Bardo explica este nombre al aceptar su compañía.
var voz_reconocida := false
## Campo opcional: las partidas anteriores conservan su entrada a Salbruma.
var origen_kharzun := false
const NOMBRE=preload("res://interfaz/narrativa/nombre_de_personaje.gd")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var argumentos := OS.get_cmdline_args()
	automatico = not ("--script" in argumentos or "-s" in argumentos or "--sin-guardado" in OS.get_cmdline_user_args())
	get_tree().scene_changed.connect(_al_cambiar_escena)
	Encargos.cambiado.connect(_programar_guardado)
	if not automatico:
		return
	get_tree().auto_accept_quit = false
	_cargar_al_abrir.call_deferred()


func _process(delta: float) -> void:
	if not automatico or _restaurando or _bloqueado or _escena_jugable()==null:return
	_tiempo_desde_guardado+=delta
	if _tiempo_desde_guardado<intervalo_autoguardado:return
	# Ante un fallo se reintenta en el próximo intervalo, nunca en cada cuadro.
	_tiempo_desde_guardado=0.0
	_pendiente=true
	_guardar_pendiente()


func _cargar_al_abrir() -> void:
	# Una escena abierta directamente desde el editor conserva su carga automática.
	var escena := _escena_jugable()
	if escena == null or not hay_partida():
		return
	# Deja que el suelo y los habitantes terminen de entrar antes de reconstruirla.
	for i in 3:
		await get_tree().physics_frame
	if is_instance_valid(escena) and escena == _escena_jugable():
		cargar()


## Guarda también el avance parcial. Los sistemas deciden qué datos son persistentes.
func guardar() -> bool:
	var escena := _escena_jugable()
	if escena == null or _restaurando:
		return false
	var escenarios: Dictionary = _datos.get("escenarios", {}).duplicate(true)
	var nodos: Dictionary = {}
	for nodo in get_tree().get_nodes_in_group(&"persistentes"):
		if escena.is_ancestor_of(nodo):
			nodos[String(escena.get_path_to(nodo))] = nodo.a_diccionario()
	escenarios[escena.scene_file_path] = nodos
	var ahora := Time.get_datetime_string_from_system(false, true)
	var nuevos := {"version": VERSION, "fecha": ahora, "escenarios": escenarios,
		"sistemas": {"encargos": Encargos.a_diccionario(), "fauna_anomala": FaunaAnomala.a_diccionario(), "relato":{"voz_reconocida":voz_reconocida}}}
	if not nombre_protagonista.is_empty():nuevos["inicio"]=_datos_de_inicio()
	return _escribir_partida(nuevos)


## Salida optativa de pruebas: conserva el origen pendiente y reutiliza la escritura atómica normal.
func guardar_salida_provisional_del_origen(datos_jugador: Dictionary) -> bool:
	var escena:=_escena_jugable()
	if escena==null or escena.scene_file_path!="res://mundo/kharzun/kharzun.tscn" or datos_jugador.is_empty():return false
	var estado:=escena.get_node_or_null("ProgresoDelOrigen")
	if estado==null or not estado.has_method("permite_salida_provisional") or not estado.permite_salida_provisional():return false
	var destino:="res://mundo/salbruma/salbruma.tscn"
	var escenarios: Dictionary=_datos.get("escenarios",{}).duplicate(true)
	# Si ya se escribió el traslado y falló la apertura, reintentar no pisa el personaje de destino.
	if not origen_kharzun:return escenarios.get(destino,{}).has("Jugador")
	if escenarios.has(destino):return _informar(false,"Ya existe progreso en Salbruma; no se reemplazará con esta salida de prueba.")
	var anteriores:=_datos.duplicate(true)
	var llegada:=datos_jugador.duplicate(true);llegada.erase("posicion")
	# Sin coordenadas heredadas: Salbruma coloca al personaje en su llegada normal de Bajíos.
	escenarios[destino]={"Jugador":llegada};_datos["escenarios"]=escenarios;origen_kharzun=false
	if guardar():return true
	_datos=anteriores;origen_kharzun=true
	return false

## Cierre y llegada N2 se escriben juntos, con premios de una sola vez y recuperación ante fallo.
func guardar_fin_del_origen(datos_jugador: Dictionary) -> bool:
	var escena:=_escena_jugable()
	if escena==null or escena.scene_file_path!="res://mundo/kharzun/kharzun.tscn" or datos_jugador.is_empty():return false
	var estado:=escena.get_node_or_null("ProgresoDelOrigen")
	if estado==null:return false
	var destino:="res://mundo/salbruma/salbruma.tscn"
	var escenarios: Dictionary=_datos.get("escenarios",{}).duplicate(true)
	if estado.origen.paso=="completado" and estado.origen.hitos.has("huida_kharzun") and not origen_kharzun:return escenarios.get(destino,{}).has("Jugador")
	if estado.origen.paso!="huida" or not estado.origen.hitos.has_all(["veterano_aviso","denuncia_antico"]):return false
	if escenarios.has(destino):return _informar(false,"Ya existe progreso en Salbruma; no se reemplazará.")
	var relato:=escena.get_node_or_null("RelatoFinalDelOrigen")
	if relato==null or relato.pagina_actual!=1 or relato.mostradas!=4 or not relato.finalizado:return false
	var anteriores:=_datos.duplicate(true);var previo:=origen_kharzun;var fase_anterior: Dictionary=estado.a_diccionario()
	if not estado.aplicar("huida_kharzun"):return false
	var llegada: Dictionary=preload("res://mundo/kharzun/vida/experiencia.gd").llegada(datos_jugador);llegada.erase("posicion")
	escenarios[destino]={"Jugador":llegada};_datos["escenarios"]=escenarios;origen_kharzun=false
	if guardar():estado.cambiado.emit();return true
	_datos=anteriores;origen_kharzun=previo;estado.desde_diccionario(fase_anterior);return false


func completo_la_huida_de_kharzun() -> bool:
	var escenas: Dictionary = _datos.get("escenarios", {})
	var kharzun: Dictionary = escenas.get("res://mundo/kharzun/kharzun.tscn", {})
	return kharzun.get("ProgresoDelOrigen", {}).get("paso", "") == "completado"


func _datos_de_inicio() -> Dictionary:
	return {"nombre":nombre_protagonista,"vision_completada":primera_vision_completada,
		"clase":clase_inicial,"subclase":subclase_inicial,"origen_kharzun":origen_kharzun}


## Punto de recuperación ligero: no necesita construir el mundo para conservar la identidad.
func guardar_inicio() -> bool:
	if not NOMBRE.es_valido(nombre_protagonista):return _informar(false,"Elegí un nombre válido.")
	var nuevos:=_datos.duplicate(true)
	if nuevos.is_empty():
		nuevos={"version":VERSION,"escenarios":{},"sistemas":{"encargos":Encargos.a_diccionario(),"fauna_anomala":FaunaAnomala.a_diccionario()}}
	nuevos["fecha"]=Time.get_datetime_string_from_system(false,true)
	nuevos["sistemas"]["relato"]={"voz_reconocida":voz_reconocida}
	nuevos["inicio"]=_datos_de_inicio()
	return _escribir_partida(nuevos)


func _escribir_partida(nuevos: Dictionary) -> bool:
	var archivo := FileAccess.open(ruta + ".tmp", FileAccess.WRITE)
	if archivo == null:
		return _informar(false, "No se pudo abrir el archivo de guardado.")
	archivo.store_string(JSON.stringify(nuevos, "\t"))
	archivo.flush()
	var error := archivo.get_error()
	archivo.close()
	if error != OK:
		return _informar(false, "No se pudo terminar de escribir la partida.")
	# Conserva una copia válida para recuperarse de un archivo dañado.
	if not _leer(ruta).is_empty():
		if DirAccess.copy_absolute(ruta, ruta + ".bak") != OK:
			return _informar(false, "No se pudo respaldar la partida anterior.")
	if DirAccess.rename_absolute(ruta + ".tmp", ruta) != OK:
		return _informar(false, "No se pudo reemplazar la partida anterior.")
	_datos = nuevos
	fecha = str(nuevos["fecha"])
	_bloqueado = false
	_pendiente = false
	_tiempo_desde_guardado = 0.0
	return _informar(true, "Partida guardada.")


## Comprueba la versión; en el menú inicial, el mundo se abre después de cargar.
func cargar() -> bool:
	var datos := _leer(ruta)
	var recuperada := false
	if datos.is_empty():
		datos = _leer(ruta + ".bak")
		recuperada = not datos.is_empty()
	if datos.is_empty():
		_bloqueado = hay_partida()
		return _informar(false, "No se pudo cargar la partida: archivo dañado o versión incompatible.")
	_restaurando = true
	_pendiente = false
	_tiempo_desde_guardado = 0.0
	_datos = datos
	var inicio: Dictionary=datos.get("inicio",{})
	nombre_protagonista=str(inicio.get("nombre",""))
	primera_vision_completada=bool(inicio.get("vision_completada",true))
	origen_kharzun=bool(inicio.get("origen_kharzun",false))
	if CatalogoDeClases.valida(str(inicio.get("clase","")),str(inicio.get("subclase",""))):
		clase_inicial=str(inicio.clase);subclase_inicial=str(inicio.subclase)
	var sistemas: Dictionary = datos["sistemas"]
	voz_reconocida=_conocimiento_guardado(datos)
	Encargos.desde_diccionario(sistemas["encargos"])
	FaunaAnomala.desde_diccionario(sistemas["fauna_anomala"])
	# Recargar reconstruye también defensas, rivales y presencias desde el progreso.
	if _escena_jugable() != null:
		get_tree().reload_current_scene()
	fecha = str(datos.get("fecha", ""))
	_bloqueado = recuperada
	_restaurando = false
	return _informar(true, "Se recuperó la copia de seguridad. Guardá para confirmarla." if recuperada else "Partida cargada.")


func hay_partida() -> bool:
	return FileAccess.file_exists(ruta) or FileAccess.file_exists(ruta + ".bak")


func _escena_jugable() -> Node:
	var escena := get_tree().current_scene
	if escena != null and escena.scene_file_path != MENU_PRINCIPAL and escena.has_node("Jugador"):
		return escena
	return null


## Borra los archivos y reinicia el progreso; la interfaz vuelve a abrir la escena.
func borrar() -> bool:
	for archivo in [ruta, ruta + ".bak", ruta + ".tmp"]:
		if FileAccess.file_exists(archivo) and DirAccess.remove_absolute(archivo) != OK:
			return _informar(false, "No se pudo borrar la partida.")
	reiniciar_progreso()
	return _informar(true, "Partida borrada. Empezás de nuevo.")


## Sustituye el comienzo solo si pudo escribirlo; el fallo conserva partida y sistemas anteriores.
func iniciar_nueva_partida(clase: String,subclase: String,nombre: String,origen := "kharzun") -> bool:
	if origen != "kharzun":return _informar(false, "Elegí un origen disponible.")
	if not CatalogoDeClases.valida(clase,subclase) or not NOMBRE.es_valido(nombre):return _informar(false,"Completá la clase, subclase y un nombre válido.")
	var anterior:=_datos.duplicate(true);var identidad:=_datos_de_inicio();var fecha_anterior:=fecha;var voz_anterior:=voz_reconocida
	var encargos_anteriores:=Encargos.a_diccionario().duplicate(true);var fauna_anterior:=FaunaAnomala.a_diccionario().duplicate(true)
	var pendiente_anterior:=_pendiente;var bloqueado_anterior:=_bloqueado;var tiempo_anterior:=_tiempo_desde_guardado
	reiniciar_progreso();clase_inicial=clase;subclase_inicial=subclase;nombre_protagonista=nombre
	if guardar_inicio():return true
	var motivo:=ultimo_mensaje
	_restaurando=true;_datos=anterior;fecha=fecha_anterior
	clase_inicial=identidad.clase;subclase_inicial=identidad.subclase;nombre_protagonista=identidad.nombre
	primera_vision_completada=identidad.vision_completada;origen_kharzun=identidad.origen_kharzun;voz_reconocida=voz_anterior
	Encargos.desde_diccionario(encargos_anteriores);FaunaAnomala.desde_diccionario(fauna_anterior)
	_pendiente=pendiente_anterior;_bloqueado=bloqueado_anterior;_tiempo_desde_guardado=tiempo_anterior;_restaurando=false
	return _informar(false,motivo)


## Nueva partida en memoria, aunque no haya archivo previo. No borra ningún archivo.
func reiniciar_progreso() -> void:
	clase_inicial = "Guerrero"
	subclase_inicial = "especialista"
	nombre_protagonista=""
	primera_vision_completada=false;voz_reconocida=false
	origen_kharzun=true
	_restaurando = true
	Encargos.desde_diccionario({})
	FaunaAnomala.desde_diccionario({})
	_datos.clear()
	fecha = ""
	_pendiente = false
	_bloqueado = false
	_tiempo_desde_guardado = 0.0
	_restaurando = false


func _conocimiento_guardado(datos: Dictionary) -> bool:
	var sistemas: Dictionary=datos.get("sistemas",{})
	if sistemas.has("relato"):return bool(sistemas.relato.get("voz_reconocida",false))
	# Compatibilidad: una partida anterior con el Bardo incorporado ya conoce el nombre.
	for nodos: Dictionary in datos.get("escenarios",{}).values():
		for ruta_nodo: String in nodos:
			if "bardo" in ruta_nodo.to_lower() and nodos[ruta_nodo].get("unido",false)==true:return true
	return false


func _leer(archivo: String) -> Dictionary:
	if not FileAccess.file_exists(archivo):
		return {}
	var lector := FileAccess.open(archivo, FileAccess.READ)
	if lector == null:
		return {}
	var json := JSON.new()
	if json.parse(lector.get_as_text()) != OK or not json.data is Dictionary:
		return {}
	var datos: Dictionary = json.data
	if datos.get("version") != VERSION or not datos.get("escenarios") is Dictionary:
		return {}
	var sistemas: Variant = datos.get("sistemas")
	if not sistemas is Dictionary or not sistemas.get("encargos") is Dictionary or not sistemas.get("fauna_anomala") is Dictionary:
		return {}
	if sistemas.has("relato"):
		if not sistemas.relato is Dictionary or not sistemas.relato.get("voz_reconocida",false) is bool:return {}
	if datos.has("inicio"):
		var inicio: Variant=datos["inicio"]
		if not inicio is Dictionary:return {}
		if not inicio.get("nombre") is String or not NOMBRE.es_valido(inicio.nombre):return {}
		if not inicio.get("vision_completada") is bool:return {}
		if inicio.has("origen_kharzun") and not inicio.origen_kharzun is bool:return {}
		if not CatalogoDeClases.valida(str(inicio.get("clase","")),str(inicio.get("subclase",""))):return {}
	# Cada nodo recibe únicamente su diccionario de datos.
	for registros: Variant in datos["escenarios"].values():
		if not registros is Dictionary:
			return {}
		for registro: Variant in registros.values():
			if not registro is Dictionary:
				return {}
	return datos


func _aplicar_escena() -> void:
	var escena := get_tree().current_scene
	if escena == null:
		return
	var escenarios: Dictionary = _datos.get("escenarios", {})
	var nodos: Dictionary = escenarios.get(escena.scene_file_path, {})
	if escena.scene_file_path=="res://mundo/salbruma/salbruma.tscn" and nodos.has("Jugador"):
		var origen_previo: Dictionary=_datos.get("escenarios",{}).get("res://mundo/kharzun/kharzun.tscn",{}).get("ProgresoDelOrigen",{})
		var personaje: Dictionary=nodos.Jugador
		if origen_previo.get("paso")=="completado" and int(personaje.get("nivel",1))<2:
			var adquirido: bool=personaje.get("whiskerwolf_reclutado",true)==true
			nodos=nodos.duplicate(true);nodos.Jugador=preload("res://mundo/kharzun/vida/experiencia.gd").llegada(personaje)
			nodos.Jugador["whiskerwolf_reclutado"]=adquirido
	if escena.has_method("adaptar_guardado"):
		nodos = escena.adaptar_guardado(nodos)
	for nodo in get_tree().get_nodes_in_group(&"persistentes"):
		var clave := String(escena.get_path_to(nodo))
		if escena.is_ancestor_of(nodo) and nodos.has(clave):
			nodo.desde_diccionario(nodos[clave])


func _al_cambiar_escena() -> void:
	_restaurando = true
	_aplicar_escena()
	_restaurando = false


func _programar_guardado() -> void:
	if not automatico or _restaurando or _bloqueado or _pendiente:
		return
	_pendiente = true


func _guardar_pendiente() -> void:
	if not _pendiente:
		return
	_pendiente = false
	if automatico and not _restaurando and not _bloqueado:
		guardar()


func _notification(aviso: int) -> void:
	if not automatico:
		return
	if aviso == NOTIFICATION_WM_CLOSE_REQUEST:
		if not _bloqueado and _escena_jugable() != null:
			if not guardar():
				return
		get_tree().quit()
	elif aviso == NOTIFICATION_APPLICATION_PAUSED and not _bloqueado:
		guardar()


func _informar(correcto: bool, mensaje: String) -> bool:
	ultimo_mensaje = mensaje
	cambiado.emit()
	resultado.emit(correcto, mensaje)
	return correcto


## Equipo y progresión marcan cambios; se guardan juntos al cumplir el intervalo.
func solicitar_guardado() -> void:
	_programar_guardado()


func escena_de_entrada() -> String:
	return "res://mundo/kharzun/kharzun.tscn" if origen_kharzun else "res://mundo/salbruma/salbruma.tscn"
