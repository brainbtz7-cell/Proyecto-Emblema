extends "res://herramientas/captura_pueblos_costa.gd"
func correr() -> void:
	salida = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(salida)
	root.position = Vector2i(-20000,-20000)
	root.size = Vector2i(1600,900)
	root.get_node("Guardado").automatico = false
	root.get_node("Guardado").ruta = "res://.godot/foto_continuidad_%d.json"%OS.get_process_id()
	Sonido.silencio = true
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	for i in 45:await physics_frame
	var jugador: CharacterBody3D = current_scene.get_node("Jugador")
	var continente: Node3D = current_scene.get_node("Terreno")
	await colocar(jugador,Vector3(43,continente.altura_en(43,34)+.15,34),-PI/2)
	await foto("01_Entrada_sin_arco")
	await colocar(jugador,Vector3(-23,1.4,908),PI/2)
	await foto("02_Junco_mirando_a_Bajios")
	await colocar(jugador,Vector3(105,1.5,906),-PI/2)
	await foto("03_Muelle_rio_y_otra_orilla")
	await colocar(jugador,Vector3(40,1.4,904))
	var inspeccion := Camera3D.new()
	inspeccion.environment = preload("res://mundo/junco/ambiente_junco.tres")
	inspeccion.far = 500
	inspeccion.fov = 65
	current_scene.add_child(inspeccion)
	inspeccion.global_position = Vector3(85,54,962)
	inspeccion.look_at(Vector3(80,1,900))
	inspeccion.make_current()
	await foto("04_Junco_ribera_inspeccion")
	var registros: Array[Dictionary] = []
	for id: StringName in preload("res://encargos/cadenas/puerto_junco.tres").encargos:
		var e: Resource = load("res://encargos/%s.tres"%id)
		registros.append({"id":str(id),"estado":3,"avance":e.cantidad})
	root.get_node("Encargos").desde_diccionario({"encargos":registros})
	for i in 20:await physics_frame
	var albor: Node3D = current_scene.get_node("Albor")
	await colocar(jugador,albor.convertir(Vector3(22,1.5,-142)),-PI/2)
	await foto("05_Albor_rio_y_continente")
	registros.resize(5)
	registros.append({"id":"puerto_junco_tablon_rescate","estado":1,"avance":0})
	root.get_node("Encargos").desde_diccionario({"encargos":registros})
	for i in 20:await physics_frame
	var bastion: Node3D = current_scene.get_node("RamaKlaimyr").recinto
	await colocar(jugador,bastion.to_global(Vector3(-20,1.4,10)),-PI/2)
	await foto("06_Bastion_camara_jugable")
	current_scene.get_node("RamaKlaimyr").incursion._gracia = 999
	await colocar(jugador,bastion.to_global(Vector3(18,1.4,3)),0)
	await foto("06b_Bastion_cautiverio")
	inspeccion.global_position = bastion.to_global(Vector3(26,35,42))
	inspeccion.look_at(bastion.to_global(Vector3(0,1,0)))
	inspeccion.make_current()
	await foto("07_Bastion_inspeccion")
	quit()
