extends "res://herramientas/prueba_redisenio_salbruma.gd"
## Recorre las calzadas de la ciudad integrada con movimiento y colisión reales.

func caminar_urbano(distrito: Node3D,puntos: Array[Vector2]) -> void:
	jugador.teletransportar(distrito.to_global(Vector3(puntos[0].x,1.5,puntos[0].y)))
	jugador.camara.rotation.y = 0
	await fisica(15)
	Input.action_press("correr")
	for punto: Vector2 in puntos.slice(1):
		var destino: Vector3 = distrito.to_global(Vector3(punto.x,1.5,punto.y))
		var limite := Time.get_ticks_msec()+30000
		while Vector2(jugador.global_position.x-destino.x,jugador.global_position.z-destino.z).length()>.8 and Time.get_ticks_msec()<limite:
			mover(Vector2(destino.x-jugador.global_position.x,destino.z-jugador.global_position.z).normalized())
			await physics_frame
		mover(Vector2.ZERO)
		await fisica(5)
		verificar(Time.get_ticks_msec()<limite and jugador.is_on_floor() and not jugador.nadando,"calzada libre sin salto: "+str(distrito.name)+" "+str(punto))
		if Time.get_ticks_msec()>=limite:print("RUTA_OBSTACULO: ",distrito.to_local(jugador.global_position))
	Input.action_release("correr")

func correr() -> void:
	guardado = root.get_node("Guardado")
	gestor = root.get_node("Encargos")
	interfaz = root.get_node("Interfaz")
	guardado.automatico = false
	guardado.reiniciar_progreso()
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await fisica(25)
	enlazar()
	progresion_completa()
	var ciudad: Node3D = current_scene.get_node("Riscabruna")
	await caminar_urbano(ciudad.etapas[0],[Vector2(128,0),Vector2(19,0),Vector2(19,14),Vector2(63,14),Vector2(63,52)])
	await caminar_urbano(ciudad.etapas[1],[Vector2(-16,-10),Vector2(-134,-10)])
	print("RUTAS_RISCABRUNA_FINAL: %d comprobaciones · %d fallos"%[total,fallos])
	quit(0 if fallos==0 else 1)
