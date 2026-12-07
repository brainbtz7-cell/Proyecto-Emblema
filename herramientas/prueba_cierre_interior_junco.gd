extends "res://herramientas/prueba_cierre_junco.gd"
## El personaje intenta salir del recinto real, incluso con doble salto.
func intentar_salida(desde: Vector2,hasta: Vector2) -> void:
	var suelo := mundo.get_node("Junco/Terreno")
	jugador.teletransportar(Vector3(desde.x,suelo.altura_en(desde.x,desde.y)+.15,desde.y))
	jugador.camara.rotation.y = 0
	await fisica(18)
	var contacto := false
	var dentro := true
	for i in 180:
		var d := desde.direction_to(hasta)
		Input.action_press("mover_derecha",maxf(0,d.x))
		Input.action_press("mover_izquierda",maxf(0,-d.x))
		Input.action_press("mover_atras",maxf(0,d.y))
		Input.action_press("mover_adelante",maxf(0,-d.y))
		if i%40 in [0,12]: Input.action_press("saltar")
		if i%40 in [4,16]: Input.action_release("saltar")
		await physics_frame
		# El contorno de roca se curva hasta 2.7 m respecto del rectángulo de composición.
		dentro = dentro and mundo.get_node("Junco").contiene(jugador.position) and cierre.recinto.grow(3.5).has_point(Vector2(jugador.position.x,jugador.position.z))
		for j in jugador.get_slide_collision_count():
			var cuerpo := jugador.get_slide_collision(j).get_collider() as Node
			if cuerpo is StaticBody3D:contacto = true
	for accion in ["mover_derecha","mover_izquierda","mover_atras","mover_adelante","saltar"]:Input.action_release(accion)
	print("SALIDA_INTERIOR: ",desde," hacia ",hasta," queda en ",jugador.position)
	verificar(contacto and dentro and Vector2(jugador.position.x,jugador.position.z).distance_to(hasta)>4,"bloqueo físico desde el interior hacia "+str(hasta))

func correr() -> void:
	Sonido.silencio = true
	var guardado := root.get_node("Guardado")
	guardado.automatico = false
	guardado.ruta = OS.get_environment("TEMP").path_join("emblema_cierre_interior_%d.json"%OS.get_process_id())
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await fisica(50)
	mundo = current_scene
	jugador = mundo.get_node("Jugador")
	interfaz = root.get_node("Interfaz")
	cierre = mundo.get_node("Junco/CierreRocosoInterior")
	var r: Rect2 = cierre.recinto
	verificar_tramo("norte",r.position,Vector2(r.end.x,r.position.y))
	verificar_tramo("sur",Vector2(r.position.x,r.end.y),r.end)
	verificar_tramo("oeste norte",r.position,Vector2(r.position.x,903))
	verificar_tramo("oeste sur",Vector2(r.position.x,913),Vector2(r.position.x,r.end.y))
	for segmento in [[872,889.5],[894.5,903.5],[908.5,928]]:
		verificar_tramo("ribera",Vector2(105,segmento[0]+.5),Vector2(105,segmento[1]-.5))
	for z in [892,906]:
		verificar(not golpe_en_cierre(Vector3(101,2,z),Vector3(109,2,z)),"paso al muelle despejado "+str(z))
	verificar(not golpe_en_cierre(Vector3(-43,2,908),Vector3(-32,2,908)),"salida señalada despejada")
	for prueba in [[Vector2(0,878),Vector2(0,865)],[Vector2(42,922),Vector2(42,935)],[Vector2(-32,895),Vector2(-45,895)],[Vector2(99,899),Vector2(112,899)]]:
		await intentar_salida(prueba[0],prueba[1])
	var libres := true
	for roca: StaticBody3D in cierre.find_children("Roca_*","StaticBody3D",true,false):
		var huella: Rect2 = roca.get_meta("huella_roca")
		for arbol in cierre.arboles_adicionales:
			libres = libres and ((arbol-huella.get_center()).abs()-huella.size*.5).max(Vector2.ZERO).length() >= cierre.margen_arboles-.001
	verificar(libres and not cierre.arboles_adicionales.is_empty(),"rocas separadas de los árboles del pueblo")
	var paso := mundo.get_node("Junco/Llegada/RegresoABajios")
	jugador.teletransportar(Vector3(-28,1.5,908))
	jugador.camara.rotation.y = 0
	await fisica(12)
	Input.action_press("mover_izquierda")
	for i in 120:
		await physics_frame
		if interfaz.en_travesia:break
	Input.action_release("mover_izquierda")
	await fisica(130)
	verificar(jugador.position.distance_to(paso.destino.global_position)<1,"salir por Bajíos usa el fundido y llega al sendero")
	print("CIERRE_INTERIOR_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(1 if fallos else 0)
