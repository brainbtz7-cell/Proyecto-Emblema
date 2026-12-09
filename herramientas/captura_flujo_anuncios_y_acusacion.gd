extends "res://herramientas/prueba_flujo_anuncios_y_acusacion.gd"
## Render de UI, objetivos y escena de acusación en la aventura real, fuera de pantalla.
var salida := "../FlujoEncargosAlbor/Capturas"
func foto(nombre: String) -> void:
	await cuadros(20)
	RenderingServer.force_draw()
	await process_frame
	print("FLUJO_FOTO: ",nombre," = ",root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))==OK)
func correr() -> void:
	DirAccess.make_dir_recursive_absolute(salida)
	root.position = Vector2i(-20000,-20000)
	root.size = Vector2i(1600,1000)
	guardado = root.get_node("Guardado")
	guardado.automatico = false
	guardado.reiniciar_progreso()
	gestor = root.get_node("Encargos")
	interfaz = root.get_node("Interfaz")
	Sonido.silencio = true
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await cuadros(45)
	mundo = current_scene
	jugador = mundo.get_node("Jugador")
	var base: Array[Dictionary] = [{"id":str(LOMOS.id),"estado":3,"avance":7}]
	gestor.desde_diccionario({"encargos":base})
	gestor.solicitar_contacto(DEFENSAS)
	jugador.teletransportar(mundo.get_node("Tablon").global_position+Vector3(1,.1,2))
	await cuadros(25)
	interfaz.abrir_tablon(mundo.get_node("Tablon"))
	seleccionar(DEFENSAS)
	await foto("01_Tablon_contacto_concreto")
	interfaz.tablon.mostrar_grupo(true)
	await foto("02_Tablon_completados")
	interfaz._cerrar_tablon()
	base.append({"id":str(DEFENSAS.id),"estado":1,"avance":0})
	base.append({"id":str(CUERO.id),"estado":1,"avance":2})
	gestor.desde_diccionario({"encargos":base})
	var defensa: Node3D = mundo.get_node("Defensas/Ribera")
	jugador.teletransportar(defensa.global_position+Vector3(0,.2,4))
	jugador.camara.rotation.y = 0
	jugador.camara.centrar()
	await foto("03_HUD_y_defensa_pendiente")
	var iniciales: Array[Dictionary] = []
	for id: StringName in preload("res://encargos/cadenas/puerto_junco.tres").encargos:
		var encargo: Resource = load("res://encargos/%s.tres"%id)
		iniciales.append({"id":str(id),"estado":3,"avance":encargo.cantidad})
	for id: String in ["puerto_albor_gruta_olvidada","puerto_albor_arena","puerto_albor_caparazones"]:iniciales.append({"id":id,"estado":1,"avance":0})
	iniciales.append({"id":"la_voz_desenmascara_al_impostor","estado":1,"avance":0})
	gestor.desde_diccionario({"encargos":iniciales})
	jugador.teletransportar(mundo.get_node("Albor").convertir(Vector3(4,2,-140)))
	jugador.camara.rotation.y = -.3
	jugador.camara.centrar()
	await foto("04_Cuatro_misiones_en_HUD")
	gestor.desde_diccionario({"encargos":datos_investigacion()})
	var bote: Node3D = mundo.get_node("BoteAAlbor")
	jugador.teletransportar(bote.global_position+Vector3.UP*.15)
	await cuadros(15)
	await create_timer(.25).timeout
	bote.get_node("Interactuable").usar(jugador)
	if not await esperar(func() -> bool:return interfaz.dialogo.abierto,15):
		print("FLUJO_FOTO_ERROR: no apareció la acusación")
		quit(1)
		return
	interfaz.dialogo._terminar_de_escribir()
	await foto("05_Profeta_y_multitud_vineta")
	await cerrar_texto()
	await create_timer(1.0).timeout
	await foto("06_Huida_automatica")
	var escena: Node3D = mundo.get_node("IntrigaAlbor/AcusacionYHuida")
	verificar(await esperar(func() -> bool:return escena.fase==3 and not interfaz.en_travesia,20),"captura: huida llega a salida")
	quit(0 if fallos==0 else 1)
