extends SceneTree
## Recorre las conversaciones originales. Con --salida incluye imágenes de la escena real.

var ciudad: Node3D
var jugador: CharacterBody3D
var dialogo: Node
var salida := ""
var controles := 0
var fallos := 0

func _initialize() -> void:
	for argumento in OS.get_cmdline_user_args():
		if argumento.begins_with("--salida="):salida=argumento.trim_prefix("--salida=")
	correr.call_deferred()

func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("GESTOS_KHARZUN: ",texto," = ",ok)

func esperar(condicion: Callable,tiempo := 8.0) -> bool:
	var hasta := Time.get_ticks_msec()+int(tiempo*1000)
	while not condicion.call() and Time.get_ticks_msec()<hasta:await process_frame
	return condicion.call()

func cuadros(n: int) -> void:
	for i in n:await physics_frame

func siguiente() -> void:
	dialogo._terminar_de_escribir()
	await process_frame
	dialogo._seguir_dialogo()
	await process_frame

func hueso(figura: Node3D,nombre: StringName) -> Vector3:
	var s: Skeleton3D=figura.esqueleto
	return s.to_global(s.get_bone_global_pose(s.find_bone(nombre)).origin)

func tomar_foto(nombre: String,objetivo: Vector3,origen: Vector3) -> void:
	if salida.is_empty():return
	var original := root.get_camera_3d()
	var lente := Camera3D.new()
	lente.fov=43
	lente.environment=original.environment
	ciudad.add_child(lente)
	lente.global_position=origen
	lente.look_at(objetivo)
	lente.make_current()
	await RenderingServer.frame_post_draw
	verificar(root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))==OK,"captura "+nombre)
	original.make_current()
	lente.queue_free()

