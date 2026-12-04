extends Node
## Un solo responsable restaura la imagen al salir de todos los pueblos de estilo definido.
const GRUPO := "perfiles_visuales_regionales"
var regiones: Array[Dictionary] = []
var _activo := false
var _anterior: Dictionary = {}
var _jugador: Node3D
var _camara: Camera3D

static func registrar(propietario: Node3D,contiene: Callable,ambiente: Environment,alcance := 170.0) -> void:
	var escena := propietario.get_tree().current_scene
	var gestor: Node = escena.get_node_or_null("PerfilVisualRegional")
	if gestor==null:
		gestor = load("res://mundo/perfil_visual_regional.gd").new()
		gestor.name = "PerfilVisualRegional"
		escena.add_child(gestor)
	gestor.regiones.push_front({"propietario":propietario,"contiene":contiene,"ambiente":ambiente,"alcance":alcance})

static func perfil_en(nodo: Node,punto: Vector3) -> Dictionary:
	for gestor in nodo.get_tree().get_nodes_in_group(GRUPO):
		for region: Dictionary in gestor.regiones:
			if is_instance_valid(region.propietario) and region.contiene.call(punto):return region
	return {}

func _ready() -> void:
	add_to_group(GRUPO)
	_jugador = get_parent().get_node("Jugador")
	_camara = _jugador.get_node("Camara/Brazo/Lente") as Camera3D

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(_jugador):return
	var perfil := perfil_en(self,_jugador.global_position)
	if perfil.is_empty():
		if _activo:_restaurar()
		return
	var ventana := get_window()
	var pixelado := get_node("/root/Pixelado")
	if not _activo:
		_anterior = {"alto":pixelado.alto_interno,"atajos":pixelado.is_processing_unhandled_key_input(),
			"msaa":ventana.msaa_3d,"escala":ventana.scaling_3d_mode,"ambiente":_camara.environment,"lejos":_camara.far}
		_activo = true
		pixelado.alto_interno = 8640
		pixelado.set_process_unhandled_key_input(false)
		ventana.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		ventana.msaa_3d = Viewport.MSAA_4X
	_camara.environment = perfil.ambiente
	_camara.far = perfil.alcance

func _restaurar() -> void:
	_activo = false
	var ventana := get_window()
	var pixelado := get_node("/root/Pixelado")
	pixelado.alto_interno = _anterior.alto
	pixelado.set_process_unhandled_key_input(_anterior.atajos)
	ventana.msaa_3d = _anterior.msaa
	ventana.scaling_3d_mode = _anterior.escala
	if is_instance_valid(_camara):
		_camara.environment = _anterior.ambiente
		_camara.far = _anterior.lejos

func _exit_tree() -> void:
	if _activo:_restaurar()
