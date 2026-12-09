extends "res://herramientas/prueba_tablones_y_accesos.gd"
## Capturas de la aventura y su interfaz fuera de pantalla; no usa la partida personal.
var salida := "../RevisionTablones/Capturas"
func foto(nombre: String) -> void:
	await cuadros(45)
	RenderingServer.force_draw()
	await process_frame
	print("REVISION_FOTO: ",nombre," = ",root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))==OK)
func correr() -> void:
	DirAccess.make_dir_recursive_absolute(salida)
	root.position = Vector2i(-20000,-20000)
	root.size = Vector2i(1600,1000)
	guardado = root.get_node("Guardado")
	guardado.automatico = false
	guardado.reiniciar_progreso()
	Sonido.silencio = true
	gestor = root.get_node("Encargos")
	interfaz = root.get_node("Interfaz")
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await cuadros(45)
	mundo = current_scene
	jugador = mundo.get_node("Jugador")
	gestor.desde_diccionario({"encargos":registros_previos()})
	var bardo: CharacterBody3D = mundo.get_node("Bardo")
	bardo.unido = true
	bardo._actualizar()
	var albor: Node3D = mundo.get_node("Albor")
	jugador.teletransportar(albor.convertir(Vector3(-14,2,-140)))
	jugador.camara.rotation.y = -.3
	jugador.camara.centrar()
	await foto("01_Albor_calle_y_acompanante")
	var inspeccion := Camera3D.new()
	inspeccion.environment = albor.ambiente
	inspeccion.fov = 45
	mundo.add_child(inspeccion)
	inspeccion.global_position = albor.convertir(Vector3(32,35,-99))
	inspeccion.look_at(albor.convertir(Vector3(-5,2,-142)))
	inspeccion.make_current()
	await foto("02_Albor_distribucion_y_muelle")
	inspeccion.queue_free()
	jugador.get_node("Camara/Brazo/Lente").make_current()
	var casa: Node3D = mundo.get_node("Riscabruna").etapas[0].edificios.A06
	jugador.teletransportar(casa.to_global(Vector3(0,.4,1.2)))
	jugador.camara.rotation.y = casa.global_rotation.y
	jugador.camara.centrar()
	await foto("03_Riscabruna_habitante_de_frente")
	interfaz._abrir_pausa(0)
	interfaz.get_node("Pausa").mostrar_pagina(3)
	await foto("04_Tab_companeros")
	interfaz._cerrar_pausa()
	await create_timer(.3).timeout
	gestor.desde_diccionario({"encargos":[]})
	interfaz.abrir_tablon(mundo.get_node("Tablon"))
	await foto("05_Tablon_de_encargos")
	interfaz._cerrar_tablon()
	await create_timer(.3).timeout
	interfaz.dialogo._mostrar("Bardo viajero","Un descanso y una canción hacen más corto el camino. Seguí, que ya volveremos a encontrarnos.")
	interfaz.dialogo._terminar_de_escribir()
	await foto("06_Dialogo_con_retrato")
	interfaz.dialogo.cerrar()
	quit()
