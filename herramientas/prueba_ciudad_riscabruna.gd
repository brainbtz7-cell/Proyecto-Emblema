extends SceneTree
## Pruebas físicas: accesos reales, recintos, fundido y aislamiento de progreso.
var total := 0
var fallos := 0
var ciudad: Node3D
var jugador: CharacterBody3D

func _initialize() -> void:correr.call_deferred()

func verificar(valor: bool,texto: String) -> void:
	total+=1
	if not valor:fallos+=1
	print("CIUDAD: ",texto," = ",valor)

func cuadros(n: int) -> void:
	for i in n:await physics_frame

func correr() -> void:
	var antes: Dictionary = root.get_node("Encargos").a_diccionario().duplicate(true)
	change_scene_to_file("res://mundo/riscabruna_ciudad/ciudad_riscabruna.tscn")
	await scene_changed
	ciudad = current_scene
	jugador = ciudad.jugador
	await cuadros(25)
	verificar(ciudad.preparada and jugador.is_on_floor(),"arranque recorrible con apoyo en el suelo")
	verificar(ciudad.distritos.size()==2,"dos recintos urbanos aislados visualmente")
	verificar(ciudad.distritos[0].edificios.size()==14 and ciudad.distritos[1].edificios.size()==14,"28 solares del plano construidos")
	verificar(not root.get_node("Guardado").automatico,"guardado personal desactivado")
	var interiores := 0
	for distrito: Node3D in ciudad.distritos:
		for casa: Node3D in distrito.edificios.values():
			if not casa.ficha.interior:continue
			interiores+=1
			await probar_puerta(casa)
	verificar(interiores==10,"diez interiores útiles accesibles")
	await cruzar(ciudad.pasos[0],ciudad.distritos[0],Vector3(3,1.5,4),ciudad.distritos[1])
	await cruzar(ciudad.pasos[1],ciudad.distritos[1],Vector3(-3,1.5,-6),ciudad.distritos[0])
	for paso: Node3D in ciudad.pasos:verificar(paso.find_child("DestinoEnSuelo",true,false)==null,"paso interno sin rótulo de destino")
	# Un lateral de casa cerrada no se puede atravesar caminando.
	var casa: Node3D = ciudad.distritos[0].edificios.A09
	jugador.teletransportar(casa.to_global(Vector3(casa.w/2+2,.1,0)))
	jugador.camara.rotation.y = PI/2
	await cuadros(10)
	Input.action_press("mover_adelante")
	await cuadros(50)
	Input.action_release("mover_adelante")
	verificar(casa.to_local(jugador.global_position).x>casa.w/2,"colisión de vivienda cerrada")
	for distrito: Node3D in ciudad.distritos:
		var x: float = distrito.recinto.end.x+7
		jugador.teletransportar(distrito.to_global(Vector3(x-2,1.5,20)))
		jugador.camara.rotation.y = -PI/2
		await cuadros(10)
		Input.action_press("mover_adelante")
		Input.action_press("saltar")
		await cuadros(8)
		Input.action_release("saltar")
		await cuadros(4)
		Input.action_press("saltar")
		await cuadros(50)
		Input.action_release("saltar")
		Input.action_release("mover_adelante")
		verificar(distrito.to_local(jugador.global_position).x<x-.1,"límite natural sin escape mediante doble salto "+str(distrito.identificador))
	await probar_descanso()
	verificar(root.get_node("Encargos").a_diccionario()==antes,"recorrido no cambia progreso de misiones")
	print("CIUDAD_FINAL: %d comprobaciones; %d fallos"%[total,fallos])
	quit(1 if fallos else 0)

func probar_descanso() -> void:
	var taberna: Node3D = ciudad.distritos[0].edificios.A03
	jugador.teletransportar(taberna.to_global(Vector3(0,.40,1.4)))
	await cuadros(15)
	jugador.pv_actuales = 2
	taberna.get_node("Descanso").call("_descansar",jugador)
	await cuadros(3)
	var dialogo: Control = root.get_node("Interfaz").dialogo
	dialogo.call("_terminar_de_escribir")
	await cuadros(3)
	var opciones := dialogo.get_node("Caja/Columna/Opciones")
	verificar(opciones.get_child_count()==2,"descanso accesible dentro de la nueva taberna")
	if opciones.get_child_count()==2:
		opciones.get_child(0).pressed.emit()
		await cuadros(3)
		verificar(jugador.pv_actuales==jugador.salud_maxima(),"descansar cura usando el servicio existente")
		dialogo.call("_terminar_de_escribir")
		await cuadros(2)
		dialogo.call("_seguir_dialogo")
		await cuadros(2)

func probar_puerta(casa: Node3D) -> void:
	jugador.teletransportar(casa.punto_de_entrada()+Vector3.UP*.12)
	jugador.camara.rotation.y = casa.global_rotation.y
	jugador.camara.centrar()
	await cuadros(12)
	Input.action_press("mover_adelante")
	for i in 250:
		await physics_frame
		if casa.contiene(jugador.global_position):break
	Input.action_release("mover_adelante")
	await cuadros(8)
	var entro: bool = casa.contiene(jugador.global_position)
	verificar(entro,"entrada caminando sin salto "+str(casa.ficha.id))
	if not entro:print("CIUDAD_OBSTACULO: ",casa.ficha.id," local=",casa.to_local(jugador.global_position)," piso=",jugador.is_on_floor())
	verificar(entro and casa._dentro and jugador.camara._edificio==casa,"corte y cámara solo después del umbral "+str(casa.ficha.id))
	Input.action_press("mover_atras")
	await cuadros(75)
	Input.action_release("mover_atras")
	await cuadros(5)
	verificar(not casa._dentro,"fachada restituida al salir "+str(casa.ficha.id))

func cruzar(paso: Node3D,origen: Node3D,p: Vector3,destino: Node3D) -> void:
	jugador.teletransportar(origen.to_global(p))
	jugador.camara.rotation.y = PI
	await cuadros(10)
	Input.action_press("mover_adelante")
	for i in 180:
		await physics_frame
		if root.get_node("Interfaz").en_travesia:break
	Input.action_release("mover_adelante")
	for i in 220:
		await physics_frame
		if destino.contiene(jugador.global_position) and not root.get_node("Interfaz").en_travesia:break
	verificar(destino.contiene(jugador.global_position),"cruce físico con fundido "+str(paso.name))
	await cuadros(20)
	verificar(not root.get_node("Interfaz").en_travesia and jugador.is_on_floor(),"retorno sin bucle y aparición apoyada")
