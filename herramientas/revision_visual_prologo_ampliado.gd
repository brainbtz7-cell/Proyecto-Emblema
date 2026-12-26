extends "res://herramientas/revision_visual_apertura_v3.gd"
## Revisión gráfica autorizada: escenas, figuras y controles reales; perfil temporal.
var guardado: Node
var lector: Control
var solo_rescate:=false
var presentacion:=false
func _initialize() -> void:
	salida="C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/PrologoAmpliado/visual_v1"
	for argumento: String in OS.get_cmdline_user_args():
		if argumento.begins_with("--salida="):salida=argumento.trim_prefix("--salida=")
		solo_rescate=solo_rescate or argumento=="--solo-rescate"
		presentacion=presentacion or argumento=="--presentacion"
	super._initialize()
func esperar_estado(condicion: Callable,segundos:=20.0) -> bool:
	var inicio:=Time.get_ticks_msec()
	while not condicion.call():
		if is_instance_valid(lector) and not root.has_focus():lector.avanzar_tiempo(minf(.1,root.get_process_delta_time()))
		if (Time.get_ticks_msec()-inicio)/1000.0>segundos:return false
		await process_frame
	return true
func poner(p: Vector3,giro:=0.0,angulo:=-25.0) -> void:
	jugador.teletransportar(p);jugador.camara.rotation.y=deg_to_rad(giro);jugador.camara.brazo.rotation.x=deg_to_rad(angulo);jugador.camara.centrar();await cuadros(35)
func siguiente() -> void:
	ui.dialogo._terminar_de_escribir();await cuadros(2);ui.dialogo._seguir_dialogo();await cuadros(5)
func elegir(indice:=0) -> bool:
	ui.dialogo._terminar_de_escribir();await cuadros(3)
	if not ui.dialogo._opciones.visible or ui.dialogo._opciones.get_child_count()<=indice:verificar(false,"opciones del diálogo disponibles");return false
	ui.dialogo._opciones.get_child(indice).pressed.emit();await cuadros(8);return true
func terminar_dialogo(condicion: Callable,maximo:=24) -> bool:
	for i in maximo:
		if condicion.call():return true
		if ui.dialogo.abierto:await siguiente()
		else:await cuadros(8)
	return condicion.call()
func cargar_real(ruta: String) -> bool:
	var carga: RefCounted=load("res://interfaz/menu/preparacion_de_escena.gd").new(ruta);carga.iniciar()
	if not await esperar_estado(func()->bool:return carga.estado()!=ResourceLoader.THREAD_LOAD_IN_PROGRESS,180):return false
	var escena: PackedScene=carga.recoger()
	if escena==null:return false
	change_scene_to_packed(escena);await scene_changed;ciudad=current_scene;jugador=ciudad.get_node("Jugador");carga=null;escena=null;await cuadros(80);return true
func contraste_del_mundo(imagen: Image) -> float:
	var minimo:=1.0;var maximo:=0.0
	for y in range(200,490,24):
		for x in range(370,960,24):
			var color:=imagen.get_pixel(x,y);var luz:=color.r*.2126+color.g*.7152+color.b*.0722;minimo=minf(minimo,luz);maximo=maxf(maximo,luz)
	return maximo-minimo
