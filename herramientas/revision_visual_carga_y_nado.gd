extends "res://herramientas/revision_visual_prologo_v5.gd"
## Detalle del nado y carga real de Salbruma, siempre en la copia aislada.
func correr() -> void:
	DirAccess.make_dir_recursive_absolute(salida);Engine.max_fps=60
	root.mode=Window.MODE_WINDOWED;root.position=Vector2i(40,40);root.size=Vector2i(1280,720);root.content_scale_size=Vector2i.ZERO;root.title="Emblema · revisión autorizada de nado y carga";root.show();root.grab_focus()
	Sonido.silencio=true;ui=root.get_node("Interfaz")
	var guardado:=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://detalle_nado.json";guardado.reiniciar_progreso();guardado.nombre_protagonista="Portavoz";guardado.primera_vision_completada=true;guardado.origen_kharzun=true
	change_scene_to_file("res://mundo/kharzun/kharzun.tscn");await scene_changed;ciudad=current_scene;jugador=ciudad.jugador;await cuadros(45)
	await poner(Vector3(-111,.05,-18),0,-18)
	var detalle:=Camera3D.new();detalle.fov=42;ciudad.add_child(detalle);detalle.make_current()
	Input.action_press("mover_derecha");Input.action_press("correr")
	for i in 4:
		await cuadros(15);detalle.position=jugador.position+Vector3(1.1,2.0,4.4);detalle.look_at(jugador.position+Vector3(1.1,.6,0));await foto("%02d_nado_detalle_%d"%[20+i,i])
	verificar(jugador.nadando,"nado activo durante las cuatro fases de detalle")
	soltar();await cuadros(75);jugador.camara.get_node("Brazo/Lente").make_current();detalle.queue_free()
	verificar(not jugador.nadando and jugador.is_on_floor(),"reposo recuperado después del detalle")
	await poner(Vector3(-100,.05,-18),0,15);await foto("24_superficie_desde_camara_de_juego")
	if "--solo-nado" in OS.get_cmdline_user_args():finalizar();return
	var anterior:=current_scene;current_scene=null;ciudad=null;jugador=null;anterior.queue_free();await cuadros(20)
	guardado.reiniciar_progreso();guardado.nombre_protagonista="Portavoz";guardado.primera_vision_completada=true;guardado.origen_kharzun=false
	var menu: Control=load("res://interfaz/menu_principal.tscn").instantiate();root.add_child(menu);current_scene=menu
	var inicio:=Time.get_ticks_msec();menu._abrir_salbruma(false)
	if await esperar(func()->bool:return is_instance_valid(menu) and menu.has_node("EsperaDeEscena"),20):
		await cuadros(3);await foto("25_carga_salbruma_visible")
		verificar(menu.get_node("EsperaDeEscena").is_visible_in_tree(),"carga visible en un hijo independiente del menú oculto")
	else:verificar(false,"carga visible antes de entrar")
	if not await esperar(func()->bool:return is_instance_valid(current_scene) and current_scene.scene_file_path=="res://mundo/salbruma/salbruma.tscn",180):verificar(false,"Salbruma preparada");finalizar();return
	await cuadros(55)
	var actor:=get_first_node_in_group("protagonista") as CharacterBody3D
	verificar(actor!=null and actor.is_physics_processing() and not ui._en_menu_principal,"Salbruma jugable después de la carga")
	var p:=actor.global_position;Input.action_press("mover_derecha");await cuadros(18);Input.action_release("mover_derecha");await cuadros(10)
	verificar(actor.global_position.distance_to(p)>.1,"control de movimiento disponible en Salbruma")
	await foto("26_salbruma_jugable")
	observaciones.append({"carga_salbruma_ms":Time.get_ticks_msec()-inicio})
	finalizar()
func finalizar() -> void:
	soltar();Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	var f:=FileAccess.open(salida.path_join("detalle_nado_final.json" if "--solo-nado" in OS.get_cmdline_user_args() else "detalle_y_carga.json"),FileAccess.WRITE);f.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"capturas":capturas,"observaciones":observaciones},"	"));f.close()
	var escena:=current_scene;current_scene=null;ciudad=null;jugador=null
	if is_instance_valid(escena):escena.queue_free()
	await cuadros(20);load("res://interfaz/menu/niebla_de_opcion.gd")._texturas.clear()
	print("CARGA_NADO_VISUAL_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
