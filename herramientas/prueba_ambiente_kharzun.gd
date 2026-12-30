extends SceneTree
var controles:=0
var fallos:=0
var ciudad: Node3D
var ui: Node
var salida:="res://arte_fuente/kharzun_ambiente_submarino"
var capturar:=false
func _initialize() -> void:correr.call_deferred()
func cuadros(n: int) -> void:
	for i in n:await physics_frame
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("KHARZUN_AMBIENTE: ",texto," = ",ok)
func foto(nombre: String) -> void:
	if not capturar:return
	await RenderingServer.frame_post_draw
	var error:=root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
	if error!=OK:fallos+=1
func pulsar_e() -> void:
	var evento:=InputEventAction.new();evento.action=&"interactuar";evento.pressed=true;root.push_input(evento);await cuadros(2);evento=InputEventAction.new();evento.action=&"interactuar";root.push_input(evento)
func correr() -> void:
	capturar=DisplayServer.get_name()!="headless"
	if capturar:
		DirAccess.make_dir_recursive_absolute(salida)
		root.mode=Window.MODE_WINDOWED;root.position=Vector2i(40,40);root.size=Vector2i(1280,720);root.content_scale_size=Vector2i.ZERO
	var guardado:=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://ambiente_kharzun.json";guardado.reiniciar_progreso();guardado.nombre_protagonista="Portavoz";guardado.primera_vision_completada=true
	ui=root.get_node("Interfaz");Sonido.silencio=true
	change_scene_to_file("res://mundo/kharzun/kharzun.tscn");await scene_changed;ciudad=current_scene
	ciudad.continuacion.automatico=false
	ciudad.vida_del_distrito.automatico=false
	ciudad.jugador.teletransportar(ciudad.ajustes.salida_habitacion)
	await cuadros(60)
	if ciudad.get("preparados")!=true:
		verificar(false,"construcción disponible");print("KHARZUN_AMBIENTE_FINAL controles=",controles," fallos=",fallos);quit(1);return
	var actor: CharacterBody3D=ciudad.jugador
	var ambiente: Node3D=ciudad.ambiente_sumergido
	verificar(ciudad.preparados and ambiente.visible,"ambiente presente en la ciudad real")
	verificar(ambiente.raices.size()==43,"grupos de algas en los bordes y el vano de la cueva despejado")
	var grupo_recibido := ambiente.get_node_or_null("AlgasRecibidas")
	if grupo_recibido==null:
		verificar(ambiente.algas.mesh.get_surface_count()==1,"algas agrupadas en una sola malla")
		verificar(ambiente.algas.material_override.shader!=null,"material de movimiento de algas disponible")
	else:
		var algas_nuevas := grupo_recibido.find_children("*","MultiMeshInstance3D",true,false)
		var lote: MultiMesh = algas_nuevas[0].multimesh
		verificar(algas_nuevas.size()==1 and lote.instance_count==ambiente.raices.size(),"algas recibidas comparten una sola malla")
		verificar(lote.mesh.surface_get_material(0) is ShaderMaterial,"corriente animada sobre las algas recibidas")
	verificar(ambiente.focos.size()==10 and ambiente.burbujas_cercanas.emitting,"diez focos de burbujas y suspensión cercana activos")
	var total: int=ambiente.burbujas_cercanas.amount
	for foco: CPUParticles3D in ambiente.focos:total+=foco.amount
	verificar(total==128,"presupuesto predeterminado acotado a 128 burbujas")
	verificar(not ambiente.burbujas_cercanas.local_coords,"las burbujas quedan en el agua sin arrastrarse con el personaje")
	verificar(ambiente.find_children("*","CollisionObject3D",true,false).is_empty(),"vegetación y partículas sin colisiones de jugador")
	var despejado:=true
	for p: Vector3 in ambiente.raices:
		for centro: Vector3 in [Vector3(-4,0,13),Vector3(13,0,13)]:despejado=despejado and Vector2(p.x-centro.x,p.z-centro.z).length()>6
		for puerta: Vector3 in [Vector3(-45,0,39),Vector3(46,0,18)]:despejado=despejado and Vector2(p.x-puerta.x,p.z-puerta.z).length()>3
	verificar(despejado,"círculos de duelo y accesos libres de plantas")
	await foto("01_llegada_bajo_el_agua")
	actor.teletransportar(Vector3(-45,.05,40.15));await cuadros(35);await foto("02_forja_algas_y_burbujas")
	await pulsar_e();await cuadros(90)
	verificar(ciudad.en_camara_seca(actor.global_position),"entrada real a la forja conservada")
	verificar(not ambiente.visible and not ambiente.burbujas_cercanas.emitting and not ciudad._sedimento.emitting,"cámara seca sin burbujas, algas o sedimento visibles")
	var apagados:=true
	for foco: CPUParticles3D in ambiente.focos:apagados=apagados and not foco.emitting
	verificar(apagados,"focos submarinos detenidos dentro del taller")
	await foto("03_taller_seco_conservado")
	actor.teletransportar(Vector3(0,-99.95,3.3));await cuadros(20);await pulsar_e();await cuadros(90)
	verificar(not ciudad.en_camara_seca(actor.global_position) and ambiente.visible and ambiente.burbujas_cercanas.emitting,"regreso al exterior reactiva el ambiente")
	Input.action_press("mover_derecha");await cuadros(20);Input.action_release("mover_derecha");await cuadros(15)
	verificar(actor.is_on_floor(),"marcha y apoyo conservados con vegetación")
	verificar(ambiente.burbujas_cercanas.global_position.distance_to(actor.global_position+Vector3.UP*1.8)<.1,"suspensión acompaña el área de cámara sin trasladar partículas emitidas")
	actor.teletransportar(Vector3(-4,.05,21));actor.camara.rotation.y=0;actor.camara.centrar();await cuadros(40);await foto("04_patio_sumergido")
	actor.teletransportar(Vector3(36,.05,18));actor.camara.rotation.y=deg_to_rad(-90);actor.camara.centrar();await cuadros(40);await foto("05_coliseo_sumergido")
	if capturar:
		ui.establecer_en_menu_principal(true)
		var camara:=Camera3D.new();ciudad.add_child(camara);camara.position=Vector3(-57,4.5,46);camara.look_at(Vector3(-51,2.4,38));camara.fov=52;camara.environment=ciudad.ambiente_exterior;camara.make_current()
		await cuadros(50);await foto("06_algas_corriente_a");await cuadros(120);await foto("07_algas_corriente_b")
	print("KHARZUN_AMBIENTE_FINAL controles=",controles," fallos=",fallos);quit(fallos)