func seguir_veterano() -> bool:
	for objetivo: Vector3 in [Vector3(-58,0,16),Vector3(-58,0,41),Vector3(-49,0,42)]:
		var comienzo:=Time.get_ticks_msec()
		while ciudad.duelos[2].position.distance_to(objetivo)>1 and Time.get_ticks_msec()-comienzo<22000:
			var v: Node3D=ciudad.duelos[2];var diferencia:=v.global_position-jugador.global_position;diferencia.y=0
			var direccion:=diferencia.normalized().rotated(Vector3.UP,-jugador.camara.rotation.y) if diferencia.length()>2.0 else Vector3.ZERO
			for accion: String in ["mover_derecha","mover_izquierda","mover_atras","mover_adelante"]:Input.action_release(accion)
			Input.action_press("mover_derecha",maxf(0,direccion.x));Input.action_press("mover_izquierda",maxf(0,-direccion.x));Input.action_press("mover_atras",maxf(0,direccion.z));Input.action_press("mover_adelante",maxf(0,-direccion.z));await physics_frame
		for accion: String in ["mover_derecha","mover_izquierda","mover_atras","mover_adelante"]:Input.action_release(accion)
		var cerca: bool=ciudad.duelos[2].position.distance_to(objetivo)<1.2;verificar(cerca,"Veterano recorre su ruta con el jugador cerca: "+str(objetivo))
		if not cerca:return false
	return true
func cuerpo_visible(nodo: Node3D,altura: float,etiqueta: String) -> void:
	var lente: Camera3D=jugador.camara.get_node("Brazo/Lente");var cabeza:=nodo.global_position+Vector3.UP*altura
	var punto:=lente.unproject_position(cabeza)
	verificar(not lente.is_position_behind(cabeza) and root.get_visible_rect().has_point(punto),"figura dentro del encuadre: "+etiqueta)
func leer(numero: int,prefijo: String) -> bool:
	for i in numero:
		if i>0:await clic(lector.pagina.avanzar)
		if not await esperar_estado(func()->bool:return lector.pagina.mostradas==i+1 and not lector.pagina.avanzar.disabled,12):verificar(false,"lectura manual "+prefijo+str(i+1));return false
		if i==numero-1:await esperar_estado(func()->bool:return lector.pagina.opacidad_borde()>.95,6)
		verificar(lector.pagina.opacidad_borde()==0 if i<numero-1 else lector.pagina.opacidad_borde()>.95,"borde tras la última viñeta: "+prefijo+str(i+1))
		await foto(prefijo+str(i+1))
	return true
func resolver_batalla(nombre: String) -> bool:
	if not await esperar_estado(func()->bool:return ui.combate.visible,15):verificar(false,"abre combate "+nombre);return false
	ui.combate.motor.tirar=func(caras: int)->int:return 12 if caras==20 else maxi(1,ceili(caras*.5))
	await cuadros(30);verificar(not is_instance_valid(ui.combate.arena.companero_domador),"sin ataque/figura de compañero antes del rescate: "+nombre);await foto(nombre+"_arena")
	var inicio:=Time.get_ticks_msec();var muestra:=false
	while ui.combate.visible and Time.get_ticks_msec()-inicio<120000:
		if not ui.combate._ocupado and ui.combate.motor.fase==MotorDeCombate.Fase.JUGADOR:
			ui.combate._accion("atacar")
			if not muestra:await cuadros(10);await foto(nombre+"_movimiento");muestra=true
		await process_frame
	verificar(not ui.combate.visible,"combate cierra automáticamente: "+nombre)
	await cuadros(12);return not ui.combate.visible
func prueba(indice: int) -> bool:
	await create_timer(.35).timeout;ciudad.duelos[indice].zona.usado.emit(jugador);await cuadros(8)
	if not await elegir():return false
	if not await resolver_batalla("07_prueba_"+str(indice+1)):return false
	var ok: bool=ciudad.estado.origen.paso=="segunda_vision" if indice==2 else ciudad.estado.origen.hitos.has("duelo_"+str(indice))
	verificar(ok,"victoria confirma hito "+str(indice));return ok
