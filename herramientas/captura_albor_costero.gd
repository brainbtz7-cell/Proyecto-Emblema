extends "res://herramientas/captura_junco_tres_etapas.gd"
## Vistas reales de la aventura; la primera permite revisar el conjunto, las otras usan cámara jugable.
func correr() -> void:
	var argumentos := OS.get_cmdline_user_args()
	salida = argumentos[0] if not argumentos.is_empty() else "res://arte_fuente/albor_costero/revision"
	DirAccess.make_dir_recursive_absolute(salida)
	root.position = Vector2i(-20000,-20000)
	root.size = Vector2i(1600,900)
	root.get_node("Guardado").automatico = false
	root.get_node("Guardado").ruta = "res://.godot/foto_albor_%d.json"%OS.get_process_id()
	Sonido.silencio = true
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	for i in 40:await physics_frame
	var entregas: Array[Dictionary] = []
	for id: StringName in preload("res://encargos/cadenas/puerto_junco.tres").encargos:
		var encargo: Resource = load("res://encargos/%s.tres"%id)
		entregas.append({"id":str(id),"estado":3,"avance":encargo.cantidad})
	root.get_node("Encargos").desde_diccionario({"encargos":entregas})
	var jugador := current_scene.get_node("Jugador") as CharacterBody3D
	var lente := jugador.get_node("Camara/Brazo/Lente") as Camera3D
	jugador.teletransportar(current_scene.get_node("Albor").convertir(Vector3(-18,2.15,-140.5)))
	for i in 20:await physics_frame
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	var inspeccion := Camera3D.new()
	inspeccion.environment = current_scene.get_node("Albor").ambiente
	inspeccion.fov = 45
	current_scene.add_child(inspeccion)
	inspeccion.global_position = current_scene.get_node("Albor").convertir(Vector3(32,35,-99))
	inspeccion.look_at(current_scene.get_node("Albor").convertir(Vector3(-4,2,-141)))
	inspeccion.make_current()
	# La vista arquitectónica muestra cubiertas completas; las tres siguientes usan el corte jugable.
	var cortes: Array[Node] = []
	for casa in current_scene.get_node("Elementos").get_children():
		if casa.get_meta("poblado_visual","")!="Albor":continue
		var corte := casa.get_child(casa.get_child_count()-1)
		corte.set_physics_process(false)
		for cubierta: Node3D in corte.get("_cubiertas"):cubierta.visible = true
		cortes.append(corte)
	await foto("01_Albor_conjunto_inspeccion")
	for corte in cortes:corte.set_physics_process(true)
	lente.make_current()
	jugador.camara.rotation.y = 0
	await foto("02_Albor_calle_camara_jugable")
	jugador.teletransportar(current_scene.get_node("Albor").convertir(Vector3(13,2.1,-142)))
	jugador.camara.rotation.y = .4
	await foto("03_Albor_embarcadero_camara_jugable")
	var taberna := current_scene.get_node("DescansoAlbor") as Node3D
	jugador.teletransportar(taberna.punto_de_atencion())
	jugador.camara.rotation.y = taberna.global_rotation.y+PI
	for i in 55:await physics_frame
	await foto("04_Albor_taberna_interior")
	quit()
