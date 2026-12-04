extends SceneTree
## Entradas caminando, conversación con E y restitución del encuadre exterior.
var fallos := 0
var total := 0
var mundo: Node3D
var jugador: CharacterBody3D
var interfaz: Node
func _initialize() -> void:correr.call_deferred()
func verificar(v: bool,texto: String) -> void:
	total += 1
	if not v:fallos += 1
	print("INTERIORES_JUNCO: ",texto," = ",v)
func fisica(n := 12) -> void:
	for i in n:await physics_frame
func tecla_e() -> void:
	for presionado in [true,false]:
		var evento := InputEventKey.new()
		evento.physical_keycode = KEY_E
		evento.keycode = KEY_E
		evento.pressed = presionado
		Input.parse_input_event(evento)
		for i in 4:await process_frame
func caminar(accion: StringName,n: int) -> void:
	Input.action_press(accion)
	await fisica(n)
	Input.action_release(accion)
	await fisica(10)
func probar(edificio: Node3D,frente: float,npc: Node3D,nombre: String) -> void:
	var planta: Vector2 = edificio.get("planta")
	var inicio := edificio.to_global(Vector3(.05,0,frente*(planta.y/2+4.4)))
	inicio.y = 1.4
	jugador.teletransportar(inicio)
	jugador.camara.rotation.y = edificio.global_rotation.y+(0 if frente>0 else PI)
	jugador.camara.get_node("Brazo").rotation.x = deg_to_rad(-18)
	await fisica(18)
	await caminar("mover_adelante",ceili((planta.y/2+4.4-.3)/jugador.velocidad*60)+3)
	verificar(edificio.contiene(jugador.global_position),nombre+": acceso caminando sin salto ni teletransporte")
	verificar(edificio.contiene(npc.global_position),nombre+": habitante dentro del edificio")
	verificar(jugador.is_on_floor(),nombre+": apoyo estable")
	if nombre=="Herrería":verificar(not edificio.get_node("CartelDeHerreria").visible and not edificio.get_node("ChimeneaExterior").visible,"letrero y chimenea no tapan al personaje dentro")
	await fisica(60)
	verificar(absf(rad_to_deg(jugador.camara.get_node("Brazo").rotation.x)+35)<.15,nombre+": interior a 35 grados")
	await tecla_e()
	verificar(interfaz.dialogo.abierto,nombre+": responde con E desde dentro")
	interfaz.dialogo.cerrar()
	await fisica(25)
	await caminar("mover_atras",110)
	verificar(not edificio.contiene(jugador.global_position),nombre+": salida caminando")
	verificar(jugador.camara._edificio==null and absf(rad_to_deg(jugador.camara.get_node("Brazo").rotation.x)+18)<.2,nombre+": cámara exterior restaurada")
	if nombre=="Herrería":verificar(edificio.get_node("CartelDeHerreria").visible and edificio.get_node("ChimeneaExterior").visible,"letrero y chimenea restaurados al salir")
func correr() -> void:
	Sonido.silencio = true
	var guardado := root.get_node("Guardado")
	guardado.automatico = false
	guardado.ruta = "res://.godot/qa_interiores_junco_%d.json"%OS.get_process_id()
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	mundo = current_scene
	jugador = mundo.get_node("Jugador")
	interfaz = root.get_node("Interfaz")
	await fisica(35)
	var lomos := preload("res://encargos/puerto_junco_pescador_lomos.tres")
	root.get_node("Encargos").desde_diccionario({"encargos":[{"id":str(lomos.id),"estado":3,"avance":lomos.cantidad}]})
	await fisica(15)
	var jefe := mundo.get_node("Junco/Plaza/Arquitectura/CasaDelJefe") as Node3D
	verificar(jefe.interior_transitable and jefe.find_child("MurosRecortables",true,false)!=null,"casa del jefe con puerta libre y paredes recortables")
	await probar(jefe,1,mundo.get_node("JefePesquero"),"Casa del jefe")
	verificar(jefe.find_child("Techo",true,false).visible and jefe.find_child("MurosRecortables",true,false).visible,"casa del jefe recupera fachada y cubierta")
	var taberna := mundo.get_node("DescansoJunco") as Node3D
	await probar(taberna,-1,taberna.get_node("Tabernera"),"Taberna")
	var herreria := mundo.get_node("HerreriaJunco") as Node3D
	await probar(herreria,-1,mundo.get_node("HerreroJunco"),"Herrería")
	root.get_node("Encargos").desde_diccionario({"encargos":[]})
	jugador.teletransportar(jefe.to_global(Vector3(0,.9,.3)))
	await fisica(25)
	await tecla_e()
	verificar(interfaz.dialogo.abierto and not root.get_node("Encargos").puede_aceptar(preload("res://encargos/puerto_junco_jefe_defensas.tres")),"jefe saluda sin desbloquear encargos antes de tiempo")
	interfaz.dialogo.cerrar()
	verificar(is_equal_approx(mundo.get_node("DescansoAlbor").identidad.inclinacion_camara,-35.0),"Albor comparte el encuadre interior de 35 grados")
	verificar(not FileAccess.file_exists(guardado.ruta),"sin escritura de partida personal")
	verificar(total==28,"todas las comprobaciones de interiores ejecutadas")
	print("INTERIORES_JUNCO_TOTAL: %d comprobaciones · %d fallos"%[total,fallos])
	quit(1 if fallos else 0)
