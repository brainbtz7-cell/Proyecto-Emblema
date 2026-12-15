extends SceneTree
## Comprueba el protagonista real, sus copias y el impacto único; capturas sólo si se piden.
var fallos: Array[String] = []
var total := 0
var capturas := false
var salida := ""
var mundo: Node3D
var figura: FiguraPortavozMeshy
var camara: Camera3D

func _initialize() -> void:
	call_deferred("correr")

func verificar(valor: bool,texto: String) -> void:
	total += 1
	print("MESHY ",texto," = ",valor)
	if not valor:fallos.append(texto)

func cuadros(cantidad := 3) -> void:
	for i in cantidad:await process_frame

func foto(nombre: String) -> void:
	if not capturas:return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))

func correr() -> void:
	Sonido.silencio = true
	root.get_node("Guardado").automatico = false
	root.get_node("Guardado").ruta = "user://ensayo_meshy_aislado.json"
	var argumentos := OS.get_cmdline_user_args()
	capturas = "--capturas" in argumentos and DisplayServer.get_name() != "headless"
	for argumento in argumentos:
		if argumento.begins_with("--salida="):salida = argumento.trim_prefix("--salida=")
	if capturas:DirAccess.make_dir_recursive_absolute(salida)
	root.size = Vector2i(1280,900)
	root.get_node("Interfaz").establecer_en_menu_principal(true)
	root.get_node("Pixelado").alto_interno = 900
	mundo = Node3D.new()
	root.add_child(mundo)
	current_scene = mundo
	var ambiente := WorldEnvironment.new()
	ambiente.environment = Environment.new()
	ambiente.environment.background_mode = Environment.BG_COLOR
	ambiente.environment.background_color = Color("343e42")
	ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color = Color("d8e0e0")
	ambiente.environment.ambient_light_energy = .65
	mundo.add_child(ambiente)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-45,-35,0)
	luz.light_energy = 1.0
	mundo.add_child(luz)
	camara = Camera3D.new()
	mundo.add_child(camara)
	camara.current = true
	camara.position = Vector3(2.7,1.9,-4.5)
	camara.look_at(Vector3(0,1,0))
	camara.fov = 34
	var jugador: CharacterBody3D = load("res://jugador/jugador.tscn").instantiate()
	mundo.add_child(jugador)
	jugador.set_physics_process(false)
	jugador.get_node("Camara").set_process(false)
	camara.current = true
	figura = jugador.get_node("Modelo") as FiguraPortavozMeshy
	verificar(figura != null,"jugador principal usa Meshy")
	if figura == null:quit(1);return
	await cuadros()
	verificar(figura.esqueleto.get_bone_count() == 35,"rig humanoide y cadena de cola")
	verificar(figura.animador.get_animation_list().size() == 13,"doce clips originales y reposo neutral")
	var colision: CapsuleShape3D = jugador.get_node("Colision").shape
	verificar(is_equal_approx(colision.radius,.3) and is_equal_approx(colision.height,1.5),"capsula de juego conservada")
	var malla := figura.find_child("KlaimyrMeshy",true,false) as MeshInstance3D
	var material := malla.mesh.surface_get_material(0) as StandardMaterial3D
	verificar(material != null and material.albedo_texture != null and material.normal_texture != null,"material texturizado con normales")
	verificar(figura.equipo_visible.montadas.has("tutorial_piece"),"proteccion inicial montada")
	await foto("00_proteccion_inicial")
	var inventario := jugador.get("equipo") as EquipoJugador
	for id: String in ["casco_sencillo","brazales_sencillos","protector_cola"]:inventario.recibir(id)
	for id: String in inventario.catalogo:inventario.equipar(id,10)
	figura.mostrar_equipo(inventario)
	verificar(figura.equipo_visible.montadas.size() == 4,"conjunto de cuatro piezas adaptadas")
	verificar(inventario.defensa_total() == 4,"las apariencias conservan un punto por pieza")
	for id: String in inventario.equipados.values():
		var grupo := figura.equipo_visible.montadas[id]
		var texturizadas := true
		for parte: MeshInstance3D in grupo.find_children("*","MeshInstance3D",true,false):
			var cuero := parte.mesh.surface_get_material(0) as StandardMaterial3D
			texturizadas = texturizadas and cuero != null and cuero.albedo_texture != null and cuero.albedo_texture.get_size() == Vector2(2048,2048)
		verificar(texturizadas,"apariencia Meshy con textura 2K: "+id)
	inventario.retirar("cabeza")
	figura.mostrar_equipo(inventario)
	verificar(not figura.equipo_visible.montadas.has("casco_sencillo") and malla.visible,"quitar arnes conserva el cuerpo visible")
	inventario.equipar("casco_sencillo",10)
	figura.mostrar_equipo(inventario)
	verificar(figura.equipo_visible.montadas.size() == 4 and inventario.defensa_total() == 4,"reequipar restaura apariencia y defensa")
	var torso := figura.equipo_visible.montadas["tutorial_piece"]
	var prenda: MeshInstance3D = torso.find_children("*","MeshInstance3D",true,false)[0]
	var caja := prenda.mesh.get_aabb()
	verificar(caja.end.y < 1.7 and caja.position.y > 1.0 and caja.size.x < .9,"peto ajustado al torso, sin invadir la cabeza")
	await cuadros()
	await foto("01_reposo_equipo")
	if capturas:
		camara.position = Vector3(-2.7,1.9,4.5)
		camara.look_at(Vector3(0,1,0))
		await foto("01b_equipo_espalda")
		camara.position = Vector3(2.7,1.9,-4.5)
		camara.look_at(Vector3(0,1,0))
	if "--solo-vista" in argumentos:
		jugador.queue_free()
		await cuadros()
		quit()
		return
	figura.set_process(false)
	var muslo := figura.esqueleto.find_bone("MusloDerecho")
	var antes := figura.esqueleto.get_bone_pose_rotation(muslo)
	var maximo := 0.0
	var origen := figura.position
	for i in 45:
		figura.animar(1.0/60,Vector3(0,0,-5.5),5.5,true,Vector3.ZERO)
		figura._process(1.0/60)
		maximo = maxf(maximo,antes.angle_to(figura.esqueleto.get_bone_pose_rotation(muslo)))
	verificar(maximo > .10,"caminar mueve piernas con el clip")
	verificar(figura._clip == figura.perfil.caminar,"marcha seleccionada")
	verificar(figura.position.is_equal_approx(origen),"clip no desplaza al controlador")
	await foto("02_marcha")
	figura.animar(.016,Vector3(0,0,-7.81),5.5,true,Vector3.ZERO,1.0)
	figura._process(.016)
	verificar(figura._clip == figura.perfil.correr,"carrera seleccionada")
	figura.animar(.016,Vector3.ZERO,5.5,true,Vector3.ZERO)
	figura._process(.016)
	figura.set_process(true)
	# Medir las guardias tras completar la mezcla de carrera a reposo.
	await create_timer(maxf(figura.perfil.mezcla,figura.perfil.mezcla_de_portado)+.05).timeout
	var arma := jugador.get("_arma_visible") as ArmaDelGuerrero
	for id: String in ["war_spear","trident","greatsword","war_axe","shortsword_dagger","dual_daggers","mace_shield","scepter_shield","whip","bow"]:
		arma.free()
		arma = ArmaDelGuerrero.new()
		arma.instalar(figura,id)
		arma.colocar(ArmaDelGuerrero.Postura.GUARDIA)
		await cuadros()
		var error_maximo := 0.0
		for sufijo: String in ["Derecho","Izquierdo"]:
			var punto: Vector3 = (figura.get_node("Inclinacion/Giro/Torso/Brazo"+sufijo+"/Mano") as Node3D).global_position
			error_maximo = maxf(error_maximo,punto.distance_to(figura.punto_de_agarre(sufijo)))
		verificar(error_maximo < .015,"agarres de "+id+" error="+str(error_maximo))
		var poses: Array[int] = []
		var p := ArmaDelGuerrero.Postura
		if id == "war_spear":poses = [p.ESTOCADA,p.ESTOCADA_BAJA,p.ESCORPION]
		elif id == "trident":poses = [p.EMPUJE_TRIDENTE,p.EMPUJE_BAJO_TRIDENTE,p.CARGA_TRIDENTE]
		elif id in ["war_axe","greatsword"]:poses = [p.ALZAR,p.PESADA]
		elif id in ["bow","scepter_shield"]:poses = [p.CARGA,p.INSIGNIA]
		else:poses = [p.ESTOCADA]
		for pose in poses:
			arma.colocar(pose)
			await cuadros(1)
			figura._process(0.0)
			var distancia := 0.0
			for sufijo: String in ["Derecho","Izquierdo"]:
				var punto: Vector3 = (figura.get_node("Inclinacion/Giro/Torso/Brazo"+sufijo+"/Mano") as Node3D).global_position
				distancia = maxf(distancia,punto.distance_to(figura.punto_de_agarre(sufijo)))
			verificar(distancia < .015,"pose "+id+"/"+str(pose)+" error="+str(distancia))
		arma.colocar(ArmaDelGuerrero.Postura.GUARDIA)
		await cuadros(1)
		if arma.con_escudo():
			for pose: int in [p.REPOSO,p.GUARDIA,p.INSIGNIA,p.ESTOCADA]:
				arma.colocar(pose)
				for paso in 24:figura._process(1.0/60)
				verificar_escudo(arma,pose)
		if id in ["war_spear","war_axe","bow"]:await foto("agarre_"+id)
		figura.set_process(false)
		figura.animar(.016,Vector3(0,0,-5.5),5.5,true,Vector3.ZERO)
		var contacto := 0.0
		for paso in 120:
			figura._process(1.0/60)
			for sufijo: String in ["Derecho","Izquierdo"]:
				var punto: Vector3 = (figura.get_node("Inclinacion/Giro/Torso/Brazo"+sufijo+"/Mano") as Node3D).global_position
				contacto = maxf(contacto,punto.distance_to(figura.punto_de_agarre(sufijo)))
		var hombro := figura.esqueleto.to_global(figura.esqueleto.get_bone_global_pose(figura.esqueleto.find_bone("BrazoDerecho")).origin)
		var palma := figura.punto_de_agarre("Derecho")
		verificar(hombro.y-palma.y > .25,"brazo bajado durante marcha "+id)
		verificar(contacto < .015,"equipo conserva agarres en marcha "+id+" error="+str(contacto))
		figura.animar(.016,Vector3.ZERO,5.5,true,Vector3.ZERO)
		for paso in 25:figura._process(1.0/60)
		verificar(is_zero_approx(figura._portado),"recupera postura al detenerse "+id)
		figura.set_process(true)
	figura.nadando = true
	await cuadros()
	verificar(not arma.visible,"nado conserva y oculta el arma")
	figura.nadando = false
	await cuadros()
	verificar(arma.visible,"arma reaparece al salir del agua")
	var gestos := GestosDeCombate.new()
	mundo.add_child(gestos)
	var blanco := Node3D.new()
	mundo.add_child(blanco)
	blanco.position = Vector3(0,0,-2)
	for id: String in ["greatsword","war_axe"]:
		arma.free()
		arma = ArmaDelGuerrero.new()
		arma.instalar(figura,id)
		var impactos := [0]
		var comienzo := figura.position
		var contacto := func() -> void:
			impactos[0] += 1
			foto("impacto_"+id)
		await gestos.corte(arma,figura,blanco,false,false,contacto)
		verificar(impactos[0] == 1,"un impacto para corte de "+id)
		verificar(figura.position.distance_to(comienzo) < .001,"corte vuelve al lugar "+id)
	var copia := figura.duplicate() as FiguraPortavozMeshy
	mundo.add_child(copia)
	copia.position.x = 3
	await cuadros()
	verificar(copia.esqueleto != figura.esqueleto,"copia con esqueleto independiente")
	verificar(copia.animador.get_animation("Walking") != figura.animador.get_animation("Walking"),"copia con biblioteca independiente")
	verificar(copia.equipo_visible.montadas.size() == 4,"copia conserva todo el equipo")
	var retrato := RetratoDeEquipo.new()
	root.add_child(retrato)
	retrato.size = Vector2(300,400)
	retrato.actualizar(jugador)
	await cuadros()
	verificar(retrato.modelo is FiguraPortavozMeshy,"inventario usa el modelo nuevo")
	verificar(retrato.modelo.equipo_visible.montadas.size() == 4,"inventario conserva las cuatro piezas")
	verificar(retrato.modelo.process_mode == Node.PROCESS_MODE_DISABLED,"retrato congelado sin locomocion o audio")
	retrato.limpiar()
	retrato.queue_free()
	var arena := ArenaDeCombate.new()
	root.add_child(arena)
	arena.presentar(figura,blanco,"war_spear")
	await cuadros()
	verificar(arena.modelo_propio is FiguraPortavozMeshy and arena.arma_propia != null,"arena principal conserva modelo y arma")
	arena.limpiar()
	arena.queue_free()
	jugador.queue_free()
	copia.queue_free()
	await cuadros()
	print("MESHY_FINAL: ",total," controles; ",fallos.size()," fallos")
	quit(0 if fallos.is_empty() else 1)

func verificar_escudo(arma: ArmaDelGuerrero,pose: int) -> void:
	var etiqueta := arma.id+"/"+str(pose)
	var indice := figura.esqueleto.find_bone("ManoIzquierdo")
	var reposo := figura.esqueleto.get_bone_rest(indice).basis.get_rotation_quaternion()
	var cambio := reposo.inverse()*figura.esqueleto.get_bone_pose_rotation(indice)
	# Aísla la torsión en el eje longitudinal: el contacto de la palma no detecta una muñeca invertida.
	var torsion := 2*atan2(absf(cambio.y),absf(cambio.w))
	verificar(torsion < deg_to_rad(70),"muneca sin media vuelta "+etiqueta+" grados="+str(rad_to_deg(torsion)))
	var maneral := arma.find_child("ManeralEscudo",true,false) as Node3D
	verificar(maneral != null and maneral.global_position.distance_to(figura.punto_de_agarre("Izquierdo")) < .015,"palma sobre maneral "+etiqueta)
