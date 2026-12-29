extends "res://herramientas/revision_visual_apertura_v3.gd"
## Pase gráfico autorizado: mundo, actor, cámara, interacción y combate reales. Perfil externo separado.
var guardado: Node
var cueva: Node
func _initialize() -> void:
	salida="C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/CuevaBlender/visual_v2"
	super._initialize()
func colocar(p: Vector3,giro:=-90.0) -> void:
	jugador.teletransportar(p);jugador.camara.rotation.y=deg_to_rad(giro);jugador.camara.centrar();await cuadros(45)
func local(p: Vector2) -> Vector3:return cueva.recinto.to_global(Vector3(p.x,.05,p.y))
func camara_cueva(etiqueta: String) -> void:
	var lente: Camera3D=jugador.camara.get_node("Brazo/Lente")
	var p: Vector3=cueva.recinto.to_local(lente.global_position)
	var en_planta:=Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),cueva.recinto.contorno)
	var pantalla:=lente.unproject_position(jugador.global_position+Vector3.UP*1.2)
	verificar(en_planta and p.y>.1 and p.y<cueva.ajustes.altura_techo,"cámara dentro del recinto: "+etiqueta)
	verificar(root.get_visible_rect().has_point(pantalla) and not lente.is_position_behind(jugador.global_position+Vector3.UP),"protagonista visible: "+etiqueta)
	observaciones.append({"camara":etiqueta,"posicion_local":str(p),"brazo":jugador.camara.brazo.get_hit_length()})
func soltar() -> void:
	for a: String in ["mover_derecha","mover_izquierda","mover_adelante","mover_atras","correr"]:Input.action_release(a)
