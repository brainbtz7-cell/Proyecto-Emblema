extends SceneTree
## Comprueba el paso entre Puerto Albor y las Praderas de Piedra (Terrain3D +
## FastNoise2): cerrado antes de la misión dorada de la montaña, ida y vuelta.
## godot --headless --path . -s herramientas/prueba_zonas.gd

const MONTANA := preload("res://encargos/la_voz_misterios_de_la_montana.tres")
var _fallos := 0


func _initialize() -> void:
	_correr.call_deferred()


func _verificar(condicion: bool, texto: String) -> void:
	print("OK · " if condicion else "FALLO · ", texto)
	if not condicion:
		_fallos += 1


func _correr() -> void:
	var encargos: Node = root.get_node("Encargos")
	encargos.desde_diccionario({})
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	for i in 10: await physics_frame
	var paso: Node = current_scene.get_node("PasoAPraderas")
	_verificar(not paso.abierto(), "El paso a las Praderas empieza cerrado")
	encargos.desde_diccionario({"encargos": [{"id": String(MONTANA.id), "estado": 1}]})
	_verificar(paso.abierto(), "Con Desentraña los misterios de la montaña en curso, el paso se abre")
	paso._viajar(current_scene.get_node("Jugador"))
	await scene_changed
	for i in 20: await physics_frame
	var praderas := current_scene
	_verificar(praderas.scene_file_path.ends_with("praderas_de_piedra.tscn"), "Se llega a las Praderas de Piedra")
	var jugador: Node3D = praderas.get_node("Jugador")
	var vuelta: Node3D = praderas.get_node("PasoAAlbor")
	_verificar(jugador.global_position.distance_to(vuelta.global_position) < 4.0 and jugador.is_on_floor(), "El protagonista aparece junto al poste, sobre el relieve (%s)" % jugador.global_position)
	vuelta._viajar(jugador)
	await scene_changed
	for i in 20: await physics_frame
	jugador = current_scene.get_node("Jugador")
	var poste: Node3D = current_scene.get_node("PasoAPraderas")
	_verificar(current_scene.scene_file_path.ends_with("salbruma.tscn") and jugador.global_position.distance_to(poste.global_position) < 4.0, "La vuelta deja al protagonista en Puerto Albor, junto al poste")
	print("ZONAS: ", "OK" if _fallos == 0 else "%d fallos" % _fallos)
	quit(0 if _fallos == 0 else 1)
