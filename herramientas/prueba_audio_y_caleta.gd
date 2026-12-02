extends SceneTree
## Mezcla real del ambiente y encuentro manual con Klaimyr, con guardado aislado.
const SALBRUMA := "res://mundo/salbruma/salbruma.tscn"
const MERMAR := preload("res://encargos/puerto_junco_guardia_asaltantes.tres")
var jugador: CharacterBody3D
var interfaz: Node
var guardado: Node
var ambiente: Node
var fallos := 0
var comprobaciones := 0
var salida := "../AudioYCaleta"
var ruta := ""

func _initialize() -> void:call_deferred("correr")

func verificar(valor: bool,texto: String) -> void:
	comprobaciones += 1
	if not valor:fallos += 1
	print("AUDIO_CALETA: ",texto," = ",valor)

func fisica(n := 10) -> void:
	for i in n:await physics_frame

func cuadros(n := 6) -> void:
	for i in n:await process_frame

func punto(p: Vector2) -> Vector3:
	return Vector3(p.x,Suelo.altura_en(jugador,p.x,p.y)+.08,p.y)

func foto(nombre: String) -> void:
	if DisplayServer.get_name()=="headless":return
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

func terminar_victoria() -> void:
	var panel: Control = interfaz.combate
	var limite := Time.get_ticks_msec()+10000
	while panel._ocupado and Time.get_ticks_msec()<limite:await process_frame
	panel.motor.rival.pv = 1
	panel.motor.tirar = func(caras: int) -> int:return caras
	panel._accion("atacar")
	limite = Time.get_ticks_msec()+10000
	while interfaz.ocupada() and Time.get_ticks_msec()<limite:await process_frame
	await cuadros()
	verificar(not interfaz.combate.visible and not interfaz.ocupada(),"victoria devuelve a exploración sin confirmación")

func probar_agua() -> void:
	var anterior := -100.0
	var distancia_anterior := INF
	for x: float in [60.0,72.0,82.0,90.0,104.0]:
		jugador.teletransportar(punto(Vector2(x,27)))
		await create_timer(1.8).timeout
		var volumen: float = ambiente.olas.volume_db
		var distancia: float = ambiente.distancia_al_agua
		print("MUESTRA_AGUA: x=",x," distancia=",distancia," db=",volumen," pausado=",ambiente.olas.stream_paused)
		verificar(volumen>=anterior-.15 and distancia<=distancia_anterior+.15,"el agua crece al acercarse desde la calle al muelle: "+str(x))
		verificar(volumen<=ambiente.perfil.olas_db+.01,"el volumen nunca supera el máximo reducido")
		if x==60:verificar(ambiente.olas.stream_paused and is_inf(distancia),"olas en silencio lejos de la orilla")
		anterior = volumen
		distancia_anterior = distancia
	verificar(ambiente.olas.volume_db>ambiente.perfil.olas_db-.2 and not ambiente.olas.stream_paused,"agua audible y discreta en el muelle")
	var antes: float = ambiente.distancia_al_agua
	var volumen_antes: float = ambiente.olas.volume_db
	var altura_antes: float = jugador.global_position.y
	Input.action_press("saltar")
	await fisica(2)
	Input.action_release("saltar")
	await create_timer(.25).timeout
	verificar(jugador.global_position.y>altura_antes+.2,"prueba el volumen durante un salto real")
	verificar(is_equal_approx(antes,ambiente.distancia_al_agua) and ambiente.olas.volume_db<=volumen_antes+.15,"saltar no acerca el ambiente del agua ni lo amplifica")
	await fisica(65)
	jugador.camara.rotation.y += PI*.75
	jugador.camara.distancia = 13.0
	await create_timer(.6).timeout
	verificar(is_equal_approx(antes,ambiente.distancia_al_agua),"la distancia depende del personaje y no de la cámara")
	Sonido.iniciar_ambiente(self)
	Sonido.iniciar_ambiente(self)
	verificar(get_nodes_in_group("ambiente_de_exploracion").size()==1,"iniciar de nuevo no duplica los bucles")
	var terreno: Node3D = current_scene.get_node("Terreno")
	var agua: MeshInstance3D = current_scene.get_node("Agua")
	var arroyo := Vector2(-29,23)
	verificar(ambiente.medir_distancia(Vector3(arroyo.x,0,arroyo.y),terreno,agua)<1,"detecta también agua interior del arroyo")
	verificar(is_inf(ambiente.medir_distancia(Vector3(104,40,27),terreno,agua)),"altura sobre el agua también atenúa")
	var taberna: Node3D = current_scene.get_node("DescansoJunco")
	jugador.teletransportar(taberna.punto_de_atencion())
	await create_timer(2.75).timeout # Incluye la consulta y el fundido completo desde el volumen del muelle.
	verificar(taberna.en_interior and ambiente.viento.volume_db<-46,"taberna atenúa el ambiente exterior")
	verificar(ambiente.olas.stream_paused,"sin olas constantes dentro de Junco")
	Sonido.silencio = true
	await cuadros()
	verificar(ambiente.olas.stream_paused and ambiente.viento.stream_paused,"silencio general detiene ambos ambientes")
	Sonido.silencio = false
	await create_timer(.5).timeout
	verificar(not ambiente.viento.stream_paused,"quitar silencio recupera el ambiente sin duplicarlo")

