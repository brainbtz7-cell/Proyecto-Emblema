extends SceneTree
## Dos visitas, pasos físicos, advertencia cancelable, escolta y secuencia mixta persistente.
const RESCATE := preload("res://encargos/puerto_junco_tablon_rescate.tres")
const MAREA := preload("res://encargos/puerto_junco_ultima_marea.tres")
var total := 0
var fallos := 0
var jugador: CharacterBody3D
var rama: Node3D
var interfaz: Node
var gestor: Node
var guardado: Node
var ruta := ""

func _initialize() -> void: correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	total += 1
	if not valor: fallos += 1
	print("RAMA: ",texto," = ",valor)
func fisica(n := 12) -> void:
	for i in n: await physics_frame
func cuadros(n := 6) -> void:
	for i in n: await process_frame
func enlazar() -> void:
	jugador = current_scene.get_node("Jugador")
	rama = current_scene.get_node("RamaKlaimyr")
func soltar() -> void:
	for a in ["mover_derecha","mover_izquierda","mover_atras","mover_adelante"]: Input.action_release(a)
func mover(d: Vector3) -> void:
	Input.action_press("mover_derecha",maxf(0,d.x))
	Input.action_press("mover_izquierda",maxf(0,-d.x))
	Input.action_press("mover_atras",maxf(0,d.z))
	Input.action_press("mover_adelante",maxf(0,-d.z))
func iniciar_paso(paso: Node3D) -> void:
	if not paso.has_node("Limite"):
		jugador.teletransportar(paso.global_position+Vector3(0,.15,1.1))
		await fisica(15)
		await create_timer(.25).timeout
		for presionado in [true,false]:
			var e := InputEventKey.new()
			e.physical_keycode = KEY_E
			e.keycode = KEY_E
			e.pressed = presionado
			Input.parse_input_event(e)
			await cuadros(3)
		return
	jugador.camara.rotation.y = 0
	jugador.teletransportar(paso.global_position+paso.global_basis.z*3+Vector3.UP*.12)
	await fisica(12)
	mover(-paso.global_basis.z)
	var limite := Time.get_ticks_msec()+6000
	while not interfaz.en_travesia and not interfaz.dialogo.abierto and Time.get_ticks_msec()<limite: await physics_frame
	soltar()
func cruzar(paso: Node3D, combate := false) -> void:
	await iniciar_paso(paso)
	var limite := Time.get_ticks_msec()+8000
	while interfaz.en_travesia and Time.get_ticks_msec()<limite: await process_frame
	if not combate:
		while interfaz.ocupada() and Time.get_ticks_msec()<limite: await process_frame
	await fisica(8)
func elegir(indice: int) -> void:
	interfaz.dialogo._terminar_de_escribir()
	await cuadros()
	interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(indice).pressed.emit()
	await cuadros()
func avanzar_dialogo() -> void:
	interfaz.dialogo._terminar_de_escribir()
	interfaz.dialogo._seguir_dialogo()
	await create_timer(.25).timeout
func esperar_turno() -> void:
	var limite := Time.get_ticks_msec()+10000
	while (not interfaz.combate.visible or interfaz.combate._ocupado) and Time.get_ticks_msec()<limite: await process_frame
func ganar() -> void:
	await esperar_turno()
	var panel: Control = interfaz.combate
	verificar(panel.visible and not panel._usando_legado,"duelo de la incursión en el formato compartido")
	if not panel.visible: return
	panel.motor.rival.pv = 1
	panel.motor.tirar = func(caras: int) -> int: return caras
	panel._accion("atacar")
	var limite := Time.get_ticks_msec()+10000
	while panel._ocupado and Time.get_ticks_msec()<limite: await process_frame
	await create_timer(.08).timeout

