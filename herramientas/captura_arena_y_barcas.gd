extends "res://herramientas/captura_pueblos_costa.gd"
func correr() -> void:
	salida = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(salida)
	root.position = Vector2i(-20000,-20000)
	root.size = Vector2i(1600,900)
	root.get_node("Guardado").automatico = false
	root.get_node("Guardado").ruta = "res://.godot/fotos_arena_%d.json"%OS.get_process_id()
	Sonido.silencio = true
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	for i in 45:await physics_frame
	var jugador: CharacterBody3D = current_scene.get_node("Jugador")
	var suelo: Node3D = current_scene.get_node("Terreno")
	await colocar(jugador,Vector3(41,suelo.altura_en(41,34)+.15,34),-PI/2)
	await foto("01_Junco_limite_y_fachadas")
	if "--limite" in OS.get_cmdline_user_args():
		quit()
		return
	await colocar(jugador,Vector3(-23,1.4,908),PI/2)
	await foto("02_Junco_vista_a_Bajios_misma_arena")
	await colocar(jugador,Vector3(-32,suelo.altura_en(-32,36)+.15,36),PI/2)
	await foto("03_Bajios_cesped_hacia_oeste")
	var mercado: Node3D = current_scene.get_node("Junco/Llegada/Arquitectura/CasaPrincipal")
	await colocar(jugador,mercado.to_global(Vector3(0,.9,5.7)))
	await foto("04_Mercado_fachada_completa")
	var taberna: Node3D = current_scene.get_node("DescansoJunco")
	await colocar(jugador,taberna.to_global(Vector3(0,.28,-taberna.planta.y*.5-1.2)),taberna.global_rotation.y+PI)
	await foto("05_Taberna_cubierta_en_galeria")
	var registros: Array[Dictionary] = []
	var cadena := preload("res://encargos/cadenas/puerto_junco.tres")
	for i in 5:
		var e: Resource = load("res://encargos/%s.tres"%cadena.encargos[i])
		registros.append({"id":str(e.id),"estado":3,"avance":e.cantidad})
	registros.append({"id":"puerto_junco_tablon_rescate","estado":1,"avance":0})
	root.get_node("Encargos").desde_diccionario({"encargos":registros})
	var barca: Node3D = current_scene.get_node("RamaKlaimyr").acceso_bastion.embarcacion
	await colocar(jugador,barca.to_global(Vector3(-1.1,1.3,-2.2)),-PI/2)
	await foto("06_Muelle_y_barca_fisica")
	await colocar(jugador,barca.punto_de_embarque(),-PI/2)
	await foto("07_A_bordo_E_al_Bastion")
	quit()
