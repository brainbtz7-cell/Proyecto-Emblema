extends SceneTree
## Render del modelo importado, sin editor ni debugger ni partida personal.
var carpeta := "../SicarioBuitre/Capturas"
var camara: Camera3D

func _initialize() -> void:correr.call_deferred()

func foto(nombre: String,posicion: Vector3,objetivo: Vector3,apertura := 32.0) -> void:
	camara.position = posicion
	camara.look_at(objetivo)
	camara.fov = apertura
	for i in 16:await process_frame
	await RenderingServer.frame_post_draw
	print("SICARIO_CAPTURA: ",nombre," = ",root.get_texture().get_image().save_png(carpeta.path_join(nombre+".png"))==OK)

func correr() -> void:
	if not OS.get_cmdline_user_args().is_empty():carpeta = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(carpeta)
	root.position = Vector2i(-20000,-20000)
	root.size = Vector2i(1200,1200)
	root.msaa_3d = Viewport.MSAA_4X
	root.get_node("Guardado").automatico = false
	root.get_node("Interfaz").establecer_en_menu_principal(true)
	root.get_node("Interfaz").hide()
	root.get_node("Pixelado").alto_interno = 8640
	var estudio := Node3D.new()
	root.add_child(estudio)
	current_scene = estudio
	var entorno := WorldEnvironment.new()
	entorno.environment = Environment.new()
	entorno.environment.background_mode = Environment.BG_COLOR
	entorno.environment.background_color = Color("b7c2ba")
	entorno.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	entorno.environment.ambient_light_color = Color("e3e4d7")
	entorno.environment.ambient_light_energy = .7
	estudio.add_child(entorno)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-42,-32,0)
	sol.light_color = Color("fff2d7")
	sol.light_energy = 1.1
	sol.shadow_enabled = true
	estudio.add_child(sol)
	var relleno := DirectionalLight3D.new()
	relleno.rotation_degrees = Vector3(-20,140,0)
	relleno.light_energy = .35
	estudio.add_child(relleno)
	var piso := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(200,200)
	piso.mesh = plano
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("b7baaa")
	material.roughness = 1
	piso.material_override = material
	estudio.add_child(piso)
	camara = Camera3D.new()
	camara.near = .05
	camara.far = 100
	estudio.add_child(camara)
	camara.make_current()
	var sicario := load("res://personajes/modelos/sicario/sicario_buitre.tscn").instantiate() as Node3D
	sicario.set("animaciones_activas",false)
	estudio.add_child(sicario)
	await foto("01_Sicario_buitre_completo",Vector3(2.0,1.65,-4.1),Vector3(0,.96,0))
	await foto("02_Rostro_tres_cuartos",Vector3(.48,1.85,-1.15),Vector3(0,1.64,-.06),29)
	await foto("03_Perfil_del_pico",Vector3(1.1,1.75,-.16),Vector3(0,1.64,-.06),30)
	await foto("04_Espalda_y_collar",Vector3(-2.2,1.65,4.0),Vector3(0,.96,0))
	sicario.position.x = .58
	var civil := load("res://personajes/modelos/habitantes/animados/civil_gris.tscn").instantiate() as Node3D
	civil.set("animaciones_activas",false)
	civil.position.x = -.58
	estudio.add_child(civil)
	await foto("05_Estilo_costero_comparado",Vector3(1.3,1.65,-4.6),Vector3(0,.94,0),34)
	quit()
