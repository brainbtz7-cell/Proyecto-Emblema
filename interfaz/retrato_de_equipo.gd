class_name RetratoDeEquipo
extends SubViewportContainer
## Copia visual aislada: nunca mueve ni equipa al personaje de exploración.
@export var posicion_camara := Vector3(2.8,1.9,-4.6)
@export var punto_de_mira := Vector3(0,.95,0)
var vista: SubViewport
var modelo: Node3D
var camara: Camera3D
var _origen: Node3D
var _jugador: Node3D
var _arma := ""

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	stretch = true
	stretch_shrink = 2
	custom_minimum_size = Vector2(184,232)
	vista = SubViewport.new()
	vista.own_world_3d = true
	vista.transparent_bg = true
	vista.render_target_update_mode = SubViewport.UPDATE_WHEN_PARENT_VISIBLE
	add_child(vista)
	var entorno := WorldEnvironment.new()
	entorno.environment = Environment.new()
	entorno.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	entorno.environment.ambient_light_color = Color("d6dfd7")
	entorno.environment.ambient_light_energy = .8
	vista.add_child(entorno)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-38,-30,0)
	luz.light_energy = 1.2
	vista.add_child(luz)
	camara = Camera3D.new()
	camara.projection = Camera3D.PROJECTION_ORTHOGONAL
	camara.size = 2.65
	vista.add_child(camara)
	camara.position = posicion_camara
	camara.look_at(punto_de_mira)
	camara.current = true
	visibility_changed.connect(_al_cambiar_visibilidad)
	resized.connect(_encuadrar)

func actualizar(jugador: Node3D) -> void:
	_jugador = jugador
	if is_instance_valid(modelo) and _origen == jugador.modelo and _arma == jugador.estilo_de_pelea.arma:
		if modelo.has_method("mostrar_equipo"):modelo.mostrar_equipo(jugador.equipo)
		_encuadrar.call_deferred()
		return
	limpiar()
	_origen = jugador.modelo
	_arma = jugador.estilo_de_pelea.arma
	modelo = _origen.duplicate() as Node3D
	for hijo in modelo.find_children("*","Node3D",true,false):
		if is_instance_valid(hijo) and hijo is ArmaDelGuerrero:
			hijo.get_parent().remove_child(hijo)
			hijo.free()
	vista.add_child(modelo)
	modelo.transform = Transform3D.IDENTITY
	modelo.nadando = false
	modelo.golpe_de_combate = 0
	modelo.guardia_de_combate = 0
	if modelo is FiguraKlaimyr:
		modelo._esfuerzo = 0
		modelo._aire = 0
		modelo._carrera = 0
		modelo._avance_de_la_vuelta = 1
		var arma := ArmaDelGuerrero.new()
		arma.instalar(modelo,_arma)
		arma.en_manos = false # Evaluar armadura y anatomía sin forzar un agarre en el retrato.
	if modelo is FiguraPortavoz:
		modelo._rapidez_visual = 0
		modelo._fase_de_paso = 0
		modelo._process(0)
	# Se posa una sola vez; la copia no corre sonidos, movimiento ni animación continua.
	modelo.process_mode = Node.PROCESS_MODE_DISABLED
	_encuadrar.call_deferred()

func _encuadrar() -> void:
	if not is_inside_tree() or not is_instance_valid(modelo) or not modelo.is_inside_tree() or not camara.is_inside_tree() or size.y <= 0:return
	var caja := AABB()
	var primera := true
	for malla: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
		if not malla.is_visible_in_tree() or malla.mesh == null:continue
		var global := malla.global_transform*malla.get_aabb()
		caja = global if primera else caja.merge(global)
		primera = false
	if primera:return
	var centro := caja.get_center()
	camara.position = centro+(posicion_camara-punto_de_mira).normalized()*6
	camara.look_at(centro)
	var minimo := Vector2(INF,INF)
	var maximo := Vector2(-INF,-INF)
	for i in 8:
		var punto := camara.to_local(caja.get_endpoint(i))
		minimo = minimo.min(Vector2(punto.x,punto.y))
		maximo = maximo.max(Vector2(punto.x,punto.y))
	var amplitud := maximo-minimo
	# Incluye el arma y la cola al cambiar de estilo, sin recortar su silueta.
	camara.size = maxf(2.65,maxf(amplitud.y,amplitud.x/maxf(.1,size.x/size.y))*1.12)

func limpiar() -> void:
	if is_instance_valid(modelo):
		modelo.get_parent().remove_child(modelo)
		modelo.queue_free()
	modelo = null
	_origen = null

func _al_cambiar_visibilidad() -> void:
	if not is_visible_in_tree():limpiar()
	elif is_instance_valid(_jugador):actualizar(_jugador)
