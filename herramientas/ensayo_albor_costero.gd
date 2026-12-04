extends SceneTree
## Pueblo actual con los siete encargos de Junco entregados, en una partida aparte.
func _initialize() -> void:iniciar.call_deferred()
func iniciar() -> void:
	var guardado := root.get_node("Guardado")
	guardado.automatico = false
	guardado.ruta = "res://.godot/ensayo_albor_%d.json"%OS.get_process_id()
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	for i in 35:await physics_frame
	var entregas: Array[Dictionary] = []
	for id: StringName in preload("res://encargos/cadenas/puerto_junco.tres").encargos:
		var encargo: Resource = load("res://encargos/%s.tres"%id)
		entregas.append({"id":str(id),"estado":3,"avance":encargo.cantidad})
	entregas.append({"id":"la_voz_desenmascara_al_impostor","estado":1,"avance":0})
	root.get_node("Encargos").desde_diccionario({"encargos":entregas})
	var jugador := current_scene.get_node("Jugador") as CharacterBody3D
	jugador.teletransportar(current_scene.get_node("Albor").convertir(Vector3(-18,2.15,-140.5)))
	jugador.camara.rotation.y = 0
	DisplayServer.window_set_title("Proyecto Emblema · Puerto Albor · Partida aparte")
	if "--verificar" in OS.get_cmdline_user_args():
		for i in 30:await physics_frame
		var bien: bool = current_scene.get_node("Albor").preparada and jugador.is_on_floor() and root.scaling_3d_scale==1.0
		for nombre in ["HabitanteDeAlbor","Barquero","Pescadora"]:
			bien = bien and current_scene.get_node(nombre+"/Interactuable").disponible
		print("ALBOR_ARRANQUE: ",bien)
		quit(0 if bien else 1)
