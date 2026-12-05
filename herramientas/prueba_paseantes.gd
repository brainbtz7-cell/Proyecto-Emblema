extends SceneTree
## Comprueba que la malla de navegación de Albor (Recast, dentro de Godot) se
## genera y que los vecinos caminan por ella.
## godot --headless --path . -s herramientas/prueba_paseantes.gd

func _initialize() -> void:
	_correr.call_deferred()


func _correr() -> void:
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	var paseantes: Node = current_scene.get_node("PaseantesAlbor")
	var fin := Time.get_ticks_msec() + 20000
	while paseantes.poligonos() == 0 and Time.get_ticks_msec() < fin:
		await physics_frame
	var poligonos: int = paseantes.poligonos()
	print("MALLA DE ALBOR: %d polígonos" % poligonos)
	var inicio: Array[Vector3] = []
	for vecino: Node3D in paseantes.vecinos():
		inicio.append(vecino.global_position)
	await create_timer(8.0).timeout
	var recorridos: Array[String] = []
	var se_movieron := 0
	for i in paseantes.vecinos().size():
		var distancia: float = paseantes.vecinos()[i].global_position.distance_to(inicio[i])
		recorridos.append("%.1f m" % distancia)
		if distancia > 1.0:
			se_movieron += 1
	print("VECINOS: ", recorridos)
	var bien := poligonos > 0 and se_movieron >= 1
	print("PASEANTES: ", "OK" if bien else "FALLO")
	quit(0 if bien else 1)
