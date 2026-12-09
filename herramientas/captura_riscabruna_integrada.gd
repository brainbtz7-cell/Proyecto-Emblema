extends "res://herramientas/prueba_redisenio_salbruma.gd"
## Capturas de la aventura completa con un perfil temporal; sin editor ni depurador visible.
var carpeta := "../IntegracionRiscabruna/Capturas"

func foto(nombre: String) -> void:
	await fisica(20)
	await RenderingServer.frame_post_draw
	print("RISCABRUNA_CAPTURA: ",nombre," = ",root.get_texture().get_image().save_png(carpeta.path_join(nombre+".png"))==OK)

func correr() -> void:
	if not OS.get_cmdline_user_args().is_empty():carpeta = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(carpeta)
	root.position = Vector2i(-20000,-20000)
	root.size = Vector2i(1600,1000)
	guardado = root.get_node("Guardado")
	gestor = root.get_node("Encargos")
	interfaz = root.get_node("Interfaz")
	guardado.automatico = false
	guardado.reiniciar_progreso()
	guardado.ruta = "user://captura_urbana_sin_partida.json"
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await fisica(30)
	enlazar()
	progresion_completa()
	var ciudad: Node3D = current_scene.get_node("Riscabruna")
	for i in 2:
		jugador.teletransportar(ciudad.etapas[i].to_global(Vector3(86,1.5,0) if i==0 else Vector3(-86,1.5,-20)))
		jugador.camara.rotation.y = PI/2 if i==0 else 0.0
		jugador.camara.centrar()
		if i==0:await create_timer(5.0).timeout
		await foto("01_Carga_y_Oficios_aventura" if i==0 else "02_Canteros_y_Anclajes_aventura")
	var taberna: Node3D = ciudad.get_node("PlazaDeTalleres/Taberna")
	jugador.teletransportar(taberna.punto_de_atencion())
	jugador.camara.rotation.y = ciudad.etapas[0].edificios.A03.global_rotation.y
	jugador.camara.centrar()
	await foto("03_Taberna_y_servicio_original")
	jugador.teletransportar(ciudad.etapas[0].to_global(Vector3(90,1.5,-10)))
	await fisica(20)
	current_scene.get_node("InterfazDelMapa/Mapa")._abrir()
	await foto("04_Plano_y_servicios")
	current_scene.get_node("InterfazDelMapa/Mapa")._cerrar()
	quit()
