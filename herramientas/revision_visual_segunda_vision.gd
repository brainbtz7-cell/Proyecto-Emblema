extends "res://herramientas/revision_visual_prologo_ampliado.gd"
## Revisión autorizada del lector real y de su entrada/salida en Kharzun real.
var solo_lector:=false
var capa_lector: CanvasLayer
var regreso_confirmado:=false

func luminosidad_media(imagen: Image,rectangulo: Rect2) -> float:
	var total:=0.0;var muestras:=0
	for y in range(int(rectangulo.position.y),int(rectangulo.end.y),8):
		for x in range(int(rectangulo.position.x),int(rectangulo.end.x),8):
			var c:=imagen.get_pixel(clampi(x,0,imagen.get_width()-1),clampi(y,0,imagen.get_height()-1))
			total+=c.r*.2126+c.g*.7152+c.b*.0722;muestras+=1
	return total/maxi(1,muestras)

func comprobar_cartelas(etiqueta: String) -> void:
	for fila: Dictionary in lector.pagina._dialogos:
		var caja: Panel=fila.caja;var columna: VBoxContainer=caja.get_child(0)
		verificar(caja.is_visible_in_tree() and caja.size.y>=columna.get_combined_minimum_size().y+11,"cartela sin recorte: "+etiqueta+"/"+str(fila.panel))
		verificar(columna.get_child(1).get_theme_font_size("font_size")>=17,"letra legible: "+etiqueta+"/"+str(fila.panel))

func revisar_lector(prefijo: String) -> bool:
	var negro:=await foto(prefijo+"01_negro_inicial")
	verificar(lector.pagina.mostradas==0 and luminosidad_media(negro,Rect2(Vector2.ZERO,Vector2(negro.get_size())))<.001,"entrada visual en negro sin viñetas o divisiones")
	if not await esperar_estado(func()->bool:return lector.pagina.mostradas==1 and not lector.pagina.avanzar.disabled,12):verificar(false,"primera viñeta tras el segundo inicial");return false
	await foto(prefijo+"02_coliseo_atenuado")
	var cantidad: int=lector.pagina.datos.paneles.size()
	for numero in range(2,cantidad+1):
		if numero%2==0:await clic(lector.pagina.avanzar)
		else:await aceptar()
		if numero==3:
			await create_timer(.28).timeout
			verificar(lector.pagina._progresos[2]>0 and lector.pagina._progresos[2]<1,"ojos aparecen progresivamente sin salto")
			await foto(prefijo+"04_presencia_apareciendo")
		if not await esperar_estado(func()->bool:return lector.pagina.mostradas==numero and not lector.pagina.avanzar.disabled,12):verificar(false,"lectura manual del panel "+str(numero));return false
		verificar(lector.pagina.mostradas==numero,"una interacción revela un único panel "+str(numero))
		if numero<cantidad:verificar(lector.pagina.opacidad_borde()==0,"ninguna división anticipada antes del panel "+str(numero))
		if numero==cantidad:
			if not await esperar_estado(func()->bool:return lector.pagina.opacidad_borde()>.95,5):verificar(false,"entramado tras completar la página");return false
		var nombres: Array[String]=["", "", "03_llamado", "05_ojos_rojos", "06_salvacion", "07_pregunta", "08_promesa", "09_pagina_completa"]
		await foto(prefijo+nombres[numero])
	comprobar_cartelas("1280x720")
	var mostradas: int=lector.pagina.mostradas
	await create_timer(1.0).timeout
	verificar(lector.pagina.mostradas==mostradas and lector.fase=="lectura","la página completa espera interacción final")
	for tamano: Vector2i in [Vector2i(1024,768),Vector2i(800,600)]:
		root.size=tamano;await cuadros(18);comprobar_cartelas(str(tamano));await foto(prefijo+"09_pagina_"+str(tamano.x)+"x"+str(tamano.y))
	root.size=Vector2i(1280,720);await cuadros(18)
	return true

