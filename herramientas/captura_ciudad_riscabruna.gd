extends SceneTree
## Capturas del render real. Se ejecuta fuera del escritorio, sin depurador.
var ciudad: Node3D
var salida := "../CiudadRiscabruna/Capturas"

func _initialize() -> void:correr.call_deferred()

func cuadros(n: int) -> void:
	for i in n:await process_frame

func foto(nombre: String) -> void:
	await cuadros(18)
	await RenderingServer.frame_post_draw
	var error := root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
	print("CIUDAD_CAPTURA: ",nombre," guardada=",error==OK)

func correr() -> void:
	var argumentos := OS.get_cmdline_user_args()
	if not argumentos.is_empty():salida = argumentos[0]
	DirAccess.make_dir_recursive_absolute(salida)
	root.position = Vector2i(-20000,-20000)
	root.size = Vector2i(1600,1000)
	change_scene_to_file("res://mundo/riscabruna_ciudad/ciudad_riscabruna.tscn")
	await scene_changed
	ciudad = current_scene
	await cuadros(30)
	for i in 2:
		ciudad.jugador.teletransportar(ciudad.distritos[i].to_global(Vector3(71,1.5,0) if i==0 else Vector3(-71,1.5,-10)))
		await cuadros(10)
		if ciudad._revision:ciudad.alternar_revision()
		ciudad.alternar_revision()
		await foto("01_Carga_y_Oficios_conjunto" if i==0 else "02_Canteros_y_Anclajes_conjunto")
	if ciudad._revision:ciudad.alternar_revision()
	await caminar_vista(0,Vector3(78,1.5,0),PI/2)
	await foto("03_Calle_de_llegada")
	await caminar_vista(0,Vector3(50,1.5,-12),.10)
	await foto("04_Plaza_de_oficios")
	var taberna: Node3D = ciudad.distritos[0].edificios.A03
	ciudad.jugador.teletransportar(taberna.to_global(Vector3(0,.40,2.0)))
	await cuadros(20)
	await foto("05_Taberna_interior")
	await caminar_vista(1,Vector3(-86,1.5,-20),0)
	await foto("06_Plaza_alta")
	await caminar_vista(1,Vector3(-108,1.5,22),.35)
	await foto("07_Barrio_de_canteros")
	# Encuadres arquitectónicos identificados, además de las vistas de juego anteriores.
	ciudad.jugador.teletransportar(ciudad.distritos[0].to_global(Vector3(50,1.5,-12)))
	await cuadros(10)
	var centro := Vector3(46,4,-30)
	ciudad.vista.position = centro+Vector3(25,13,34)
	ciudad.vista.look_at(centro)
	ciudad.vista.current = true
	await foto("08_Taberna_y_oficios_arquitectura")
	ciudad.jugador.teletransportar(ciudad.distritos[1].to_global(Vector3(-86,1.5,-20)))
	await cuadros(10)
	centro = ciudad.distritos[1].to_global(Vector3(-83,4,-41))
	ciudad.vista.position = centro+Vector3(28,16,36)
	ciudad.vista.look_at(centro)
	await foto("09_Plaza_alta_arquitectura")
	root.get_node("Interfaz").hide()
	for capa: Node in ciudad.get_children():
		if capa is CanvasLayer:capa.hide()
	ciudad.jugador.hide()
	ciudad.jugador.set_physics_process(false)
	var pedestal := MeshInstance3D.new()
	var base := BoxMesh.new()
	base.size = Vector3(70,.2,70)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("aaa58d")
	material.roughness = 1
	base.material = material
	pedestal.mesh = base
	pedestal.position = Vector3(0,-.10,1000)
	ciudad.add_child(pedestal)
	for distrito: Node3D in ciudad.distritos:
		for casa: Node3D in distrito.edificios.values():
			var modelo := (load(casa.ficha.modelo) as PackedScene).instantiate() as Node3D
			modelo.position = Vector3(0,0,1000)
			ciudad.add_child(modelo)
			centro = Vector3(0,3.1,1000)
			var distancia := maxf(casa.w,casa.d)*1.75+7
			ciudad.vista.position = centro+Vector3(.42,.36,1).normalized()*distancia
			ciudad.vista.look_at(centro)
			await foto("Solar_"+str(casa.ficha.id))
			modelo.queue_free()
			await cuadros(1)
	quit()

func caminar_vista(distrito: int,p: Vector3,giro: float) -> void:
	ciudad.jugador.teletransportar(ciudad.distritos[distrito].to_global(p))
	ciudad.jugador.camara.distancia = 13
	ciudad.jugador.camara.rotation.y = giro
	ciudad.jugador.camara.get_node("Brazo").rotation.x = deg_to_rad(-35)
	ciudad.jugador.camara.centrar()
	await cuadros(20)
