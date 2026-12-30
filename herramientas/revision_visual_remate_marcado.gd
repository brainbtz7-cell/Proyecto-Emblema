extends "res://herramientas/revision_visual_apertura_v3.gd"

var cueva: Node
var tomas_remate: Array[Image]=[]
var instantes: Array[int]=[]
var distancias: Array[float]=[]

func _initialize() -> void:
	for argumento: String in OS.get_cmdline_user_args():
		if argumento.begins_with("--salida="):salida=argumento.trim_prefix("--salida=")
	super._initialize()

func correr() -> void:
	DirAccess.make_dir_recursive_absolute(salida)
	Engine.max_fps=60
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1280,720)
	root.position=Vector2i(30,35)
	root.content_scale_size=Vector2i.ZERO
	root.title="Emblema · revisión de El Marcado y la salvación"
	root.show()
	root.grab_focus()
	Sonido.silencio=true
	ui=root.get_node("Interfaz")
	var guardado:=root.get_node("Guardado")
	guardado.automatico=false
	guardado.ruta="user://revision_remate.json"
	guardado.reiniciar_progreso()
	guardado.nombre_protagonista="Emi"
	guardado.primera_vision_completada=true
	guardado.origen_kharzun=true
	guardado.clase_inicial="Guerrero"
	guardado.subclase_inicial="especialista"
	var hitos: Dictionary={}
	for hito: String in ["veterano_intro","encargo_forja","ayuda_taller","equipo_preparado","duelo_0","duelo_1","arma_forjada","coliseo","reconocimiento","segunda_vision","marca_reconocida","encargo_antico","viaje_cueva","llegada_cueva"]:
		hitos[hito]=true
	guardado._datos={"escenarios":{"res://mundo/kharzun/kharzun.tscn":{
		"ProgresoDelOrigen":{"version":1,"iniciado":true,"paso":"cueva","hitos":hitos},
		"Jugador":{"posicion":[16,-129.95,9],"nivel":1,"progreso":{"nivel":1,"porcentaje":80}}
	}}}
	ui.establecer_en_menu_principal(false)
	var preparacion: RefCounted=load("res://interfaz/menu/preparacion_de_escena.gd").new("res://mundo/kharzun/kharzun.tscn")
	var espera: Control=load("res://interfaz/menu/espera_de_escena.gd").new()
	root.add_child(espera)
	await espera.mostrar("Kharzun · El Marcado")
	preparacion.iniciar()
	if not await esperar(func()->bool:return preparacion.estado()!=ResourceLoader.THREAD_LOAD_IN_PROGRESS,105):
		verificar(false,"preparación de la capital")
		finalizar()
		return
	var escena: PackedScene=preparacion.recoger()
	if escena==null:
		verificar(false,"escena de la capital")
		finalizar()
		return
	espera.entrando()
	await cuadros(2)
	change_scene_to_packed(escena)
	await scene_changed
	espera.queue_free()
	ciudad=current_scene
	jugador=ciudad.jugador
	cueva=ciudad.cueva
	await cuadros(48)
	verificar(ciudad.preparados and cueva.figura.get_meta("modelo_recibido","")=="El Marcado","capital, recinto y modelo originales")
	jugador.teletransportar(cueva.recinto.to_global(Vector3(16,.05,9)))
	await cuadros(30)
	if not cueva.abrir_encuentro(jugador):
		print("CUEVA: ",ciudad.estado.origen.paso," ocupado=",cueva.ocupado," combatiendo=",ciudad.combatiendo," dialogo=",ui.dialogo.abierto)
		verificar(false,"apertura del combate real")
		finalizar()
		return
	var combate: Control=ui.combate
	var rondas: Array[int]=[]
	var inicio:=Time.get_ticks_msec()
	var reloj_remate:=0
	var ultima_toma:=0
	var negro_capturado:=false
	while Time.get_ticks_msec()-inicio<43000 and not is_instance_valid(cueva._lector_salvacion):
		if combate.visible and not combate._ocupado and combate.motor.fase==MotorDeCombate.Fase.JUGADOR:
			rondas.append(combate.motor.jugador.turno)
			combate._accion("atacar")
		if combate.visible and combate._titulo.text=="Último golpe" and reloj_remate==0:
			reloj_remate=Time.get_ticks_msec()
		var rapidez_captura:=14 if is_instance_valid(combate.arena.modelo_rival) and combate.arena.modelo_rival.get("_clip_accion")==&"Ataque" else 30
		if reloj_remate>0 and (not is_instance_valid(cueva._capa) or not negro_capturado) and Time.get_ticks_msec()-ultima_toma>=rapidez_captura:
			await RenderingServer.frame_post_draw
			var imagen:=root.get_texture().get_image()
			tomas_remate.append(imagen)
			ultima_toma=Time.get_ticks_msec()
			instantes.append(ultima_toma-reloj_remate)
			distancias.append(distancia_hoja(combate.arena))
			if is_instance_valid(cueva._capa):
				negro_capturado=true
				guardar_toma(imagen,"02_corte_al_impacto")
		await process_frame
	verificar(rondas==[1,2,3],"tres rondas naturales con la interfaz habitual")
	verificar(tomas_remate.size()>4 and negro_capturado,"se ve el gesto y el corte a negro al impacto")
	var minimo:=INF
	var mejor:=0
	for i in distancias.size():
		if distancias[i]>=0 and distancias[i]<minimo and i<distancias.size()-1:
			minimo=distancias[i]
			mejor=i
	verificar(minimo<.49,"la hoja alcanza al Portavoz antes del corte (%.2f m desde el eje del cuerpo)"%minimo)
	if not tomas_remate.is_empty():guardar_toma(tomas_remate[mejor],"01_ultimo_golpe")
	observaciones.append({"instantes_remate_ms":instantes,"distancias_aproximadas_hoja_cuerpo":distancias})
	for i in tomas_remate.size():
		tomas_remate[i].save_png(salida.path_join("remate_%03d.png"%i))
	if not is_instance_valid(cueva._lector_salvacion):
		verificar(false,"el golpe abre el cómic")
		finalizar()
		return
	var lector: Control=cueva._lector_salvacion
	vision_actual=lector
	var pagina: Control=lector.pagina
	for i in 4:
		if not await esperar(func()->bool:return pagina.mostradas==i+1,6):
			verificar(false,"revelación de la viñeta "+str(i+1))
			finalizar()
			return
		await grabar_revelado(lector,i+1)
		if not await esperar(func()->bool:return pagina.mostradas==i+1 and pagina.terminada_aparicion(),8):
			verificar(false,"viñeta "+str(i+1))
			finalizar()
			return
		await cuadros(25)
		await foto(["03_impacto","04_la_mano","05_aliento","06_pagina_completa"][i])
		verificar(ui.en_secuencia and not ui._panel_experiencia.visible and ciudad.estado.origen.paso=="salvacion","sin HUD y avance manual en viñeta "+str(i+1))
		if i<3:
			if i==0:await clic(pagina.avanzar)
			else:await aceptar()
	var ultimo: Dictionary=pagina.datos.paneles.back()
	verificar(ultimo.imagen.ends_with("04_la_elevacion.png") and ultimo.conservar_altura,"el dibujo nuevo conserva el encuadre de la elevación en 3D")
	await aceptar()
	var ampliada:=false
	var empalme:=false
	var fotograma_cierre:=0
	while is_instance_valid(lector) and lector.fase=="cierre" and not lector._terminada:
		await process_frame
		if not root.has_focus():lector.avanzar_tiempo(root.get_process_delta_time())
		if not ampliada and pagina.expansion>.92 and pagina.modulate.a>.89:
			await foto("07_ilustracion_a_pantalla_completa")
			ampliada=true
		await RenderingServer.frame_post_draw
		var imagen:=root.get_texture().get_image()
		imagen.save_png(salida.path_join("cierre_%02d.png"%fotograma_cierre))
		if not empalme and pagina.fondo_transparente and pagina.modulate.a>.18 and pagina.modulate.a<.82:
			guardar_toma(imagen,"08_dibujo_fundido_con_el_modelo")
			empalme=is_instance_valid(cueva._plano_salvacion) and cueva._negro.color.a<.01
		fotograma_cierre+=1
		await create_timer(.08).timeout
	verificar(ampliada,"la pose se ve a pantalla completa antes del fundido")
	verificar(empalme,"el dibujo y el modelo 3D aparecen juntos sin una pantalla en negro")
	if not await esperar(func()->bool:return is_instance_valid(cueva._plano_salvacion) and cueva._negro.color.a<.12,8):
		verificar(false,"la cueva vuelve a verse después del cómic")
		finalizar()
		return
	var plano: Node3D=cueva._plano_salvacion
	var cuerpo: Node3D=plano.figura
	var altura_del_cuerpo:=cuerpo.global_position.y
	verificar(plano.camara.current and not jugador.modelo.visible and not ui.combate.visible,"la toma usa el rig 3D del protagonista en la cueva")
	await foto("09_portavoz_suspendido_en_3D")
	var caida:=0
	while is_instance_valid(cueva._plano_salvacion):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(salida.path_join("elevacion_%02d.png"%caida))
		caida+=1
		await create_timer(.12).timeout
		if is_instance_valid(cuerpo) and cuerpo.global_position.y>altura_del_cuerpo+.16 and caida<8:
			await foto("10_elevacion_3D")
			altura_del_cuerpo+=1.0
	verificar(await esperar(func()->bool:return ciudad.estado.origen.paso=="posada" and not cueva.ocupado,10),"despertar y recuperar el control")
	await cuadros(35)
	await foto("11_despertar")
	finalizar()

