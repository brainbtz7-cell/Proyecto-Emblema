extends SceneTree
## Revisión gráfica expresamente autorizada. Nunca carga la partida habitual.
var mundo: Node3D
var objetivo: Node3D
var jugador: CharacterBody3D
var camara: Camera3D
var titulo: Label
var salida: String
var offset:=Vector3(3,1.6,-4)
var altura:=1.0
var marcha_fauna:=0.0
func _initialize() -> void:correr.call_deferred()
func _process(delta: float) -> bool:
	if is_instance_valid(objetivo) and is_instance_valid(camara):
		camara.global_position=objetivo.global_position+offset
		camara.look_at(objetivo.global_position+Vector3.UP*altura)
		if objetivo!=jugador:
			objetivo.position.z-=marcha_fauna*delta
			objetivo._modelo.animar_movimiento(delta,Vector3(0,0,-marcha_fauna),1.5,true)
	return false
func foto(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
func correr() -> void:
	if DisplayServer.get_name()=="headless":quit(1);return
	salida=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(salida)
	Sonido.silencio=true
	root.get_node("Guardado").automatico=false
	var interfaz:=root.get_node("Interfaz")
	interfaz.establecer_en_menu_principal(false)
	interfaz._explorando=true
	interfaz.visible=false
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1280,720)
	root.get_node("Pixelado").alto_interno=10000
	root.msaa_3d=Viewport.MSAA_2X
	mundo=Node3D.new()
	root.add_child(mundo)
	current_scene=mundo
	var ambiente:=WorldEnvironment.new()
	ambiente.environment=Environment.new()
	ambiente.environment.background_mode=Environment.BG_COLOR
	ambiente.environment.background_color=Color("303a40")
	ambiente.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color=Color("ced6dd")
	ambiente.environment.ambient_light_energy=.5
	mundo.add_child(ambiente)
	var luz:=DirectionalLight3D.new()
	luz.rotation_degrees=Vector3(-45,-30,0)
	luz.shadow_enabled=true
	luz.directional_shadow_max_distance=30
	mundo.add_child(luz)
	var suelo:=StaticBody3D.new()
	suelo.collision_layer=Suelo.CAPA_DEL_MUNDO
	var colision:=CollisionShape3D.new()
	var forma:=BoxShape3D.new()
	forma.size=Vector3(100,.2,100)
	colision.shape=forma
	colision.position.y=-.1
	suelo.add_child(colision)
	var malla:=MeshInstance3D.new()
	var plano:=PlaneMesh.new()
	plano.size=Vector2(100,100)
	malla.mesh=plano
	var material:=StandardMaterial3D.new()
	material.albedo_color=Color("81867d")
	material.roughness=.9
	malla.material_override=material
	suelo.add_child(malla)
	mundo.add_child(suelo)
	camara=Camera3D.new()
	camara.fov=35
	mundo.add_child(camara)
	camara.current=true
	var capa:=CanvasLayer.new()
	root.add_child(capa)
	titulo=Label.new()
	titulo.position=Vector2(20,16)
	titulo.add_theme_font_size_override("font_size",24)
	capa.add_child(titulo)
	jugador=load("res://jugador/jugador.tscn").instantiate()
	mundo.add_child(jugador)
	jugador.camara.set_process(false)
	jugador.camara.rotation.y=0
	camara.current=true
	objetivo=jugador
	for vista: Dictionary in [{"id":"frente","offset":Vector3(2.5,1.5,-3.8)},{"id":"perfil","offset":Vector3(4.1,1.4,0)}]:
		offset=vista.offset
		jugador.teletransportar(Vector3.ZERO)
		titulo.text="Manos libres · reposo / marcha / carrera · "+vista.id
		await create_timer(.5).timeout
		Input.action_press("mover_adelante")
		await create_timer(.8).timeout
		Input.action_press("correr")
		await create_timer(1.5).timeout
		await foto("manos_"+vista.id)
		Input.action_release("correr")
		Input.action_release("mover_adelante")
		await create_timer(.5).timeout
	jugador.set_physics_process(false)
	jugador.hide()
	for especie: String in ["uscita","escarion"]:
		var animal: CharacterBody3D=load("res://fauna/"+especie+".tscn").instantiate()
		mundo.add_child(animal)
		animal.set_physics_process(false)
		objetivo=animal
		altura=1.0 if especie=="uscita" else .45
		offset=Vector3(3.6,1.05,0) if especie=="uscita" else Vector3(3.4,.9,0)
		for movimiento: Dictionary in [{"id":"reposo","v":0.0},{"id":"marcha","v":1.4},{"id":"carrera","v":4.0}]:
			marcha_fauna=movimiento.v
			titulo.text=especie.capitalize()+" · "+("marcha rápida (ensayo)" if especie=="escarion" and movimiento.id=="carrera" else str(movimiento.id))
			await create_timer(1.5).timeout
			await foto(especie+"_"+movimiento.id)
		marcha_fauna=0
		offset=Vector3(2.8,1.1,-3.5)
		titulo.text=especie.capitalize()+" · preparación / ataque / recuperación"
		animal._modelo.preparar_golpe(.5,.35,.6,1.0)
		await create_timer(.8).timeout
		await foto(especie+"_ataque")
		await create_timer(.8).timeout
		objetivo=null
		animal.queue_free()
		await process_frame
	print("REVISION_VISUAL_FAUNA_Y_MANOS_FINAL")
	current_scene=null
	mundo.queue_free()
	await process_frame
	quit()
