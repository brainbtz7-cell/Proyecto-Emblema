extends SceneTree
var controles := 0
var fallos := 0
var ciudad: Node3D
var ui: Node
func _initialize() -> void:correr.call_deferred()
func cuadros(n: int) -> void:
	for i in n:await physics_frame
func verificar(valor: bool,texto: String) -> void:
	controles+=1
	if not valor:fallos+=1
	print("KHARZUN_BLOQUE: ",texto," = ",valor)
func correr() -> void:
	ui=root.get_node("Interfaz")
	var guardado:=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://kharzun_acotado.json";guardado.reiniciar_progreso();guardado.nombre_protagonista="Prueba Kharzun";guardado.primera_vision_completada=true
	Sonido.silencio=true
	var recurso:=load("res://mundo/kharzun/kharzun.tscn") as PackedScene
	verificar(recurso!=null,"escena del bloque disponible")
	if recurso==null:print("KHARZUN_BLOQUE_FINAL controles=",controles," fallos=",fallos);quit(1);return
	ciudad=recurso.instantiate();root.add_child(ciudad);current_scene=ciudad;await cuadros(20)
	if not is_instance_valid(ciudad) or not ciudad.get("preparados"):
		verificar(false,"construcción completa de la escena");print("KHARZUN_BLOQUE_FINAL controles=",controles," fallos=",fallos);quit(1);return
	var jugador: CharacterBody3D=ciudad.jugador
	verificar(ciudad.preparados and jugador.is_on_floor(),"escena real construida y protagonista apoyado")
	verificar(ciudad.en_habitacion(jugador.global_position) and not ciudad.en_camara_seca(jugador.global_position),"nuevo comienzo en la habitación inundada, junto al lecho")
	verificar(ciudad._objetivo.text.contains("Tu habitación") and is_instance_valid(ciudad._sala_de_camara),"objetivo y cámara interior aplicados al despertar")
	jugador.teletransportar(Vector3(0,-49.95,4.4));await cuadros(15)
	var puerta: Area3D=jugador.get_node("Alcance")._a_mano
	verificar(puerta!=null and puerta.accion=="Salir de la habitación","puerta inicial alcanzable sin atravesar mobiliario")
	var usar:=InputEventAction.new();usar.action=&"interactuar";usar.pressed=true;root.push_input(usar);usar=InputEventAction.new();usar.action=&"interactuar";root.push_input(usar);await cuadros(95)
	verificar(not ciudad.en_habitacion(jugador.global_position) and jugador.global_position.distance_to(ciudad.ajustes.salida_habitacion)<.3 and jugador.is_on_floor(),"salir por E llega físicamente a la calle frente a la posada")
	verificar(ciudad._sala_de_camara==null,"cámara exterior recuperada al salir de la habitación")
	verificar(ciudad.ajustes.recinto.size==Vector2(260,112),"huella del plano V2 conservada")
	verificar(ciudad.ajustes.color_agua.r>ciudad.ajustes.color_agua.b,"agua parda, sin predominio azul")
	verificar(not ciudad.estado.puede_duelo(0) and not ciudad.estado.puede_duelo(2),"duelos y coliseo cerrados antes de hablar con el forjador")
	verificar(ciudad.confirmar_accion("encargo_forja"),"encargo confirmado con escritura real")
	verificar(ciudad.estado.puede_duelo(0) and not ciudad.estado.puede_duelo(1),"primer duelo disponible; segundo espera su requisito")
	var anterior: Dictionary=ciudad.estado.a_diccionario();var ruta: String=guardado.ruta;guardado.ruta="user://no_existe/kharzun.json"
	verificar(not ciudad.confirmar_accion("duelo_0") and ciudad.estado.a_diccionario()==anterior,"fallo al guardar no concede material ni avance")
	guardado.ruta=ruta
	verificar(ciudad.confirmar_accion("duelo_0") and not ciudad.confirmar_accion("duelo_0"),"material del primer duelo único ante repetición")
	verificar(ciudad.estado.puede_duelo(1) and not ciudad.estado.puede_duelo(2),"segundo duelo habilitado, coliseo aún cerrado")
	verificar(ciudad.confirmar_accion("duelo_1") and ciudad.confirmar_accion("forjar"),"dos materiales permiten confeccionar armamento")
	verificar(ciudad.estado.puede_duelo(2) and not ciudad.confirmar_accion("forjar"),"coliseo abierto y recompensa de forja única")
	# Comprueba todos los perfiles mediante su contrato de combate, sin ejecutar ocho escenas.
	for clase: String in CatalogoDeClases.CLASES:
		for estilo: String in CatalogoDeClases.CLASES[clase]:
			jugador.estilo_de_pelea=CatalogoDeClases.crear(clase,estilo);jugador.pv_actuales=jugador.salud_maxima()
			var datos: Dictionary=ui.combate.reglas.leer();jugador.configurar_duelo(datos)
			verificar(str(datos.player.weapon.id)==jugador.estilo_de_pelea.arma,"arma de clase/estilo conservada: "+clase+"/"+estilo)
	jugador.estilo_de_pelea=CatalogoDeClases.crear("Explorador","domador")
	var experiencia: Dictionary=jugador.progreso.a_diccionario()
	jugador.nadando=true;jugador.modelo.nadando=true
	verificar(ciudad.abrir_duelo(2),"coliseo utiliza la interfaz de combate vigente")
	await cuadros(3)
	verificar(not ui.combate.arena.modelo_propio.nadando,"iniciar una prueba desde el nado devuelve al combatiente a su postura de combate")
	verificar(not ui.combate._usando_legado and ui.combate.motor!=null,"motor actual, sin escenario legado")
	verificar(not is_instance_valid(ui.combate.arena.companero_domador) and not is_instance_valid(jugador.acompanante_domador),"prueba individual sin compañero visible")
	verificar(ui.combate.arena.entorno.nombre.contains("Kharzun"),"combate conserva la locación real del coliseo")
	# Resultado controlado del motor: prueba retorno, premio y persistencia, no balance aleatorio.
	ui.combate.motor.rival.pv=0;ui.combate.motor.fase=MotorDeCombate.Fase.VICTORIA
	ui.combate._actualizar();await cuadros(60)
	verificar(not ui.combate.visible and not ciudad.combatiendo,"victoria devuelve automáticamente a la exploración")
	verificar(jugador.progreso.nivel==experiencia.nivel and is_equal_approx(jugador.progreso.porcentaje,float(experiencia.porcentaje)),"práctica no concede experiencia adicional")
	verificar(ciudad.estado.origen.paso=="segunda_vision" and not ciudad.estado.puede_duelo(2),"bloque finalizado sin ejecutar el arco posterior")
	var archivo: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(guardado.ruta))
	verificar(archivo.inicio.origen_kharzun and archivo.inicio.nombre=="Prueba Kharzun","checkpoint conserva origen y nombre")
	verificar(archivo.escenarios[ciudad.scene_file_path].ProgresoDelOrigen.paso=="segunda_vision","fase final persistida en el guardado real")
	verificar(is_instance_valid(ciudad.segunda_vision) and ui.en_secuencia,"segunda visión abre tras el coliseo y bloquea la aventura")
	var segunda: Control=ciudad.segunda_vision
	segunda.set_process(false)
	var cancelar:=InputEventAction.new();cancelar.action=&"ui_cancel";cancelar.pressed=true;segunda._unhandled_input(cancelar);await cuadros(3)
	verificar(not is_instance_valid(ciudad.segunda_vision) and not ui.en_secuencia and ciudad.estado.origen.paso=="segunda_vision","cancelar conserva la visión pendiente sin repetirla en bucle")
	verificar(ciudad.duelos[2].zona.disponible and ciudad.duelos[2].zona.accion=="Continuar la visión","punto de reanudación disponible en el coliseo")
	ciudad._iniciar_duelo(jugador,2);segunda=ciudad.segunda_vision;segunda.set_process(false)
	segunda.avanzar_tiempo(segunda.silencio_inicial)
	for i in segunda.pagina.datos.paneles.size():segunda.avanzar_tiempo(2);segunda._avanzar()
	var ruta_real: String=guardado.ruta;guardado.ruta="user://no_existe/segunda.json";segunda.avanzar_tiempo(segunda.duracion_cierre)
	verificar(segunda.fase=="error" and ciudad.estado.origen.paso=="segunda_vision","fallo al guardar no completa la segunda visión")
	guardado.ruta=ruta_real;segunda.avanzar_tiempo(2);segunda._avanzar();await cuadros(4)
	verificar(ciudad.estado.origen.paso=="mision_antico" and not ui.en_secuencia and not is_instance_valid(ciudad.segunda_vision),"visión confirmada devuelve el control sin iniciar una misión todavía no construida")
	# Movimiento real: nado al esprintar y regreso al apoyo sin modificar el controlador global.
	jugador.teletransportar(Vector3(-72,.03,42));await cuadros(16)
	Input.action_press("mover_derecha");Input.action_press("correr");await cuadros(30)
	verificar(jugador.nadando and jugador.global_position.y>.2,"esprintar desplaza nadando por encima de la calle")
	Input.action_release("correr");Input.action_release("mover_derecha");await cuadros(80)
	verificar(not jugador.nadando and jugador.is_on_floor() and jugador.global_position.y<.15,"soltar el esprint recupera el apoyo")
	jugador.teletransportar(Vector3(-45,.03,41));await cuadros(20)
	var zona: Area3D=jugador.get_node("Alcance")._a_mano
	verificar(zona!=null and zona.accion=="Entrar en la forja","puerta de la forja alcanzable desde la avenida")
	var pulsar:=InputEventAction.new();pulsar.action=&"interactuar";pulsar.pressed=true;root.push_input(pulsar);await cuadros(2)
	var soltar:=InputEventAction.new();soltar.action=&"interactuar";soltar.pressed=false;root.push_input(soltar);await cuadros(90)
	verificar(ciudad.en_camara_seca(jugador.global_position) and not ui.en_travesia,"entrar por E usa el fundido existente y llega a la cámara seca")
	jugador.teletransportar(Vector3(0,-99.95,2));await cuadros(20)
	Input.action_press("correr");Input.action_press("mover_derecha");await cuadros(12)
	verificar(ciudad.en_camara_seca(jugador.global_position) and not jugador.nadando and jugador.is_on_floor(),"cámara seca usa locomoción terrestre")
	Input.action_release("correr");Input.action_release("mover_derecha")
	jugador.teletransportar(Vector3(127,.03,44));await cuadros(15);Input.action_press("mover_derecha");Input.action_press("correr");await cuadros(35)
	verificar(jugador.global_position.x<129.4,"perímetro impide salir al nadar")
	Input.action_release("correr");Input.action_release("mover_derecha")
	verificar(guardado.cargar(),"recuperación real solicitada desde el punto guardado")
	await scene_changed
	ciudad=current_scene;await cuadros(20)
	verificar(ciudad.estado.origen.paso=="mision_antico" and ciudad.estado.origen.hitos.has("arma_forjada"),"recargar reconstruye la fase y conserva materiales ya usados")
	verificar(not ciudad.estado.puede_duelo(0) and not ciudad.estado.puede_duelo(2),"al recargar no reaparecen recompensas o pruebas completadas")
	ciudad.queue_free();current_scene=null;await cuadros(4)
	print("KHARZUN_BLOQUE_FINAL controles=",controles," fallos=",fallos);quit(fallos)
