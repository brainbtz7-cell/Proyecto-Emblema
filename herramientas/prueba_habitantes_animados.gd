extends SceneTree
## Comprueba las ocho copias, sus poses y su integración sin usar la partida personal.
## El argumento opcional animacion genera cuadros de revisión sin abrir la ruta.
const NOMBRES := ["pescador","jefe_pesquero","tabernera","lider_albor","anciano","salvia","civil_gris","mostaza"]
var total := 0
var fallos := 0
var salida := ""
var figuras: Array[FiguraHabitante] = []

func _initialize() -> void:call_deferred("correr")
func comprobar(valor: bool,texto: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("HABITANTES: ",texto," = ",valor)
func cuadros(n := 6) -> void:
	for i in n:await process_frame
func foto(nombre: String) -> void:
	if salida.is_empty() or DisplayServer.get_name()=="headless":return
	await cuadros(4)
	RenderingServer.force_draw()
	await process_frame
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
func caja(nodo: Node3D) -> AABB:
	var minimo := Vector3(INF,INF,INF)
	var maximo := Vector3(-INF,-INF,-INF)
	var inversa := nodo.global_transform.affine_inverse()
	for hijo: Node in nodo.find_children("*","MeshInstance3D",true,false):
		var malla := hijo as MeshInstance3D
		var geometria: Mesh = malla.bake_mesh_from_current_skeleton_pose() if malla.skin!=null else malla.mesh
		var matriz := inversa*malla.global_transform
		for i in geometria.get_surface_count():
			var vertices: PackedVector3Array = geometria.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
			for vertice in vertices:
				var punto := matriz*vertice
				minimo = minimo.min(punto)
				maximo = maximo.max(punto)
	return AABB(minimo,maximo-minimo)
func finitos(figura: FiguraHabitante) -> bool:
	for i in figura.esqueleto.get_bone_count():
		if not figura.esqueleto.get_bone_global_pose(i).is_finite():return false
	return true
func rotacion(figura: FiguraHabitante,nombre: String) -> Quaternion:
	return figura.esqueleto.get_bone_pose_rotation(figura.esqueleto.find_bone(nombre))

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
	ambiente.environment.background_color = Color("8da7ab")
	ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color = Color("d7e2dc")
	ambiente.environment.ambient_light_energy = .6
	estudio.add_child(ambiente)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-45,-30,0)
	luz.shadow_enabled = true
	estudio.add_child(luz)
	var suelo := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(40,30)
	suelo.mesh = plano
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("b9baa5")
	suelo.material_override = mat
	estudio.add_child(suelo)
	var camara := Camera3D.new()
	camara.fov = 40
	estudio.add_child(camara)
	camara.position = Vector3(.2,3.6,-9)
	camara.look_at(Vector3(0,.95,0))
	camara.current = true
	for tanda in 2:
		for i in 4:
			var id: String = NOMBRES[tanda*4+i]
			var figura := load("res://personajes/modelos/habitantes/animados/%s.tscn"%id).instantiate() as FiguraHabitante
			figura.animaciones_activas = false
			figura.caminar_al_moverse = false
			estudio.add_child(figura)
			figura.position.x = (i-1.5)*2.3
			figuras.append(figura)
			var carpeta := "" if tanda*4+i<3 else "costeros/"
			var original := load("res://personajes/modelos/habitantes/%s%s.glb"%[carpeta,id]).instantiate() as Node3D
			estudio.add_child(original)
			original.global_transform = figura.global_transform
			original.hide()
			await cuadros(2)
			var antes := caja(original)
			var despues := caja(figura)
			print("VOLUMEN: ",id," original=",antes," articulada=",despues)
			comprobar(antes.position.distance_to(despues.position)<.003 and antes.size.distance_to(despues.size)<.003,"mismo volumen en reposo: "+id)
			comprobar(figura.esqueleto.get_bone_count()==21 and finitos(figura),"21 huesos con poses finitas: "+id)
			comprobar(figura.find_children("*","CollisionObject3D",true,false).is_empty(),"visual sin colisiones nuevas: "+id)
			original.queue_free()
			figura.animaciones_activas = true
			var rotulo := Label3D.new()
			rotulo.text = id.capitalize().replace("_"," ")
			rotulo.position = figura.position+Vector3(0,2.45,0)
			rotulo.font_size = 34
			rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			estudio.add_child(rotulo)
		await create_timer(.3).timeout
		await foto("reposo_%d"%tanda)
		for figura in figuras:
			figura.animar_movimiento(0,Vector3(0,0,-1.6),1.6,true)
			figura._fase = 0
		var flexiones: Array[float] = [0.0,0.0,0.0,0.0]
		var fin := Time.get_ticks_msec()+650
		while Time.get_ticks_msec()<fin:
			await process_frame
			for i in figuras.size():
				for nombre: String in ["PiernaDerecho","PiernaIzquierdo"]:
					var indice := figuras[i].esqueleto.find_bone(nombre)
					var neutra := figuras[i].esqueleto.get_bone_rest(indice).basis.get_rotation_quaternion()
					flexiones[i] = maxf(flexiones[i],rotacion(figuras[i],nombre).angle_to(neutra))
		for i in figuras.size():
			var figura := figuras[i]
			print("FLEXION: ",NOMBRES[tanda*4+i]," ",flexiones[i])
			comprobar(flexiones[i]>.015 and finitos(figura),"rodilla articulada durante el ciclo: "+NOMBRES[tanda*4+i])
			var altura := caja(figura).size.y
			comprobar(altura<2.6 and altura>1.4,"deformación acotada al caminar")
		await foto("marcha_%d"%tanda)
		if args.size()>1 and args[1]=="animacion" and DisplayServer.get_name()!="headless":
			var carpeta := salida.path_join("cuadros_%d"%tanda)
			DirAccess.make_dir_recursive_absolute(carpeta)
			for muestra in figuras:
				muestra._rapidez_objetivo = 1.5
				muestra._rapidez = 1.5
				muestra._marcha = 1
				muestra._fase = 0
				muestra._hasta_parpadeo = 5
			for cuadro in 54:
				await process_frame
				RenderingServer.force_draw()
				await RenderingServer.frame_post_draw
				var imagen := root.get_texture().get_image()
				imagen.resize(960,600,Image.INTERPOLATE_LANCZOS)
				imagen.save_png(carpeta.path_join("%03d.png"%cuadro))
		var figura := figuras[1]
		var fase := figura._fase
		paused = true
		await create_timer(.12).timeout
		comprobar(is_equal_approx(figura._fase,fase),"el menú congela la animación")
		paused = false
		figura.animar_movimiento(0,Vector3.ZERO,1,true)
		figura._hasta_parpadeo = 0
		await create_timer(.065).timeout
		var parpado := figura.esqueleto.find_bone("ParpadoDerecho")
		comprobar(figura.esqueleto.get_bone_pose_scale(parpado).y<.95,"parpadeo articulado")
		figura.hide()
		await cuadros()
		comprobar(is_zero_approx(figura._marcha) and finitos(figura),"figura oculta vuelve al reposo")
		figura.show()
		figura.rotation.z = PI*.5
		await cuadros()
		comprobar(is_zero_approx(figura._marcha) and is_equal_approx(figura.esqueleto.get_bone_pose_scale(parpado).y,1),"testigo tendido permanece quieto")
		for objeto in estudio.get_children():
			if objeto is FiguraHabitante or objeto is Label3D:objeto.queue_free()
		figuras.clear()
		await cuadros()
	estudio.queue_free()
	await cuadros()
	if args.size()>1 and args[1]=="animacion":
		print("MUESTRA_FINAL: ",total," comprobaciones, ",fallos," fallos")
		quit(0 if fallos==0 else 1)
		return
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await cuadros(25)
	for nombre: String in ["Pescador","Guardia","JefePesquero","HabitanteDeAlbor","Barquero","Pescadora","Rescate/Jefe","IntrigaAlbor/LiderAlbor","IntrigaAlbor/HabitanteDesconfiado","IntrigaAlbor/Testigo","IntrigaAlbor/JefeAcompanante"]:
		var visual: Node = current_scene.get_node(nombre+"/Modelo").get_child(0)
		comprobar(visual is FiguraHabitante,"copia articulada integrada: "+nombre)
	for nombre: String in ["DescansoJunco","DescansoAlbor"]:
		var visual: Node = current_scene.get_node(nombre+"/Tabernera")
		comprobar(visual is FiguraHabitante,"tabernera articulada conserva su servicio: "+nombre)
	current_scene.get_node("IntrigaAlbor").set_physics_process(false)
	var jefe: Node3D = current_scene.get_node("IntrigaAlbor/JefeAcompanante")
	jefe.visible = true
	var visual: Node3D = jefe.get_node("Modelo").get_child(0)
	var origen := jefe.position
	for i in 35:
		await physics_frame
		jefe.position += Vector3(0,0,-.025)
	comprobar(visual.get("_marcha")>.8,"seguimiento real activa la marcha sin modificar su ruta")
	jefe.position = origen+Vector3(20,0,0)
	await physics_frame
	await physics_frame
	comprobar(visual.get("_rapidez_objetivo")==0,"reunión o carga no produce pasos instantáneos")
	current_scene.queue_free()
	await cuadros()
	print("HABITANTES_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
