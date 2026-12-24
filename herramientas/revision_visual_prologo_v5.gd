extends "res://herramientas/revision_visual_apertura_v3.gd"
## Revisión autorizada: entrada real sin sustituir la precarga; perfil temporal externo.
func _initialize() -> void:
	salida="C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/Kharzun/prologo_visual_v5"
	super._initialize()
func poner(p: Vector3,giro:=0.0,angulo:=-22.0) -> void:
	jugador.teletransportar(p);jugador.camara.rotation.y=deg_to_rad(giro);jugador.camara.brazo.rotation.x=deg_to_rad(angulo);jugador.camara.centrar();await cuadros(55)
func pulsar() -> void:await interactuar()
func dialogo_siguiente() -> void:
	ui.dialogo._terminar_de_escribir();await cuadros(3);ui.dialogo._seguir_dialogo();await cuadros(15)
func soltar() -> void:
	for a in ["mover_derecha","mover_izquierda","mover_adelante","mover_atras","correr"]:Input.action_release(a)
func batalla(indice: int) -> bool:
	var antes:=jugador.global_position
	await interactuar();await cuadros(12)
	verificar(ui.dialogo.abierto,"interacción exterior y aviso de prueba "+str(indice))
	if not ui.dialogo.abierto:return false
	ui.dialogo._terminar_de_escribir();await cuadros(3);ui.dialogo._opciones.get_child(0).pressed.emit()
	if not await esperar(func()->bool:return ui.combate.visible,15):verificar(false,"se abre duelo "+str(indice));return false
	await cuadros(45)
	var arena: ArenaDeCombate=ui.combate.arena
	verificar(arena.entorno.origen.distance_to(Vector3(64,.05,18))<.1,"duelo en el centro del coliseo "+str(indice))
	await foto("%02d_combate_%d"%[12+indice,indice+1])
	var comienzo:=Time.get_ticks_msec();var ataques:=0
	while ui.combate.visible and Time.get_ticks_msec()-comienzo<120000:
		if not ui.combate._ocupado and ui.combate.motor.fase==MotorDeCombate.Fase.JUGADOR:
			ui.combate._accion("atacar");ataques+=1
		if not ui.combate._ocupado and ui.combate.motor.fase==MotorDeCombate.Fase.DERROTA:
			await foto("derrota_"+str(indice));ui.combate._cerrar();break
		await process_frame
	await cuadros(40)
	var victoria: bool=ciudad.estado.origen.paso=="segunda_vision" if indice==2 else ciudad.estado.origen.hitos.has("duelo_"+str(indice))
	verificar(victoria,"victoria y retorno de prueba "+str(indice))
	verificar(jugador.global_position.distance_to(antes)<.4,"posición exterior conservada "+str(indice))
	observaciones.append({"duelo":indice,"ataques":ataques,"victoria":victoria})
	return victoria
