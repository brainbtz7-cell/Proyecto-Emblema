extends "res://herramientas/revision_visual_latigo_adaptado.gd"
## Usa la ciudad, la apertura de duelo y el HUD reales. Solo el checkpoint y los dados son preparados.
func correr() -> void:
	DirAccess.make_dir_recursive_absolute(salida);DirAccess.make_dir_recursive_absolute(salida.path_join("frames"));Engine.max_fps=40
	root.mode=Window.MODE_WINDOWED;root.size=Vector2i(1280,720);root.position=Vector2i(30,30);root.content_scale_size=Vector2i.ZERO;root.title="Emblema · Domador en el coliseo, revisión autorizada";root.show();root.grab_focus()
	Sonido.silencio=true;ui=root.get_node("Interfaz");var guardado:=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://latigo_coliseo.json";guardado.reiniciar_progreso();guardado.clase_inicial="Explorador";guardado.subclase_inicial="domador";guardado.nombre_protagonista="Portavoz";guardado.primera_vision_completada=true;guardado.origen_kharzun=true
	change_scene_to_file("res://mundo/kharzun/kharzun.tscn");await scene_changed;ciudad=current_scene;jugador=ciudad.jugador;ciudad.continuacion.automatico=false;ciudad.vida_del_distrito.automatico=false;ui.establecer_en_menu_principal(false);await cuadros(70)
	for accion: String in ["veterano_intro","encargo_forja","ayuda_taller","equipo_preparado"]:verificar(ciudad.confirmar_accion(accion),"checkpoint de preparación: "+accion)
	jugador.teletransportar(Vector3(-4,.05,17));await cuadros(15)
	verificar(ciudad.abrir_duelo(0),"abre primer aspirante en el motor y HUD principales")
	var combate: Control=ui.combate;combate.motor.tirar=func(caras: int)->int:return 20 if caras==20 else caras
	if not await esperar(func()->bool:return combate.visible and not combate._ocupado and combate.motor.fase==MotorDeCombate.Fase.JUGADOR,15):verificar(false,"turno de jugador disponible");terminar_real();return
	figura=combate.arena.modelo_propio as FiguraPortavozMeshy;arma=combate.arena.arma_propia;rival=combate.arena.modelo_rival
	await cuadros(20);tomar_medidas=true;await foto("01_guardia_hud_real")
	var margen_hud:=true
	for lado: String in ["Derecho","Izquierdo"]:
		var pie:=figura.esqueleto.to_global(figura.esqueleto.get_bone_global_pose(figura._huesos["Pie"+lado]).origin)
		margen_hud=margen_hud and combate.arena.camara.unproject_position(pie).y<root.size.y*.67
	verificar(margen_hud,"guardia completa por encima de la franja inferior del HUD")
	verificar(figura._guardia_latigo and figura._clip==&"Latigo_guardia","HUD principal usa la guardia adaptada")
	verificar(combate.motor.jugador.datos.level==1 and not is_instance_valid(combate.arena.companero_domador),"prólogo N1 sigue sin Acoso o compañero adelantado")
	combate._accion("atacar")
	var fotos:=0;var inicio:=Time.get_ticks_msec();var ultimo:=0
	while combate.visible and combate._ocupado and Time.get_ticks_msec()-inicio<16000:
		await RenderingServer.frame_post_draw
		if not is_instance_valid(figura):break
		medir()
		var fase: float=figura.animador.current_animation_position/maxf(.01,figura.animador.current_animation_length)
		if figura._clip_forzado==&"Latigo_corte" and fotos<3 and fase>=[.18,.57,.87][fotos]:
			var nombre: String=["02_carga_hud.png","03_contacto_hud.png","04_remate_hud.png"][fotos]
			verificar(root.get_texture().get_image().save_png(salida.path_join(nombre))==OK,"captura "+nombre);capturas.append(nombre);fotos+=1
		if Time.get_ticks_msec()-ultimo>=100:root.get_texture().get_image().save_jpg(salida.path_join("frames/%05d.jpg"%cuadros_video),.88);cuadros_video+=1;ultimo=Time.get_ticks_msec()
	verificar(fotos==3,"tres fases del corte lateral en la pelea real")
	verificar(combate.visible and not combate._ocupado and figura._clip==&"Latigo_guardia","recupera guardia y controles tras el turno real")
	await foto("05_guardia_tras_turno")
	verificar(minimo_cuerpo>=-.002 and fallos_agarre==0,"correa y mango conservan separación en el duelo real")
	tomar_medidas=false
	var limite:=Time.get_ticks_msec()+45000
	while combate.visible and Time.get_ticks_msec()<limite:
		if not combate._ocupado and combate.motor.fase==MotorDeCombate.Fase.JUGADOR:combate._accion("atacar")
		await process_frame
	await cuadros(12)
	verificar(not combate.visible and ciudad.estado.origen.hitos.has("duelo_0"),"victoria normal vuelve a Kharzun y confirma el primer duelo")
	await cuadros(15);await foto("06_regreso_a_exploracion")
	verificar(not combate.visible and not jugador._arma_visible.en_manos and not jugador.modelo._guardia_latigo,"exploración mantiene armas ocultas y marcha normal")
	terminar_real()
func terminar_real() -> void:
	tomar_medidas=false
	var archivo:=FileAccess.open(salida.path_join("resultado.json"),FileAccess.WRITE);archivo.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"capturas":capturas,"frames":cuadros_video,"minimo_torso":minimo_cuerpo,"errores_agarre":fallos_agarre,"revision_grafica":true,"checkpoint_preparado":true,"dados_controlados":true},"\t"));archivo.close()
	var escena:=current_scene;current_scene=null;ciudad=null;jugador=null;figura=null;arma=null;rival=null
	if is_instance_valid(escena):escena.queue_free()
	await cuadros(20);load("res://interfaz/menu/niebla_de_opcion.gd")._texturas.clear();Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	print("LATIGO_COLISEO_VISUAL_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
