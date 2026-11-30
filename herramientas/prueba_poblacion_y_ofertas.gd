extends SceneTree
## Verifica las nuevas ofertas y las figuras sin leer ni modificar la partida personal.
## Uso: -- <carpeta_salida> [galeria], para revisar solo los modelos sin cargar la ruta.
var fallos := 0
var total := 0
var salida := ""
var recibidas: Array[String] = []

func _initialize() -> void:
	call_deferred("_correr")

func comprobar(valor: bool,texto: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("POBLACION: ",texto," = ",valor)

func cuadros(n := 5) -> void:
	for i in n:await process_frame

func foto(nombre: String) -> void:
	if salida.is_empty() or DisplayServer.get_name()=="headless":return
	await cuadros(4)
	RenderingServer.force_draw()
	await process_frame
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))

func ofertas(nuevas: Array[Encargo]) -> void:
	for e in nuevas:recibidas.append(e.id)

func _correr() -> void:
	Sonido.silencio = true
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		salida = args[0]
		DirAccess.make_dir_recursive_absolute(salida)
	var encargos := root.get_node("Encargos")
	var interfaz := root.get_node("Interfaz")
	encargos.nuevas_ofertas.connect(ofertas)
	var cadenas: Array[CadenaDeEncargos] = encargos.catalogo.cadenas
	comprobar(cadenas.size()==2,"catálogo incluye ambos pueblos")
	var registros: Array[Dictionary] = []
	for cadena in cadenas:
		for id in cadena.encargos:
			var e := load("res://encargos/%s.tres"%id) as Encargo
			encargos.desde_diccionario({"encargos":registros})
			if not encargos.puede_aceptar(e):continue
			var antes: Array[Encargo] = encargos.ofertas_habilitadas()
			comprobar(encargos.cadena_de(e)==cadena,"región de "+String(id))
			encargos.aceptar(e)
			# Algunos hitos usan elementos únicos: cargar el objetivo cumplido mantiene ese contrato.
			var cumplidas: Array[Dictionary] = registros.duplicate(true)
			cumplidas.append({"id":String(id),"estado":2,"avance":e.cantidad})
			encargos.desde_diccionario({"encargos":cumplidas})
			recibidas.clear()
			interfaz._avisos_pendientes.clear()
			encargos.entregar(e)
			var esperadas: Array[String] = []
			for nueva: Encargo in encargos.ofertas_habilitadas():
				if not antes.has(nueva):esperadas.append(nueva.id)
			comprobar(recibidas==esperadas,"aviso exacto al entregar "+String(id))
			for nueva_id in esperadas:
				var nueva := load("res://encargos/%s.tres"%nueva_id) as Encargo
				comprobar(interfaz._avisos_pendientes.get(nueva)==0 and encargos.estado_de(nueva)==0,"oferta notificada sin aceptar: "+nueva_id)
			registros.append({"id":String(id),"estado":3,"avance":e.cantidad})
			recibidas.clear()
			encargos.desde_diccionario({"encargos":registros})
			comprobar(recibidas.is_empty(),"continuar no repite ofertas")
	encargos.desde_diccionario({})
	interfaz.hide()
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1440,900)
	root.get_node("Pixelado").alto_interno = 900
	var estudio := Node3D.new()
	root.add_child(estudio)
	current_scene = estudio
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-55,-30,0)
	luz.light_energy = 1.3
	luz.shadow_enabled = true
	estudio.add_child(luz)
	var ambiente := WorldEnvironment.new()
	ambiente.environment = Environment.new()
	ambiente.environment.background_mode = Environment.BG_COLOR
	ambiente.environment.background_color = Color("c4d5d6")
	ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color = Color("dfebec")
	ambiente.environment.ambient_light_energy = .65
	estudio.add_child(ambiente)
	var suelo := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(40,30)
	suelo.mesh = plano
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("b5b39a")
	suelo.material_override = material
	estudio.add_child(suelo)
	var camara := Camera3D.new()
	camara.fov = 40
	estudio.add_child(camara)
	camara.position = Vector3(0,4.7,-12.0)
	camara.look_at(Vector3(0,.7,0))
	camara.current = true
	var figuras: Array[Node3D] = []
	for i in 4:
		var id: String = ["uscita","escarion","krabchio","desgarracarnes"][i]
		var figura := load("res://fauna/modelos/aprobados/%s.tscn"%id).instantiate() as Node3D
		estudio.add_child(figura)
		figura.position.x = (i-1.5)*3.2
		figura.rotation.y = -.25
		figuras.append(figura)
		comprobar(figura.esqueleto.get_bone_count()>=16,"esqueleto "+id)
		var copia := figura.duplicate() as FiguraFauna
		estudio.add_child(copia)
		copia.hide()
		comprobar(copia.esqueleto!=figura.esqueleto,"copia de combate independiente: "+id)
		var caja := RasgoAnomalo._caja_del_modelo(figura)
		comprobar(caja.size.y>.4 and caja.size.y<2.3,"escala visible de "+id)
		var malla := figura.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
		var original := malla.get_active_material(0)
		RasgoAnomalo.aplicar(copia,.45,null)
		var clon := copia.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
		comprobar(clon.material_override!=null and clon.material_override!=original and malla.material_override==null,"Anómalo no modifica materiales compartidos: "+id)
		copia.queue_free()
		var rotulo := Label3D.new()
		rotulo.text = id.capitalize()+ (" · estudio" if i==3 else "")
		rotulo.position = figura.position+Vector3(0,2.3,0)
		rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		rotulo.font_size = 40
		estudio.add_child(rotulo)
	await foto("fauna_reposo")
	for figura in figuras:figura.animar_movimiento(.016,Vector3(0,0,1),1,true)
	await create_timer(.35).timeout
	await foto("fauna_marcha")
	for figura in figuras:figura.preparar_golpe(.2,.3,.3,1)
	await create_timer(.4).timeout
	await foto("fauna_ataque")
	for figura in figuras:
		figura.restaurar_pose()
		comprobar(is_zero_approx(figura._golpe),"restaura pose sin modificar recurso")
	for nodo in estudio.get_children():
		if nodo is FiguraFauna or nodo is Label3D:nodo.queue_free()
	await cuadros()
	camara.fov = 37
	camara.position = Vector3(2.1,3.9,-10.4)
	camara.look_at(Vector3(0,.85,0))
	for i in 5:
		var id: String = ["lider_albor","anciano","salvia","civil_gris","mostaza"][i]
		var figura := load("res://personajes/modelos/habitantes/costeros/%s.glb"%id).instantiate() as Node3D
		estudio.add_child(figura)
		figura.position.x = (i-2)*2.1
		figura.rotation.y = -.15
		comprobar(figura.find_children("*","MeshInstance3D",true,false).size()>5,"prendas separadas por material: "+id)
		var rotulo := Label3D.new()
		rotulo.text = id.capitalize().replace("_"," ")
		rotulo.position = figura.position+Vector3(0,2.15,0)
		rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		rotulo.font_size = 40
		estudio.add_child(rotulo)
	await foto("habitantes_costeros")
	camara.fov = 50
	camara.position = Vector3(-3.2,2.10,-2.3)
	camara.look_at(Vector3(-4.2,1.1,0))
	await foto("lider_albor_detalle")
	estudio.queue_free()
	await cuadros()
	if args.size()>1 and args[1]=="galeria":
		print("GALERIA_FINAL: ",total," comprobaciones, ",fallos," fallos")
		quit(0 if fallos==0 else 1)
		return
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await cuadros(25)
	var mundo := current_scene as Node3D
	var jugador := mundo.get_node("Jugador") as CharacterBody3D
	interfaz.show()
	for nombre: String in ["Guardia","HabitanteDeAlbor","Barquero","Pescadora","IntrigaAlbor/LiderAlbor","IntrigaAlbor/HabitanteDesconfiado","IntrigaAlbor/Testigo","IntrigaAlbor/JefeAcompanante","Rescate/Jefe"]:
		var npc: Node = mundo.get_node(nombre)
		comprobar(npc.modelo_visual!=null and npc.get_node("Modelo").get_child_count()==1,"figura integrada conserva habitante: "+nombre)
	for nombre: String in ["HabitanteDeAlbor","Barquero","Pescadora","InstructorAlbor"]:
		var npc: Node3D = mundo.get_node(nombre)
		var altura: float = mundo.get_node("Terreno").altura_en(npc.global_position.x,npc.global_position.z)
		comprobar(absf(npc.global_position.y-altura)<.25,"NPC apoyado con acceso todavía cerrado: "+nombre)
	for grupo: String in ["ManadaOeste","LagartosPoniente","Krabchios"]:
		var manada := mundo.get_node_or_null(grupo)
		if manada==null:
			comprobar(false,"manada existente: "+grupo)
			continue
		for animal: CharacterBody3D in manada.get_children():
			comprobar(animal.get_node("Modelo") is FiguraFauna,"figura de exploración articulada: "+grupo)
	# Una última entrega real anuncia Albor; la dorada ya aceptada evita repetir la visión.
	var junco: Array[Dictionary] = registros.slice(0,6)
	var ultima := load("res://encargos/%s.tres"%cadenas[0].encargos[6]) as Encargo
	junco.append({"id":String(ultima.id),"estado":2,"avance":ultima.cantidad})
	junco.append({"id":"la_voz_desenmascara_al_impostor","estado":1,"avance":0})
	encargos.desde_diccionario({"encargos":junco})
	interfaz._avisos_pendientes.clear()
	encargos.entregar(ultima)
	var sitio: Node3D = mundo.get_node("Pescadora")
	jugador.teletransportar(sitio.global_position+Vector3(-2,0,-2.5))
	jugador.camara.rotation.y = PI+.25
	jugador.camara.distancia = 10
	jugador.camara.brazo.rotation.x = -.72
	jugador.camara.centrar()
	await create_timer(.8).timeout
	interfaz._abrir_pausa(0)
	await cuadros()
	var textos := ""
	for etiqueta: Node in interfaz._pausa._lista.find_children("*","Label",true,false):textos += (etiqueta as Label).text+"\n"
	comprobar(textos.contains("Puerto Albor") and textos.contains("Disponible · "),"diario incluye nuevas ofertas de Albor")
	comprobar(not textos.contains("Disponible · El rostro del engaño"),"diario oculta la investigación futura")
	await foto("albor_diario")
	interfaz._cerrar_pausa()
	await create_timer(4.0).timeout
	await foto("albor_vecinos_y_oferta")
	print("OFERTA_VISIBLE: ",interfaz._estado_del_aviso.text," / ",interfaz._titulo_del_aviso.text)
	# Acercamientos de revisión con la misma cámara del jugador, sin recolocar los habitantes.
	jugador.camara.brazo.collision_mask = 0
	jugador.camara.distancia = 4.7
	jugador.camara.brazo.rotation.x = -.35
	for nombre: String in ["Guardia","Barquero","Pescadora","IntrigaAlbor/LiderAlbor"]:
		var npc: Node3D = mundo.get_node(nombre)
		jugador.teletransportar(npc.global_position+Vector3(3,0,-3))
		jugador.camara.objetivo = npc
		jugador.camara.rotation.y = npc.global_rotation.y+PI+.35
		jugador.camara.centrar()
		await cuadros(15)
		var caja := RasgoAnomalo._caja_del_modelo(npc.get_node("Modelo"))
		comprobar(npc.is_visible_in_tree() and caja.size.y>1.5 and caja.size.y<2.1,"habitante visible y a escala: "+nombre)
		print("HABITANTE_POSICION: ",nombre," ",npc.global_position," caja=",caja)
		await foto("habitante_"+nombre.get_file())
	mundo.queue_free()
	await cuadros()
	print("POBLACION_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