func guardar_toma(imagen: Image,nombre: String) -> void:
	verificar(imagen.save_png(salida.path_join(nombre+".png"))==OK,"captura "+nombre)

func grabar_revelado(lector: Control,indice: int) -> void:
	var fotograma:=0
	var limite:=Time.get_ticks_msec()+3600
	while not lector.pagina.terminada_aparicion() and Time.get_ticks_msec()<limite:
		await RenderingServer.frame_post_draw
		if not root.has_focus():lector.avanzar_tiempo(.1)
		root.get_texture().get_image().save_png(salida.path_join("vineta_%d_%02d.png"%[indice,fotograma]))
		fotograma+=1
		await create_timer(.105).timeout

func distancia_hoja(arena: Node) -> float:
	if not is_instance_valid(arena.modelo_rival):return -1.0
	var mano: Node3D=arena.modelo_rival.find_child("ArmaDelDuelo",true,false)
	if mano==null:return -1.0
	var arma:=mano.get_node("ModeloMeshy") as Node3D
	var extremo: Vector3=arma.to_global(Vector3(0,arena.modelo_rival._longitud_hoja/arma.scale.y,0))
	var base: Vector3=arena.modelo_propio.global_position
	var distancia:=INF
	for altura: float in [.32,.55,.8,1.05,1.30,1.55]:
		var punto:=base+Vector3.UP*altura
		distancia=minf(distancia,Geometry3D.get_closest_point_to_segment(punto,arma.global_position,extremo).distance_to(punto))
	return distancia
