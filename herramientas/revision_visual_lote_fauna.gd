extends SceneTree
## Banco gráfico autorizado para este lote. No carga ni guarda la aventura del usuario.
const MODELOS: Array[String]=["uscita_especial","uscita_anomalo","escarion","escarion_especial","escarion_anomalo","krabchio","desgarracarnes","serrabeak"]
var mundo: Node3D
var objetivo: Node3D
var camara: Camera3D
var rotulo: Label
var salida: String
var velocidad:=0.0
var altura:=.5
var offset:=Vector3(3,1.5,-3.5)
func _initialize() -> void:correr.call_deferred()
func _process(delta: float) -> bool:
	if is_instance_valid(objetivo) and is_instance_valid(camara):
		objetivo.position.z-=velocidad*delta
		objetivo.animar_movimiento(delta,Vector3(0,0,-velocidad),1.5,true)
		camara.position=objetivo.position+offset
		camara.look_at(objetivo.position+Vector3.UP*altura)
	return false
func foto(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
func presentar_video_serrabeak() -> void:
	velocidad=0
	objetivo.restaurar_pose()
	offset=Vector3(0,3.6,-12)
	rotulo.text="Serrabeak · frente · alas separadas"
	await create_timer(4).timeout
	await foto("video_frente")
	offset=Vector3(7.2,3.5,-7.5)
	rotulo.text="Serrabeak · reposo, miradas y ajuste de alas"
	await create_timer(4.2).timeout
	await foto("video_reposo")
	offset=Vector3(12.5,4,-.5)
	altura=2.5
	rotulo.text="Serrabeak · ataque completo · perfil"
	await create_timer(.4).timeout
	objetivo.preparar_golpe(.65,.45,.8,1)
	await create_timer(.62).timeout
	await foto("video_preparacion")
	await create_timer(.48).timeout
	await foto("video_contacto")
	await create_timer(1.1).timeout
	rotulo.text="Repeticion lenta · preparacion, golpe y recuperacion"
	objetivo.preparar_golpe(.975,.675,1.2,1)
	await create_timer(3.1).timeout
	altura=1.9
	offset=Vector3(0,4,10)
	rotulo.text="Serrabeak · espalda · separacion de las alas"
	await create_timer(1.6).timeout
	await foto("video_espalda")
	offset=Vector3(0,3.6,-12)
	velocidad=1.5
	rotulo.text="Serrabeak · caminar · frente"
	await create_timer(1.4).timeout
	offset=Vector3(9.5,2.5,-.5)
	rotulo.text="Serrabeak · caminar · perfil"
	await create_timer(1.4).timeout
	offset=Vector3(7.2,3.5,-7.5)
	velocidad=4
	rotulo.text="Serrabeak · correr"
	await create_timer(2.2).timeout
	velocidad=0
	objetivo.animar_movimiento(0,Vector3.ZERO,1.5,true)
	await create_timer(.3).timeout
	rotulo.text="Serrabeak · derrota"
	await objetivo.animar_caida(1.25)
	await create_timer(1).timeout
	await foto("video_derrota")
func revisar_referencia_serrabeak() -> void:
	velocidad=0
	objetivo.restaurar_pose()
	var anterior:=0.0
	for muestra: Dictionary in [{"t":.15,"nombre":"neutral"},{"t":1.95,"nombre":"mirada_izquierda"},{"t":2.95,"nombre":"ajuste_ala"},{"t":5.55,"nombre":"mirada_derecha"},{"t":6.55,"nombre":"ajuste_ala_derecha"},{"t":7.9,"nombre":"fin_ciclo"}]:
		rotulo.text="Serrabeak · reposo · "+str(muestra.nombre).replace("_"," ")
		await create_timer(muestra.t-anterior).timeout
		await foto("serrabeak_referencia_"+str(muestra.nombre))
		anterior=muestra.t
	var offset_anterior:=offset
	offset=Vector3(10,2.5,0)
	rotulo.text="Serrabeak · alas recogidas · perfil"
	await create_timer(.15).timeout
	await foto("serrabeak_referencia_perfil")
	offset=Vector3(7,3.5,7)
	rotulo.text="Serrabeak · alas recogidas · espalda"
	await create_timer(.15).timeout
	await foto("serrabeak_referencia_espalda")
	offset=offset_anterior
	objetivo.restaurar_pose()
	objetivo.preparar_golpe(.65,.45,.8,1.0)
	anterior=0
	for muestra: Dictionary in [{"t":.60,"nombre":"preparacion"},{"t":1.10,"nombre":"contacto"},{"t":1.72,"nombre":"recuperacion"}]:
		rotulo.text="Serrabeak · ataque · "+str(muestra.nombre)
		await create_timer(muestra.t-anterior).timeout
		await foto("serrabeak_referencia_"+str(muestra.nombre))
		anterior=muestra.t
	await create_timer(.3).timeout
	objetivo.restaurar_pose()
func correr() -> void:
	if DisplayServer.get_name()=="headless":quit(1);return
	salida=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(salida)
	root.get_node("Guardado").automatico=false
	Sonido.silencio=true
	var interfaz:=root.get_node("Interfaz")
	interfaz.establecer_en_menu_principal(true)
	interfaz.visible=false
	root.get_node("Pixelado").alto_interno=10000
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1280,720)
	root.title="Proyecto Emblema · revisión del lote de fauna"
	root.msaa_3d=Viewport.MSAA_2X
	Engine.max_fps=60
	mundo=Node3D.new()
	root.add_child(mundo)
	current_scene=mundo
	var ambiente:=WorldEnvironment.new()
	ambiente.environment=Environment.new()
	ambiente.environment.background_mode=Environment.BG_COLOR
	ambiente.environment.background_color=Color("29343e")
	ambiente.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color=Color("d6dee3")
	ambiente.environment.ambient_light_energy=.5
	mundo.add_child(ambiente)
	var luz:=DirectionalLight3D.new()
	luz.rotation_degrees=Vector3(-45,-35,0)
	luz.shadow_enabled=true
	luz.directional_shadow_max_distance=55
	mundo.add_child(luz)
	var suelo:=StaticBody3D.new()
	var forma:=BoxShape3D.new()
	forma.size=Vector3(250,.2,250)
	var colision:=CollisionShape3D.new()
	colision.shape=forma
	colision.position.y=-.1
	suelo.add_child(colision)
	var malla:=MeshInstance3D.new()
	var plano:=PlaneMesh.new()
	plano.size=Vector2(250,250)
	malla.mesh=plano
	var material:=StandardMaterial3D.new()
	material.albedo_color=Color("879084")
	material.roughness=.95
	malla.material_override=material
	suelo.add_child(malla)
	mundo.add_child(suelo)
	camara=Camera3D.new()
	camara.fov=43
	mundo.add_child(camara)
	camara.current=true
	var capa:=CanvasLayer.new()
	root.add_child(capa)
	rotulo=Label.new()
	rotulo.position=Vector2(24,18)
	rotulo.add_theme_font_size_override("font_size",24)
	capa.add_child(rotulo)
	var modelos: Array[String]=MODELOS.duplicate()
	if OS.get_cmdline_user_args().size()>1:
		modelos.assign(OS.get_cmdline_user_args()[1].split(","))
	for id: String in modelos:
		objetivo=load("res://fauna/modelos/lote_meshy_20261216/"+id+".tscn").instantiate()
		mundo.add_child(objetivo)
		altura=1.0 if id.begins_with("uscita") else .5
		offset=Vector3(3,1.4,-3.8)
		if id=="desgarracarnes":altura=.85;offset=Vector3(4,1.7,-4)
		if id=="serrabeak":altura=1.9;offset=Vector3(7.2,3.5,-7.5)
		if id=="serrabeak" and OS.get_cmdline_user_args().has("video"):
			await presentar_video_serrabeak()
			objetivo.queue_free()
			objetivo=null
			await process_frame
			continue
		if id=="serrabeak" and OS.get_cmdline_user_args().has("referencia"):await revisar_referencia_serrabeak()
		for paso: Dictionary in [{"id":"reposo","v":0.0},{"id":"caminar","v":1.5},{"id":"correr","v":4.0}]:
			velocidad=paso.v
			rotulo.text=id.replace("_"," ").capitalize()+" · "+str(paso.id)
			await create_timer(1.5).timeout
			await foto(id+"_"+str(paso.id))
		velocidad=0
		rotulo.text=id.replace("_"," ").capitalize()+" · ataque"
		objetivo.preparar_golpe(.4,.3,.5,1.0)
		await create_timer(.68).timeout
		await foto(id+"_ataque")
		await create_timer(.6).timeout
		rotulo.text=id.replace("_"," ").capitalize()+" · derrota"
		await objetivo.animar_caida(1.0)
		await create_timer(.3).timeout
		await foto(id+"_derrota")
		objetivo.restaurar_pose()
		objetivo.queue_free()
		objetivo=null
		await process_frame
	print("REVISION_VISUAL_LOTE_FAUNA_FINAL")
	current_scene=null
	mundo.queue_free()
	capa.queue_free()
	await process_frame
	quit()
