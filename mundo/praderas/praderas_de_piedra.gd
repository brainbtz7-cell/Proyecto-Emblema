extends Node3D
## Praderas de Piedra (Documento Maestro, 9.6: SubZona 9, 3 etapas, fauna de
## lagartos acorazados y aves rapaces cuadrúpedas).
##
## El relieve sale de FastNoise2 (herramientas/fastnoise2/generar_relieve.c) y lo
## dibuja Terrain3D (addons/terrain_3d), dos de los repos del reel. Se importa al
## cargar la escena, así no hace falta guardar los datos binarios de Terrain3D.
##
## PROVISIONAL: la forma del relieve, sus texturas y el tamaño. Las etapas, la
## fauna y la conexión con Puerto Albor todavía no están hechas.

const RELIEVE := "res://mundo/praderas/relieve.r32"
## Lado del mapa de alturas, en muestras (lo escribe generar_relieve.c).
const LADO := 512

## Diferencia de altura, en metros, entre la parte más baja y la más alta.
@export_range(1.0, 120.0, 0.5) var altura := 24.0
## Texturas del suelo (pradera y piedra) para Terrain3D.
@export var texturas: Array[Texture2D] = []

var terreno: Node3D

@onready var jugador: Jugador = $Jugador


func _ready() -> void:
	terreno = ClassDB.instantiate(&"Terrain3D") as Node3D
	terreno.name = "Terreno3D"
	add_child(terreno)
	_cargar_texturas()
	var datos := FileAccess.get_file_as_bytes(RELIEVE)
	var alturas := Image.create_from_data(LADO, LADO, false, Image.FORMAT_RF, datos)
	var esquina := Vector3(-LADO * 0.5, 0.0, -LADO * 0.5)
	terreno.get(&"data").call(&"import_images", [alturas, null, null], esquina, 0.0, altura)
	var inicio := jugador.global_position
	inicio.y = altura_en(inicio.x, inicio.z) + 0.3
	jugador.teletransportar(inicio)
	# Los postes de la escena se apoyan en el relieve recién importado.
	for hijo in get_children():
		if hijo is PasoEntreZonas:
			hijo.global_position.y = altura_en(hijo.global_position.x, hijo.global_position.z)
	Interfaz.establecer_ubicacion("Praderas de Piedra", "Por ahora, un terreno para recorrer.")


## Altura del terreno en un punto (x, z) del mundo.
func altura_en(x: float, z: float) -> float:
	var valor: float = terreno.get(&"data").call(&"get_height", Vector3(x, 0.0, z))
	return 0.0 if is_nan(valor) else valor


# La primera textura es la piedra y la segunda la pradera: el material automático
# de Terrain3D pinta la primera en las pendientes y la segunda en lo plano.
func _cargar_texturas() -> void:
	if texturas.is_empty():
		return
	var recursos: Object = terreno.get(&"assets")
	for i in texturas.size():
		var textura: Object = ClassDB.instantiate(&"Terrain3DTextureAsset")
		textura.set(&"name", ["piedra", "pradera"][mini(i, 1)])
		textura.set(&"albedo_texture", texturas[i])
		textura.set(&"uv_scale", 0.25)
		recursos.call(&"set_texture_asset", i, textura)
	var material: Object = terreno.get(&"material")
	material.set(&"auto_shader_enabled", true)
	material.set(&"world_background", 0)
	# Texturas sin suavizado, como el resto del mundo pixelado.
	material.set(&"texture_filtering", 1)
