extends "res://herramientas/prueba_tablones_y_accesos.gd"
## Cubre los perfiles asignados en el mundo, la ribera de Junco y las huellas.
var salida := ""
var lente: Camera3D

func _initialize() -> void:
	for argumento: String in OS.get_cmdline_user_args():
		if argumento.begins_with("--salida="):salida=argumento.trim_prefix("--salida=")
	super._initialize()

func figura_de(actor: Node3D) -> Node3D:
	for nodo: Node3D in actor.find_children("*","Node3D",true,false):
		if nodo.get_script()!=null and nodo.get_script().resource_path=="res://personajes/figura_habitante.gd":
			return nodo
	return null

func comprobar_oficio(actor: Node3D,oficio: StringName) -> void:
	var figura := figura_de(actor)
	verificar(figura!=null and figura.oficio==oficio,"oficio "+str(oficio)+" en "+str(actor.name))

func distancia_horizontal(a: AABB,b: AABB) -> float:
	var separacion := (b.position-a.end).max(a.position-b.end).max(Vector3.ZERO)
	return Vector2(separacion.x,separacion.z).length()

func comprobar_rocas(muelle: Node3D,cierre: Node3D) -> void:
	var cajas: Array[AABB]=[]
	for malla: MeshInstance3D in cierre.find_children("*","MeshInstance3D",true,false):
		if malla.mesh!=null:cajas.append(malla.global_transform*malla.get_aabb())
	verificar(not cajas.is_empty(),"se miden las rocas visibles del perímetro generado")
	for casa: Node3D in muelle.solares:
		var visual := INF
		for malla: MeshInstance3D in casa.find_children("*","MeshInstance3D",true,false):
			if malla.mesh==null:continue
			var caja := malla.global_transform*malla.get_aabb()
			for roca: AABB in cajas:visual=minf(visual,distancia_horizontal(caja,roca))
		var fisica := INF
		for forma: CollisionShape3D in casa.find_children("*","CollisionShape3D",true,false):
			var local := AABB()
			if forma.shape is BoxShape3D:
				local=AABB(-forma.shape.size*.5,forma.shape.size)
			elif forma.shape is ConvexPolygonShape3D:
				var puntos: PackedVector3Array=forma.shape.points
				local=AABB(puntos[0],Vector3.ZERO)
				for p: Vector3 in puntos:local=local.expand(p)
			else:continue
			var caja := forma.global_transform*local
			for huella: Rect2 in cierre._huellas:
				var roca := AABB(Vector3(huella.position.x,0,huella.position.y),Vector3(huella.size.x,0,huella.size.y))
				fisica=minf(fisica,distancia_horizontal(caja,roca))
		verificar(visual>1.0 and fisica>1.0 and is_finite(visual+fisica),
			"%s libre de las rocas · visual %.2f m · colisión %.2f m"%[casa.name,visual,fisica])

func apuntar(origen: Vector3,objetivo: Vector3,fov := 42.0) -> void:
	lente.environment=jugador.camara.get_node("Brazo/Lente").environment
	lente.global_position=origen
	lente.fov=fov
	lente.look_at(objetivo)

