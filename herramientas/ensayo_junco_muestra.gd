extends SceneTree
## Arranque independiente; se ejecuta sin leer ni sobrescribir la partida habitual.
func _initialize() -> void: iniciar.call_deferred()

func iniciar() -> void:
	var guardado := root.get_node("Guardado")
	guardado.automatico = false
	guardado.ruta = "res://.godot/ensayo_junco_%d.json"%OS.get_process_id()
	change_scene_to_file("res://mundo/junco_muestra/Junco_Etapa1_Muestra.tscn")
	await scene_changed
	DisplayServer.window_set_title("Proyecto Emblema · Junco Etapa 1 · Muestra independiente")
	if "--verificar" in OS.get_cmdline_user_args():
		for i in 20:await physics_frame
		var bien: bool = current_scene.get_node("Jugador").is_on_floor() and not guardado.automatico and root.scaling_3d_scale==1.0
		print("MUESTRA_JUNCO_ARRANQUE: ",bien)
		quit(0 if bien else 1)
