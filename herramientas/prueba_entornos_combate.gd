extends SceneTree
## Comprueba el fondo de cada lugar sin modificar sus escenas ni las reglas del duelo.

var fallos: Array[String] = []
var salida := ""

func _initialize() -> void:
	call_deferred("_correr")

func comprobar(valor: bool, texto: String) -> void:
	print("ENTORNO: ", texto, " = ", valor)
	if not valor:
		fallos.append(texto)

func esperar(cantidad := 8) -> void:
	for i in cantidad:
		await process_frame

func guardar(nombre: String) -> void:
	if salida.is_empty() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join(nombre + ".png"))

func _correr() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		salida = args[0]
		DirAccess.make_dir_recursive_absolute(salida)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1600, 900)
	var escena: Node3D = load("res://mundo/salbruma/salbruma.tscn").instantiate()
	root.add_child(escena)
	await esperar(30)
	var jugador: CharacterBody3D = escena.get_node("Jugador")
	var terreno: Node3D = escena.get_node("Terreno")
	var panel: Control = root.get_node("Interfaz").combate
	panel.pausa_de_resultado = 9999
	var lugares: Array[Vector2] = [TrazadoSalbruma.BAJIOS, TrazadoSalbruma.PUERTO, TrazadoSalbruma.MARISMAS, TrazadoSalbruma.CALETA]
	var nombres := ["Bajíos de Salbruma", "Puerto Junco", "Marismas del Caparazón", "Caleta de las Redes Rotas"]
	var huellas: Array[Vector3] = []
	for i in lugares.size():
		var punto := lugares[i]
		var propio := Vector3(punto.x - .5, float(terreno.altura_en(punto.x - .5, punto.y)), punto.y)
		jugador.teletransportar(propio)
		jugador.set_physics_process(false)
		var npc: CharacterBody3D = load("res://fauna/uscita.tscn").instantiate()
		escena.add_child(npc)
		npc.set_physics_process(false)
		npc.global_position = Vector3(punto.x + .5, terreno.altura_en(punto.x + .5, punto.y), punto.y)
		await esperar(6)
		var posicion_antes := jugador.global_position
		var mascara: int = jugador.camara.get_node("Brazo/Lente").cull_mask
		var suelo_antes: MeshInstance3D
		for hijo in terreno.get_children(true):
			if hijo is MeshInstance3D:
				suelo_antes = hijo
				break
		panel.iniciar(jugador.modelo, npc.get_node("Modelo"), "Uscita", 12, 4, ManiobrasDeCombate.Estilo.USCITA)
		panel.motor.tirar = func(_caras: int) -> int: return 1
		panel.motor.responder()
		panel.motor.avanzar()
		panel._ocupado = false
		panel._actualizar()
		await esperar(8)
		comprobar(panel.arena.entorno.nombre == nombres[i] and panel._lugar.text == nombres[i], "nombre y fondo: " + nombres[i])
		comprobar(panel.arena.entorno.piezas > 1, "geometría real copiada: " + nombres[i])
		comprobar(panel.arena.entorno.escena_origen == escena, "origen real: " + nombres[i])
		comprobar(panel.arena.entorno.find_children("*", "CollisionObject3D", true, false).is_empty(), "sin colisiones duplicadas")
		comprobar(panel.arena.entorno.find_children("*", "CharacterBody3D", true, false).is_empty(), "sin NPC adicionales")
		for boton in [panel._atacar, panel._guardia, panel._habilidades[0], panel._habilidades[1]]:
			comprobar(root.get_visible_rect().encloses(boton.get_global_rect()), "botones visibles: " + nombres[i])
		var propia: Vector2 = panel.arena.camara.unproject_position(panel.arena.modelo_propio.global_position)
		var rival: Vector2 = panel.arena.camara.unproject_position(panel.arena.modelo_rival.global_position)
		comprobar(propia.x < rival.x and propia.y > rival.y, "suroeste/noreste: " + nombres[i])
		huellas.append(panel.arena.entorno.origen)
		await guardar("entorno_%d" % (i + 1))
		if i == 0:
			panel._abrir_ficha(true)
			await esperar()
			await guardar("ficha_legible")
			panel._ficha.hide()
			root.size = Vector2i(1280, 720)
			await esperar(8)
			for boton in [panel._atacar, panel._guardia, panel._habilidades[0], panel._habilidades[1]]:
				comprobar(root.get_visible_rect().encloses(boton.get_global_rect()), "layout 1280x720")
			await guardar("layout_1280")
			root.size = Vector2i(1920, 1080)
			await esperar(8)
			await guardar("layout_1920")
			root.size = Vector2i(1600, 900)
		panel.arena.limpiar()
		panel.hide()
		npc.queue_free()
		await esperar(4)
		comprobar(jugador.camara.get_node("Brazo/Lente").cull_mask == mascara, "cámara de exploración restaurada")
		comprobar(jugador.global_position.distance_to(posicion_antes) < .2, "cuerpos de exploración intactos")
		comprobar(is_instance_valid(suelo_antes), "suelo original conservado")
	comprobar(huellas[0].distance_to(huellas[1]) > 50, "fondos obtenidos en lugares diferentes")
	print("ENTORNOS_FINAL: ", fallos.size(), " fallos")
	quit(0 if fallos.is_empty() else 1)
