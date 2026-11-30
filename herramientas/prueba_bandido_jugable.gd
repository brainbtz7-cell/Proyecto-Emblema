extends SceneTree
## Revisa el visual instalado, poses articuladas y la conexión con los gestos existentes.
var total := 0
var fallos := 0
var salida := "../BandidoJugable"
var jugador: CharacterBody3D
var modelo: Node3D

func _initialize() -> void:call_deferred("correr")
func verificar(valor: bool,texto: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("BANDIDO: ",texto," = ",valor)
func cuadros(n := 6) -> void:
	for i in n:await process_frame
func fisica(n := 10) -> void:
	for i in n:await physics_frame
func foto(nombre: String) -> void:
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
func hueso(nombre: String) -> Quaternion:
	return modelo.esqueleto.get_bone_pose_rotation(modelo.esqueleto.find_bone(nombre))
func finitos() -> bool:
	for i in modelo.esqueleto.get_bone_count():
		if not modelo.esqueleto.get_bone_global_pose(i).is_finite():return false
	return true

func correr() -> void:
	Sonido.silencio = true
	seed(29112026)
	var guardado: Node = root.get_node("Guardado")
	guardado.automatico = false
	guardado.reiniciar_progreso()
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():salida = args[0]
	DirAccess.make_dir_recursive_absolute(salida)
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await fisica(35)
	jugador = current_scene.get_node("Jugador")
	var grupo: Node3D = current_scene.get_node("Asaltantes")
	verificar(grupo.get_child_count()==8,"ocho apariciones conservadas")
	var rival: CharacterBody3D = grupo.get_child(0)
	for otro: CharacterBody3D in grupo.get_children():
		otro.set_physics_process(false)
		verificar(otro.get_node("Modelo") is FiguraBandidoRobusto,"robusto jugable instalado en cada asaltante")
		if otro.global_position.distance_to(grupo.global_position)<rival.global_position.distance_to(grupo.global_position):rival = otro
	modelo = rival.get_node("Modelo")
	verificar(modelo.esqueleto!=null and modelo.esqueleto.get_bone_count()==24,"esqueleto completo de 24 huesos")
	verificar(modelo.find_children("*","CollisionObject3D",true,false).is_empty(),"visual sin cuerpos físicos adicionales")
	verificar(is_equal_approx((rival.get_node("Colision").shape as CapsuleShape3D).height,1.8),"cápsula original conservada")
	verificar(rival.vida_de_combate==16 and rival.nivel_hostil==1,"estadísticas originales conservadas")
	var colores := false
	var pieles := 0
	var minimo := Vector3(INF,INF,INF)
	var maximo := Vector3(-INF,-INF,-INF)
	for pieza: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
		if pieza.skin!=null:pieles += 1
		var caja := pieza.get_aabb()
		if pieza.skin!=null and pieza.has_method("bake_mesh_from_current_skeleton_pose"):
			var visible_pose := pieza.call("bake_mesh_from_current_skeleton_pose") as ArrayMesh
			if visible_pose:caja = visible_pose.get_aabb()
		for esquina in 8:
			var punto := modelo.to_local(pieza.to_global(caja.get_endpoint(esquina)))
			minimo = minimo.min(punto)
			maximo = maximo.max(punto)
		for s in pieza.mesh.get_surface_count():
			var mat := pieza.mesh.surface_get_material(s) as StandardMaterial3D
			if mat and mat.vertex_color_use_as_albedo:colores = true
	verificar(pieles>20 and colores,"mallas con piel y pigmentos originales importados")
	print("BANDIDO_DIMENSIONES_POSE: ",maximo-minimo)
	verificar(maximo.y-minimo.y>1.7 and maximo.y-minimo.y<2.1,"escala de la geometría jugable coherente con el estudio")
	var copia := modelo.duplicate() as Node3D
	current_scene.add_child(copia)
	copia.position = Vector3(-170,30,70)
	await cuadros()
	verificar(copia.esqueleto!=modelo.esqueleto,"copia con esqueleto independiente")
	copia.free()
	var capitan: CharacterBody3D = load("res://personajes/capitan_klaimyr.tscn").instantiate()
	current_scene.add_child(capitan)
	capitan.position = Vector3(-180,30,75)
	verificar(capitan.get_node("Modelo") is FiguraCapitanOcre and capitan.modelo_visual!=rival.modelo_visual,"capitán usa el jefe ocre elegido y no el robusto común")
	capitan.queue_free()
	# Cámara real de juego, desde la entrada norte de este claro sin el cartel delante.
	var p := rival.global_position+Vector3(0,.1,2)
	p.y = Suelo.altura_en(rival,p.x,p.z)+.08
	jugador.teletransportar(p)
	jugador.camara.rotation.y = -.25
	jugador.camara.distancia = 6.5
	jugador.camara.brazo.rotation.x = -.40
	modelo.global_rotation.y = PI
	await fisica(20)
	await foto("01_caleta_reposo")
	# Acercamiento de QA: misma cámara orbital, centrada en el enemigo para ver su cuerpo completo.
	jugador.teletransportar(rival.global_position+Vector3(0,3,9))
	jugador.camara.objetivo = modelo
	jugador.camara.rotation.y = .45
	jugador.camara.distancia = 5.0
	jugador.camara.brazo.collision_mask = 0
	jugador.camara.centrar()
	await cuadros(15)
	await foto("01b_robusto_reposo")
	var rodilla := hueso("PiernaDerecho")
	modelo._fase = 0.0
	modelo.animar_movimiento(0,Vector3(0,0,-1),1,true)
	await create_timer(.50).timeout
	verificar(hueso("PiernaDerecho").angle_to(rodilla)>.01 and finitos(),"marcha flexiona rodilla con poses finitas")
	await foto("02_marcha")
	modelo.animar_movimiento(0,Vector3.ZERO,1,true)
	var brazo := hueso("BrazoDerecho")
	modelo.poner_guardia(true)
	await cuadros()
	verificar(hueso("BrazoDerecho").angle_to(brazo)>.3 and finitos(),"guardia articula brazos")
	await foto("03_guardia")
	modelo.poner_guardia(false)
	modelo.preparar_golpe(.18,.15,.32,1)
	await create_timer(.15).timeout
	await foto("04_anticipacion")
	await create_timer(.18).timeout
	verificar(modelo._golpe>.6 and hueso("BrazoDerecho").angle_to(brazo)>.5 and finitos(),"golpe sin arma extiende el brazo")
	await foto("05_golpe")
	await create_timer(.45).timeout
	verificar(is_zero_approx(modelo._golpe),"ataque recupera su pose")
	modelo.recibir_impacto(3,false)
	await cuadros(2)
	verificar(modelo._impacto>0 and finitos(),"reacción articulada al daño")
	await foto("06_impacto")
	await create_timer(.3).timeout
	modelo.animar_caida(.30)
	await create_timer(.32).timeout
	verificar(is_equal_approx(modelo._caida,1) and finitos(),"derrota articulada completa")
	await foto("07_derrota")
	modelo.restaurar_pose()
	await cuadros()
	verificar(is_zero_approx(modelo._caida) and is_zero_approx(modelo._golpe),"restauración cancela estados y tweens")
	# Contrato real de los gestos: un solo contacto y regreso sin desplazar la cápsula.
	var gestos: Node = load("res://efectos/gestos_de_combate.gd").new()
	current_scene.add_child(gestos)
	var contactos := [0]
	var inicio := modelo.transform
	var cuerpo := rival.transform
	await gestos.golpear(modelo,jugador.modelo,2,false,func() -> void:contactos[0] += 1)
	await create_timer(.1).timeout
	verificar(contactos[0]==1,"gesto existente emite un solo impacto")
	verificar(modelo.position.distance_to(inicio.origin)<.001 and rival.transform==cuerpo,"gesto recupera el modelo y conserva el cuerpo")
	verificar(finitos(),"poses finitas tras gesto integrado")
	modelo.restaurar_pose()
	guardado.automatico = false
	current_scene.queue_free()
	await cuadros()
	Sonido._cache.clear()
	print("BANDIDO_JUGABLE_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
