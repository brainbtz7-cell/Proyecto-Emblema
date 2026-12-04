extends SceneTree
## Recorre las puertas con los controles reales y usa un guardado separado de la partida personal.
var jugador: CharacterBody3D
var interfaz: Node
var guardado: Node
var fallos := 0
var comprobaciones := 0
var salida := "../Tabernas"
var ruta := ""

func _initialize() -> void:call_deferred("correr")

func verificar(valor: bool,texto: String) -> void:
	comprobaciones += 1
	if not valor:fallos += 1
	print("TABERNA: ",texto," = ",valor)

func fisica(n := 8) -> void:
	for i in n:await physics_frame

func cuadros(n := 6) -> void:
	for i in n:await process_frame

func foto(nombre: String) -> void:
	if DisplayServer.get_name()=="headless":return
	await cuadros(12)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))

func tecla(codigo: Key) -> void:
	for presionado in [true,false]:
		var evento := InputEventKey.new()
		evento.keycode = codigo
		evento.physical_keycode = codigo
		evento.pressed = presionado
		Input.parse_input_event(evento)
		await cuadros(3)

func elegir(indice: int) -> void:
	interfaz.dialogo._terminar_de_escribir()
	await cuadros()
	interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(indice).pressed.emit()
	await cuadros()

func mover(accion: String,frames: int) -> void:
	Input.action_press(accion)
	var continua := true
	var anterior := jugador.global_position
	for i in frames:
		await physics_frame
		continua = continua and anterior.distance_to(jugador.global_position)<.25
		anterior = jugador.global_position
	Input.action_release(accion)
	await fisica(10)
	verificar(continua,"recorrido continuo sin teletransporte: "+accion)

func probar_taberno(nombre: String,prefijo: String) -> void:
	var taberna: Node3D = current_scene.get_node(nombre)
	jugador.teletransportar(taberna.punto_de_entrada())
	jugador.camara.rotation.y = taberna.rotation.y+PI
	jugador.camara.distancia = 8.0
	jugador.camara.brazo.rotation.x = -.42
	await fisica(25)
	var yaw: float = jugador.camara.rotation.y
	var mascara: int = jugador.camara.brazo.collision_mask
	verificar(not taberna.en_interior and taberna.get_node("Exterior").visible,nombre+": casa y cubierta desde la calle")
	verificar(not taberna.get_node("Interactuable").disponible,nombre+": no ofrece descansar desde la calle")
	jugador.pv_actuales = 7
	taberna._descansar(jugador)
	await cuadros()
	verificar(not interfaz.dialogo.abierto and jugador.pv_actuales==7,nombre+": no se cura a través de la fachada")
	# Retrocede por la calle para encuadrar el cartel y la puerta sin cambiar de cámara.
	await mover("mover_atras",15)
	await foto(prefijo+"_exterior")
	var distancia := absf(taberna.to_local(jugador.global_position).z)-.3
	await mover("mover_adelante",ceili(distancia/jugador.velocidad*60)+3)
	var p: Vector3 = taberna.to_local(jugador.global_position)
	print("TABERNA_POSICION: ",nombre," entrada=",p)
	verificar(taberna.en_interior,nombre+": entrada caminando por la rampa, sin salto")
	verificar(p.z>-.9 and p.z<.25 and absf(p.x)<.3,nombre+": puerta a mostrador despejado")
	verificar(jugador.is_on_floor() and absf(p.y-.23)<.12,nombre+": piso físico estable")
	verificar(not taberna.get_node("Exterior").visible and taberna.get_node("MurosRecortados").visible,nombre+": cubierta retirada y paredes bajas")
	await fisica(40)
	verificar(absf(jugador.camara.brazo.rotation.x-deg_to_rad(taberna.identidad.inclinacion_camara))<.02,nombre+": encuadre interior")
	verificar(is_equal_approx(jugador.camara.rotation.y,yaw) and jugador.camara.brazo.collision_mask==0,nombre+": dirección horizontal conservada y cámara despejada")
	verificar(taberna.get_node_or_null("Tabernera")!=null and taberna.mostrar_nombre,nombre+": albatros visible en el mostrador")
	jugador.camara._girar(.30,.20)
	await cuadros()
	verificar(absf(angle_difference(jugador.camara.rotation.y,yaw+.30))<.001 and absf(jugador.camara.brazo.rotation.x-deg_to_rad(taberna.identidad.inclinacion_camara))<.02,nombre+": órbita horizontal libre, inclinación interior estable")
	jugador.camara._girar(-.30,0)
	await foto(prefijo+"_interior")
	await tecla(KEY_E)
	verificar(interfaz.dialogo.abierto,nombre+": tabernera responde con E")
	if interfaz.dialogo.abierto:
		await elegir(1)
		await create_timer(.3).timeout
	verificar(jugador.pv_actuales==7 and not interfaz.dialogo.abierto,nombre+": cancelar conserva la vida")
	await tecla(KEY_E)
	if interfaz.dialogo.abierto:
		await elegir(0)
		await foto(prefijo+"_descanso")
		interfaz.dialogo._terminar_de_escribir()
		interfaz.dialogo._seguir_dialogo()
		await create_timer(.3).timeout
	verificar(jugador.pv_actuales==jugador.salud_maxima(),nombre+": mismo descanso gratuito recupera todos los PV")
	await mover("mover_atras",55)
	verificar(not taberna.en_interior and taberna.get_node("Exterior").visible,nombre+": salida caminando recupera la fachada")
	verificar(jugador.camara.brazo.collision_mask==mascara and is_equal_approx(jugador.camara.brazo.rotation.x,-.42),nombre+": cámara exterior restaurada")
	# La fachada a un costado de la puerta sigue siendo física aun con el techo ocultable.
	jugador.teletransportar(taberna.to_global(Vector3(2,.4,-taberna.planta.y*.5-1.2)))
	await fisica(15)
	await mover("mover_adelante",35)
	verificar(not taberna.en_interior and taberna.to_local(jugador.global_position).z<-taberna.planta.y*.5,nombre+": pared impide atravesar la fachada")

