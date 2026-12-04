extends "res://herramientas/captura_junco_tres_etapas.gd"
## Usa la cámara jugable, con los encuadres reales de exterior e interiores.
func correr() -> void:
	var argumentos := OS.get_cmdline_user_args()
	salida = argumentos[0] if not argumentos.is_empty() else "../JuncoInteriores"
	DirAccess.make_dir_recursive_absolute(salida)
	root.position = Vector2i(-20000,-20000)
	root.size = Vector2i(1600,900)
	root.get_node("Guardado").automatico = false
	root.get_node("Guardado").ruta = "res://.godot/foto_interiores_%d.json"%OS.get_process_id()
	Sonido.silencio = true
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	var jugador := current_scene.get_node("Jugador") as CharacterBody3D
	var junco := current_scene.get_node("Junco")
	for i in 40:await physics_frame
	jugador.teletransportar(junco.etapas[0].to_global(Vector3(-24,1.5,8)))
	jugador.camara.rotation.y = 0
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	await foto("01_Junco_camara_aventura")
	var casa := current_scene.get_node("Junco/Plaza/Arquitectura/CasaDelJefe") as Node3D
	jugador.teletransportar(casa.to_global(Vector3(0,.9,.45)))
	for i in 55:await physics_frame
	await foto("02_Junco_casa_del_jefe_interior")
	var taberna := current_scene.get_node("DescansoJunco") as Node3D
	jugador.teletransportar(taberna.punto_de_atencion())
	jugador.camara.rotation.y = taberna.global_rotation.y+PI
	for i in 55:await physics_frame
	await foto("03_Junco_taberna_interior")
	var herreria := current_scene.get_node("HerreriaJunco") as Node3D
	jugador.teletransportar(herreria.to_global(Vector3(0,.28,-.4)))
	jugador.camara.rotation.y = herreria.global_rotation.y+PI
	for i in 55:await physics_frame
	await foto("04_Junco_herreria_interior")
	quit()