func correr() -> void:
	var guardado := root.get_node("Guardado")
	guardado.automatico=false
	guardado.ruta="user://gestos_kharzun_%d.json"%OS.get_process_id()
	guardado.nombre_protagonista="Portavoz"
	guardado.primera_vision_completada=true
	guardado.origen_kharzun=true
	Sonido.silencio=true
	dialogo=root.get_node("Interfaz").dialogo
	if not salida.is_empty():
		DirAccess.make_dir_recursive_absolute(salida)
		root.size=Vector2i(1280,720)
		root.get_node("Pixelado").alto_interno=720
	if change_scene_to_file("res://mundo/kharzun/kharzun.tscn")!=OK:
		quit(1)
		return
	await scene_changed
	ciudad=current_scene
	jugador=ciudad.jugador
	ciudad.continuacion.automatico=false
	await cuadros(16)
	verificar(ciudad.ambiente_sumergido.focos.size()==10 and ciudad.ambiente_sumergido.focos.back().position.is_equal_approx(Vector3(92,.25,38.8)),
		"los diez focos conservan sus posiciones aunque se despeje el acceso a la cueva")
	var veterano: Node3D=ciudad.duelos[2]
	var figura: Node3D=veterano.figura
	var frente_anterior := figura.global_basis.z
	ciudad.continuacion.comenzar()
	verificar(figura.global_basis.z.is_equal_approx(frente_anterior),"al empezar la conversación el giro se interpola")
	await cuadros(2)
	verificar(dialogo.abierto and figura._conversando,"comienza la conversación real del Veterano")
	var hacia_jugador := (jugador.global_position-veterano.global_position)*Vector3(1,0,1)
	verificar(await esperar(func() -> bool:return (-figura.global_basis.z).dot(hacia_jugador.normalized())>.95),
		"el Veterano termina mirando al Portavoz")
	verificar(await esperar(func() -> bool:return jugador.modelo._peso_escucha>.75),"el Portavoz entra en la pose de escucha")
	var centro := veterano.global_position.lerp(jugador.global_position,.45)+Vector3.UP*1.02
	var lateral := hacia_jugador.normalized().cross(Vector3.UP)
	var origen := centro+lateral*4.45+hacia_jugador.normalized()*.48+Vector3.UP*.5
	await tomar_foto("01_escucha_en_la_posada",centro,origen)
	for i in 3:await siguiente()
	var mano_derecha := hueso(figura,&"ManoDerecho")
	var mano_izquierda := hueso(figura,&"ManoIzquierdo")
	await siguiente()
	await cuadros(29)
	verificar(figura._tiempo_indicacion>0 and figura._tiempo_indicacion<1.35,"la frase de la forja activa la indicación")
	verificar(figura.clip_actual==figura.clip_reposo,"la indicación se mezcla sobre el reposo")
	verificar(maxf(hueso(figura,&"ManoDerecho").distance_to(mano_derecha),
		hueso(figura,&"ManoIzquierdo").distance_to(mano_izquierda))>.17,"el Veterano extiende el brazo al indicar la salida")
	var pies := [hueso(figura,&"PieDerecho"),hueso(figura,&"PieIzquierdo")]
	await tomar_foto("02_indicacion_del_veterano",centro,origen)
	await cuadros(15)
	verificar(hueso(figura,&"PieDerecho").distance_to(pies[0])<.09
		and hueso(figura,&"PieIzquierdo").distance_to(pies[1])<.09,"los apoyos se mantienen al señalar")
	for i in 22:
		if ciudad.estado.origen.hitos.has("veterano_intro"):break
		if dialogo._opciones.visible:
			dialogo._terminar_de_escribir()
			await cuadros(2)
			dialogo._opciones.get_child(0).pressed.emit()
			await cuadros(6)
		else:await siguiente()
	verificar(ciudad.estado.origen.hitos.has("veterano_intro"),"el gesto no altera el hito del Veterano")
	verificar(await esperar(func() -> bool:return not ciudad.continuacion.ocupado),"termina la despedida y devuelve el control")
	jugador.teletransportar(ciudad.ajustes.salida_habitacion)
	await cuadros(26)
	var tramo := int(ciudad.vida_del_distrito.tramo)
	var ultimo := int(ciudad.vida_del_distrito.ajustes.ruta_veterano.size())
	var hasta := Time.get_ticks_msec()+30000
	while tramo<ultimo and Time.get_ticks_msec()<hasta:
		var waypoint: Vector3=ciudad.vida_del_distrito.ajustes.ruta_veterano[tramo]
		if jugador.global_position.distance_to(veterano.global_position)>5.3:
			jugador.teletransportar(veterano.global_position+Vector3.BACK*2)
		await cuadros(12)
		if veterano.position.distance_to(waypoint)<.12:await cuadros(3)
		var nuevo := int(ciudad.vida_del_distrito.tramo)
		if nuevo<tramo or not veterano.visible:break
		tramo=nuevo
	verificar(tramo==ultimo,"se conserva el recorrido del Veterano hasta la Forja")
	var forjador: Node3D=ciudad.forjador
	var trabajador: Node3D=forjador.figura
	jugador.teletransportar(Vector3(3.5,-99.95,-.9))
	await cuadros(64)
	verificar(trabajador._peso_trabajo>.9,"el Forjador trabaja cuando el jugador no conversa")
	var pieza: Vector3=forjador.punto_de_trabajo.global_position
	var alcance_derecho := .51 if is_instance_valid(trabajador._martillo_del_oficio) else .31
	verificar(hueso(trabajador,&"ManoDerecho").distance_to(pieza)<alcance_derecho
		and hueso(trabajador,&"ManoIzquierdo").distance_to(pieza)<.43,"las manos quedan cerca de la pieza sobre el banco")
	verificar(minf(hueso(trabajador,&"ManoDerecho").y,hueso(trabajador,&"ManoIzquierdo").y)>=pieza.y-.05,
		"las muñecas quedan por encima del tablero al revisar la pieza")
	var atril := forjador.global_position+Vector3(-.45,1.03,.19)
	await tomar_foto("03_forjador_revisa_la_pieza",atril,atril+Vector3(1.85,1.35,2.95))
	forjador.zona.usar(jugador)
	verificar(await esperar(func() -> bool:return dialogo.abierto and dialogo._nombre.text=="Forjador"),"se abre el encargo real del Forjador")
	await cuadros(36)
	verificar(trabajador._peso_trabajo<.05 and trabajador._peso_atencion>.9,"deja de revisar la pieza y levanta la mirada")
	verificar(jugador.modelo._peso_escucha>.85,"el Portavoz también reacciona al Forjador")
	centro=forjador.global_position.lerp(jugador.global_position,.48)+Vector3.UP*1.06
	await tomar_foto("04_forjador_atiende_al_portavoz",centro,centro+Vector3(2.95,.60,-1.95))
	await siguiente()
	verificar(await esperar(func() -> bool:return ciudad.estado.origen.hitos.has("encargo_forja") and not dialogo.abierto),"recibir el encargo sigue usando su hito original")
	await cuadros(48)
	verificar(trabajador._peso_trabajo>.95 and jugador.modelo._peso_escucha<.05,"el Forjador retoma su trabajo y el Portavoz vuelve al reposo")
	verificar(jugador.progreso.nivel==1,"el prólogo conserva el nivel inicial")
	current_scene=null
	ciudad.queue_free()
	await process_frame
	print("GESTOS_KHARZUN_FINAL controles=",controles," fallos=",fallos)
	quit(1 if fallos>0 else 0)