func correr() -> void:
	seed(4381);DirAccess.make_dir_recursive_absolute(salida);Engine.max_fps=60
	root.mode=Window.MODE_WINDOWED;root.position=Vector2i(40,40);root.size=Vector2i(1280,720);root.content_scale_size=Vector2i.ZERO
	root.title="Emblema · revisión autorizada del prólogo";root.show();root.grab_focus()
	Sonido.silencio=true;ui=root.get_node("Interfaz")
	var guardado:=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://revision_prologo.json";guardado.reiniciar_progreso()
	var menu: Control=load("res://interfaz/menu_principal.tscn").instantiate();root.add_child(menu);current_scene=menu
	await cuadros(20);await clic(menu._comenzar)
	if not await esperar(func()->bool:return menu._acciones.is_visible_in_tree()):verificar(false,"menú responde");finalizar();return
	await clic(menu._nueva);await cuadros(12)
	menu._seleccion.clases.select(0);menu._seleccion.clases.item_selected.emit(0);menu._seleccion.subclases.select(0);menu._seleccion.subclases.item_selected.emit(0)
	await cuadros(20);await clic(menu._seleccion.aceptar);await cuadros(15);menu._identidad.campo.text="Portavoz";await clic(menu._identidad.aceptar)
	if not await esperar(func()->bool:return menu._vision!=null):verificar(false,"primera visión comienza");finalizar();return
	var vision: Control=menu._vision;vision_actual=vision
	if not await esperar(func()->bool:return vision.pagina.mostradas==1 and not vision.avanzar.disabled):verificar(false,"primer llamado");finalizar();return
	await foto("00_primera_vision")
	for i in range(1,6):
		await aceptar()
		if not await esperar(func()->bool:return vision.pagina.mostradas==i+1 and not vision.avanzar.disabled):verificar(false,"lectura panel "+str(i));finalizar();return
	await aceptar()
	if not await esperar(func()->bool:return vision.pagina.tipo=="despertar" and not vision.avanzar.disabled):verificar(false,"segunda página");finalizar();return
	for i in range(1,5):
		await aceptar();await esperar(func()->bool:return vision.pagina.mostradas==i+1 and not vision.avanzar.disabled)
	await foto("01_despertar_completo");await aceptar()
	var comienzo:=Time.get_ticks_msec()
	if not await esperar(func()->bool:return is_instance_valid(current_scene) and current_scene.has_node("HabitacionDelProtagonista"),90):
		verificar(false,"entrada después de la visión")
		observaciones.append({"escena":current_scene.scene_file_path,"precarga":menu._preparacion.estado(),"mensaje":menu._estado.text});await foto("error_tras_vision");finalizar();return
	ciudad=current_scene;jugador=ciudad.jugador;await cuadros(100)
	verificar(guardado.primera_vision_completada and ciudad.en_habitacion(jugador.global_position) and jugador.is_on_floor(),"visión entrega control en habitación")
	verificar(jugador.nivel_de_prueba==1,"protagonista inicia N1")
	verificar(ui.brujula.visible and ui.brujula.proveedor_local.is_valid() and ciudad.datos_minimapa().objetivo.nombre=="Salida","minimapa interior dirige a puerta")
	verificar(not ciudad.duelos[2].visible,"veterano inicialmente ausente")
	observaciones.append({"entrada_tras_vision_ms":Time.get_ticks_msec()-comienzo})
	await foto("02_habitacion_tras_vision")
	await caminar(Vector3(0,-50,4.4),"puerta de habitación");await interactuar();await esperar(func()->bool:return not ciudad.en_habitacion(jugador.global_position) and not ui.en_travesia);await cuadros(55)
	verificar(not ciudad.en_habitacion(jugador.global_position),"salida E a la ciudad")
	await foto("03_minimapa_exterior")
	await poner(Vector3(-111,.05,-18),0,-18)
	Input.action_press("mover_derecha");Input.action_press("correr");await cuadros(35)
	verificar(jugador.nadando,"esprint activa nado horizontal")
	await foto("04_nado_lateral_a");await cuadros(25);await foto("05_nado_lateral_b")
	var cabeza: int=jugador.modelo._huesos.Cabeza
	observaciones.append({"nado_inclinacion":rad_to_deg(jugador.modelo._inclinacion.rotation.x),"cabeza":str(jugador.modelo.esqueleto.get_bone_global_pose(cabeza).basis.get_euler())})
	soltar();await cuadros(80);verificar(jugador.is_on_floor() and not jugador.nadando,"terminar nado recupera apoyo")
	await foto("06_retorno_al_apoyo")
	var detalles:=Camera3D.new();ciudad.add_child(detalles);detalles.position=Vector3(-100,3.8,-10);detalles.look_at(Vector3(-100,4,-18));detalles.fov=50;detalles.make_current();await cuadros(25);await foto("07_peces_detalle")
	detalles.position=Vector3(-100,2,-18);detalles.look_at(Vector3(-100,18,-40));await cuadros(15);await foto("08_superficie_desde_abajo")
	verificar(ciudad.ambiente_sumergido.has_node("SuperficieDelAgua") and ciudad.ambiente_sumergido.has_node("PecesPequenos"),"superficie y peces presentes")
	jugador.camara.get_node("Brazo/Lente").make_current();detalles.queue_free()
	await poner(Vector3(-45,.05,41),0,-22);await interactuar();await esperar(func()->bool:return ciudad.en_camara_seca(jugador.global_position) and not ui.en_travesia)
	await poner(Vector3(0,-99.95,0),180,-20);jugador.encarar(Vector3(0,-100,5.8));await cuadros(20);await foto("09_forja_puerta_interior")
	verificar(ciudad.interior.has_node("PuertaSalida") and not ciudad.ambiente_sumergido.visible,"puerta visible y forja seca")
	await caminar(Vector3(2.8,-100,-1.1),"forjador");await interactuar();await cuadros(15);verificar(ui.dialogo.abierto,"forjador accesible")
	await dialogo_siguiente();verificar(ciudad.estado.puede_duelo(0),"encargo habilita práctica")
	await caminar(Vector3(0,-100,4.2),"puerta visible de forja");await foto("10_salida_forja_por_e");await interactuar();await esperar(func()->bool:return not ciudad.en_camara_seca(jugador.global_position) and not ui.en_travesia)
	verificar(not ciudad.en_camara_seca(jugador.global_position),"puerta interior devuelve a calle")
	await poner(Vector3(-4,.05,14.8),0,-22)
	if not await batalla(0):finalizar();return
	verificar(not ciudad.duelos[2].visible,"veterano sigue ausente tras primera victoria")
	await poner(Vector3(13,.05,14.8),0,-22)
	if not await batalla(1):finalizar();return
	verificar(ciudad.duelos[2].visible,"veterano aparece tras segunda victoria")
	await poner(Vector3(-45,.05,41),0,-22);await interactuar();await esperar(func()->bool:return ciudad.en_camara_seca(jugador.global_position) and not ui.en_travesia)
	await caminar(Vector3(2.8,-100,-1.1),"entrega de materiales");await interactuar();await cuadros(10);await dialogo_siguiente();await dialogo_siguiente()
	verificar(ciudad.estado.puede_duelo(2),"forja conserva desbloqueo del veterano")
	await poner(Vector3(0,-99.95,4.2),0,-22);await interactuar();await esperar(func()->bool:return not ciudad.en_camara_seca(jugador.global_position) and not ui.en_travesia)
	await poner(Vector3(41,.05,18),-90,-22);await foto("15_coliseo_desde_acceso")
	await caminar(Vector3(62.2,0,18),"entrada libre al coliseo")
	await foto("16_gradas_y_veterano")
	var frente: Vector3=-ciudad.duelos[2].figura.global_basis.z;verificar(frente.dot(Vector3.LEFT)>.98,"veterano mira hacia puerta")
	if not await batalla(2):finalizar();return
	verificar(ciudad.estado.origen.paso=="segunda_vision","tres pruebas conservan continuidad")
	finalizar()
func finalizar() -> void:
	soltar();Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	var archivo:=FileAccess.open(salida.path_join("resultado.json"),FileAccess.WRITE);archivo.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"capturas":capturas,"observaciones":observaciones,"revision_grafica":true},"	"));archivo.close()
	var escena:=current_scene;current_scene=null;ciudad=null;jugador=null;vision_actual=null
	if is_instance_valid(escena):escena.queue_free()
	await cuadros(15);load("res://interfaz/menu/niebla_de_opcion.gd")._texturas.clear()
	print("PROLOGO_VISUAL_V5_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
