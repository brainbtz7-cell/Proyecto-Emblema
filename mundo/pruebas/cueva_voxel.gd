extends Node3D
## Prueba de Voxel Tools (addons/zylann.voxel), uno de los repos del reel: colinas
## de vóxeles que el protagonista puede cavar con la tecla de interactuar.
##
## La malla suave sale de Transvoxel y se simplifica con meshoptimizer (otro repo
## del reel, incluido dentro de Voxel Tools).
##
## ESCENA DE PRUEBA, NO CANON: el Documento Maestro no tiene terreno destructible.
## Queda para evaluar si sirve más adelante (por ejemplo, en las Galerías Sin Luz).

## Radio, en metros, de cada hueco que se cava.
@export_range(0.5, 4.0, 0.1) var radio_de_excavacion := 1.6
## Distancia, en metros, delante del protagonista donde se cava.
@export_range(0.5, 4.0, 0.1) var alcance := 1.8

var terreno: Node3D
var _herramienta: Object

@onready var jugador: Jugador = $Jugador


func _ready() -> void:
	terreno = ClassDB.instantiate(&"VoxelTerrain") as Node3D
	terreno.name = "TerrenoVoxel"
	var ruido := FastNoiseLite.new()
	ruido.frequency = 1.0 / 48.0
	ruido.fractal_octaves = 3
	var generador := ClassDB.instantiate(&"VoxelGeneratorNoise2D") as Resource
	generador.set(&"noise", ruido)
	generador.set(&"height_start", -4.0)
	generador.set(&"height_range", 22.0)
	var mallador := ClassDB.instantiate(&"VoxelMesherTransvoxel") as Resource
	mallador.set(&"mesh_optimization_enabled", true)
	terreno.set(&"generator", generador)
	terreno.set(&"mesher", mallador)
	terreno.set(&"generate_collisions", true)
	terreno.set(&"collision_layer", 1)
	terreno.set(&"max_view_distance", 96)
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/toon.gdshader")
	material.set_shader_parameter(&"color", Color("8a7a5e"))
	terreno.set(&"material_override", material)
	add_child(terreno)
	var visor := ClassDB.instantiate(&"VoxelViewer") as Node3D
	visor.name = "Visor"
	visor.set(&"view_distance", 96)
	jugador.add_child(visor)
	_herramienta = terreno.call(&"get_voxel_tool")
	_herramienta.set(&"channel", 1)  # Canal SDF: la superficie suave.
	_herramienta.set(&"mode", 1)  # Quitar.
	Interfaz.establecer_ubicacion("Cueva de vóxeles (prueba)", "Apretá E para cavar delante tuyo.")
	_apoyar_al_jugador.call_deferred()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed(&"interactuar") and not Interfaz.ocupada():
		cavar(jugador.global_position + Vector3.UP * 0.8 - jugador.modelo.global_basis.z * alcance)


## Quita una esfera de terreno en un punto del mundo.
func cavar(centro: Vector3) -> void:
	_herramienta.call(&"do_sphere", centro, radio_de_excavacion)


# Espera a que se genere el suelo bajo el protagonista y lo apoya encima.
func _apoyar_al_jugador() -> void:
	for i in 240:
		await get_tree().physics_frame
		var suelo := Suelo.altura_en(self, jugador.global_position.x, jugador.global_position.z)
		if not is_nan(suelo):
			jugador.teletransportar(Vector3(jugador.global_position.x, suelo + 0.3, jugador.global_position.z))
			return
