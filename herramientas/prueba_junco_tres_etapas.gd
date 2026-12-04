extends SceneTree
## Recorrido y transiciones reales, servicios, misión exclusiva y migración sin perder progreso.
var total := 0
var fallos := 0
var mundo: Node3D
var junco: Node3D
var jugador: CharacterBody3D
func _initialize() -> void:correr.call_deferred()
func verificar(bien: bool,texto: String) -> void:
	total += 1
	if not bien:fallos += 1
	print("JUNCO_TRES: ",texto," = ",bien)
func fisica(n := 12) -> void:
	for i in n:await physics_frame
func poner(etapa: int,p: Vector3) -> void:
	jugador.teletransportar(junco.etapas[etapa].to_global(p))
	jugador.camara.rotation.y = 0
	await fisica(15)
func cruzar(paso: Node3D,indice: int,texto: String) -> void:
	jugador.teletransportar(paso.global_position)
	await fisica(5)
	var fin := Time.get_ticks_msec()+5000
	while Time.get_ticks_msec()<fin and (root.get_node("Interfaz").en_travesia or not junco.etapas[indice].contiene(jugador.global_position)):await process_frame
	await fisica(15)
	verificar(junco.etapas[indice].contiene(jugador.global_position) and not root.get_node("Interfaz").en_travesia,texto)
	verificar(jugador.global_position.distance_to(paso.destino.global_position)<.6,"aparición definida y sin rebote")
func correr() -> void:
	Sonido.silencio = true
	var guardado := root.get_node("Guardado")
	guardado.automatico = false
	guardado.ruta = "res://.godot/qa_junco_tres_%d.json"%OS.get_process_id()
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	mundo = current_scene
	junco = mundo.get_node("Junco")
	jugador = mundo.get_node("Jugador")
	await fisica(35)
	verificar(junco.preparada and junco.etapas.size()==3,"tres etapas listas en aventura")
	verificar(mundo.get_node("Pescador").encargos.size()==2,"mismos encargos y pescador en llegada")
	for ruta: String in junco.ubicaciones:
		var etapa: int = junco.ubicaciones[ruta][0]
		verificar(junco.etapas[etapa].contiene(mundo.get_node(ruta).global_position),"ubicación conservando nodo: "+ruta)
	for i in 3:
		for valla: Node3D in junco.etapas[i].vallas:
			var p: Vector3 = valla.position
			verificar(junco.etapas[i].libre_de_casas(Vector2(p.x,p.z),.8),"valla fuera de estructuras en etapa %d"%(i+1))
	var perfil: int = root.get_node("Pixelado").alto_interno
	await cruzar(junco.acceso,0,"entrada automática desde Bajíos")
	verificar(root.scaling_3d_scale==1 and root.msaa_3d==Viewport.MSAA_4X,"acabado aprobado activo en Junco")
	verificar(not junco.etapas[1].visible and not junco.etapas[2].visible,"etapas siguientes ocultas")
	await poner(0,Vector3(-24,1.5,8))
	Input.action_press("mover_derecha")
	await fisica(690)
	Input.action_release("mover_derecha")
	await fisica(70)
	verificar(junco.etapas[1].contiene(jugador.global_position),"sendero completo de llegada y cruce caminando sin salto")
	await cruzar(junco.etapas[1].get_node("SalidaOeste"),0,"retorno plaza a llegada")
	await cruzar(junco.etapas[0].get_node("SalidaEste"),1,"llegada a plaza")
	await poner(1,Vector3(-25,1.5,0))
	Input.action_press("mover_derecha")
	await fisica(690)
	Input.action_release("mover_derecha")
	await fisica(70)
	verificar(junco.etapas[2].contiene(jugador.global_position),"cruce físico completo de plaza a muelle")
	await cruzar(junco.etapas[2].get_node("SalidaOeste"),1,"retorno muelle a plaza")
	for paso in junco.pasos:
		if paso!=junco.acceso and paso.get_parent()!=junco.etapas[0]:verificar(not paso.has_node("DestinoEnSuelo"),"sin rótulo en paso interno")
	verificar(junco.acceso.get_node("DestinoEnSuelo").text=="PUERTO JUNCO","rótulo reservado al cambio de SubZona")
	var taberna := mundo.get_node("DescansoJunco") as Node3D
	var inicio: Vector3 = taberna.punto_de_entrada()
	jugador.teletransportar(inicio+Vector3.UP*.08)
	jugador.camara.rotation.y = 0
	await fisica(15)
	Input.action_press("mover_adelante")
	await fisica(52)
	Input.action_release("mover_adelante")
	await fisica(10)
	verificar(taberna.contiene(jugador.global_position) and taberna.en_interior,"entrada física a taberna con la albatros existente")
	verificar(taberna._puede_descansar(jugador),"descanso disponible dentro")
	verificar(mundo.get_node("HerreriaJunco").contiene(mundo.get_node("HerreroJunco").global_position),"herrero dentro de su casa propia")
	await poner(2,Vector3(23,1.5,6))
	verificar(jugador.is_on_floor(),"muelle pisable en la barca")
	verificar(not mundo.get_node("RamaKlaimyr").acceso_bastion._zona.disponible,"barca sigue esperando misión de rescate")
	verificar(mundo.get_node("Asaltantes")._vivos()==0,"reconocimiento ausente antes de misión")
	var encargo := preload("res://encargos/puerto_junco_guardia_asaltantes.tres")
	root.get_node("Encargos").desde_diccionario({"encargos":[{"id":str(encargo.id),"estado":1,"avance":0}]})
	await fisica(18)
	verificar(mundo.get_node("Asaltantes")._vivos()==7,"solo los siete rivales de misión en Junco")
	for rival: Node in mundo.get_node("Asaltantes").get_children():
		if rival is CharacterBody3D:verificar(junco.etapas[2].contiene(rival.global_position),"rival dentro de ribera de Junco")
	root.get_node("Encargos").desde_diccionario({"encargos":[]})
	await fisica(15)
	for etapa in range(3):
		var viejo := Vector3(60+etapa*20,2,30)
		var datos := {"Geografia":{"revision":3},"Jugador":{"posicion":[viejo.x,viejo.y,viejo.z],"pv_actuales":7,"marca":"conservar"}}
		var nuevo: Dictionary = mundo.adaptar_guardado(datos)
		var p: Array = nuevo.Jugador.posicion
		verificar(junco.etapas[etapa].contiene(Vector3(p[0],p[1],p[2])) and nuevo.Jugador.marca=="conservar" and nuevo.Jugador.pv_actuales==7,"migración sin tocar PV ni datos: %d"%etapa)
	var fuera: Dictionary = mundo.adaptar_guardado({"Geografia":{"revision":3},"Jugador":{"posicion":[-60,2,-40]}})
	verificar(fuera.Jugador.posicion==[-60,2,-40],"no reubica otra zona")
	await poner(0,Vector3(-26,1.5,8))
	var salida: Node3D = junco.etapas[0].get_node("RegresoABajios")
	jugador.teletransportar(salida.global_position)
	await fisica(120)
	verificar(jugador.global_position.z<100 and root.get_node("Pixelado").alto_interno==perfil,"regreso a Bajíos restaura perfil anterior")
	verificar(not FileAccess.file_exists(guardado.ruta),"prueba sin escribir partida personal")
	print("JUNCO_TRES_TOTAL: %d comprobaciones · %d fallos"%[total,fallos])
	quit(1 if fallos else 0)