func correr() -> void:
	seed(4821);DirAccess.make_dir_recursive_absolute(salida);Engine.max_fps=40
	root.mode=Window.MODE_WINDOWED;root.position=Vector2i(40,40);root.size=Vector2i(1280,720);root.content_scale_size=Vector2i.ZERO;root.title="Emblema · revisión visual autorizada del prólogo ampliado";root.show();root.grab_focus()
	Sonido.silencio=true;ui=root.get_node("Interfaz");guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://prologo_visual.json";guardado.reiniciar_progreso();guardado.nombre_protagonista="Portavoz";guardado.clase_inicial="Explorador";guardado.subclase_inicial="domador";guardado.primera_vision_completada=true;guardado.origen_kharzun=true
	ui.establecer_en_menu_principal(false)
	if solo_rescate:
		var estilo: RefCounted=CatalogoDeClases.crear("Explorador","domador")
		guardado.origen_kharzun=false;guardado._datos={"escenarios":{"res://mundo/salbruma/salbruma.tscn":{"Jugador":{"nivel":2,"progreso":{"nivel":2,"porcentaje":0},"equipo_guerrero":estilo.a_diccionario(),"whiskerwolf_reclutado":false,"pv":23}}}}
		if not await cargar_real("res://mundo/salbruma/salbruma.tscn"):verificar(false,"carga de Salbruma");finalizar();return
		await rescatar();finalizar();return
	if not await cargar_real("res://mundo/kharzun/kharzun.tscn"):verificar(false,"capital real disponible");finalizar();return
	if presentacion:await revisar_presentacion();finalizar();return
	verificar(jugador.nivel_de_prueba==1 and ciudad.preparados,"capital y Domador reales en nivel 1")
	if not await esperar_estado(func()->bool:return ui.dialogo.abierto and ciudad.continuacion.dialogo_actual=="intro",15):verificar(false,"presentación del Veterano");finalizar();return
	ui.dialogo._terminar_de_escribir();cuerpo_visible(ciudad.duelos[2],1.8,"Veterano al despertar");await foto("01_despertar_con_veterano")
	if not await terminar_dialogo(func()->bool:return not ciudad.continuacion.ocupado):verificar(false,"cierre de intro");finalizar();return
	await poner(Vector3(0,-49.95,2.6));if not await caminar(Vector3(0,-50,4.3),"puerta de habitación"):finalizar();return
	await interactuar()
	if not await esperar_estado(func()->bool:return not ciudad.en_habitacion(jugador.global_position) and not ui.en_travesia):verificar(false,"salida a Kharzun");finalizar();return
	await poner(Vector3(-72,.05,14.8),180)
	ciudad.duelos[2].zona.usado.emit(jugador);await cuadros(10);ui.dialogo._terminar_de_escribir();await foto("02_motivacion_del_portavoz");if not await elegir():finalizar();return
	await siguiente();await cuadros(8)
	await poner(Vector3(-72,.05,18.5),0,-25)
	if not await seguir_veterano():finalizar();return
	await poner(Vector3(-49,.05,44.5),0,-25);cuerpo_visible(ciudad.duelos[2],1.8,"Veterano junto al taller");await foto("03_veterano_y_trabajador")
	await poner(Vector3(-49,.05,42),180,-25);await cuadros(60)
	var imagen_camara:=await foto("03b_camara_fachada");verificar(contraste_del_mundo(imagen_camara)>.04,"fachada no ocupa toda la imagen de la cámara")
	observaciones.append({"camara_fachada":str(jugador.camara.get_node("Brazo/Lente").global_position),"brazo":jugador.camara.brazo.get_hit_length(),"contraste":contraste_del_mundo(imagen_camara)})
	await poner(Vector3(-45,.05,41));await interactuar()
	if not await esperar_estado(func()->bool:return ciudad.en_camara_seca(jugador.global_position) and not ui.en_travesia):verificar(false,"entrada en forja");finalizar();return
	await poner(Vector3(2.8,-99.95,-1.2));ciudad.forjador.zona.usado.emit(jugador);await cuadros(8);ui.dialogo._terminar_de_escribir();await foto("04_forjador_prepara_el_dia");await terminar_dialogo(func()->bool:return not ciudad.vida_del_distrito.ocupado)
	verificar(ciudad.estado.origen.hitos.has("encargo_forja") and not ciudad.estado.puede_duelo(0),"banco requerido antes de las pruebas")
	await poner(Vector3(0,-99.95,4.3));await interactuar();await esperar_estado(func()->bool:return not ciudad.en_camara_seca(jugador.global_position) and not ui.en_travesia)
	await poner(Vector3(-51,.05,43),0);ciudad.vida_del_distrito.caja.get_node("Interactuable").usado.emit(jugador);await cuadros(10);ui.dialogo._terminar_de_escribir();await foto("05_ayuda_al_trabajador");await terminar_dialogo(func()->bool:return not ciudad.vida_del_distrito.ocupado)
	verificar(ciudad.estado.origen.hitos.has("ayuda_taller"),"ayuda confirmada")
	await poner(Vector3(-45,.05,41));await interactuar();await esperar_estado(func()->bool:return ciudad.en_camara_seca(jugador.global_position) and not ui.en_travesia)
	await poner(Vector3(-2.5,-99.95,1),0,-30);cuerpo_visible(ciudad.vida_del_distrito.banco,.8,"banco y arma");await foto("06_banco_equipo_real")
	ciudad.vida_del_distrito.banco.get_node("Interactuable").usado.emit(jugador);await terminar_dialogo(func()->bool:return not ciudad.vida_del_distrito.ocupado)
	verificar(ciudad.estado.origen.hitos.has("equipo_preparado") and jugador.progreso.porcentaje==10,"preparación real entrega EXP única")
	await poner(Vector3(0,-99.95,4.3));await interactuar();await esperar_estado(func()->bool:return not ciudad.en_camara_seca(jugador.global_position) and not ui.en_travesia)
	for i in 2:
		await poner(Vector3(-4 if i==0 else 13,.05,15));if not await prueba(i):finalizar();return
	await poner(Vector3(-45,.05,41));await interactuar();await esperar_estado(func()->bool:return ciudad.en_camara_seca(jugador.global_position) and not ui.en_travesia)
	await poner(Vector3(2.8,-99.95,-1.2));ciudad.forjador.zona.usado.emit(jugador);await terminar_dialogo(func()->bool:return not ciudad.vida_del_distrito.ocupado)
	verificar(ciudad.estado.puede_duelo(2),"confección habilita prueba final")
	ciudad._segunda_intentada=true
	await poner(Vector3(62.5,.05,18),-90);if not await prueba(2):finalizar();return
	if not await esperar_estado(func()->bool:return ui.dialogo.abierto and ciudad.vida_del_distrito.ocupado):verificar(false,"reconocimiento del Veterano");finalizar();return
	ui.dialogo._terminar_de_escribir();await foto("08_reconocimiento_en_coliseo");await terminar_dialogo(func()->bool:return not ciudad.vida_del_distrito.ocupado)
	verificar(ciudad.estado.origen.hitos.has("reconocimiento") and jugador.progreso.porcentaje==80 and jugador.nivel_de_prueba==1,"pausa y 80 EXP antes de partir")
	await poner(Vector3(42,.05,24),0);ciudad.vida_del_distrito.vecino.zona.usado.emit(jugador);await cuadros(10);ui.dialogo._terminar_de_escribir();await foto("09_vecino_reacciona_a_prueba");await terminar_dialogo(func()->bool:return not ciudad.vida_del_distrito.ocupado)
	# Los guiones de segunda visión y Antico no cambian aquí: se prepara explícitamente su final.
	for accion: String in ["segunda_vision","marca_reconocida","encargo_antico"]:verificar(ciudad.confirmar_accion(accion),"preparación del punto de revisión: "+accion)
	await poner(Vector3(30,.05,-50.4),0);await interactuar();await cuadros(10)
	if not ui.dialogo.abierto:verificar(false,"advertencia por E en acceso");finalizar();return
	ui.dialogo._terminar_de_escribir();await foto("10_advertencia_viaje");if not await elegir(1):finalizar();return
	verificar(not ciudad.estado.origen.hitos.has("viaje_cueva"),"cancelar permite seguir en Kharzun")
	await create_timer(.4).timeout;await interactuar();await cuadros(10);if not await elegir(0):finalizar();return
	if not await esperar_estado(func()->bool:return is_instance_valid(ciudad.cueva.viaje_narrado.lector)):verificar(false,"viaje abre la página");finalizar();return
	lector=ciudad.cueva.viaje_narrado.lector
	if not await leer(5,"11_viaje_"):finalizar();return
	root.size=Vector2i(1024,768);await cuadros(25);await foto("12_viaje_4_3");root.size=Vector2i(1280,720);await cuadros(20)
	await clic(lector.pagina.avanzar)
	if not await esperar_estado(func()->bool:return ciudad.estado.origen.hitos.has("llegada_cueva") and not ui.en_secuencia):verificar(false,"viñetas terminan en vestíbulo");finalizar();return
	lector=null;await cuadros(60);verificar(ciudad.en_cueva(jugador.global_position) and jugador.is_on_floor(),"llegada real al vestíbulo con apoyo");await foto("13_vestibulo_tras_viaje")
	# Recorrido ya construido: posicionamiento para revisar el encuentro y la salvación.
	await poner(ciudad.cueva.recinto.to_global(Vector3(25,.05,-1.5)),-30)
	ciudad.cueva.zona.usado.emit(jugador);await cuadros(10);ui.dialogo._terminar_de_escribir();await foto("14_desconocido_en_cueva")
	if not await terminar_dialogo(func()->bool:return ui.combate.visible,8):verificar(false,"encuentro tras diálogo");finalizar();return
	if not await resolver_batalla("15_marcado"):finalizar();return
	if not await esperar_estado(func()->bool:return ciudad.estado.origen.paso=="posada" and ui.dialogo.abierto,20):verificar(false,"salvación y aviso en posada");finalizar();return
	ui.dialogo._terminar_de_escribir();await foto("16_veterano_tras_salvacion")
	if not await terminar_dialogo(func()->bool:return is_instance_valid(ciudad.continuacion.lector),22):verificar(false,"aviso lleva a denuncia");finalizar();return
	lector=ciudad.continuacion.lector;if not await leer(4,"17_denuncia_"):finalizar();return
	await clic(lector.pagina.avanzar);await esperar_estado(func()->bool:return lector.indice_pagina==1 and lector.pagina.tipo=="huida")
	if not await leer(4,"18_huida_"):finalizar();return
	await clic(lector.pagina.avanzar)
	if not await esperar_estado(func()->bool:return is_instance_valid(current_scene) and current_scene.scene_file_path=="res://mundo/salbruma/salbruma.tscn",180):verificar(false,"llegada a Salbruma real");finalizar();return
	lector=null;ciudad=current_scene;jugador=ciudad.get_node("Jugador");await cuadros(100)
	verificar(jugador.nivel_de_prueba==2 and not guardado.origen_kharzun,"llegada real en nivel 2 con cierre guardado")
	await rescatar();finalizar()
