extends "res://herramientas/captura_junco_tres_etapas.gd"
func colocar(jugador: Node3D,p: Vector3,giro := 0.0) -> void:
	jugador.teletransportar(p)
	jugador.camara.rotation.y = giro
	jugador.camara.get_node("Brazo/Lente").make_current()
	for i in 25:await physics_frame
func correr() -> void:
	salida = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(salida)
	root.position = Vector2i(-20000,-20000)
	root.size = Vector2i(1600,900)
	root.get_node("Guardado").automatico = false
	root.get_node("Guardado").ruta = "res://.godot/capturas_costa_%d.json"%OS.get_process_id()
	Sonido.silencio = true
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	for i in 40:await physics_frame
	var jugador := current_scene.get_node("Jugador") as CharacterBody3D
	var continente := current_scene.get_node("Terreno") as Node3D
	var albor := current_scene.get_node("Albor") as Node3D
	var registros: Array[Dictionary] = []
	for id: StringName in preload("res://encargos/cadenas/puerto_junco.tres").encargos:
		var e: Resource = load("res://encargos/%s.tres"%id)
		registros.append({"id":str(id),"estado":3,"avance":e.cantidad})
	registros.append({"id":"la_voz_desenmascara_al_impostor","estado":1,"avance":0})
	root.get_node("Encargos").desde_diccionario({"encargos":registros})
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	await colocar(jugador,Vector3(43,continente.altura_en(43,34)+.15,34),-PI/2)
	await foto("01_Junco_vista_desde_el_camino")
	await colocar(jugador,Vector3(40,1.4,904))
	var inspeccion := Camera3D.new()
	inspeccion.environment = preload("res://mundo/junco/ambiente_junco.tres")
	inspeccion.fov = 60
	current_scene.add_child(inspeccion)
	inspeccion.global_position = Vector3(42,78,1000)
	inspeccion.look_at(Vector3(42,1,900))
	inspeccion.make_current()
	await foto("02_Junco_completo_inspeccion")
	await colocar(jugador,Vector3(43,1.4,903))
	await foto("03_Junco_camara_jugable")
	await colocar(jugador,Vector3(-44,continente.altura_en(-44,-132)+.15,-132),-PI/2)
	await foto("04_Albor_vista_desde_el_sendero")
	await colocar(jugador,albor.convertir(Vector3(-18,2.2,-142)))
	inspeccion.global_position = albor.convertir(Vector3(32,35,-99))
	inspeccion.look_at(albor.convertir(Vector3(-4,2,-141)))
	inspeccion.make_current()
	await foto("05_Albor_completo_inspeccion")
	await colocar(jugador,Vector3(-8,continente.altura_en(-8,29)+.15,29),-.35)
	await foto("06_Bajios_camara_jugable")
	await colocar(jugador,Vector3(-55,continente.altura_en(-55,-38)+.15,-38),-.4)
	await foto("07_Marismas_camara_jugable")
	await colocar(jugador,Vector3(-112,continente.altura_en(-112,-119)+.15,-119))
	await foto("08_Faros_camara_jugable")
	await colocar(jugador,Vector3(42,1.4,904))
	current_scene.get_node("InterfazDelMapa/Mapa")._abrir()
	await foto("09_Junco_plano_completo")
	quit()
