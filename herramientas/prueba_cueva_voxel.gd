extends SceneTree
## Comprueba la cueva de Voxel Tools: se genera el suelo y cavar abre un hueco.
## godot --headless --path . -s herramientas/prueba_cueva_voxel.gd

func _initialize() -> void:
	_correr.call_deferred()


func _correr() -> void:
	change_scene_to_file("res://mundo/pruebas/cueva_voxel.tscn")
	await scene_changed
	var escena := current_scene
	var jugador: Node3D = escena.get_node("Jugador")
	var fin := Time.get_ticks_msec() + 20000
	var suelo := NAN
	while Time.get_ticks_msec() < fin:
		await physics_frame
		suelo = Suelo.altura_en(escena, 0.0, 0.0)
		if not is_nan(suelo) and jugador.is_on_floor():
			break
	print("SUELO VÓXEL: %.2f  protagonista apoyado: %s" % [suelo, jugador.is_on_floor()])
	escena.cavar(Vector3(0.0, suelo, 0.0))
	for i in 60:
		await physics_frame
	var despues := Suelo.altura_en(escena, 0.0, 0.0)
	print("TRAS CAVAR: %.2f" % despues)
	var bien := not is_nan(suelo) and (is_nan(despues) or despues < suelo - 0.5)
	print("CUEVA VÓXEL: ", "OK" if bien else "FALLO")
	quit(0 if bien else 1)
