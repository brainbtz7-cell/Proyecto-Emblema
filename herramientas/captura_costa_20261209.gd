extends "res://herramientas/prueba_redisenio_salbruma.gd"
## Render del Cayo, Albor y Bastión en perfil temporal y fuera del escritorio.
var carpeta := "../CorreccionesCosta/Capturas"
var inspeccion: Camera3D

func foto(nombre: String) -> void:
	await fisica(18)
	await RenderingServer.frame_post_draw
	print("COSTA_CAPTURA: ",nombre," = ",root.get_texture().get_image().save_png(carpeta.path_join(nombre+".png"))==OK)

func mirar(centro: Vector3,distancia: Vector3) -> void:
	inspeccion.position = centro+distancia
	inspeccion.look_at(centro)
	inspeccion.make_current()

func correr() -> void:
	root.position = Vector2i(-20000,-20000)
	root.size = Vector2i(1600,1000)
	DirAccess.make_dir_recursive_absolute(carpeta)
	guardado = root.get_node("Guardado")
	gestor = root.get_node("Encargos")
	interfaz = root.get_node("Interfaz")
	guardado.automatico = false
	guardado.reiniciar_progreso()
	guardado.ruta = "user://capturas_costa_sin_partida.json"
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await fisica(30)
	enlazar()
	progresion_completa()
	var datos: Dictionary = gestor.a_diccionario()
	for fila: Dictionary in datos.encargos:
		if fila.id=="puerto_albor_caparazones":fila.estado=1;fila.avance=0
	gestor.desde_diccionario(datos)
	inspeccion = Camera3D.new()
	inspeccion.far = 320
	inspeccion.near = .2
	inspeccion.fov = 45
	inspeccion.environment = preload("res://mundo/junco/ambiente_junco.tres")
	current_scene.add_child(inspeccion)
	jugador.teletransportar(Vector3(18,2,-107))
	await create_timer(4.0).timeout
	mirar(Vector3(20,0,-103),Vector3(21,28,32))
	await foto("01_Cayo_ampliado_y_siete_Krabchio")
	jugador.camara.get_node("Brazo/Lente").make_current()
	jugador.camara.distancia = 14
	jugador.camara.rotation.y = .45
	jugador.camara.centrar()
	await foto("02_Indicadores_amarillos_en_juego")
	var albor: Node3D = current_scene.get_node("Albor")
	jugador.teletransportar(albor.convertir(Vector3(-10,2.2,-142)))
	mirar(albor.convertir(Vector3(-5,1,-142)),Vector3(33,38,44))
	await foto("03_Albor_mas_espacioso_y_ayuntamiento")
	jugador.teletransportar(albor.convertir(Vector3(-30,2.2,-143)))
	jugador.camara.get_node("Brazo/Lente").make_current()
	jugador.camara.rotation.y = PI/2
	jugador.camara.centrar()
	await foto("04_Ayuntamiento_interior")
	datos.encargos.clear()
	var cadena := preload("res://encargos/cadenas/puerto_junco.tres")
	for i in 5:
		var e: Encargo = load("res://encargos/%s.tres"%cadena.encargos[i])
		datos.encargos.append({"id":str(e.id),"estado":3,"avance":e.cantidad})
	datos.encargos.append({"id":"puerto_junco_tablon_rescate","estado":1,"avance":0})
	gestor.desde_diccionario(datos)
	var rama: Node3D = current_scene.get_node("RamaKlaimyr")
	jugador.teletransportar(rama.recinto.to_global(Vector3(-22,1.5,9)))
	mirar(rama.recinto.to_global(Vector3(0,1.25,0)),Vector3(24,38,33))
	await foto("05_Bastion_tres_patrullas_y_acopios")
	quit()
