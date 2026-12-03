extends CharacterBody3D
## Encuentro preparado para Praderas de Piedra. No se instancia en otro lugar de la campaña.
@export var nombre := "Bardo viajero"
@export var mostrar_nombre := true
## El encuentro corresponde al viaje posterior al desenlace de Albor.
@export var encargo_requerido: Encargo
## Texto de prueba basado en el sueño y reconocimiento de la Marca definidos.
@export_multiline var presentacion := "Soñé con una Tableta, vista desde este mismo lugar. Por eso vine hasta aquí. Al ver tu Marca, comprendí que quería acompañarte."
## Distancia que conserva detrás del protagonista.
@export var distancia_seguimiento := 2.5
## Rapidez para recuperar el paso; no es una estadística de combate.
@export var velocidad_seguimiento := 8.5
## Salto entre muestras del camino recorrido por el protagonista.
@export var separacion_huellas := .55
var unido := false
var _jugador: Node3D
var _huellas: Array[Vector3] = []
var _ultima_huella := Vector3.INF
@onready var _zona: Interactuable = $Interactuable

func _ready() -> void:
	add_to_group(&"persistentes")
	add_to_group(&"personajes_con_nombre")
	_zona.usado.connect(_conversar)
	Encargos.cambiado.connect(_actualizar)
	_jugador = get_tree().get_first_node_in_group(&"protagonista") as Node3D
	_actualizar()

func _actualizar() -> void:
	visible = unido or encargo_requerido==null or Encargos.iniciada(encargo_requerido)
	_zona.disponible = visible
	_zona.accion = "Hablar · "+nombre

func _conversar(_quien: Node3D) -> void:
	if Interfaz.ocupada():return
	if unido:
		await Interfaz.dialogo.decir(nombre,"Me alegra compartir el camino.")
	else:
		var opcion: int = await Interfaz.dialogo.preguntar(nombre,presentacion,["Acompañame","Ahora no"],1)
		if opcion==0:
			unido = true
			_huellas.clear()
			_ultima_huella = Vector3.INF
			Guardado.solicitar_guardado()
	Interfaz.dialogo.cerrar()

func _physics_process(delta: float) -> void:
	if not is_instance_valid(_jugador):_jugador = get_tree().get_first_node_in_group(&"protagonista") as Node3D
	if not unido or not visible or not is_instance_valid(_jugador) or Interfaz.ocupada():return
	var destino := _jugador.global_position
	# Los viajes con fundido reconstruyen el rastro en el nuevo punto de llegada.
	if global_position.distance_to(destino)>18:
		var reunion := destino+Vector3(1,0,1)
		var piso := Suelo.altura_en(self,reunion.x,reunion.z,[get_rid()])
		if not is_nan(piso):
			reunion.y = piso+.1
			global_position = reunion
			_huellas.clear()
			_ultima_huella = destino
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
		var piso := Suelo.altura_en(self,siguiente.x,siguiente.z,[get_rid()])
		# Conserva el terreno: el acompañante se detiene ante vacíos o escalones altos.
		if not is_nan(piso) and absf(piso-global_position.y)<.7:
			horizontal = hacia.normalized()*minf(velocidad_seguimiento,hacia.length()/maxf(delta,.001))
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	move_and_slide()
	if horizontal.length_squared()>.01:
		$Modelo.rotation.y = lerp_angle($Modelo.rotation.y,atan2(-horizontal.x,-horizontal.z),1-exp(-8*delta))

func a_diccionario() -> Dictionary:
	return {"unido":unido,"posicion":[position.x,position.y,position.z]}

func desde_diccionario(datos: Dictionary) -> void:
	unido = datos.get("unido",false) is bool and datos.get("unido",false)
	var p: Variant = datos.get("posicion",[])
	if p is Array and p.size()==3 and p.all(func(v: Variant) -> bool:return (v is int or v is float) and is_finite(float(v))):position = Vector3(p[0],p[1],p[2])
	_huellas.clear()
	_ultima_huella = Vector3.INF
	_actualizar()
