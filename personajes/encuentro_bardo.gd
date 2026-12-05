extends CharacterBody3D
## Encuentro de compañía; las apariciones ambientales opcionales usan la misma identidad.
@export var nombre := "Bardo viajero"
@export var mostrar_nombre := true
## La oferta de compañía corresponde al viaje posterior al desenlace de Albor.
@export var encargo_requerido: Encargo
## Texto de prueba basado en el sueño y reconocimiento de la Marca definidos.
@export_multiline var presentacion := "Soñé con una Tableta, vista desde este mismo lugar. Por eso vine hasta aquí. Al ver tu Marca, comprendí que quería acompañarte."
## Distancia que conserva detrás del protagonista.
@export var distancia_seguimiento := 2.5
## Rapidez para recuperar el paso; no es una estadística de combate.
@export var velocidad_seguimiento := 8.5
## Salto entre muestras del camino recorrido por el protagonista.
@export var separacion_huellas := .55
## Nombres descriptivos y cifras revisables; no ocupa una habilidad del Guerrero.
@export var canciones: CancionesDelBardo = preload("res://nucleo/canciones_bardo_prueba.tres")
var unido := false
var cancion: StringName = &"iniciativa"
var apariciones: Node
var _jugador: Node3D
var _huellas: Array[Vector3] = []
var _ultima_huella := Vector3.INF
@onready var _zona: Interactuable = $Interactuable

func _ready() -> void:
	add_to_group(&"persistentes")
	add_to_group(&"acompanantes")
	add_to_group(&"personajes_con_nombre")
	_zona.usado.connect(_conversar)
	Encargos.cambiado.connect(_actualizar)
	_jugador = get_tree().get_first_node_in_group(&"protagonista") as Node3D
	_actualizar()

func _actualizar() -> void:
	visible = unido or encargo_requerido==null or Encargos.iniciada(encargo_requerido)
	_zona.disponible = visible
	_zona.accion = "Cambiar canción · "+canciones.nombre_de(cancion) if unido else "Hablar · "+nombre
	if apariciones != null:apariciones._actualizar_momento()

func _conversar(_quien: Node3D) -> void:
	if Interfaz.ocupada():return
	if apariciones != null and apariciones.preparada and apariciones.momento != apariciones.Momento.DEFINITIVO:
		await apariciones.conversar()
		return
	if unido:
		await _elegir_cancion()
	else:
		var opcion: int = await Interfaz.dialogo.preguntar(nombre,presentacion,["Acompañame","Ahora no"],1)
		if opcion==0:
			unido = true
			_huellas.clear()
			_ultima_huella = Vector3.INF
			Interfaz.dialogo.cerrar()
			await _elegir_cancion()
			Guardado.solicitar_guardado()
	Interfaz.dialogo.cerrar()
	_actualizar()

func bonos_de_cancion() -> Dictionary:
	return canciones.bonos_de(cancion) if unido else {}

func equipar_cancion(id: StringName) -> bool:
	if not unido or id not in [&"iniciativa",&"ataque"] or Interfaz.combate.visible: return false
	cancion = id
	_actualizar()
	Guardado.solicitar_guardado()
	return true

func _elegir_cancion() -> void:
	var opciones := PackedStringArray(["%s · +%d"%[canciones.nombre_iniciativa,canciones.bono_iniciativa],"%s · +%d"%[canciones.nombre_ataque,canciones.bono_ataque],"Seguir camino"])
	var mensaje := "Activa: %s. Podés mantener una sola canción y cambiarla fuera de combate.\n%s\n%s"%[canciones.nombre_de(cancion),canciones.descripcion_de(&"iniciativa"),canciones.descripcion_de(&"ataque")]
	var elegida: int = await Interfaz.dialogo.preguntar(nombre,mensaje,opciones,2)
	if elegida in [0,1]: equipar_cancion(&"iniciativa" if elegida==0 else &"ataque")

