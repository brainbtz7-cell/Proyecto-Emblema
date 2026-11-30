extends SceneTree
## Vistas comparables para revisar el rostro sin cargar ni modificar una partida.
func _initialize() -> void:call_deferred("correr")

func correr() -> void:
	var argumentos := OS.get_cmdline_user_args()
	var salida := argumentos[0] if not argumentos.is_empty() else "../HocicosKlaimyr/Despues"
	DirAccess.make_dir_recursive_absolute(salida)
	root.size = Vector2i(1100,850)
	root.get_node("Interfaz").establecer_en_menu_principal(true)
	root.get_node("Pixelado").alto_interno = 850
	change_scene_to_file("res://herramientas/catalogo_klaimyr.tscn")
	await scene_changed
	for i in 8:await process_frame
	var visor: Node3D = current_scene
	for capa: CanvasLayer in visor.find_children("*","CanvasLayer",false,false):capa.hide()
	for i in visor.catalogo.size():
		visor.seleccionar(i)
		visor.establecer_vista(4)
		visor.mostrar_equipo(true)
		var foco := visor.figura.find_child("FocoRostro",true,false) as Node3D
		var caja: AABB = visor.caja_visual()
		var centro: Vector3 = foco.global_position if foco else Vector3(0,caja.end.y-.23,.08)
		for vista: String in ["perfil","tres_cuartos"]:
			visor.camara.size = .82
			visor.camara.position = centro+(Vector3(7,.10,0) if vista=="perfil" else Vector3(3,.5,6))
			visor.camara.look_at(centro)
			for j in 4:await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(salida.path_join(str(visor.catalogo[i].id)+"_"+vista+".png"))
	print("ROSTROS_KLAIMYR: 26 vistas guardadas en ",salida)
	quit()