func foto(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	var resultado := root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
	if resultado!=OK:verificar(false,"guardar "+nombre)

func clip_oficio(actor: Node3D,nombre: String) -> void:
	var figura := figura_de(actor)
	if figura==null:return
	jugador.teletransportar(actor.global_position+figura.global_basis.z.normalized()*5.5)
	await cuadros(18)
	var centro := figura.global_position+Vector3.UP*1.05
	var frente := -figura.global_basis.z.normalized()
	var lado := figura.global_basis.x.normalized()
	apuntar(centro+frente*3.8+lado*2+Vector3.UP*.55,centro,38)
	var brazos: Array[float]=[]
	var s: Skeleton3D=figura.esqueleto
	var hombro := s.find_bone("BrazoDerecho")
	var base := s.get_bone_rest(hombro).basis.get_rotation_quaternion()
	for i in 24:
		await create_timer(.14).timeout
		brazos.append(s.get_bone_pose_rotation(hombro).angle_to(base))
		await foto(nombre+"_%02d"%i)
	verificar(brazos.max()-brazos.min()>.10,"se observa un ciclo de trabajo de "+nombre)

func reiniciar_marcas() -> void:
	var mapa := mundo.get_node("HuellasDelPortavoz") as MultiMeshInstance3D
	mapa.multimesh.visible_instance_count=0
	mapa._siguiente=0

func revisar_en_movimiento(suelo_cantera: Node3D) -> void:
	DirAccess.make_dir_recursive_absolute(salida)
	var original := root.get_camera_3d()
	lente=Camera3D.new()
	lente.name="VistaDeRevision"
	mundo.add_child(lente)
	lente.make_current()
	jugador.teletransportar(Vector3(78,1.45,900))
	await cuadros(15)
	apuntar(Vector3(100,14,907),Vector3(83,2.0,880),49)
	await cuadros(9)
	await foto("01_casas_y_perimetro")
	apuntar(Vector3(90,5.5,920),Vector3(84,1.8,908),50)
	await foto("02_franja_de_los_secaderos")
	jugador.teletransportar(Vector3(74,1.45,900))
	jugador.camara.rotation.y=0.0
	await cuadros(15)
	reiniciar_marcas()
	for i in 28:
		mover(Vector3.RIGHT if i<17 else Vector3.ZERO)
		await create_timer(.13).timeout
		var p := jugador.global_position
		apuntar(p+Vector3(1.9,4.35,3.5),p+Vector3(-1.4,.45,0),43)
		await foto("03_huellas_%02d"%i)
	mover(Vector3.ZERO)
	await clip_oficio(mundo.get_node("Pescador"),"04_pescador")
	await clip_oficio(mundo.get_node("Pescadora"),"05_pescadora")
	await clip_oficio(mundo.get_node("Barquero"),"06_barquero")
	var reconstruccion: Node3D=mundo.get_node("Riscabruna/Reconstruccion")
	reconstruccion.escenas.append("llegada")
	await clip_oficio(mundo.get_node("Riscabruna/Reconstruccion/Constructor"),"07_maestro_de_obras")
	var p := suelo_cantera.global_position+Vector3(5,0,0)
	p.y=suelo_cantera.altura_en(p.x,p.z)+.12
	jugador.teletransportar(p)
	jugador.camara.rotation.y=0.0
	await cuadros(16)
	reiniciar_marcas()
	var marcas := mundo.get_node("HuellasDelPortavoz") as MultiMeshInstance3D
	for i in 21:
		mover(Vector3.RIGHT if i<15 else Vector3.ZERO)
		await create_timer(.13).timeout
		var punto := jugador.global_position
		apuntar(punto+Vector3(1.9,3.9,3.0),punto+Vector3(-1.4,.25,0),43)
		await foto("08_huellas_en_tierra_%02d"%i)
	mover(Vector3.ZERO)
	verificar(marcas.multimesh.visible_instance_count>=3 and marcas.multimesh.get_instance_custom_data(0).g<.05,
		"caminar sobre la tierra de Canteras deja marcas visibles")
	original.make_current()
	lente.queue_free()

func correr() -> void:
	guardado=root.get_node("Guardado")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	Sonido.silencio=true
	if change_scene_to_file("res://mundo/salbruma/salbruma.tscn")!=OK:
		quit(1)
		return
	await scene_changed
	await cuadros(35)
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	var junco := mundo.get_node("Junco") as Node3D
	var muelle := junco.get_node("Muelle") as Node3D
	verificar(junco.preparada and mundo.get_node("Albor").preparada,"los dos pueblos terminan de preparar")
	comprobar_oficio(mundo.get_node("Pescador"),&"pescador")
	comprobar_oficio(mundo.get_node("Pescadora"),&"redes")
	comprobar_oficio(mundo.get_node("Barquero"),&"barquero")
	comprobar_oficio(mundo.get_node("MercaderAlbor"),&"mercader")
	comprobar_oficio(mundo.get_node("InstructorAlbor"),&"instructor")
	comprobar_oficio(mundo.get_node("DescansoAlbor"),&"tabernera")
	comprobar_oficio(mundo.get_node("IntrigaAlbor/LiderAlbor"),&"lider")
	comprobar_oficio(mundo.get_node("Riscabruna/Reconstruccion/Constructor"),&"maestro_de_obras")
	var cierre := junco.get_node("CierreRocosoInterior") as Node3D
	comprobar_rocas(muelle,cierre)
	verificar(cierre.get_child_count()>=6 and muelle.get_node("Rocas").get_child_count()==0,
		"queda el perímetro sin la hilera interior del muelle")
	var palmeras := 0
	var arbustos := 0
	for sector: Node3D in junco.etapas:
		for planta: Node3D in sector.get_node("Vegetacion").get_children():
			if planta.is_in_group("palmeras_de_playa"):
				palmeras+=1
			elif planta.global_position.y>=.4:
				arbustos+=1
	verificar(arbustos==0 and palmeras>0,"los tres sectores de Junco quedan libres de arbustos y conservan palmeras")
	var almacen := muelle.get_node("Arquitectura/AlmacenDeRedes") as Node3D
	verificar(almacen.global_position.is_equal_approx(Vector3(88,1.25,879)),
		"el almacén se acerca al límite norte")
	jugador.teletransportar(almacen.global_position)
	junco._despejar_viviendas_del_muelle(jugador)
	verificar(jugador.global_position.distance_to(almacen.global_position)>4.0,
		"una posición antigua dentro del almacén se recupera en el sendero")

	var marcas := mundo.get_node("HuellasDelPortavoz") as MultiMeshInstance3D
	jugador.teletransportar(Vector3(74,1.45,900))
	await cuadros(14)
	verificar(marcas.multimesh.visible_instance_count==0,"un traslado sin caminar no imprime huellas")
	await andar(Vector3(74,1.45,900),Vector3(82,1.45,900),"centro de la ribera")
	var lote := marcas.multimesh
	verificar(lote.visible_instance_count>=5 and lote.instance_count==144,"el recorrido imprime un lote acotado de huellas")
	if DisplayServer.get_name()!="headless":
		var primera := lote.get_instance_custom_data(0)
		var segunda := lote.get_instance_custom_data(1)
		verificar(primera.g>.95 and segunda.g>.95 and not is_equal_approx(primera.b,segunda.b),
			"arena y lateral de pisadas alternado "+str([primera,segunda]))
	var estampadas := lote.visible_instance_count
	await cuadros(24)
	verificar(lote.visible_instance_count==estampadas,"detenerse no deja nuevas huellas")
	var cantera := mundo.get_node("Riscabruna/BordesClausurados/Terreno") as Node3D
	verificar(marcas._tono_del_suelo(cantera,cantera.global_position)==0.0,"las Canteras reciben marcas de tierra")
	verificar(marcas._tono_del_suelo(null,Vector3.ZERO)<0.0,"un puente o un piso ajeno al terreno rechaza las marcas")
	jugador.estilo_de_pelea=EstiloDelExplorador.new()
	jugador.whiskerwolf_reclutado=true
	jugador._actualizar_acompanante_domador()
	var companero: CharacterBody3D=jugador.acompanante_domador
	reiniciar_marcas()
	await andar(Vector3(74,1.45,900),Vector3(82,1.45,900),"ribera con el Whiskercat")
	await cuadros(35)
	var con_patas := lote.visible_instance_count
	verificar(con_patas>=estampadas+4,"la marcha del acompañante añade sus marcas al lote del Portavoz")
	if DisplayServer.get_name()!="headless":
		var patas := 0
		for i in con_patas:
			if lote.get_instance_custom_data(i).a>1.5:patas+=1
		verificar(patas>=4,"las marcas del Whiskercat usan la silueta de almohadillas")
	companero.reunirse()
	await cuadros(25)
	verificar(lote.visible_instance_count==con_patas,"reunirse y quedarse quieto no añade huellas")
	jugador.whiskerwolf_reclutado=false
	jugador._actualizar_acompanante_domador()
	if not salida.is_empty() and DisplayServer.get_name()!="headless":
		await revisar_en_movimiento(cantera)
	print("OFICIOS_Y_HUELLAS_FINAL controles=",total," fallos=",fallos)
	quit(1 if fallos else 0)
