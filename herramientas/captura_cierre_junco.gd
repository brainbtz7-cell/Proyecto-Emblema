extends "res://herramientas/captura_pueblos_costa.gd"
func correr() -> void:
	salida = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(salida)
	root.position = Vector2i(-20000,-20000)
	root.size = Vector2i(1600,900)
	root.get_node("Guardado").automatico = false
	root.get_node("Guardado").ruta = "res://.godot/foto_cierre_%d.json"%OS.get_process_id()
	Sonido.silencio = true
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	for i in 45:await physics_frame
	var jugador: CharacterBody3D = current_scene.get_node("Jugador")
	var terreno: Node3D = current_scene.get_node("Terreno")
	await colocar(jugador,Vector3(40,terreno.altura_en(40,34)+.15,34),-PI/2)
	await foto("01_Paso_unico_camara_jugable")
	await colocar(jugador,Vector3(44,terreno.altura_en(44,46)+.15,46),-PI/2)
	await foto("02_Lateral_bloqueado_camara_jugable")
	var inspeccion := Camera3D.new()
	# Solo para inspeccionar el contorno completo, sin que las nubes tapen la vista superior.
	current_scene.get_node("Nubes").hide()
	inspeccion.environment = preload("res://mundo/junco/ambiente_junco.tres")
	inspeccion.far = 250
	inspeccion.fov = 60
	current_scene.add_child(inspeccion)
	inspeccion.global_position = Vector3(23,64,88)
	inspeccion.look_at(Vector3(78,1,32))
	inspeccion.make_current()
	await foto("03_Cierre_completo_inspeccion")
	quit()