func revisar_presentacion() -> void:
	ciudad.continuacion.automatico=false
	if ui.dialogo.abierto:await terminar_dialogo(func()->bool:return not ciudad.continuacion.ocupado)
	ciudad._segunda_intentada=true;ciudad.vida_del_distrito.automatico=false
	await poner(Vector3(-49,.05,42),180,-25);await cuadros(100)
	var lente: Camera3D=jugador.camara.get_node("Brazo/Lente")
	observaciones.append({"camara_forja":str(lente.global_position),"brazo":jugador.camara.brazo.get_hit_length(),"giro":jugador.camara.rotation.y})
	verificar(jugador.camara.brazo.get_hit_length()>2.2,"cámara recupera espacio ante la fachada");cuerpo_visible(jugador,1.1,"protagonista junto a la forja");await foto("25_camara_fachada_corregida")
	await poner(Vector3(-72,.05,14.4),140,-25);ciudad.duelos[2].zona.usado.emit(jugador);await cuadros(12);ui.dialogo._terminar_de_escribir()
	verificar(not ciudad.duelos[2].rotulo.visible,"rótulo del interlocutor oculto durante diálogo");await foto("26_motivacion_y_rotulos_corregidos")
	if not await elegir():return
	await siguiente()
	# Seguimos al mentor a distancia real, sin exigir que alcance a un jugador que corre delante.
	await poner(Vector3(-72,.05,18.5),0,-25)
	for objetivo: Vector3 in [Vector3(-58,0,16),Vector3(-58,0,41),Vector3(-49,0,42)]:
		var comienzo:=Time.get_ticks_msec()
		while ciudad.duelos[2].position.distance_to(objetivo)>1 and Time.get_ticks_msec()-comienzo<22000:
			var v: Node3D=ciudad.duelos[2];var diferencia:=v.global_position-jugador.global_position;diferencia.y=0
			var direccion:=diferencia.normalized().rotated(Vector3.UP,-jugador.camara.rotation.y) if diferencia.length()>2.0 else Vector3.ZERO
			for accion: String in ["mover_derecha","mover_izquierda","mover_atras","mover_adelante"]:Input.action_release(accion)
			Input.action_press("mover_derecha",maxf(0,direccion.x));Input.action_press("mover_izquierda",maxf(0,-direccion.x));Input.action_press("mover_atras",maxf(0,direccion.z));Input.action_press("mover_adelante",maxf(0,-direccion.z));await physics_frame
		for accion: String in ["mover_derecha","mover_izquierda","mover_atras","mover_adelante"]:Input.action_release(accion)
		verificar(ciudad.duelos[2].position.distance_to(objetivo)<1.2,"Veterano recorre su ruta con el jugador cerca: "+str(objetivo))
	await poner(Vector3(-49,.05,44.5),0,-25);await foto("27_veterano_llega_al_taller")
	await poner(Vector3(-2.5,-99.95,1),0,-35);await cuadros(30)
	var banco: Node3D=ciudad.vida_del_distrito.banco
	observaciones.append({"equipo_banco":str(banco.get_node("EquipoDePractica").transform)})
	await foto("28_equipo_y_cuerda_en_banco")
	for accion: String in ["encargo_forja","ayuda_taller","equipo_preparado","duelo_0","duelo_1","forjar","coliseo","reconocimiento","segunda_vision","marca_reconocida","encargo_antico"]:ciudad.confirmar_accion(accion)
	await poner(Vector3(30,.05,-50.4));await create_timer(.4).timeout;await interactuar();await cuadros(10);if not await elegir():return
	if not await esperar_estado(func()->bool:return is_instance_valid(ciudad.cueva.viaje_narrado.lector)):verificar(false,"viaje corregido disponible");return
	lector=ciudad.cueva.viaje_narrado.lector;if not await leer(5,"29_viaje_corregido_"):return
	root.size=Vector2i(1024,768);await cuadros(25);await foto("30_viaje_corregido_4_3");root.size=Vector2i(1280,720);await cuadros(15)
	await clic(lector.pagina.avanzar);await esperar_estado(func()->bool:return not ui.en_secuencia);lector=null
	verificar(ciudad.estado.origen.hitos.has("llegada_cueva"),"viaje corregido conserva llegada y guardado")
