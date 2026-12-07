extends "res://herramientas/prueba_riscabruna_bardo.gd"
## Cruza los límites en ambos sentidos usando el movimiento real.
func correr() -> void:
	Sonido.silencio = true
	guardado = root.get_node("Guardado")
	guardado.automatico = false
	guardado.ruta = OS.get_environment("TEMP").path_join("emblema_canteras_%d.json" % OS.get_process_id())
	interfaz = root.get_node("Interfaz")
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await fisica(30)
	enlazar()
	var ciudad := current_scene.get_node("Riscabruna")
	jugador.nivel_de_prueba = 3
	var anterior: Node3D = ciudad.get_node("CaminoMinero")
	for nombre in ["BordesClausurados","TerrazasRotas","FrenteProfundo"]:
		var siguiente: Node3D = ciudad.get_node(nombre)
		var ida := anterior.get_node("HaciaCanteras")
		var vuelta := siguiente.get_node("RegresoEste")
		verificar(ida.has_node("DestinoEnSuelo") == (anterior.name == "CaminoMinero"),"rótulo solo entre SubZonas")
		await cruzar(ida, anterior.global_position + Vector3(-27,1.4,0), siguiente)
		await recorrer_sector(siguiente)
		var zona: Area3D = siguiente.get_node("InspeccionDelDerrumbe")
		var inspeccion := [false]
		zona.connect("usado",func(_quien: Node3D) -> void: inspeccion[0] = true, CONNECT_ONE_SHOT)
		jugador.teletransportar(zona.global_position + Vector3(.5,.1,0))
		await fisica(16)
		await tecla()
		verificar(inspeccion[0] and jugador.is_on_floor(),"inspección con E desde suelo firme: "+nombre)
		var punto_guardado := jugador.global_position
		var nombre_anterior := anterior.name
		verificar(guardado.guardar(), "guardar en "+nombre)
		jugador.teletransportar(anterior.global_position + Vector3(0,1.4,0))
		await fisica()
		verificar(guardado.cargar(),"continuar desde el archivo temporal")
		await scene_changed
		await fisica(30)
		enlazar()
		ciudad = current_scene.get_node("Riscabruna")
		anterior = ciudad.get_node(NodePath(nombre_anterior))
		siguiente = ciudad.get_node(nombre)
		vuelta = siguiente.get_node("RegresoEste")
		verificar(Suelo.region_en(jugador,jugador.global_position) == siguiente and jugador.global_position.distance_to(punto_guardado) < 1 and jugador.is_on_floor(),"recuperar posición y apoyo en "+nombre)
		await cruzar(vuelta, siguiente.global_position + Vector3(27,1.4,0), anterior)
		anterior = siguiente
	print("CANTERAS: %d comprobaciones, %d fallos" % [total, fallos])
	quit(1 if fallos else 0)
