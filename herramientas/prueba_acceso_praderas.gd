extends "res://herramientas/prueba_tablones_y_accesos.gd"
func correr() -> void:
	Sonido.silencio=true
	guardado=root.get_node("Guardado")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	gestor=root.get_node("Encargos")
	interfaz=root.get_node("Interfaz")
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await cuadros(45)
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	var albor: Node3D=mundo.get_node("Albor")
	var salida: Node3D=albor.get_node("SenderoDeSalidaAPraderas")
	jugador.teletransportar(salida.punto_en(-175)+Vector3.UP*.2)
	jugador.camara.rotation.y=0
	await cuadros(20)
	mover(Vector3(0,0,-1))
	await cuadros(90)
	verificar(jugador.global_position.z>salida.punto_en(-179).z,"el guardia bloquea físicamente el paso cerrado")
	jugador.doble_salto=true
	Input.action_press("saltar");await cuadros(2);Input.action_release("saltar")
	await cuadros(15)
	Input.action_press("saltar");await cuadros(2);Input.action_release("saltar")
	await cuadros(75)
	mover(Vector3.ZERO)
	verificar(jugador.global_position.z>salida.punto_en(-179).z,"no se puede saltar el control ni atravesarlo")
	verificar(albor.contiene(jugador.global_position),"el sendero conserva el perfil visual del pueblo")
	gestor.desde_diccionario({"encargos":registros_previos()})
	await cuadros(20)
	await andar(salida.punto_en(-176)+Vector3.UP*.15,salida.punto_en(-184),"paso abierto del guardia")
	jugador.camara.rotation.y=0
	mover(Vector3(0,0,-1))
	var fin := Time.get_ticks_msec()+4500
	while albor.contiene(jugador.global_position) and Time.get_ticks_msec()<fin:await physics_frame
	mover(Vector3.ZERO)
	await cuadros(80)
	verificar(not albor.contiene(jugador.global_position) and Vector2(jugador.global_position.x+62,jugador.global_position.z+166).length()<2,"salir lleva al camino exterior separado de la ciudad")
	var acceso: Node3D=mundo.get_node("EntradaAAlborDesdePraderas")
	jugador.teletransportar(acceso.global_position-Vector3(3,0,0)+Vector3.UP*.2)
	await cuadros(20)
	acceso._al_usar(jugador)
	await cuadros(100)
	verificar(albor.contiene(jugador.global_position) and not interfaz.en_travesia,"retorno seguro desde Praderas sin bucle de viajes")
	print("ACCESO_PRADERAS_FINAL: ",fallos==0," · ",total," comprobaciones")
	quit(0 if fallos==0 else 1)
