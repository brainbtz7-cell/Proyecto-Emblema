extends "res://herramientas/revision_visual_apertura_v3.gd"
## Revisión gráfica autorizada del cierre real; usa un perfil nuevo y no modifica partidas jugables.
var guardado: Node
var relato: Node
var lector: Control
var reloj_lectura_asistido:=false
func _initialize() -> void:
	salida="C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/CierreNarrativo/visual_v2"
	if "--solo-veterano" in OS.get_cmdline_user_args():salida="C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/CierreNarrativo/visual_v3_veterano"
	super._initialize()
func esperar_lectura(condicion: Callable,segundos:=15.0) -> bool:
	var inicio:=Time.get_ticks_msec()
	while not condicion.call():
		if is_instance_valid(lector) and not root.has_focus():
			reloj_lectura_asistido=true;lector.avanzar_tiempo(minf(.1,root.get_process_delta_time()))
		if (Time.get_ticks_msec()-inicio)/1000.0>segundos:return false
		await process_frame
	return true
func pasar_dialogo() -> void:
	ui.dialogo._terminar_de_escribir();await cuadros(2);await aceptar();await cuadros(3)
func encuadre_veterano(etiqueta: String) -> void:
	var lente: Camera3D=jugador.camara.get_node("Brazo/Lente")
	var v: Node3D=ciudad.duelos[2]
	var cabeza: Vector3=v.global_position+Vector3.UP*1.8
	var centro:=lente.unproject_position(cabeza)
	verificar(v.visible and not lente.is_position_behind(cabeza) and root.get_visible_rect().has_point(centro),"Veterano dentro del encuadre: "+etiqueta)
	var consulta:=PhysicsRayQueryParameters3D.create(lente.global_position,cabeza,129)
	var golpe:=ciudad.get_world_3d().direct_space_state.intersect_ray(consulta)
	verificar(golpe.is_empty(),"Veterano sin muro entre él y la cámara: "+etiqueta)
	observaciones.append({"encuadre":etiqueta,"veterano":str(v.position),"pantalla":str(centro),"lente":str(lente.global_position),"brazo":jugador.camara.brazo.get_hit_length()})
func leer_pagina(prefijo: String) -> bool:
	for numero in range(1,5):
		if numero>1:await clic(lector.pagina.avanzar)
		if not await esperar_lectura(func()->bool:return lector.pagina.mostradas==numero and not lector.pagina.avanzar.disabled):
			verificar(false,"lectura de "+prefijo+str(numero));return false
		if numero==4:await create_timer(.65).timeout
		verificar(lector.pagina.opacidad_borde()==0 if numero<4 else lector.pagina.opacidad_borde()>.95,"entramado espera todas las viñetas: "+prefijo+str(numero))
		await foto(prefijo+str(numero))
	return true
