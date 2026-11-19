class_name ArenaDeCombate
extends SubViewportContainer
## Mundo de presentación propio: las posiciones de exploración nunca se trasladan.

## Posiciones X/Z: oeste es -X; norte es -Z.
@export var posicion_propia := Vector3(-2.6, 0, 2.2)
@export var posicion_rival := Vector3(2.6, 0, -2.2)
@export var posicion_camara := Vector3(0, 9, 14)
@export var mira := Vector3(0, 0.4, 0)
@export_range(1, 8) var tamano_pixel := 3

var vista: SubViewport
var camara: Camera3D
var escenario: Node3D
var modelo_propio: Node3D
var modelo_rival: Node3D
var marca: MeshInstance3D

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	stretch = true
	stretch_shrink = tamano_pixel
	vista = SubViewport.new()
	vista.own_world_3d = true
	vista.render_target_update_mode = SubViewport.UPDATE_WHEN_PARENT_VISIBLE
	add_child(vista)
	escenario = Node3D.new()
	vista.add_child(escenario)
	var entorno := WorldEnvironment.new()
	entorno.environment = Environment.new()
	entorno.environment.background_mode = Environment.BG_COLOR
	entorno.environment.background_color = Color("a9c9c7")
	entorno.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	entorno.environment.ambient_light_color = Color("c5d4c4")
	entorno.environment.ambient_light_energy = .35
	vista.add_child(entorno)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-55, -35, 0)
	luz.light_color = Color("fff5dd")
	luz.light_energy = .65
	luz.shadow_enabled = true
	vista.add_child(luz)
	_plano(Vector2(45, 45), -.16, Color("6a9a99"))
	_plano(Vector2(15, 11), -.01, Color("b6a178"))
	for i in 18:
		var piedra := MeshInstance3D.new()
		var malla := SphereMesh.new()
		malla.radius = .25 + .1 * (i % 3)
		malla.height = malla.radius * .8
		malla.radial_segments = 7
		malla.rings = 3
		piedra.mesh = malla
		piedra.material_override = _material(Color("7b8170"))
		piedra.position = Vector3(cos(i * TAU / 18) * 7.5, .07, sin(i * TAU / 18) * 5.5)
		vista.add_child(piedra)
	camara = Camera3D.new()
	camara.fov = 42
	vista.add_child(camara)
	camara.position = posicion_camara
	camara.look_at(mira)
	camara.current = true
	marca = MeshInstance3D.new()
	var aro := TorusMesh.new()
	aro.inner_radius = .43
	aro.outer_radius = .49
	aro.rings = 24
	aro.ring_segments = 8
	marca.mesh = aro
	var dorado := _material(Color("efc776"))
	dorado.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	marca.material_override = dorado
	marca.position = posicion_rival + Vector3.UP * .035
	marca.visible = false
	escenario.add_child(marca)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1
	return material

func _plano(tamano: Vector2, altura: float, color: Color) -> void:
	var plano := MeshInstance3D.new()
	var malla := PlaneMesh.new()
	malla.size = tamano
	plano.mesh = malla
	plano.material_override = _material(color)
	plano.position.y = altura
	vista.add_child(plano)

func presentar(propio: Node3D, rival: Node3D) -> void:
	limpiar()
	modelo_propio = propio.duplicate() as Node3D
	modelo_rival = rival.duplicate() as Node3D
	escenario.add_child(modelo_propio)
	escenario.add_child(modelo_rival)
	modelo_propio.position = posicion_propia
	modelo_rival.position = posicion_rival
	modelo_propio.rotation = Vector3.ZERO
	modelo_rival.rotation = Vector3.ZERO
	modelo_propio.look_at(posicion_rival)
	modelo_rival.look_at(posicion_propia)
	marca.visible = true

func limpiar() -> void:
	if is_instance_valid(marca):
		marca.visible = false
	for modelo in [modelo_propio, modelo_rival]:
		if is_instance_valid(modelo):
			modelo.get_parent().remove_child(modelo)
			modelo.queue_free()
	modelo_propio = null
	modelo_rival = null
