extends SceneTree
## Ensayo jugable independiente: nunca abre ni reemplaza el archivo de la aventura habitual.
func _initialize() -> void: iniciar.call_deferred()

func iniciar() -> void:
	var guardado := root.get_node("Guardado")
	var encargos := root.get_node("Encargos")
	guardado.automatico = false
	guardado.ruta = "res://.godot/ensayo_bastion_%d.json"%OS.get_process_id()
	guardado.reiniciar_progreso()
	var filas: Array[Dictionary] = []
	var cadena := preload("res://encargos/cadenas/puerto_junco.tres")
	for i in 5:
		var encargo := load("res://encargos/%s.tres"%cadena.encargos[i]) as Encargo
		filas.append({"id":String(encargo.id),"estado":3,"avance":encargo.cantidad})
	filas.append({"id":"puerto_junco_tablon_rescate","estado":1,"avance":0})
	encargos.desde_diccionario({"encargos":filas})
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	for i in 25: await physics_frame
	var jugador := current_scene.get_node("Jugador") as CharacterBody3D
	var rama: Node3D = current_scene.get_node("RamaKlaimyr")
	jugador.teletransportar(rama.acceso_bastion.global_position+Vector3(0,.2,1))
	for i in 15: await physics_frame
	if "--verificar" in OS.get_cmdline_user_args():
		var bien: bool = not guardado.automatico and guardado.ruta!=guardado.RUTA and encargos.estado_de(preload("res://encargos/puerto_junco_tablon_rescate.tres"))==1 and rama.incursion.centinelas.size()==2 and jugador.global_position.x>100
		print("ENSAYO_SIGILO_ARRANQUE: ",bien)
		quit(0 if bien else 1)
		return
	DisplayServer.window_set_title("Proyecto Emblema · Ensayo del Bastión · Partida aparte")
	root.get_node("Interfaz").mostrar_aviso_contextual("Ensayo del Bastión","Esta partida de prueba es independiente. E en la barca para embarcar; acercate al pueblo si querés prepararte.")
