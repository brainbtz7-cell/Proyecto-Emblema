extends SceneTree
## Revisa la sustitución real, las empuñaduras y la independencia de la copia del duelo.
var fallos: Array[String] = []
var total := 0
var salida := "../PortavozJugable/Capturas"
func _initialize() -> void:
	call_deferred("_correr")
func verificar(valor: bool,descripcion: String) -> void:
	total += 1
	print("PORTAVOZ: ",descripcion," = ",valor)
	if not valor:fallos.append(descripcion)
func cuadros(n := 5) -> void:
	for i in n:await process_frame
func foto(nombre: String) -> void:
	if DisplayServer.get_name() == "headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
func _correr() -> void:
	Sonido.silencio = true
	var argumentos := OS.get_cmdline_user_args()
	if not argumentos.is_empty():salida = argumentos[0]
	DirAccess.make_dir_recursive_absolute(salida)
	root.size = Vector2i(1400,900)
	root.get_node("Interfaz").establecer_en_menu_principal(true)
	root.get_node("Pixelado").alto_interno = 900
	var mundo := Node3D.new();root.add_child(mundo);current_scene = mundo
	var ambiente := WorldEnvironment.new();ambiente.environment = Environment.new()
	ambiente.environment.background_mode = Environment.BG_COLOR;ambiente.environment.background_color = Color("394744")
	ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR;ambiente.environment.ambient_light_color = Color("d1d9cc");ambiente.environment.ambient_light_energy = .60;mundo.add_child(ambiente)
	var luz := DirectionalLight3D.new();luz.rotation_degrees = Vector3(-45,-30,0);luz.light_energy = 1.0;mundo.add_child(luz)
	var jugador: CharacterBody3D = load("res://jugador/jugador.tscn").instantiate();mundo.add_child(jugador);jugador.set_physics_process(false)
	var figura: FiguraPortavoz = jugador.get_node("Modelo")
	verificar(figura != null,"escena predeterminada usa el Portavoz nuevo")
	await cuadros(8)
	verificar(figura.esqueleto != null and figura.esqueleto.get_bone_count() == 24,"esqueleto completo importado")
	verificar(figura._ojos_visuales.size()==6,"ojos nuevos conservan seis piezas reconocidas")
	figura._proximo_parpadeo = -.01
	figura._process(0)
	verificar(figura._ojos_visuales.all(func(o: MeshInstance3D) -> bool: return not o.visible),"parpadeo cierra ambas miradas")
	figura._proximo_parpadeo = 1.0
	figura._process(0)
	verificar(figura._ojos_visuales.all(func(o: MeshInstance3D) -> bool: return o.visible),"parpadeo restituye ambas miradas")
	var forma: CapsuleShape3D = jugador.get_node("Colision").shape
	verificar(is_equal_approx(forma.radius,.3) and is_equal_approx(forma.height,1.5),"colisión de juego conservada")
	var camara := Camera3D.new();mundo.add_child(camara);camara.current = true
	camara.position = Vector3(2.5,2.0,-4.3);camara.look_at(Vector3(0,1.0,0));camara.fov = 36
	var arma: ArmaDelGuerrero
	for hijo in figura.get_node("Inclinacion/Giro/Torso").get_children():
		if hijo is ArmaDelGuerrero:arma = hijo
	verificar(arma != null,"arma del estilo instalada")
	var gestos := GestosDeCombate.new();mundo.add_child(gestos)
	var blanco := Node3D.new();mundo.add_child(blanco);blanco.position = Vector3(0,0,-2.8)
	for ident: String in ArmaDelGuerrero.ARMAS:
		arma.free();arma = ArmaDelGuerrero.new();arma.instalar(figura,ident)
		var poses: Array=[ArmaDelGuerrero.Postura.GUARDIA,ArmaDelGuerrero.Postura.ESTOCADA_BAJA,ArmaDelGuerrero.Postura.ALZAR,ArmaDelGuerrero.Postura.CAIMAN]
		if arma.doble():poses.append_array([ArmaDelGuerrero.Postura.CARGA,ArmaDelGuerrero.Postura.ESTOCADA])
		for pose: int in poses:
			arma.colocar(pose);await cuadros()
			for sufijo: String in ["Derecho","Izquierdo"]:
				var real := figura.punto_de_agarre(sufijo)
				var marca := (figura.get_node("Inclinacion/Giro/Torso/Brazo"+sufijo+"/Mano") as Node3D).global_position
				var error := real.distance_to(marca)
				print("AGARRE ",ident," ",pose," ",sufijo," error=",error)
				verificar(error<.035,"mano sigue empuñadura · "+ident+"/"+str(pose)+"/"+sufijo)
				var mano := figura.esqueleto.find_bone("Mano"+sufijo)
				var transversal := figura.esqueleto.global_basis*figura.esqueleto.get_bone_global_pose(mano).basis.x
				verificar(transversal.normalized().dot(arma.eje_de_agarre(sufijo))>.999,"palma orientada a su propia empuñadura · "+ident+"/"+str(pose)+"/"+sufijo)
			if pose == ArmaDelGuerrero.Postura.GUARDIA:await foto("guardia_"+ident)
		var impactos := [0]
		var origen := figura.position
		var impacto := func() -> void:
			impactos[0] += 1
			foto("impacto_"+ident)
		if arma.pesada():await gestos.corte(arma,figura,blanco,false,false,impacto)
		else:await gestos.estocada(arma,figura,blanco,0,false,false,impacto,false,true)
		verificar(impactos[0] == 1,"gesto de ataque existente resuelve una vez · "+ident)
		verificar(figura.position.distance_to(origen)<.001,"ataque regresa al lugar · "+ident)
	arma.free();arma = ArmaDelGuerrero.new();arma.instalar(figura,"war_spear");arma.colocar(arma.reposo());await cuadros()
	await foto("reposo")
	var muslo := figura.esqueleto.find_bone("MusloDerecho")
	var antes := figura.esqueleto.get_bone_pose_rotation(muslo)
	# Muestrear un ciclo completo evita comparar por azar dos apoyos equivalentes.
	var giro_maximo := 0.0
	figura.set_process(false)
	for i in 96:
		figura.animar(.016,Vector3(3,0,0),3,true,Vector3.ZERO)
		figura._process(.016)
		giro_maximo = maxf(giro_maximo,figura.esqueleto.get_bone_pose_rotation(muslo).angle_to(antes))
	figura.set_process(true)
	verificar(giro_maximo>.02,"marcha articula las piernas")
	await foto("marcha")
	figura.nadando = true;await cuadros(12)
	verificar(not arma.visible,"nado conserva equipo y aparta el arma visual")
	await foto("nado")
	figura.nadando = false;await cuadros(12)
	verificar(arma.visible,"arma vuelve al salir del agua")
	var copia := figura.duplicate() as FiguraPortavoz;mundo.add_child(copia);copia.position.x = 2
	await cuadros()
	verificar(copia.esqueleto != figura.esqueleto,"esqueleto propio para copia de combate")
	var quieto := figura.esqueleto.get_bone_pose_rotation(muslo)
	copia.esqueleto.set_bone_pose_rotation(muslo,Quaternion(Vector3.RIGHT,1))
	verificar(figura.esqueleto.get_bone_pose_rotation(muslo).is_equal_approx(quieto),"copia no modifica la pose original")
	verificar(figura.find_children("*","CollisionObject3D",true,false).is_empty(),"el modelo no introduce colisiones nuevas")
	jugador.queue_free();copia.queue_free();await cuadros(2)
	print("PORTAVOZ_JUGABLE_FINAL: ",total," comprobaciones, ",fallos.size()," fallos")
	quit(0 if fallos.is_empty() else 1)
