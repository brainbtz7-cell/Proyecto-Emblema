class_name PasoEntreZonas
extends Node3D
## Poste que lleva a otra escena (otra SubZona) con un fundido, y que recibe al
## protagonista cuando vuelve. Cada paso tiene un nombre de llegada: al cambiar de
## escena, el paso del otro lado con ese nombre coloca al protagonista a su lado.
##
## PROVISIONAL: el poste y dónde está cada paso; el documento solo dice que Puerto
## Albor conecta con Praderas de Piedra.

## Escena a la que lleva.
@export_file("*.tscn") var destino := ""
## Nombre del paso, en la escena de destino, junto al que aparece el protagonista.
@export var llegada_en_destino := ""
## Nombre de este paso, para recibir a quien llega desde la otra escena.
@export var nombre_de_llegada := ""
## Texto del aviso al acercarse.
@export var accion := "Ir a otra zona"
## Si tiene un encargo, el paso se abre cuando ese encargo está en curso o entregado.
@export var habilitado_por: Encargo

## Llegada pendiente después de cambiar de escena.
static var _llegada_pendiente := ""

var _zona: Interactuable


func _ready() -> void:
	_construir_poste()
	_zona = Interactuable.new()
	_zona.name = "Interactuable"
	_zona.accion = accion
	_zona.position.y = 0.8
	var forma := CollisionShape3D.new()
	var esfera := SphereShape3D.new()
	esfera.radius = 1.3
	forma.shape = esfera
	_zona.add_child(forma)
	_zona.usado.connect(_viajar)
	add_child(_zona)
	Encargos.cambiado.connect(_actualizar)
	_actualizar()
	if not nombre_de_llegada.is_empty() and _llegada_pendiente == nombre_de_llegada:
		_llegada_pendiente = ""
		_recibir.call_deferred()


func abierto() -> bool:
	return habilitado_por == null or Encargos.estado_de(habilitado_por) != Encargos.Estado.DISPONIBLE


func _actualizar() -> void:
	_zona.disponible = abierto()


func _viajar(_jugador: Jugador) -> void:
	if not abierto() or destino.is_empty():
		return
	Interfaz.en_travesia = true
	var velo := ColorRect.new()
	velo.color = Color(0.03, 0.04, 0.05, 0.0)
	velo.set_anchors_preset(Control.PRESET_FULL_RECT)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var capa := CanvasLayer.new()
	capa.layer = 50
	capa.add_child(velo)
	get_tree().root.add_child(capa)
	var fundido := velo.create_tween()
	fundido.tween_property(velo, "color:a", 1.0, 0.35)
	await fundido.finished
	_llegada_pendiente = llegada_en_destino
	# Este nodo se borra con la escena vieja: se sigue con el árbol guardado.
	var arbol := get_tree()
	arbol.change_scene_to_file(destino)
	await arbol.scene_changed
	for i in 3:
		await arbol.physics_frame
	Interfaz.en_travesia = false
	var salida := velo.create_tween()
	salida.tween_property(velo, "color:a", 0.0, 0.35)
	salida.tween_callback(capa.queue_free)


func _recibir() -> void:
	for i in 4:
		await get_tree().physics_frame
	var jugador := get_tree().current_scene.get_node_or_null(^"Jugador") as Jugador
	if jugador == null:
		return
	var punto := global_position + global_basis.z * 2.0
	var suelo := Suelo.altura_en(self, punto.x, punto.z)
	if not is_nan(suelo):
		punto.y = suelo + 0.2
	jugador.teletransportar(punto)


func _construir_poste() -> void:
	var madera := ShaderMaterial.new()
	madera.shader = preload("res://shaders/toon.gdshader")
	madera.set_shader_parameter(&"color", Color("785743"))
	var cartel := ShaderMaterial.new()
	cartel.shader = preload("res://shaders/toon.gdshader")
	cartel.set_shader_parameter(&"color", Color("4d4839"))
	for parte in [[Vector3(0, 0.95, 0), Vector3(0.16, 1.9, 0.16), madera], [Vector3(0, 1.62, 0), Vector3(1.5, 0.42, 0.14), cartel]]:
		var vista := MeshInstance3D.new()
		var malla := BoxMesh.new()
		malla.size = parte[1]
		vista.mesh = malla
		vista.position = parte[0]
		vista.material_override = parte[2]
		add_child(vista)
