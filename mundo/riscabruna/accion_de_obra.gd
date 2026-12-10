extends Node3D
## Un puesto real de trabajo, con una única identidad de objetivo y marca de misión.
## Recurso compartido con el tablón y el diario.
@export var encargo: Encargo
## Identidad única de este trabajo dentro del encargo.
@export var clave: StringName
## Acción que se muestra al acercarse.
@export var titulo := "Revisar puesto"
## Detalle al realizar el trabajo, sin alterar su premio.
@export_multiline var texto := ""
## Color del acopio original de prueba.
@export var color := Color("b49772")
var _zona: Interactuable
var _marca: Sprite3D
var _ocupado := false

func _ready() -> void:
	_zona = Interactuable.new()
	_zona.name = "Interactuable"
	_zona.accion = titulo
	_zona.prioridad = 2
	var forma := CollisionShape3D.new()
	var alcance := SphereShape3D.new()
	alcance.radius = 1.6
	forma.shape = alcance
	forma.position.y = .8
	_zona.add_child(forma)
	add_child(_zona)
	_zona.usado.connect(_usar)
	_marca = Sprite3D.new()
	_marca.name = "ObjetivoPendiente"
	_marca.texture = preload("res://personajes/globo_de_encargo.svg")
	_marca.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_marca.pixel_size = .022
	_marca.position.y = 2
	_marca.modulate = Color("f3d15f")
	add_child(_marca)
	var mesa := MeshInstance3D.new()
	var caja := BoxMesh.new()
	caja.size = Vector3(1.0,.7,.65)
	mesa.mesh = caja
	mesa.position.y = .35
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1
	mesa.material_override = material
	add_child(mesa)
	# Una hoja o paquete sobre el acopio: nunca ocupa el eje de circulación.
	var contenido := MeshInstance3D.new()
	var hoja := BoxMesh.new()
	hoja.size = Vector3(.65,.035,.45)
	contenido.mesh = hoja
	contenido.position.y = .72
	var crema := StandardMaterial3D.new()
	crema.albedo_color = Color("e2d1a7")
	contenido.material_override = crema
	add_child(contenido)
	Encargos.cambiado.connect(_actualizar)
	_actualizar()

func _actualizar() -> void:
	var pendiente := Encargos.estado_de(encargo)==Encargos.Estado.ACTIVO and not Encargos.contado(encargo,clave)
	_zona.disponible = pendiente
	_marca.visible = pendiente

func _usar(_jugador: Jugador) -> void:
	if _ocupado or not _zona.disponible or Interfaz.ocupada():return
	_ocupado = true
	await Interfaz.dialogo.decir(titulo,texto)
	Interfaz.dialogo.cerrar()
	Encargos.contar(encargo.clave_de_conteo,clave)
	Guardado.solicitar_guardado()
	_ocupado = false
