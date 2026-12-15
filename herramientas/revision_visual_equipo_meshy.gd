extends SceneTree
## Banco visual aislado. Sólo ejecutarlo gráficamente con autorización del creador.
var figura: FiguraPortavozMeshy
var arma: ArmaDelGuerrero
var camara: Camera3D
var mundo: Node3D
var salida := ""
var etiqueta: Label
var extension_maxima := 1.0
var armas: Array[String] = ["war_spear","trident","greatsword","war_axe","mace_shield","scepter_shield","shortsword_dagger","dual_daggers","whip","bow"]

func _initialize() -> void:
	correr.call_deferred()

func foto(nombre: String, punto: Vector3 = Vector3(2.7,1.9,-4.5)) -> void:
	var foco := .98
	if is_instance_valid(arma) and arma.id == "scepter_shield":
		punto = Vector3(3.4,2.0,-6.7)
		foco = 1.40
	camara.position = figura.position+punto
	camara.look_at(figura.position+Vector3(0,foco,0))
	etiqueta.text = nombre.replace("_"," ")
	for i in 3:await process_frame
	if DisplayServer.get_name() == "headless" or salida.is_empty():return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))

func medir_extension() -> void:
	for sufijo: String in ["Derecho","Izquierdo"]:
		for nombre: String in ["Antebrazo","Mano"]:
			var indice := figura.esqueleto.find_bone(nombre+sufijo)
			var reposo := figura.esqueleto.get_bone_rest(indice).origin.length()
			if reposo > .001:
				extension_maxima = maxf(extension_maxima,figura.esqueleto.get_bone_pose_position(indice).length()/reposo)

func foto_del_remate(id: String) -> void:
	await create_timer(figura.perfil.duracion_corte*.42).timeout
	await foto(id+"_final_del_golpe",Vector3(3.8,1.6,-2.8))

func correr() -> void:
	root.get_node("Guardado").automatico = false
	root.get_node("Guardado").ruta = "user://revision_visual_meshy.json"
	root.get_node("Interfaz").establecer_en_menu_principal(true)
	root.get_node("Pixelado").alto_interno = 900
	Sonido.silencio = true
	for argumento in OS.get_cmdline_user_args():
		if argumento.begins_with("--salida="):salida = argumento.trim_prefix("--salida=")
		if argumento.begins_with("--armas="):
			var elegidas := argumento.trim_prefix("--armas=").split(",")
			for elegida in elegidas:
				if elegida not in armas:quit(1);return
			armas.assign(elegidas)
		if argumento.begins_with("--arma="):
			var elegida := argumento.trim_prefix("--arma=")
			if elegida not in armas:
				push_error("Arma de revisión desconocida: "+elegida)
				quit(1)
				return
			armas.assign([elegida])
	if not salida.is_empty():DirAccess.make_dir_recursive_absolute(salida)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1100,800)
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
	luz.shadow_enabled = true
	mundo.add_child(luz)
	var piso := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(24,24)
	piso.mesh = plano
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("a2a38c")
	material.roughness = 1
	piso.material_override = material
	mundo.add_child(piso)
	camara = Camera3D.new()
	camara.fov = 34
	mundo.add_child(camara)
	camara.current = true
	etiqueta = Label.new()
	etiqueta.position = Vector2(16,16)
	etiqueta.add_theme_font_size_override("font_size",20)
	etiqueta.add_theme_color_override("font_color",Color.WHITE)
	root.add_child(etiqueta)
	var jugador: CharacterBody3D = load("res://jugador/jugador.tscn").instantiate()
	mundo.add_child(jugador)
	jugador.set_physics_process(false)
	jugador.get_node("Camara").set_process(false)
	figura = jugador.get_node("Modelo") as FiguraPortavozMeshy
	camara.current = true
	var equipo: EquipoJugador = jugador.get("equipo")
	for id: String in ["casco_sencillo","brazales_sencillos","protector_cola"]:equipo.recibir(id)
	for id: String in equipo.catalogo:equipo.equipar(id,10)
	figura.mostrar_equipo(equipo)
	arma = jugador.get("_arma_visible") as ArmaDelGuerrero
	for i in 5:await process_frame
	var p := ArmaDelGuerrero.Postura
	var gestos := GestosDeCombate.new()
	mundo.add_child(gestos)
	var blanco := Node3D.new()
	blanco.position = Vector3(0,0,-2.5)
	mundo.add_child(blanco)
	for id: String in armas:
		arma.free()
		arma = ArmaDelGuerrero.new()
		arma.instalar(figura,id)
		figura.animar(.016,Vector3.ZERO,5.5,true,Vector3.ZERO)
		arma.colocar(arma.reposo())
		await create_timer(.35).timeout
		await foto(id+"_reposo")
		if id in ["greatsword","war_axe"]:
			await foto(id+"_agarre_detalle",Vector3(1.2,1.25,-1.5))
			await foto(id+"_reposo_lateral",Vector3(4.5,1.6,-1.7))
			await foto(id+"_reposo_espalda",Vector3(-2.7,1.9,4.5))
		arma.colocar(p.GUARDIA,.16)
		await create_timer(.20).timeout
		medir_extension()
		await foto(id+"_guardia")
		if id == "war_spear":
			arma.colocar(p.ESTOCADA_BAJA,.16)
			await create_timer(.20).timeout
			medir_extension()
			await foto(id+"_estocada",Vector3(4,1.9,-2.4))
		if id in ["war_spear","mace_shield","bow","greatsword","war_axe"]:
			arma.colocar(arma.reposo())
			figura.animar(.016,Vector3(0,0,-5.5),5.5,true,Vector3.ZERO)
			await create_timer(.45).timeout
			await foto(id+"_marcha",Vector3(3.8,1.6,-2.8))
			await foto(id+"_marcha_espalda",Vector3(-3.8,1.7,2.8))
			figura.animar(.016,Vector3.ZERO,5.5,true,Vector3.ZERO)
			await create_timer(.35).timeout
		if id in ["greatsword","war_axe"]:
			var contacto := func() -> void:
				foto(id+"_corte_contacto",Vector3(2.7,1.9,-4.5))
				foto_del_remate(id)
			await gestos.corte(arma,figura,blanco,false,false,contacto)
			await create_timer(.35).timeout
			await foto(id+"_retorno")
		print("VISUAL: ",id," extensión máxima acumulada=",extension_maxima)
	print("VISUAL_FINAL: recorrido completado; capturas=",salida)
	jugador.queue_free()
	await process_frame
	quit()
