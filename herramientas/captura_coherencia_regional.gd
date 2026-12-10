extends "res://herramientas/prueba_coherencia_regional.gd"
## Capturas de la aventura real; los estados se preparan expresamente para inspección visual.
var salida := "../CoherenciaActo1/Capturas"
func foto(nombre: String) -> void:
	await cuadros(20)
	RenderingServer.force_draw()
	await process_frame
	print("COHERENCIA_FOTO: ",nombre," = ",root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))==OK)
func registros_hasta(indice: int) -> Array[Dictionary]:
	var registros:=registros_previos()
	for i in indice:
		var e: Encargo=obra.ficha(obra.IDS[i])
		registros.append({"id":str(e.id),"estado":3,"avance":e.cantidad})
	registros.append({"id":"la_voz_piedad","estado":1,"avance":0})
	return registros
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
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	ciudad=mundo.get_node("Riscabruna")
	obra=ciudad.get_node("Reconstruccion")
	obra.escenas.assign(["aviso","llegada","plan","convocar","cierre"])
	var datos:=registros_hasta(2)
	for id: String in ["cazadores","minerales","relevo","manos"]:
		var e: Encargo=obra.ficha(id)
		datos.append({"id":str(e.id),"estado":1,"avance":0})
	gestor.desde_diccionario({"encargos":datos})
	jugador.teletransportar(ciudad.etapas[0].to_global(Vector3(56,1.45,0)))
	jugador.camara.rotation.y=0
	await foto("01_Carga_y_Oficios_misiones")
	interfaz.abrir_tablon(ciudad.etapas[0].get_node("TablonDeEncargos"))
	await foto("02_Tablon_contexto_y_pendientes")
	interfaz._cerrar_tablon()
	gestor.desde_diccionario({"encargos":registros_hasta(6)})
	gestor.aceptar(obra.ficha("union"))
	jugador.teletransportar(ciudad.etapas[0].to_global(Vector3(18,1.45,12)))
	jugador.camara.rotation.y=0
	await foto("03_Cuadrilla_y_apoyos_del_pasaje")
	gestor.contar(obra.ficha("union").clave_de_conteo,&"apoyo_0")
	gestor.contar(obra.ficha("union").clave_de_conteo,&"apoyo_1")
	await cuadros(18)
	obra.resolver_maniobra()
	await process_frame
	interfaz.dialogo._terminar_de_escribir()
	await foto("04_Convocatoria_del_constructor")
	await drenar()
	gestor.entregar(obra.ficha("union"))
	await foto("05_Paso_reabierto")
	gestor.desde_diccionario({"encargos":registros_hasta(10)})
	gestor.aceptar(obra.ficha("cobros"))
	gestor.contar(obra.ficha("cobros").clave_de_conteo,&"herramientas")
	gestor.contar(obra.ficha("cobros").clave_de_conteo,&"raciones")
	jugador.teletransportar(ciudad.etapas[1].to_global(Vector3(-81,1.45,-9)))
	jugador.camara.rotation.y=0
	await cuadros(18)
	obra.decidir_respaldo()
	await cuadros(2)
	interfaz.dialogo._terminar_de_escribir()
	await foto("06_Reclamo_publico")
	interfaz.dialogo._avanzado.emit()
	await cuadros(2)
	interfaz.dialogo._terminar_de_escribir()
	await foto("07_La_Voz_privada")
	interfaz.dialogo._avanzado.emit()
	await cuadros(3)
	interfaz.dialogo._terminar_de_escribir()
	await foto("08_Decision_con_consecuencia")
	await drenar()
	gestor.desde_diccionario({"encargos":registros_hasta(14)})
	obra.unido=true
	obra.respaldo=0
	obra.escenas.assign(["aviso","llegada","plan","convocar","cierre"])
	mundo.get_node("Bardo").unido=true
	await foto("09_Ambos_companeros_en_HUD")
	interfaz._pausa.show()
	interfaz._pausa.mostrar_pagina(interfaz._pausa.COMPANEROS)
	await cuadros(12)
	interfaz._pausa._interior.scroll_vertical=100000
	await foto("10_Companeros_y_memoria_del_vinculo")
	quit()
