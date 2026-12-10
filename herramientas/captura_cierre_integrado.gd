extends "res://herramientas/prueba_cierre_del_acto.gd"
var salida_capturas := "C:/Users/Emi/Desktop/Emblema/Codex/CierreActoIntegrado20261210"
func foto(nombre: String) -> void:
	await cuadros(12)
	RenderingServer.force_draw()
	await process_frame
	root.get_texture().get_image().save_png(salida_capturas+"/"+nombre+".png")
func correr() -> void:
	root.position=Vector2i(-20000,-20000)
	root.size=Vector2i(1600,1000)
	Sonido.silencio=true
	guardado=root.get_node("Guardado")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	gestor=root.get_node("Encargos")
	interfaz=root.get_node("Interfaz")
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await cuadros(45)
	enlazar()
	var salida: Node3D=mundo.get_node("Albor/SenderoDeSalidaAPraderas")
	jugador.teletransportar(salida.punto_en(-170)+Vector3.UP*.2)
	jugador.camara.rotation.y=0
	await cuadros(30)
	await foto("albor_guardia")
	if "--solo-albor" in OS.get_cmdline_user_args():
		print("CAPTURA_ALBOR: true")
		quit()
		return
	await listo_para_misiones()
	for i in 3:cierre.ascenso.mostrar_paso(i,true)
	cierre.bienvenida=true
	cierre.actualizar()
	jugador.teletransportar(cierre.ascenso.to_global(Vector3(-21,3.8,2)))
	jugador.camara.rotation.y=0
	jugador.modelo.rotation.y=-PI/2
	await cuadros(30)
	await foto("ascenso_integrado")
	await iniciar_pelea()
	var combate: Control=interfaz.combate
	combate.pausa_de_resultado=.03
	combate.motor.tirar=func(_caras: int) -> int:return 1
	for i in 3:
		combate._accion("guardia")
		await esperar(func() -> bool:return not combate._ocupado and combate.motor.fase==MotorDeCombate.Fase.JUGADOR,"turno de captura")
	await foto("serrabeak_combate")
	combate._retirarse()
	await esperar(func() -> bool:return not cierre._ocupado,"cierre de captura de combate")
	cierre.resolucion="piedad"
	cierre.actualizar()
	jugador.teletransportar(cierre.cumbre.to_global(Vector3(27,1.5,0)))
	jugador.camara.rotation.y=0
	await cuadros(25)
	cierre.cumbre.get_node("LecturaDeLaTableta").usar(jugador)
	var fin := Time.get_ticks_msec()+6000
	while cierre.vision_paso<2 and Time.get_ticks_msec()<fin:
		await process_frame
		if interfaz.dialogo.abierto:
			interfaz.dialogo._terminar_de_escribir()
			await process_frame
			interfaz.dialogo._avanzado.emit()
	await cuadros(10)
	interfaz.dialogo._terminar_de_escribir()
	await foto("tableta_vision")
	await drenar(1)
	await drenar(1)
	print("CAPTURAS_CIERRE: true")
	quit()
