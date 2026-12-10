extends "res://herramientas/prueba_agresion_al_remanente.gd"
var salida := "../RemanenteYMaestro/Capturas"
func foto(nombre: String) -> void:
	await cuadros(20)
	RenderingServer.force_draw()
	await process_frame
	print("REMANENTE_FOTO: ",nombre," = ",root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))==OK)
func correr() -> void:
	DirAccess.make_dir_recursive_absolute(salida)
	root.position=Vector2i(-20000,-20000)
	root.size=Vector2i(1600,1000)
	guardado=root.get_node("Guardado")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	gestor=root.get_node("Encargos")
	interfaz=root.get_node("Interfaz")
	Sonido.silencio=true
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await cuadros(45)
	enlazar_nuevo()
	obra.escenas.assign(["aviso","llegada","plan","convocar","cierre"])
	var datos:=registros_previos()
	for id: String in obra.IDS.slice(0,9):
		var e: Encargo=obra.ficha(id)
		datos.append({"id":str(e.id),"estado":3,"avance":e.cantidad})
	gestor.desde_diccionario({"encargos":datos})
	gestor.aceptar(obra.ficha("remanente"))
	jugador.teletransportar(representante.global_position+Vector3(0,.15,2.3))
	jugador.camara.rotation.y=0
	await cuadros(20)
	representante.get_node("Interactuable").usar(jugador)
	await hasta_opciones()
	await opciones_elegir(1)
	await esperar(func() -> bool:return interfaz.dialogo.abierto and interfaz.dialogo._nombre.text=="Maestro de obras","advertencia del Maestro")
	interfaz.dialogo._terminar_de_escribir()
	await foto("01_Advertencia_antes_de_atacar")
	await hasta_opciones()
	await foto("02_Confirmacion_con_consecuencias")
	await opciones_elegir(1)
	await esperar(func() -> bool:return interfaz.combate.visible and interfaz.combate.motor!=null,"combate real")
	await foto("03_Defensor_en_combate_actual")
	quit()