func correr() -> void:
	seed(4821);DirAccess.make_dir_recursive_absolute(salida);Engine.max_fps=40
	solo_lector="--solo-lector" in OS.get_cmdline_user_args()
	root.mode=Window.MODE_WINDOWED;root.position=Vector2i(40,40);root.size=Vector2i(1280,720);root.content_scale_size=Vector2i.ZERO
	root.title="Emblema · revisión autorizada de la segunda visión";root.show();root.grab_focus();Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	Sonido.silencio=true;ui=root.get_node("Interfaz");guardado=root.get_node("Guardado")
	guardado.automatico=false;guardado.ruta="user://segunda_vision_visual.json";guardado.reiniciar_progreso()
	guardado.nombre_protagonista="Portavoz";guardado.primera_vision_completada=true;guardado.origen_kharzun=true
	guardado.clase_inicial="Guerrero";guardado.subclase_inicial="especialista"
	if solo_lector:
		ui.establecer_en_menu_principal(true)
		capa_lector=CanvasLayer.new();capa_lector.layer=120;root.add_child(capa_lector)
		lector=load("res://interfaz/narrativa/segunda_vision.gd").new()
		lector.confirmar_cierre=func()->bool:regreso_confirmado=true;return true
		capa_lector.add_child(lector)
		if not await revisar_lector("lector_"):finalizar();return
		await clic(lector.pagina.avanzar);await create_timer(.65).timeout
		verificar(lector.pagina.opacidad_dialogos==0 and lector.pagina.expansion>0,"el regreso se amplía sin cartelas superpuestas")
		await foto("lector_10_regreso_gradual")
		if not await esperar_estado(func()->bool:return lector._terminada,10):verificar(false,"cierre del lector");finalizar();return
		verificar(regreso_confirmado,"confirmación única después del fundido")
		finalizar();return
	var hitos: Dictionary={}
	for h: String in ["veterano_intro","encargo_forja","ayuda_taller","equipo_preparado","duelo_0","duelo_1","arma_forjada"]:hitos[h]=true
	guardado._datos={"escenarios":{"res://mundo/kharzun/kharzun.tscn":{
		"ProgresoDelOrigen":{"version":1,"iniciado":true,"paso":"coliseo","hitos":hitos},
		"Jugador":{"posicion":[64,.05,18],"nivel":1,"progreso":{"nivel":1,"porcentaje":55},"whiskerwolf_reclutado":false}
	}}}
	ui.establecer_en_menu_principal(false)
	if not await cargar_real("res://mundo/kharzun/kharzun.tscn"):verificar(false,"carga de Kharzun real");finalizar();return
	ciudad.continuacion.automatico=false;ciudad.vida_del_distrito.automatico=false;ciudad._segunda_intentada=true
	verificar(ciudad.preparados and ciudad.estado.origen.paso=="coliseo" and not ui.dialogo.abierto,"checkpoint de revisión disponible en el coliseo real")
	verificar(jugador.nivel_de_prueba==1 and jugador.progreso.nivel==1 and is_equal_approx(jugador.progreso.porcentaje,55),"preparación conserva nivel uno antes de la recompensa del coliseo")
	jugador.teletransportar(Vector3(64,.05,18));jugador.camara.rotation.y=deg_to_rad(-90);jugador.camara.centrar();await cuadros(35)
	verificar(ciudad.confirmar_accion("coliseo") and ciudad.confirmar_accion("reconocimiento"),"preparación explícita de los hitos posteriores a la prueba, sin simular otro combate")
	verificar(jugador.progreso.nivel==1 and is_equal_approx(jugador.progreso.porcentaje,80),"la recompensa de la prueba deja nivel uno y 80 EXP antes de Salbruma")
	ciudad._segunda_intentada=false;await cuadros(8)
	verificar(not is_instance_valid(ciudad.segunda_vision),"la visión espera a salir del coliseo")
	await foto("mundo_01_coliseo_antes")
	var limite:=Time.get_ticks_msec()+15000
	while not is_instance_valid(ciudad.segunda_vision) and Time.get_ticks_msec()<limite:
		var diferencia:=Vector3(42,jugador.global_position.y,18)-jugador.global_position
		var direccion:=diferencia.normalized().rotated(Vector3.UP,-jugador.camara.rotation.y)
		Input.action_press("mover_derecha",maxf(0,direccion.x));Input.action_press("mover_izquierda",maxf(0,-direccion.x));Input.action_press("mover_atras",maxf(0,direccion.z));Input.action_press("mover_adelante",maxf(0,-direccion.z))
		await physics_frame
	for accion: String in ["mover_derecha","mover_izquierda","mover_atras","mover_adelante"]:Input.action_release(accion)
	if not is_instance_valid(ciudad.segunda_vision):verificar(false,"salir físicamente del coliseo abre la visión");finalizar();return
	lector=ciudad.segunda_vision
	verificar(ui.en_secuencia and ciudad.estado.origen.paso=="segunda_vision","visión real bloquea movimiento sin adelantar Antico")
	var posicion:=jugador.global_position;var experiencia: Dictionary=jugador.progreso.a_diccionario();var vida: int=jugador.pv_actuales
	if not await revisar_lector("mundo_"):finalizar();return
	await clic(lector.pagina.avanzar);await create_timer(.65).timeout
	verificar(lector.pagina.opacidad_dialogos==0 and lector.pagina.expansion>0,"el regreso se amplía sin cartelas superpuestas")
	await foto("mundo_10_regreso_gradual")
	if not await esperar_estado(func()->bool:return not is_instance_valid(ciudad.segunda_vision) and not ui.en_secuencia,12):verificar(false,"regreso al mundo real");finalizar();return
	lector=null;await cuadros(35)
	verificar(ciudad.estado.origen.paso=="mision_antico" and ciudad.encuentro_antico.puesto.visible,"el consejero se habilita al terminar la visión")
	verificar(jugador.global_position.distance_to(posicion)<.6 and jugador.progreso.a_diccionario()==experiencia and jugador.pv_actuales==vida,"regreso conserva posición, experiencia y vida")
	var archivo: Dictionary=guardado._leer(guardado.ruta)
	verificar(archivo.escenarios[ciudad.scene_file_path].ProgresoDelOrigen.paso=="mision_antico","confirmación escrita en el guardado temporal real")
	await foto("mundo_11_coliseo_tras_vision")
	# Posicionamiento para revisar el encuadre del NPC; la interacción se realiza con E.
	jugador.teletransportar(ciudad.encuentro_antico.puesto.global_position+Vector3(0,.05,1.8))
	jugador.camara.rotation.y=0;jugador.camara.brazo.rotation.x=deg_to_rad(-22);jugador.camara.centrar();await cuadros(35)
	await interactuar()
	if not await esperar_estado(func()->bool:return ui.dialogo.abierto,8):verificar(false,"conversación posterior con Antico");finalizar();return
	ui.dialogo._terminar_de_escribir();await cuadros(8);await foto("mundo_12_antico_disponible")
	verificar(ui.dialogo._texto.text==ciudad.ajustes_antico.reconocimiento[0] and not guardado.voz_reconocida,"Antico conserva su presentación y el misterio de la Voz")
	finalizar()

func finalizar() -> void:
	for accion: String in ["mover_derecha","mover_izquierda","mover_adelante","mover_atras","correr"]:Input.action_release(accion)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	var archivo:=FileAccess.open(salida.path_join("resultado.json"),FileAccess.WRITE)
	archivo.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"capturas":capturas,"solo_lector":solo_lector,"revision_grafica":true,"checkpoint_preparado":not solo_lector,"perfil_temporal":OS.get_environment("APPDATA")},"\t"));archivo.close()
	if is_instance_valid(capa_lector):capa_lector.queue_free()
	var anterior:=current_scene;current_scene=null;ciudad=null;jugador=null;lector=null;vision_actual=null
	if is_instance_valid(anterior):anterior.queue_free()
	await cuadros(40);load("res://interfaz/menu/niebla_de_opcion.gd")._texturas.clear()
	print("SEGUNDA_VISION_VISUAL_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