func rescatar() -> void:
	await foto("19_llegada_domador_sin_companero")
	var rescate: Node3D=ciudad.get_node("RescateWhiskerwolf")
	if not await esperar_estado(func()->bool:return is_instance_valid(rescate.enemigo),35):verificar(false,"evento de rescate aparece");return
	verificar(not jugador.whiskerwolf_reclutado and not is_instance_valid(jugador.acompanante_domador),"todavía no hay seguidor duplicado")
	await poner(rescate.enemigo.global_position+Vector3(-4,.1,4),-45,-22);await cuadros(35)
	cuerpo_visible(rescate.enemigo,1.0,"Desgarracarnes");cuerpo_visible(rescate.companero,.7,"Whiskerwolf acorralado");await foto("20_encuentro_rescate")
	observaciones.append({"enemigo":str(rescate.enemigo.position),"animal":str(rescate.companero.position),"suelo_protagonista":str(jugador.global_position)})
	await poner(rescate.enemigo.global_position+Vector3(-1.5,.2,0),-90,-25);rescate.enemigo.get_node("Interactuable").usado.emit(jugador);await cuadros(10)
	if not await elegir(0):return
	if not await resolver_batalla("21_rescate"):return
	verificar(rescate.fase=="vencido" and not rescate.enemigo.visible,"derrotado no reaparece en evento único")
	await poner(rescate.companero.global_position+Vector3(-1.3,.1,1.2),-40,-25);rescate.companero.get_node("Interactuable").usado.emit(jugador);await cuadros(10);ui.dialogo._terminar_de_escribir()
	var lente: Camera3D=jugador.camara.get_node("Brazo/Lente")
	var consulta:=PhysicsRayQueryParameters3D.create(lente.global_position,rescate.companero.global_position+Vector3.UP*.5,131)
	var obstruccion:=ciudad.get_world_3d().direct_space_state.intersect_ray(consulta)
	verificar(obstruccion.is_empty(),"animal visible sin protagonista o árbol entre él y la cámara")
	await foto("22_calmar_al_whiskerwolf")
	await terminar_dialogo(func()->bool:return not rescate.ocupado,5);await cuadros(50)
	verificar(jugador.whiskerwolf_reclutado and is_instance_valid(jugador.acompanante_domador) and rescate.fase=="rescatado","rescate incorpora acompañante físico")
	verificar(not rescate.companero.visible and not rescate.enemigo.visible,"sin copias estáticas al reclutar")
	var datos: Dictionary=load("res://nucleo/combate/reglas_especialista.tres").leer();jugador.configurar_duelo(datos)
	verificar(not datos.player.vinculo_persecucion and not jugador.estilo_de_pelea.cacerias.vinculo,"cacería de Uscita conserva ataque coordinado bloqueado")
	await poner(Vector3(-28,jugador.global_position.y+.1,35),0,-22);await cuadros(70);await foto("23_companero_en_reposo")
	if await caminar(Vector3(-17,0,31),"paseo tras rescate"):
		await cuadros(65);await foto("24_companero_tras_caminar")
	var archivo: Dictionary=guardado._leer(guardado.ruta)
	verificar(archivo.escenarios[ciudad.scene_file_path].Jugador.whiskerwolf_reclutado and archivo.escenarios[ciudad.scene_file_path].RescateWhiskerwolf.fase=="rescatado","reclutamiento real guardado")
func finalizar() -> void:
	for accion: String in ["mover_derecha","mover_izquierda","mover_adelante","mover_atras","correr"]:Input.action_release(accion)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	var archivo:=FileAccess.open(salida.path_join("resultado.json"),FileAccess.WRITE)
	archivo.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"capturas":capturas,"observaciones":observaciones,"revision_grafica":true,"dados_controlados":"12 en d20 y mitad superior en daño, sólo para revisar presentación","segunda_vision_y_antico":"se preparó su final, no se revisó ese guion sin cambios","perfil_temporal":OS.get_environment("APPDATA")},"	"));archivo.close()
	var anterior:=current_scene;current_scene=null;ciudad=null;jugador=null;lector=null;vision_actual=null
	if is_instance_valid(anterior):anterior.queue_free()
	await cuadros(40);load("res://interfaz/menu/niebla_de_opcion.gd")._texturas.clear()
	print("PROLOGO_AMPLIADO_VISUAL_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
