extends SceneTree
## Recorre la ciudad con entradas reales; las victorias no se fuerzan.
var ciudad: Node3D
var jugador: CharacterBody3D
var ui: Node
var controles:=0
var fallos:=0
var pasos: Array[Dictionary]=[]
var salida:="res://arte_fuente/kharzun_revision_3d"
func _initialize() -> void: correr.call_deferred()
func cuadros(n: int) -> void:
	for i in n:await physics_frame
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("KHARZUN_RECORRIDO: ",texto," = ",ok)
func foto(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	var error:=root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
	verificar(error==OK,"captura "+nombre)
func pulsar_e() -> void:
	var pulsar:=InputEventAction.new();pulsar.action=&"interactuar";pulsar.pressed=true;root.push_input(pulsar)
	await cuadros(2)
	var soltar:=InputEventAction.new();soltar.action=&"interactuar";soltar.pressed=false;root.push_input(soltar)
func soltar_movimiento() -> void:
	for accion in ["mover_derecha","mover_izquierda","mover_adelante","mover_atras","correr"]:Input.action_release(accion)
func caminar(destino: Vector3,nombre: String) -> bool:
	var inicio:=jugador.global_position
	var logro:=false
	for i in 1200:
		var diferencia:=destino-jugador.global_position;diferencia.y=0
		if diferencia.length()<.22:logro=true;break
		var local:=diferencia.normalized().rotated(Vector3.UP,-jugador.camara.rotation.y)
		Input.action_press("mover_derecha",maxf(0,local.x));Input.action_press("mover_izquierda",maxf(0,-local.x))
		Input.action_press("mover_atras",maxf(0,local.z));Input.action_press("mover_adelante",maxf(0,-local.z))
		await physics_frame
	soltar_movimiento();await cuadros(10)
	pasos.append({"tramo":nombre,"desde":str(inicio),"hasta":str(jugador.global_position),"alcanzado":logro})
	verificar(logro,"recorrido físico "+nombre)
	return logro
func seguir_dialogo() -> void:
	ui.dialogo._terminar_de_escribir();await cuadros(2);ui.dialogo._seguir_dialogo();await cuadros(12)
func combatir(indice: int) -> bool:
	await pulsar_e();await cuadros(3)
	verificar(ui.dialogo.abierto,"aviso previo al duelo %d por E"%(indice+1))
	if not ui.dialogo.abierto:return false
	ui.dialogo._terminar_de_escribir();await cuadros(3)
	ui.dialogo._opciones.get_child(0).pressed.emit();await cuadros(35)
	verificar(ui.combate.visible,"combate actual abierto %d"%(indice+1))
	if not ui.combate.visible:return false
	await foto("%02d_combate_%s"%[15+indice,["aspirante_1","aspirante_2","coliseo"][indice]])
	var ataques:=0
	for i in 7200:
		if not ui.combate.visible:break
		if not ui.combate._ocupado and ui.combate.motor.fase==MotorDeCombate.Fase.JUGADOR:
			ui.combate._accion("atacar");ataques+=1
		if ui.combate.motor.fase==MotorDeCombate.Fase.DERROTA and not ui.combate._ocupado:
			await foto("derrota_prueba_%d"%indice);ui.combate._cerrar();break
		await physics_frame
	await cuadros(35)
	var victoria: bool=ciudad.estado.origen.paso=="segunda_vision" if indice==2 else ciudad.estado.origen.hitos.has("duelo_"+str(indice))
	print("KHARZUN_DUELO_REAL indice=",indice," ataques=",ataques," victoria=",victoria)
	verificar(victoria,"victoria jugada y retorno automático %d"%(indice+1))
	return victoria
func correr() -> void:
	seed(4381)
	DirAccess.make_dir_recursive_absolute(salida)
	root.mode=Window.MODE_WINDOWED;root.position=Vector2i(40,40);root.size=Vector2i(1280,720);root.content_scale_size=Vector2i.ZERO
	root.get_node("Pixelado").alto_interno=10000
	var guardado:=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://recorrido_kharzun.json";guardado.reiniciar_progreso();guardado.nombre_protagonista="Portavoz";guardado.primera_vision_completada=true
	ui=root.get_node("Interfaz");Sonido.silencio=true
	change_scene_to_file("res://mundo/kharzun/kharzun.tscn");await scene_changed
	ciudad=current_scene;jugador=ciudad.jugador;await cuadros(75)
	await foto("07_llegada_camara_de_juego")
	await caminar(Vector3(-45,0,41),"llegada a la forja");await foto("08_forja_acceso_real")
	await pulsar_e();await cuadros(90)
	verificar(ciudad.en_camara_seca(jugador.global_position),"entrada por fundido a la cámara seca")
	await foto("09_taller_entrada_camara_de_juego")
	await caminar(Vector3(2.8,-100,-1.1),"acercamiento al forjador");await pulsar_e();await cuadros(8)
	verificar(ui.dialogo.abierto,"forjador accesible sin atravesar el banco")
	ui.dialogo._terminar_de_escribir();await cuadros(3);await foto("10_encargo_de_forja");await seguir_dialogo()
	verificar(ciudad.estado.puede_duelo(0),"conversación habilita el primer duelo")
	await caminar(Vector3(0,-100,3.3),"salida del taller");await pulsar_e();await cuadros(90)
	verificar(not ciudad.en_camara_seca(jugador.global_position),"salida de cámara seca por E")
	await caminar(Vector3(-22,0,42),"avenida hacia el patio")
	await caminar(Vector3(-22,0,29),"calle lateral del patio")
	await caminar(Vector3(-4,0,29),"entrada sur de los duelos")
	await caminar(Vector3(-4,0,14.8),"primer círculo transitable")
	await foto("11_patio_primer_aspirante")
	if not await combatir(0):finalizar();return
	await caminar(Vector3(-4,0,21),"salida del primer círculo")
	await caminar(Vector3(13,0,21),"entre ambos círculos")
	await caminar(Vector3(13,0,14.8),"segundo círculo transitable")
	await foto("12_segundo_aspirante")
	if not await combatir(1):finalizar();return
	await caminar(Vector3(13,0,29),"retorno desde el patio")
	await caminar(Vector3(-22,0,29),"retorno por calle lateral")
	await caminar(Vector3(-22,0,42),"retorno a la avenida")
	await caminar(Vector3(-45,0,41),"retorno a la forja")
	await pulsar_e();await cuadros(90);await caminar(Vector3(2.8,-100,-1.1),"entrega de materiales")
	await pulsar_e();await cuadros(5);await seguir_dialogo();await seguir_dialogo()
	verificar(ciudad.estado.puede_duelo(2),"arma confeccionada habilita el coliseo")
	await caminar(Vector3(0,-100,3.3),"salida con armamento");await pulsar_e();await cuadros(90)
	await caminar(Vector3(36,0,42),"avenida de la prueba de ingreso")
	await caminar(Vector3(36,0,18),"acceso oeste al coliseo")
	jugador.camara.rotation.y=deg_to_rad(-90);jugador.camara.centrar();await cuadros(25)
	await foto("13_coliseo_desde_la_calle")
	await caminar(Vector3(62.2,0,18),"puerta y gradas del coliseo")
	await foto("14_veterano_camara_de_juego")
	if not await combatir(2):finalizar();return
	verificar(ciudad.estado.origen.paso=="segunda_vision","recorrido completo hasta el límite del bloque")
	await foto("18_prueba_de_ingreso_superada")
	jugador.camara.rotation.y=0;jugador.camara.centrar();await caminar(Vector3(60,0,9),"salida de la arena")
	Input.action_press("mover_izquierda");Input.action_press("correr");await cuadros(18)
	verificar(jugador.nadando,"nado al esprintar en calles inundadas");await foto("19_nado_sumergido")
	soltar_movimiento();await cuadros(65);verificar(jugador.is_on_floor() and not jugador.nadando,"regreso al apoyo tras nado")
	finalizar()
func finalizar() -> void:
	soltar_movimiento()
	var archivo:=FileAccess.open(salida.path_join("recorrido.json"),FileAccess.WRITE);archivo.store_string(JSON.stringify({"tramos":pasos,"controles":controles,"fallos":fallos},"\t"));archivo.close()
	print("KHARZUN_RECORRIDO_FINAL controles=",controles," fallos=",fallos);quit(fallos)