func correr() -> void:
	Sonido.silencio = true
	seed(24112026)
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():salida = args[0]
	DirAccess.make_dir_recursive_absolute(salida)
	guardado = root.get_node("Guardado")
	interfaz = root.get_node("Interfaz")
	ruta = "res://.godot/tabernas_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	guardado.automatico = false
	guardado.reiniciar_progreso()
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await fisica(30)
	jugador = current_scene.get_node("Jugador")
	verificar(not current_scene.get_node("AccesoAlbor").abierto,"el acceso de Albor conserva su requisito de encargos")
	var junco: Node3D = current_scene.get_node("DescansoJunco")
	var albor: Node3D = current_scene.get_node("DescansoAlbor")
	verificar(junco.identidad.servicio==albor.identidad.servicio and junco.identidad.color_senal==albor.identidad.color_senal,"ambos edificios comparten identidad de servicio con encuadre local configurable")
	verificar(junco.modelo_visual==albor.modelo_visual,"ambos usan provisionalmente la albatros aprobada")
	var costeras := get_nodes_in_group("tabernas").filter(func(n: Node) -> bool:return n.get_parent()==current_scene)
	var descansos := get_nodes_in_group("puntos_descanso").filter(func(n: Node) -> bool:return n.get_parent()==current_scene)
	verificar(costeras.size()==2 and descansos.size()==2,"dos tabernas costeras sustituyen a los dos bancos; Riscabruna conserva la suya")
	var matas_interiores := 0
	for lote: MultiMeshInstance3D in current_scene.get_node("Pasto").get_children():
		for i in lote.multimesh.instance_count:
			var p := lote.to_global(lote.multimesh.get_instance_transform(i).origin)
			for edificio: Node3D in [junco,albor]:
				var local := edificio.to_local(p)
				if absf(local.x)<edificio.planta.x*.5 and absf(local.z)<edificio.planta.y*.5:matas_interiores += 1
	verificar(matas_interiores==0,"el reparto de pasto no atraviesa los pisos interiores")
	await probar_taberno("DescansoJunco","01_junco")
	var gestor: Node = root.get_node("Encargos")
	var registros: Array[Dictionary] = []
	for id: StringName in preload("res://encargos/cadenas/puerto_junco.tres").encargos:
		var encargo: Resource = load("res://encargos/%s.tres"%id)
		registros.append({"id":String(id),"estado":3,"avance":encargo.cantidad,"elementos":[]})
	gestor.desde_diccionario({"encargos":registros})
	gestor.aceptar(preload("res://encargos/la_voz_desenmascara_al_impostor.tres"))
	verificar(current_scene.get_node("AccesoAlbor").abierto,"Albor abre tras las siete entregas, solo en la prueba")
	await probar_taberno("DescansoAlbor","02_albor")
	# Continuar dentro de la sala debe restaurar también la vista, sin modificar el formato del guardado.
	jugador.teletransportar(albor.punto_de_atencion())
	await fisica(20)
	jugador.pv_actuales = 9
	guardado.automatico = true
	verificar(guardado.guardar(),"guardado aislado dentro de la taberna")
	verificar(guardado.cargar(),"continuar desde la taberna")
	await scene_changed
	await fisica(30)
	jugador = current_scene.get_node("Jugador")
	albor = current_scene.get_node("DescansoAlbor")
	verificar(albor.en_interior and not albor.get_node("Exterior").visible,"continuar reconstruye el interior")
	verificar(jugador.pv_actuales==9 and jugador.is_on_floor(),"continuar conserva PV y apoyo en el piso")
	verificar(current_scene.get_node("AccesoAlbor").abierto,"continuar conserva las entregas y acceso")
	await foto("03_continuar_en_taberna")
	guardado.automatico = false
	current_scene.queue_free()
	await cuadros(5)
	Sonido._cache.clear()
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo):DirAccess.remove_absolute(ruta+sufijo)
	print("TABERNAS_FINAL: ",comprobaciones," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
