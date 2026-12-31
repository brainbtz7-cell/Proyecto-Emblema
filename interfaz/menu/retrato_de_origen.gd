extends RetratoDeEquipo
## Vista de origen que anima y gira su propia copia del Portavoz.

const INTERVALO_IDLE := 5.0
const SENSIBILIDAD_DE_GIRO := .012
const MOMENTOS := [.0,.22,.48,.74,1.0]

var _animador: AnimationPlayer
var _reposos_del_visor: Array[StringName] = []
var _indice_idle := 0
var _tiempo_del_idle := 0.0
var _arrastrando := false

func _ready() -> void:
	super._ready()
	stretch_shrink = 1
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_DRAG
	set_process(false)

func mostrar_modelo() -> void:
	if not is_instance_valid(modelo):
		var escena := load("res://jugador/modelos/portavoz_meshy.tscn") as PackedScene
		var portavoz := escena.instantiate() as FiguraPortavozMeshy
		modelo = portavoz
		# El visor avanza su animador manualmente sin evaluar locomoción o combate.
		modelo.process_mode = Node.PROCESS_MODE_DISABLED
		vista.add_child(modelo)
		_animador = portavoz.animador
		_preparar_reposos(portavoz)
		_animador.play(_reposos_del_visor[0])
		_animador.advance(0.0)
	set_process(is_visible_in_tree())
	_encuadrar.call_deferred()

func reiniciar_modelo() -> void:
	_arrastrando = false
	_indice_idle = 0
	_tiempo_del_idle = 0.0
	set_process(false)
	limpiar()
	_animador = null
	_reposos_del_visor.clear()

func _al_cambiar_visibilidad() -> void:
	_arrastrando = false
	set_process(is_visible_in_tree() and is_instance_valid(_animador))

func _gui_input(evento: InputEvent) -> void:
	if not is_instance_valid(modelo):
		return
	if evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
		_arrastrando = evento.pressed
		accept_event()
	elif evento is InputEventMouseMotion and _arrastrando:
		_arrastrando = (evento.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0
		if _arrastrando:
			modelo.rotation.y = wrapf(modelo.rotation.y - evento.relative.x*SENSIBILIDAD_DE_GIRO, -PI, PI)
			accept_event()

func _process(delta: float) -> void:
	_tiempo_del_idle += delta
	if _tiempo_del_idle < INTERVALO_IDLE:
		_animador.advance(delta)
		return
	var ciclos := floori(_tiempo_del_idle / INTERVALO_IDLE)
	_tiempo_del_idle = fposmod(_tiempo_del_idle, INTERVALO_IDLE)
	_indice_idle = (_indice_idle + ciclos) % _reposos_del_visor.size()
	_animador.play(_reposos_del_visor[_indice_idle], .34)
	_animador.advance(_tiempo_del_idle)

func _preparar_reposos(portavoz: FiguraPortavozMeshy) -> void:
	_reposos_del_visor = [portavoz.perfil.reposo]
	_agregar_idle(portavoz,&"Idle_MirarAlrededor",{
		"Cabeza": [Vector3.UP,[.0,.23,.12,-.21,.0]],
		"Cuello": [Vector3.UP,[.0,.09,.06,-.07,.0]],
	})
	_agregar_idle(portavoz,&"Idle_RelajarHombros",{
		"Columna": [Vector3.FORWARD,[.0,-.075,-.062,.035,.0]],
		"Torax": [Vector3.UP,[.0,-.09,-.05,.04,.0]],
		"ClaviculaDerecho": [Vector3.FORWARD,[.0,.065,.02,-.015,.0]],
		"AntebrazoDerecho": [Vector3.RIGHT,[.0,.10,.065,.015,.0]],
		"AntebrazoIzquierdo": [Vector3.RIGHT,[.0,.03,.07,.025,.0]],
	})

func _agregar_idle(portavoz: FiguraPortavozMeshy, nombre: StringName, gestos: Dictionary) -> void:
	var base := _animador.get_animation(portavoz.perfil.reposo)
	var variante := base.duplicate(true) as Animation
	var esqueleto := portavoz.esqueleto
	variante.length = INTERVALO_IDLE
	for pista in variante.get_track_count():
		var ruta := variante.track_get_path(pista)
		if variante.track_get_type(pista) != Animation.TYPE_ROTATION_3D or ruta.get_subname_count() != 1:
			continue
		var hueso := String(ruta.get_subname(0))
		if not gestos.has(hueso):
			continue
		var articulacion := esqueleto.find_bone(hueso)
		if articulacion<0 or variante.track_get_key_count(pista)==0:
			continue
		var gesto: Array = gestos[hueso]
		var direccion: Vector3 = gesto[0]
		var angulos: Array = gesto[1]
		var orientacion := esqueleto.global_basis * esqueleto.get_bone_global_rest(articulacion).basis
		var eje := (orientacion.orthonormalized().inverse() * (modelo.global_basis * direccion)).normalized()
		var reposo: Quaternion = base.track_get_key_value(pista,0)
		for llave in range(variante.track_get_key_count(pista)-1,-1,-1):
			variante.track_remove_key(pista,llave)
		for i in MOMENTOS.size():
			variante.track_insert_key(pista, MOMENTOS[i]*INTERVALO_IDLE, reposo*Quaternion(eje,angulos[i]))
		variante.track_set_interpolation_type(pista, Animation.INTERPOLATION_CUBIC)
	_animador.get_animation_library(&"").add_animation(nombre,variante)
	_reposos_del_visor.append(nombre)

func _encuadrar() -> void:
	if not is_visible_in_tree() or not is_instance_valid(modelo) or size.y <= 0.0:
		return
	var minimo := INF
	var maximo := -INF
	var radio := 0.0
	for malla: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
		if not malla.is_visible_in_tree() or malla.mesh == null:
			continue
		var en_modelo := modelo.global_transform.affine_inverse() * malla.global_transform
		var volumen := malla.get_aabb()
		for i in 8:
			var punto := en_modelo * volumen.get_endpoint(i)
			minimo = minf(minimo,punto.y)
			maximo = maxf(maximo,punto.y)
			radio = maxf(radio,Vector2(punto.x,punto.z).length())
	if is_inf(minimo):
		return
	var centro := Vector3(0,(minimo+maximo)*.5,0)
	var direccion := (posicion_camara-punto_de_mira).normalized()
	camara.position = centro + direccion*6.0
	camara.look_at(centro)
	var alto := (maximo-minimo)*Vector2(direccion.x,direccion.z).length() + 2.0*radio*absf(direccion.y)
	camara.size = maxf(alto,2.0*radio/maxf(.1,size.x/size.y))*1.06