func correr() -> void:
	seed(41291);DirAccess.make_dir_recursive_absolute(salida);Engine.max_fps=60
	root.mode=Window.MODE_WINDOWED;root.position=Vector2i(40,40);root.size=Vector2i(1280,720);root.content_scale_size=Vector2i.ZERO
	root.title="Emblema · revisión autorizada del Veterano y la huida";root.show();root.grab_focus()
	Sonido.silencio=true;ui=root.get_node("Interfaz");guardado=root.get_node("Guardado")
	guardado.automatico=false;guardado.ruta="user://cierre_visual.json";guardado.reiniciar_progreso();guardado.nombre_protagonista="Portavoz";guardado.primera_vision_completada=true;guardado.origen_kharzun=true
	var preparacion: RefCounted=load("res://interfaz/menu/preparacion_de_escena.gd").new("res://mundo/kharzun/kharzun.tscn")
	var espera: Control=load("res://interfaz/menu/espera_de_escena.gd").new();root.add_child(espera);await espera.mostrar("Kharzun · Veterano y huida")
	preparacion.iniciar()
	if not await esperar(func()->bool:return preparacion.estado()!=ResourceLoader.THREAD_LOAD_IN_PROGRESS,150):verificar(false,"preparación de la capital real");finalizar();return
	var escena: PackedScene=preparacion.recoger()
	if escena==null:verificar(false,"capital disponible");finalizar();return
	espera.entrando();await cuadros(2);change_scene_to_packed(escena);await scene_changed
	espera.queue_free();preparacion=null;escena=null;ciudad=current_scene;jugador=ciudad.jugador;relato=ciudad.continuacion
	if not await esperar(func()->bool:return ui.dialogo.abierto and relato.dialogo_actual=="intro",15):verificar(false,"intro automática del Veterano");finalizar();return
	await cuadros(65);ui.dialogo._terminar_de_escribir();encuadre_veterano("primer despertar");comprobar_camara("primer despertar");await foto("01_veterano_presenta_el_dia")
	var unico: Node3D=ciudad.duelos[2]
	verificar(ciudad.duelos.filter(func(n: Node)->bool:return n.titulo=="Veterano de Guerra").size()==1,"Veterano único")
	while relato.linea<12 and relato.dialogo_actual=="intro":await pasar_dialogo()
	ui.dialogo._terminar_de_escribir();await foto("02_preparate_para_la_prueba")
	await pasar_dialogo();await create_timer(.65).timeout;verificar(not unico.rotulo.visible,"retirada sin rótulo que crezca ante la cámara");await foto("03_veterano_se_retira")
	if not await esperar(func()->bool:return not relato.ocupado,8):verificar(false,"despedida termina");finalizar();return
	verificar(ciudad.estado.origen.hitos.has("veterano_intro") and not unico.visible and not ui.en_secuencia,"intro libera el control y oculta al Veterano")
	# Preparación explícita del punto de revisión posterior: no se simulan duelos ni se editan perfiles reales.
	for accion: String in ["encargo_forja","duelo_0","duelo_1"]:ciudad.estado.aplicar(accion)
	ciudad.estado.cambiado.emit();jugador.teletransportar(Vector3(58,.05,23));jugador.camara.rotation.y=deg_to_rad(-40);jugador.camara.centrar();await cuadros(60)
	verificar(unico==ciudad.duelos[2] and unico.visible and unico.position==Vector3(64,0,18),"mismo Veterano aparece en el coliseo tras dos duelos")
	await foto("04_veterano_en_el_coliseo")
	if "--solo-veterano" in OS.get_cmdline_user_args():
		verificar(unico.rotulo.visible,"rótulo restaurado en el coliseo");finalizar();return
	for accion: String in ["forjar","coliseo","segunda_vision","marca_reconocida","encargo_antico","derrota_marcado","salvacion_marca"]:ciudad.estado.aplicar(accion)
	ciudad.estado.cambiado.emit();jugador.teletransportar(ciudad.ajustes_cueva.despertar);jugador.camara.rotation.y=0;jugador.camara.centrar()
	if not await esperar(func()->bool:return ui.dialogo.abierto and relato.dialogo_actual=="aviso",15):verificar(false,"advertencia automática tras salvación");finalizar();return
	await cuadros(65);ui.dialogo._terminar_de_escribir();encuadre_veterano("posada");await foto("05_veterano_advierte_en_posada")
	while relato.linea<6 and relato.dialogo_actual=="aviso":await pasar_dialogo()
	ui.dialogo._terminar_de_escribir();await foto("06_la_denuncia_de_antico")
	while relato.linea<15 and relato.dialogo_actual=="aviso":await pasar_dialogo()
	ui.dialogo._terminar_de_escribir();await foto("07_es_hora_de_irte")
	var personaje: Dictionary=jugador.a_diccionario().duplicate(true);personaje.erase("posicion")
	await pasar_dialogo()
	if not await esperar(func()->bool:return is_instance_valid(relato.lector),8):verificar(false,"viñetas tras la advertencia");finalizar();return
	lector=relato.lector;verificar(lector.pagina.mostradas==0,"página espera antes de la primera viñeta");await foto("08_negro_antes_de_denuncia")
	if not await leer_pagina("09_denuncia_"):finalizar();return
	root.size=Vector2i(640,480);await cuadros(20);await foto("10_denuncia_ventana_pequena");root.size=Vector2i(1280,720);await cuadros(15)
	await clic(lector.pagina.avanzar)
	if not await esperar_lectura(func()->bool:return lector.indice_pagina==1 and lector.pagina.tipo=="huida"):verificar(false,"cambio de página");finalizar();return
	if not await leer_pagina("11_huida_"):finalizar();return
	verificar(ciudad.estado.origen.paso=="huida" and not ciudad.salida_de_prueba.disponible(),"huida canónica sin salida de prueba")
	var inicio:=Time.get_ticks_msec();await clic(lector.pagina.avanzar)
	if not await esperar(func()->bool:return is_instance_valid(current_scene) and current_scene.scene_file_path=="res://mundo/salbruma/salbruma.tscn",180):verificar(false,"llegada automática a Salbruma real");await foto("error_traslado");finalizar();return
	ciudad=current_scene;jugador=ciudad.get_node("Jugador");relato=null;lector=null;await cuadros(150)
	verificar(jugador.is_on_floor() and not ui.en_secuencia and not ui.en_travesia and not ui.dialogo.abierto,"llegada con apoyo y control de exploración")
	var despues: Dictionary=jugador.a_diccionario();despues.erase("posicion")
	verificar(JSON.parse_string(JSON.stringify(personaje))==JSON.parse_string(JSON.stringify(despues)),"personaje real conservado al llegar a Bajíos")
	var archivo: Dictionary=guardado._leer(guardado.ruta)
	verificar(archivo.escenarios["res://mundo/kharzun/kharzun.tscn"].ProgresoDelOrigen.paso=="completado" and not guardado.origen_kharzun,"cierre real guardado y Continuar dirigido a Salbruma")
	await foto("12_llegada_automatica_a_bajios")
	var antes: Vector3=jugador.global_position;Input.action_press("mover_derecha");await cuadros(18);Input.action_release("mover_derecha");await cuadros(20)
	verificar(jugador.global_position.distance_to(antes)>.25,"se puede caminar tras llegar")
	await foto("13_exploracion_disponible")
	observaciones.append({"salbruma_carga_ms":Time.get_ticks_msec()-inicio,"montaje":"capital y Salbruma reales","punto_preparado":"hitos previos a la salvación, sin reproducir combates ya revisados","reloj_lector_asistido":reloj_lectura_asistido})
	finalizar()
func finalizar() -> void:
	for a: String in ["mover_derecha","mover_izquierda","mover_adelante","mover_atras","correr"]:Input.action_release(a)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	var f:=FileAccess.open(salida.path_join("resultado.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"capturas":capturas,"observaciones":observaciones,"revision_grafica":true,"principal_modificado":false},"\t"));f.close()
	var anterior:=current_scene;current_scene=null;ciudad=null;jugador=null;relato=null;lector=null
	if is_instance_valid(anterior):anterior.queue_free()
	await cuadros(35);load("res://interfaz/menu/niebla_de_opcion.gd")._texturas.clear()
	print("CIERRE_VISUAL_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
