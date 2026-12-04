extends SceneTree
## Entrada directa a Junco con progreso independiente; no carga ni sobrescribe la aventura.
func _initialize() -> void: iniciar.call_deferred()
func iniciar() -> void:
	var guardado := root.get_node("Guardado")
	guardado.automatico = false
	guardado.ruta = "res://.godot/ensayo_junco_tres_%d.json"%OS.get_process_id()
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	var junco := current_scene.get_node("Junco")
	for i in 30:await physics_frame
	if not junco.preparada:
		push_error("Junco no terminó de prepararse")
		quit(1)
		return
	var jugador := current_scene.get_node("Jugador") as CharacterBody3D
	jugador.teletransportar(junco.etapas[0].to_global(Vector3(-24,1.5,8)))
	jugador.camara.rotation.y = 0
	# Conserva distancia e inclinación de jugador.tscn, igual que la aventura habitual.
	DisplayServer.window_set_title("Proyecto Emblema · Puerto Junco · Pueblo completo · Partida aparte")
	if "--verificar" in OS.get_cmdline_user_args():
		for i in 20:await physics_frame
		print("JUNCO_CAMARA_INICIAL: ",rad_to_deg(jugador.camara.get_node("Brazo").rotation.x)," distancia=",jugador.camara.distancia)
		print("JUNCO_TRES_ARRANQUE: ",jugador.is_on_floor() and junco.preparada and root.scaling_3d_scale==1.0)
		quit()
