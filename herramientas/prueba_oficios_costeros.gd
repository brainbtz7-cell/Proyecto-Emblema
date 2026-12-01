extends SceneTree
## Revisa oficio, figura y colocación sin escribir la partida personal.
var total := 0
var fallos := 0
var salida := ""
func _initialize() -> void:call_deferred("correr")
func comprobar(valor: bool,texto: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("OFICIOS: ",texto," = ",valor)
func cuadros(n := 6) -> void:
	for i in n:await process_frame
func foto(nombre: String) -> void:
	if salida.is_empty() or DisplayServer.get_name()=="headless":return
	await cuadros(3)
	RenderingServer.force_draw()
	await process_frame
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
func probar_unas(figura: Node3D) -> bool:
	# Las uñas deben elevarse con la pata, no quedarse en el piso.
	var piezas: Array[MeshInstance3D] = []
	var selecciones: Array[PackedInt32Array] = []
	var minimo := INF
	for hijo: Node in figura.find_children("*","MeshInstance3D",true,false):
		var malla := hijo as MeshInstance3D
		if not String(malla.name).begins_with("Oscuro"):continue
		var datos := malla.bake_mesh_from_current_skeleton_pose()
		var vertices: PackedVector3Array = datos.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var matriz := figura.global_transform.affine_inverse()*malla.global_transform
		var indices := PackedInt32Array()
		for i in vertices.size():
			var punto := matriz*vertices[i]
			if punto.y<.09 and punto.x>0:
				indices.append(i)
				minimo = minf(minimo,punto.y)
		piezas.append(malla)
		selecciones.append(indices)
	figura.caminar_al_moverse = false
	figura._fase = TAU*.78
	figura._marcha = 1
	figura._rapidez = 1.5
	figura._rapidez_objetivo = 1.5
	figura._process(0)
	figura.set_process(false)
	await cuadros(3)
	var elevado := INF
	for i in piezas.size():
		var datos := piezas[i].bake_mesh_from_current_skeleton_pose()
		var vertices: PackedVector3Array = datos.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var matriz := figura.global_transform.affine_inverse()*piezas[i].global_transform
		for indice: int in selecciones[i]:elevado = minf(elevado,(matriz*vertices[indice]).y)
	print("ELEVACION_UNAS: ",minimo," -> ",elevado)
	return minimo<INF and elevado-minimo>.035

func correr() -> void:
	Sonido.silencio = true
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		salida = args[0]
		DirAccess.make_dir_recursive_absolute(salida)
	root.get_node("Interfaz").establecer_en_menu_principal(true)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1440,900)
	root.get_node("Pixelado").alto_interno = 900
	var estudio := Node3D.new()
	root.add_child(estudio)
	current_scene = estudio
	var ambiente := WorldEnvironment.new()
	ambiente.environment = Environment.new()
	ambiente.environment.background_mode = Environment.BG_COLOR
	ambiente.environment.background_color = Color("9aafb3")
	ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color = Color("dce5dc")
	ambiente.environment.ambient_light_energy = .6
	estudio.add_child(ambiente)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-45,-30,0)
	luz.shadow_enabled = true
	estudio.add_child(luz)
	var suelo := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(30,30)
	suelo.mesh = plano
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("bdbea9")
	suelo.material_override = mat
	estudio.add_child(suelo)
	var camara := Camera3D.new()
	camara.fov = 40
	estudio.add_child(camara)
	camara.position = Vector3(0,2.4,-5.6)
	camara.look_at(Vector3(0,1,0))
	camara.current = true
	var figuras: Array[Node3D] = []
	for i in 2:
		var id: String = ["mercader","herrero"][i]
		var figura := load("res://personajes/modelos/habitantes/animados/%s.tscn"%id).instantiate() as Node3D
		estudio.add_child(figura)
		figura.position.x = -1.2+i*2.4
		figuras.append(figura)
		comprobar(figura.esqueleto.get_bone_count()==21,"rig del "+id)
		comprobar(figura.find_children("*","CollisionObject3D",true,false).is_empty(),"figura sin nuevas colisiones: "+id)
		var alto: float = RasgoAnomalo._caja_del_modelo(figura).size.y
		comprobar(alto>1.7 and alto<2.1,"escala de presentación: "+id)
		var etiqueta := Label3D.new()
		etiqueta.text = id.capitalize()
		etiqueta.position = figura.position+Vector3(0,2.1,0)
		etiqueta.font_size = 34
		etiqueta.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		estudio.add_child(etiqueta)
	await foto("oficios_frente")
	camara.position = Vector3(2.7,2.2,-5.5)
	camara.look_at(Vector3(0,1,0))
	await foto("oficios_tres_cuartos")
	for i in figuras.size():
		if DisplayServer.get_name()=="headless":
			print("OFICIOS: elevación de vértices deformados requiere render; se omite sin ventana: ",figuras[i].name)
			continue
		comprobar(await probar_unas(figuras[i]),"uñas y pata se elevan juntas: "+["mercader","herrero"][i])
	await foto("oficios_marcha")
	estudio.queue_free()
	await cuadros()
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	for i in 25:await physics_frame
	var mundo := current_scene as Node3D
	var jugador: CharacterBody3D = mundo.get_node("Jugador")
	var encargos := root.get_node("Encargos")
	var registros: Array[Dictionary] = []
	var cadena: CadenaDeEncargos = load("res://encargos/cadenas/puerto_junco.tres")
	for id in cadena.encargos:registros.append({"id":String(id),"estado":3,"avance":100})
	registros.append({"id":"la_voz_desenmascara_al_impostor","estado":1,"avance":0})
	encargos.desde_diccionario({"encargos":registros})
	await cuadros()
	var interfaz := root.get_node("Interfaz")
	interfaz.establecer_en_menu_principal(false)
	for nombre: String in ["HerreroJunco","MercaderAlbor"]:
		var npc: Node3D = mundo.get_node(nombre)
		var altura: float = mundo.get_node("Terreno").altura_en(npc.global_position.x,npc.global_position.z)
		comprobar(absf(npc.global_position.y-altura)<.25,"pies apoyados: "+nombre)
		comprobar(npc.get_node("Modelo").get_child(0) is FiguraHabitante,"figura articulada integrada: "+nombre)
		comprobar(npc.get_node("Interactuable").disponible == (nombre=="MercaderAlbor") and not npc.get_node("Globo").visible,"mercader consultable y herrero ambiental, sin falsas ofertas: "+nombre)
		jugador.teletransportar(npc.global_position+Vector3(0,.15,-1.6))
		for i in 20:await physics_frame
		comprobar(not interfaz.dialogo.abierto and not interfaz.ocupada(),"aproximarse conserva exploración: "+nombre)
		var alcance: Node = jugador.get_node("Alcance")
		comprobar((alcance.get("_a_mano")==npc.get_node("Interactuable")) == (nombre=="MercaderAlbor"),"E solo para el mercader consultable: "+nombre)
		jugador.camara.objetivo = npc
		jugador.camara.rotation.y = npc.global_rotation.y+PI+.25
		jugador.camara.distancia = 5.3
		jugador.camara.brazo.rotation.x = -.37
		jugador.camara.centrar()
		for i in 10:await physics_frame
		await foto(nombre)
		var rivales := npc.get_world_3d().direct_space_state
		var consulta := PhysicsRayQueryParameters3D.create(npc.global_position+Vector3(1,1,0),npc.global_position+Vector3(-1,1,0),1)
		var golpe := rivales.intersect_ray(consulta)
		comprobar(not golpe.is_empty(),"colisión física del habitante: "+nombre)
	var pasto: Node = mundo.get_node("Pasto")
	var matas_en_puesto := 0
	var matas_totales := 0
	for lote: MultiMeshInstance3D in pasto.get_children():
		for i in lote.multimesh.instance_count:
			matas_totales += 1
			var punto := lote.to_global(lote.multimesh.get_instance_transform(i).origin)
			if pasto._en_puesto(punto):matas_en_puesto += 1
	comprobar(matas_en_puesto==0 and matas_totales>1000,"claros visibles sin vaciar el paisaje")
	comprobar(mundo.get_node("HerreroJunco/Yunque").get_child_count()==6,"yunque original presente sin interacción inventada")
	comprobar(encargos.ofertas_de(cadena).is_empty(),"incorporar oficios no reabre misiones entregadas")
	mundo.queue_free()
	await cuadros()
	print("OFICIOS_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