func probar_klaimyr() -> void:
	var grupo: Node3D = current_scene.get_node("Asaltantes")
	verificar(grupo._vivos()==0,"sin reconocimiento antes de su misión")
	var encargos: Node = root.get_node("Encargos")
	var antecedentes: Array[Dictionary] = []
	for id in ["puerto_junco_pescador_lomos","puerto_junco_jefe_defensas","puerto_junco_pescador_cuero"]:
		var encargo := load("res://encargos/%s.tres"%id) as Encargo
		antecedentes.append({"id":id,"estado":3,"avance":encargo.cantidad,"elementos":[]})
	encargos.desde_diccionario({"encargos":antecedentes})
	encargos.aceptar(MERMAR)
	await fisica(20)
	verificar(grupo._vivos()==7,"siete exploradores exclusivos de misión en Junco")
	for rival: CharacterBody3D in grupo.get_children().filter(func(n: Node) -> bool: return n is CharacterBody3D):
		verificar(rival.visible and rival.get_node_or_null("Interactuable")!=null,"Klaimyr visible e interactuable")
		verificar(rival.global_position.y>.1 and rival.global_position.distance_to(grupo.global_position)<32,"aparición en tierra dentro de Junco")
	var rival: CharacterBody3D = grupo.get_children().filter(func(n: Node) -> bool: return n is CharacterBody3D)[0]
	rival.set_physics_process(false)
	var clave: StringName = rival.clave_de_derrota_unica
	var referencia: WeakRef = weakref(rival)
	jugador.nivel_de_prueba = 2
	jugador.teletransportar(punto(Vector2(rival.global_position.x,rival.global_position.z+1.8)))
	jugador.camara.rotation.y = 0
	jugador.camara.distancia = 7.0
	await fisica(25)
	rival.set_physics_process(true)
	await fisica(20)
	verificar(not interfaz.combate.visible,"nivel 2 conserva la regla de no agresión automática del rival de nivel 1")
	var zona: Area3D = jugador.get_node("Alcance")
	verificar(zona._a_mano==rival.get_node("Interactuable"),"E selecciona el Klaimyr cercano")
	await foto("01_klaimyr_caleta")
	await tecla(KEY_E)
	await cuadros(12)
	verificar(interfaz.combate.visible and not interfaz.combate._usando_legado,"E inicia combate v2 desde nivel 2")
	if interfaz.combate.visible:
		var entorno: Node3D = interfaz.combate.arena.entorno
		verificar(entorno.terreno==current_scene.get_node("Terreno") and entorno.nombre=="Puerto Junco","arena usa el suelo y fondo de Junco")
		var copia: Node3D = interfaz.combate.arena.modelo_propio
		verificar(absf(copia.position.y-entorno.altura(copia.position.x,copia.position.z,-99))<.02,"combatiente apoyado sobre el suelo local de Junco")
		await foto("02_combate_klaimyr")
		await terminar_victoria()
	verificar(not is_instance_valid(referencia.get_ref()),"el derrotado desaparece")
	verificar(encargos.avance_de(MERMAR)==1,"la victoria cuenta una vez para Mermar sus filas")
	verificar(encargos.contado(MERMAR,clave),"la baja persiste en su punto original")
	guardado.automatico = true
	verificar(guardado.guardar() and guardado.cargar(),"guardar y continuar con la baja en archivo temporal")
	await scene_changed
	await fisica(35)
	jugador = current_scene.get_node("Jugador")
	grupo = current_scene.get_node("Asaltantes")
	verificar(grupo._vivos()==6 and encargos.avance_de(MERMAR)==1,"continuar conserva baja y avance")
	verificar(get_nodes_in_group("ambiente_de_exploracion").size()==1,"continuar conserva un solo ambiente")
	jugador.teletransportar(current_scene.get_node("DescansoJunco").punto_de_atencion())
	await fisica(20)
	await tecla(KEY_E)
	verificar(interfaz.dialogo.abierto,"descanso disponible con E dentro de la taberna")
	if interfaz.dialogo.abierto:
		interfaz.dialogo._terminar_de_escribir()
		await cuadros()
		interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(0).pressed.emit()
		await cuadros(10)
		interfaz.dialogo._terminar_de_escribir()
		interfaz.dialogo._seguir_dialogo()
		await create_timer(.3).timeout
	verificar(grupo._vivos()==6,"descansar no repone a los exploradores de misión")
	# Los encuentros únicos reutilizan la zona heredada, sin sumar otra conexión o premio.
	for nombre: String in ["Emboscada","UltimaMarea"]:
		var encuentro: Node3D = current_scene.get_node(nombre)
		var unico: CharacterBody3D = encuentro.escena_del_rival.instantiate()
		encuentro._agregar_interaccion(unico)
		verificar(unico.find_children("*","Area3D",false,false).filter(func(n: Node) -> bool:return n.name=="Interactuable").size()==1,"encuentro único reutiliza una sola zona: "+nombre)
		unico.free()
	# La agresión original a nivel 1 sigue funcionando sin pulsar E.
	rival = grupo.get_children().filter(func(n: Node) -> bool: return n is CharacterBody3D)[0]
	jugador.nivel_de_prueba = 1
	jugador.teletransportar(punto(Vector2(rival.global_position.x,rival.global_position.z+1.6)))
	await fisica(25)
	verificar(interfaz.combate.visible,"nivel 1 conserva el ataque automático")
	if interfaz.combate.visible:
		var limite := Time.get_ticks_msec()+10000
		while interfaz.combate._ocupado and Time.get_ticks_msec()<limite:await process_frame
		interfaz.combate._retirada.pressed.emit()
		await create_timer(1).timeout
	guardado.automatico = false