func correr() -> void:
	seed(67241);DirAccess.make_dir_recursive_absolute(salida);Engine.max_fps=60
	root.mode=Window.MODE_WINDOWED;root.position=Vector2i(40,40);root.size=Vector2i(1280,720);root.content_scale_size=Vector2i.ZERO
	root.title="Emblema · revisión autorizada de muestra de Blender y Marca";root.show();root.grab_focus()
	Sonido.silencio=true;ui=root.get_node("Interfaz")
	guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://cueva_visual.json";guardado.reiniciar_progreso();guardado.nombre_protagonista="Portavoz";guardado.primera_vision_completada=true
	var menu: Control=load("res://interfaz/menu_principal.tscn").instantiate()
	menu._preparacion=load("res://herramientas/prueba_menu_salvation.gd").PreparacionLigera.new()
	root.add_child(menu);await cuadros(20)
	var fondo: TextureRect=menu._fondo_cueva;fondo.set_process(false)
	fondo.ajustes=fondo.ajustes.duplicate(true);fondo.ajustes.resonancia_habilitada=false
	fondo.avanzar_animacion(0);await foto("01_portada_en_reposo")
	fondo.avanzar_animacion(6);await foto("02_corriente_y_burbujas")
	verificar(fondo.corriente_actual>.8 and fondo.burbujas.puntos.size()>0,"corriente y primer respiradero activos")
	fondo.avanzar_animacion(2.4);await foto("03_tres_respiraderos")
	verificar(fondo.corriente_actual==0 and fondo.burbujas.puntos.size()>0,"descanso de agua con burbujas independientes")
	menu.queue_free();await cuadros(15)
	print("CUEVA_VISUAL preparando la capital real en perfil de revisión")
	var preparacion: RefCounted=load("res://interfaz/menu/preparacion_de_escena.gd").new("res://mundo/kharzun/kharzun.tscn")
	var espera: Control=load("res://interfaz/menu/espera_de_escena.gd").new();root.add_child(espera);await espera.mostrar("Kharzun · Revisión de la cueva")
	preparacion.iniciar()
	if not await esperar(func()->bool:return preparacion.estado()!=ResourceLoader.THREAD_LOAD_IN_PROGRESS,120):verificar(false,"preparación de Kharzun");finalizar();return
	var escena: PackedScene=preparacion.recoger()
	if escena==null:verificar(false,"escena real disponible");finalizar();return
	espera.entrando();await cuadros(2);change_scene_to_packed(escena);await scene_changed
	espera.queue_free();preparacion=null;escena=null;ciudad=current_scene;jugador=ciudad.jugador;cueva=ciudad.cueva
	await cuadros(65)
	verificar(cueva.recinto.get_meta("modulos_recibidos_instalados",false),"revestimiento continuo de la cueva instalado")
	verificar(cueva.recinto.get_meta("ambiente").fog_light_color.is_equal_approx(cueva.ajustes.color_agua),"agua parda conservada")
	verificar(jugador.nivel_de_prueba==1 and ciudad.preparados,"capital real y protagonista N1 activos")
	verificar(ciudad.get_meta("acabado_biselado",0)>0,"Kharzun con aristas de Blender y texturas minerales")
	await colocar(Vector3(-45,.05,43),0);await foto("04_forja_exterior")
	await colocar(Vector3(-72,.05,17),0);await foto("05_posada_exterior")
	await colocar(Vector3(41,.05,18),-90);await foto("06_coliseo_exterior")
	await colocar(Vector3(57,.05,18),-90);await foto("18_coliseo_interior")
	await colocar(Vector3(0,-99.95,1),0);await foto("19_forja_camara_seca")
	# Solo se prepara el punto de partida de la revisión, sin simular victorias anteriores.
	for accion: String in ["encargo_forja","duelo_0","duelo_1","forjar","coliseo","segunda_vision","marca_reconocida","encargo_antico"]:ciudad.estado.aplicar(accion)
	ciudad.estado.cambiado.emit();await cuadros(25)
	if "--solo-encuentro" in OS.get_cmdline_user_args():
		await colocar(local(Vector2(3,5)),-90)
		for punto: Vector2 in [Vector2(15,8),Vector2(22,3)]:
			if not await caminar(local(punto),"muestra: "+str(punto)):finalizar();return
		jugador.camara.rotation.y=deg_to_rad(-30);await cuadros(35);camara_cueva("acabado Blender");await foto("07_camara_del_marcado")
		await colocar(local(Vector2(31,4)),0);await foto("20_roca_y_sedimento")
		await colocar(local(Vector2(22,3)),-30)
	else:
		await colocar(Vector3(30,.05,-48),0)
		await foto("01_acceso_desde_kharzun")
		verificar(ciudad.datos_minimapa().objetivo.nombre=="Cueva prohibida","brújula exterior señala el acceso")
		if not await caminar(Vector3(30,0,-51.3),"hasta la entrada de la cueva"):finalizar();return
		await interactuar()
		if not await esperar(func()->bool:return ciudad.en_cueva(jugador.global_position) and not ui.en_travesia,12):verificar(false,"entrada E a la cueva");finalizar();return
		await cuadros(55)
		verificar(jugador.is_on_floor() and not ciudad.en_camara_seca(jugador.global_position),"llegada apoyada a recinto sumergido")
		verificar(ciudad._sala_de_camara==cueva.recinto and jugador.camara.get_node("Brazo/Lente").environment==cueva.recinto.get_meta("ambiente"),"cámara y agua parda propias de la cueva")
		await caminar(local(Vector2(-23,14)),"vestíbulo")
		jugador.camara.rotation.y=deg_to_rad(-90);await cuadros(45);camara_cueva("vestíbulo");await foto("02_vestibulo_camara_de_juego")
		# Se comprueba el regreso real antes de comprometer el encuentro.
		await caminar(local(Vector2(-27,14)),"salida del vestíbulo");await interactuar()
		if not await esperar(func()->bool:return not ciudad.en_cueva(jugador.global_position) and not ui.en_travesia,12):verificar(false,"regreso a la calzada");finalizar();return
		verificar(jugador.global_position.distance_to(cueva.ajustes.retorno_ciudad)<.4,"retorno E seguro a la ciudad")
		await cuadros(20);await caminar(Vector3(30,0,-51.3),"entrada repetida");await interactuar()
		if not await esperar(func()->bool:return ciudad.en_cueva(jugador.global_position) and not ui.en_travesia,12):verificar(false,"segunda entrada");finalizar();return
		await cuadros(25)
		for i in 4:
			var puntos: Array[Vector2]=[Vector2(-22,12),Vector2(-7,6),Vector2(3,5),Vector2(15,8)]
			if not await caminar(local(puntos[i]),"tramo "+str(i+1)):finalizar();return
			camara_cueva("tramo "+str(i+1))
			if i in [1,3]:await foto("%02d_pasaje_%d"%[3+i,i])
		verificar(jugador.is_on_floor(),"apoyo conservado después de recorrer el pasaje")
		if not await caminar(local(Vector2(22,3)),"cámara del encuentro"):finalizar();return
		jugador.camara.rotation.y=deg_to_rad(-30);await cuadros(45);camara_cueva("cámara del encuentro");await foto("07_camara_del_marcado")
	if not await caminar(local(Vector2(26,-1.6)),"aproximación a El Marcado"):finalizar();return
	await cuadros(20);await interactuar();await cuadros(15)
	verificar(ui.dialogo.abierto and ui.dialogo._texto.text==cueva.ajustes.encuentro,"encuentro E abre la frase de El Marcado")
	if not ui.dialogo.abierto:finalizar();return
	await foto("08_dialogo_del_marcado")
	var personaje: Dictionary=jugador.a_diccionario().duplicate(true);personaje.erase("posicion")
	ui.dialogo._terminar_de_escribir();await cuadros(3);ui.dialogo._seguir_dialogo()
	if not await esperar(func()->bool:return ui.combate.visible,15):verificar(false,"combate actual abierto");finalizar();return
	verificar(not ui.combate._usando_legado and ui.combate.motor.has_method("resumen_narrativo"),"combate usa la interfaz actual y perfil de tres rondas")
	verificar(ui.combate.arena.entorno.nombre.contains("Cueva") and ui.combate.arena.entorno.origen.distance_to(cueva.recinto.to_global(cueva.ajustes.centro_combate))<.1,"arena conserva la cámara de la cueva")
	var paredes: Array=ui.combate.arena.entorno.find_children("ParedesRocosas","MeshInstance3D",true,false)
	verificar(paredes.size()==1 and ui.combate.arena.contexto.get_child_count()==3,"paredes e iluminación local conservadas en la arena")
	var propia: Vector3=ui.combate.arena.modelo_propio.position;var enemiga: Vector3=ui.combate.arena.modelo_rival.position
	verificar(propia.x<enemiga.x and propia.z>enemiga.z,"protagonista SO y El Marcado NE")
	var turnos: Array[int]=[];var marcas: Array[int]=[];var derrota_revisada:=false;var inicio:=Time.get_ticks_msec()
	while Time.get_ticks_msec()-inicio<90000:
		if ui.combate.visible:
			var m: MotorDeCombate=ui.combate.motor
			if not ui.combate._ocupado and m.fase==MotorDeCombate.Fase.JUGADOR:
				if not turnos.has(m.jugador.turno):turnos.append(m.jugador.turno);var pie: Vector2=ui.combate.arena.camara.unproject_position(ui.combate.arena.modelo_propio.position);verificar(pie.y<ui.combate._banda_hud.get_global_rect().position.y-8,"pies por encima del HUD en ronda "+str(m.jugador.turno));await foto("%02d_combate_ronda_%d"%[8+m.jugador.turno,m.jugador.turno])
				ui.combate._accion("atacar")
			if m.fase==MotorDeCombate.Fase.DERROTA and not derrota_revisada:
				derrota_revisada=true;verificar(not ui.combate._reintentar.visible and not ui.combate._volver.visible,"derrota narrativa sin botones de reintento o salida")
		elif is_instance_valid(cueva._resplandor):
			var energia: float=cueva._resplandor.light_energy
			if energia>.8 and not marcas.has(1):marcas.append(1);verificar(not ui._panel_experiencia.visible,"barra de EXP oculta durante la salvación");await foto("12_marca_comienza_a_brillar")
			elif energia>4.7 and not marcas.has(2):marcas.append(2);await foto("13_marca_resplandor")
		if ciudad.estado.origen.paso=="posada" and not cueva.ocupado:break
		await process_frame
	verificar(turnos==[1,2,3] and ui.combate.motor.ronda==4,"tres rondas efectivas completas")
	verificar(marcas.size()==2,"resplandor capturado en dos momentos de la salvación")
	verificar(ciudad.estado.origen.paso=="posada" and ciudad.estado.origen.hitos.has_all(["derrota_marcado","salvacion_marca"]),"salvación termina en posada")
	await cuadros(65);await foto("14_despertar_en_la_posada")
	verificar(ciudad.en_habitacion(jugador.global_position) and jugador.is_on_floor() and not ui.en_secuencia and not ui.combate.visible and ui._panel_experiencia.visible,"despertar con apoyo, cámara interior y control recuperado")
	var despues: Dictionary=jugador.a_diccionario();despues.erase("posicion")
	verificar(JSON.parse_string(JSON.stringify(despues))==JSON.parse_string(JSON.stringify(personaje)),"clase, vida previa, EXP y objetos conservados")
	verificar(not ciudad.estado.origen.hitos.has("huida") and not ciudad.estado.origen.hitos.has("completado"),"no adelanta la denuncia ni la huida")
	var archivo: Dictionary=guardado._leer(guardado.ruta)
	verificar(archivo.escenarios[ciudad.scene_file_path].ProgresoDelOrigen.paso=="posada","despertar escrito en archivo real de revisión")
	var antes:=jugador.global_position;Input.action_press("mover_derecha");await cuadros(12);Input.action_release("mover_derecha");await cuadros(15)
	verificar(jugador.global_position.distance_to(antes)>.15,"movimiento de exploración disponible tras salvarse")
	observaciones.append({"rondas":turnos,"perfil":"temporal de revisión","clase":"Guerrero Especialista N1","cierre":"posada","modelos":"protagonista real, El Marcado provisional","duracion_encuentro_ms":Time.get_ticks_msec()-inicio})
	finalizar()
func finalizar() -> void:
	soltar();Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	var f:=FileAccess.open(salida.path_join("resultado.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"capturas":capturas,"observaciones":observaciones,"revision_grafica":true,"principal_modificado":false},"\t"));f.close()
	var escena:=current_scene;current_scene=null;ciudad=null;jugador=null;cueva=null
	if is_instance_valid(escena):escena.queue_free()
	await cuadros(20);load("res://interfaz/menu/niebla_de_opcion.gd")._texturas.clear()
	print("MUESTRA_VISUAL_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