func _physics_process(delta: float) -> void:
	if apariciones != null and apariciones.conducir(delta):return
	if not is_instance_valid(_jugador):_jugador = get_tree().get_first_node_in_group(&"protagonista") as Node3D
	if not unido or not visible or not is_instance_valid(_jugador) or Interfaz.ocupada():return
	var destino := _jugador.global_position
	# Los viajes con fundido reconstruyen el rastro en el nuevo punto de llegada.
	if global_position.distance_to(destino)>18:
		reunir_tras_viaje(_jugador)
	if _ultima_huella.distance_to(destino)>=separacion_huellas:
		_huellas.append(destino)
		_ultima_huella = destino
	if _huellas.size()>256:_huellas.pop_front()
	if not is_on_floor():velocity.y = maxf(-20,velocity.y-22*delta)
	else:velocity.y = 0
	var cerca := Vector2(destino.x-global_position.x,destino.z-global_position.z).length()<=distancia_seguimiento
	while _huellas.size()>1 and global_position.distance_to(_huellas[0])<.7:_huellas.pop_front()
	var horizontal := Vector3.ZERO
	if not cerca and not _huellas.is_empty():
		var hacia := _huellas[0]-global_position
		hacia.y = 0
		var siguiente := global_position+hacia.normalized()*.5
		var piso := _piso_de_apoyo(siguiente)
		# Conserva el terreno: el acompañante se detiene ante vacíos o escalones altos.
		if not is_nan(piso) and absf(piso-global_position.y)<.7:
			horizontal = hacia.normalized()*minf(velocidad_seguimiento,hacia.length()/maxf(delta,.001))
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	move_and_slide()
	if horizontal.length_squared()>.01:
		$Modelo.rotation.y = lerp_angle($Modelo.rotation.y,atan2(-horizontal.x,-horizontal.z),1-exp(-8*delta))

## Se llama durante el negro, para que el compañero ya esté presente cuando reaparece la imagen.
func reunir_tras_viaje(jugador: Node3D) -> void:
	if not unido or not is_instance_valid(jugador): return
	for desplazamiento: Vector3 in [Vector3(1,0,1),Vector3(-1,0,1),Vector3(0,0,2)]:
		var reunion := jugador.global_position+desplazamiento
		var piso := _piso_de_apoyo(reunion)
		if is_nan(piso): continue
		reunion.y = piso+.1
		global_position = reunion
		velocity = Vector3.ZERO
		_huellas.clear()
		_ultima_huella = jugador.global_position
		return

func _piso_de_apoyo(p: Vector3) -> float:
	# Un rayo cercano a los pies encuentra el piso de un interior, en lugar de su tejado.
	var consulta := PhysicsRayQueryParameters3D.create(p+Vector3.UP,p-Vector3.UP*2,1)
	consulta.exclude = [get_rid()]
	var golpe := get_world_3d().direct_space_state.intersect_ray(consulta)
	return float(golpe.position.y) if not golpe.is_empty() else NAN

func a_diccionario() -> Dictionary:
	var datos := {"unido":unido,"posicion":[position.x,position.y,position.z],"cancion":String(cancion)}
	if apariciones != null:datos["apariciones"] = apariciones.a_diccionario()
	return datos

func desde_diccionario(datos: Dictionary) -> void:
	unido = datos.get("unido",false) is bool and datos.get("unido",false)
	var elegida: Variant = datos.get("cancion","iniciativa")
	cancion = StringName(elegida) if elegida is String and elegida in ["iniciativa","ataque"] else &"iniciativa"
	var p: Variant = datos.get("posicion",[])
	if p is Array and p.size()==3 and p.all(func(v: Variant) -> bool:return (v is int or v is float) and is_finite(float(v))):position = Vector3(p[0],p[1],p[2])
	_huellas.clear()
	_ultima_huella = Vector3.INF
	if apariciones != null:
		var previas: Variant = datos.get("apariciones")
		if not previas is Dictionary:
			previas = {"saludo_junco":unido or Encargos.iniciada(preload("res://encargos/puerto_junco_pescador_lomos.tres"))}
		apariciones.desde_diccionario(previas)
	_actualizar()