func correr() -> void:
	seed(28112026)
	guardado = root.get_node("Guardado")
	interfaz = root.get_node("Interfaz")
	guardado.automatico = false
	ruta = "res://.godot/audio_caleta_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	guardado.reiniciar_progreso()
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():salida = args[0]
	DirAccess.make_dir_recursive_absolute(salida)
	change_scene_to_file(SALBRUMA)
	await scene_changed
	await fisica(35)
	jugador = current_scene.get_node("Jugador")
	ambiente = get_first_node_in_group("ambiente_de_exploracion")
	verificar(ambiente!=null,"controlador de audio cargado durante la exploración")
	if ambiente:
		await probar_agua()
		await probar_klaimyr()
	change_scene_to_file("res://interfaz/menu_principal.tscn")
	await scene_changed
	await create_timer(2.5).timeout
	if ambiente:verificar(ambiente.olas.stream_paused and ambiente.viento.stream_paused,"regresar al menú silencia el ambiente")
	Sonido.silencio = true
	if is_instance_valid(Sonido._ambiente):Sonido._ambiente.queue_free()
	Sonido._ambiente = null
	for voz in Sonido._voces+Sonido._voces_planas:
		if is_instance_valid(voz):voz.queue_free()
	Sonido._voces.clear()
	Sonido._voces_planas.clear()
	await cuadros()
	Sonido._cache.clear()
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo):DirAccess.remove_absolute(ruta+sufijo)
	print("AUDIO_CALETA_FINAL: ",comprobaciones," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