func correr() -> void:
	Sonido.silencio = true
	seed(12022026)
	guardado = root.get_node("Guardado")
	gestor = root.get_node("Encargos")
	interfaz = root.get_node("Interfaz")
	guardado.automatico = false
	ruta = "res://.godot/rama_klaimyr_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	guardado.reiniciar_progreso()
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await fisica(30)
	enlazar()
	interfaz.combate.pausa_de_resultado = .01
	interfaz.combate.pausa_de_victoria = .03
	verificar(rama.etapas.size()==9,"Caleta tres etapas, Campamento una y Bastión cinco")
	for i in 9:
		verificar(rama.etapas[i].is_in_group("regiones_de_ambiente"),"región propia de la etapa "+str(i+1))
		if i>0: verificar(rama.etapas[i].global_position.distance_to(rama.etapas[i-1].global_position)>300,"siguiente etapa fuera de vista y niebla")
		if i<8:
			verificar(rama.etapas[i].get_node("SalidaEste").has_node("DestinoEnSuelo")==(i in [2,3]),"rótulo de piso solo al cambiar SubZona, salida "+str(i+1))
	verificar(not rama.acceso_caleta._zona.disponible,"ruta al rescate bloqueada antes de su misión")
	var filas: Array[Dictionary] = []
	var cadena: CadenaDeEncargos = preload("res://encargos/cadenas/puerto_junco.tres")
	for i in 5:
		var e := load("res://encargos/%s.tres"%cadena.encargos[i]) as Encargo
		filas.append({"id":str(e.id),"estado":3,"avance":e.cantidad,"elementos":[]})
	gestor.desde_diccionario({"encargos":filas})
	gestor.aceptar(RESCATE)
	verificar(rama.acceso_caleta._zona.disponible and not gestor.puede_aceptar(MAREA),"primera visita solo con rescate activo")
	await cruzar(rama.acceso_caleta)
	verificar(jugador.global_position.distance_to(rama.entradas_oeste[0].global_position)<1,"cruce físico desde la ribera carga el punto de entrada de Caleta")
	for i in range(0,7):
		await cruzar(rama.etapas[i].get_node("SalidaEste"))
		verificar(Suelo.region_en(jugador,jugador.global_position)==rama.etapas[i+1],"avance automático de etapa "+str(i+1))
	var rescate: Node3D = current_scene.get_node("Rescate")
	var encuentro: Node3D = current_scene.get_node("UltimaMarea")
	verificar(rescate.global_position.distance_to(rama.etapas[7].global_position)<2 and rescate._jefe.visible,"cautivo dentro del Bastión, en su cámara")
	verificar(encuentro._rivales.is_empty() and not rama.etapas[7].get_node("SalidaEste")._zona.disponible,"capitán y núcleo reservados para la segunda visita")
	jugador.teletransportar(rescate.global_position+Vector3(0,.1,1.8))
	await fisica(15)
	var evento := InputEventKey.new()
	evento.keycode = KEY_E
	evento.physical_keycode = KEY_E
	evento.pressed = true
	Input.parse_input_event(evento)
	await cuadros()
	evento = evento.duplicate()
	evento.pressed = false
	Input.parse_input_event(evento)
	verificar(gestor.contado(RESCATE,&"liberar") and rescate._siguiendo,"E libera al jefe y activa su seguimiento")
	if not rescate._siguiendo:
		print("RAMA_ABORTADA: no se liberó al jefe")
		quit(1)
		return
	await avanzar_dialogo()
	for i in range(7,-1,-1):
		await cruzar(rama.etapas[i].get_node("SalidaOeste"))
		verificar(jugador.global_position.distance_to(rescate._jefe.global_position)<5,"acompañante conserva el retorno entre etapas")
	jugador.teletransportar(Vector3(74,2,33))
	await fisica(25)
	verificar(gestor.estado_de(RESCATE)==3 and gestor.puede_aceptar(MAREA),"regreso del jefe entrega rescate y desbloquea la segunda visita")
	gestor.aceptar(MAREA)
	await cruzar(rama.acceso_caleta)
	for i in range(0,3): await cruzar(rama.etapas[i].get_node("SalidaEste"))
	await iniciar_paso(rama.acceso_bastion)
	verificar(interfaz.dialogo.abierto and not interfaz.en_travesia,"advertencia antes del fundido hacia el Bastión")
	verificar("bien" in rama.acceso_bastion.advertencia,"aviso de preparación y peligro configurable")
	await elegir(1)
	await create_timer(.3).timeout
	verificar(Suelo.region_en(jugador,jugador.global_position)==rama.etapas[3] and not interfaz.ocupada(),"cancelar deja volver a prepararse en el Campamento")
	await iniciar_paso(rama.acceso_bastion)
	await elegir(0)
	await create_timer(1.7).timeout
	verificar(Suelo.region_en(jugador,jugador.global_position)==rama.etapas[4],"confirmar entra en la primera cámara, sin buceo")
	for i in range(4,8): await cruzar(rama.etapas[i].get_node("SalidaEste"),i==7)
	await esperar_turno()
	encuentro = current_scene.get_node("UltimaMarea")
	verificar(encuentro._rivales.size()==3 and interfaz.en_secuencia,"entrada al núcleo inicia dos soldados y capitán")
	verificar(interfaz.combate.motor.rival.datos.species=="Soldado Klaimyr","primer combate contra soldado")
	interfaz.combate.motor.jugador.pv = 22
	await ganar()
	verificar(encuentro._vencidos.size()==1 and gestor.avance_de(MAREA)==0,"primer soldado queda registrado sin cumplir la misión del capitán")
	var xp: Dictionary = jugador.progreso.a_diccionario()
	verificar(guardado.guardar() and guardado.cargar(),"continuar a mitad de la incursión en archivo aislado")
	await scene_changed
	await fisica(10)
	enlazar()
	encuentro = current_scene.get_node("UltimaMarea")
	await esperar_turno()
	verificar(encuentro.pendientes()==2 and jugador.progreso.a_diccionario()==xp,"continuar conserva el soldado vencido y no repite su EXP")
	verificar(interfaz.en_secuencia and jugador.recuperar_vida()==0,"continuar mantiene el bloqueo y no regala curación entre duelos")
	verificar(interfaz.combate.motor.jugador.pv==22,"vida conservada al continuar la secuencia")
	verificar(interfaz.combate.motor.rival.datos.species=="Soldado Klaimyr","segundo combate contra soldado")
	interfaz.combate.motor.jugador.pv = 20
	await ganar()
	await esperar_turno()
	verificar(interfaz.combate.motor.rival.datos.species=="Capitán Klaimyr" and gestor.avance_de(MAREA)==0,"tercer combate contra capitán, único objetivo final")
	verificar(interfaz.combate.motor.jugador.pv==20 and not interfaz.combate._permite_retirada,"sin pausa libre y con la vida del combate anterior")
	verificar(interfaz.combate.motor.datos.rules.limiteTurnosPropios==15,"capitán conserva su límite de quince turnos")
	await ganar()
	await create_timer(.4).timeout
	verificar(gestor.estado_de(MAREA)==2 and gestor.avance_de(MAREA)==1 and encuentro.pendientes()==0,"capitán completa una vez la misión tras tres victorias")
	verificar(not interfaz.en_secuencia and not interfaz.combate.visible,"retorno automático al explorar al terminar la cadena")
	call_group("manadas","reponer_tras_descanso")
	verificar(encuentro.pendientes()==0,"descanso no repone soldados o capitán de misión")
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo): DirAccess.remove_absolute(ruta+sufijo)
	print("RAMA_FINAL: %d comprobaciones · %d fallos"%[total,fallos])
	quit(0 if fallos==0 else 1)
