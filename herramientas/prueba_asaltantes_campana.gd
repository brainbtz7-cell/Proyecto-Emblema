extends SceneTree
## Reconocimiento y emboscada: retirada, derrota, bajas únicas y descanso sin reposición de misión.
const MERMAR := preload("res://encargos/puerto_junco_guardia_asaltantes.tres")
var jugador: CharacterBody3D
var interfaz: Node
var guardado: Node
var panel: Control
var total := 0
var fallos := 0
var salida := "../AsaltantesV2/Activacion"

func _initialize() -> void:call_deferred("correr")
func verificar(valor: bool, texto: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("ASALTANTES_CAMPANA: ",texto," = ",valor)
func cuadros(n := 6) -> void:
	for i in n:await process_frame
func fisica(n := 12) -> void:
	for i in n:await physics_frame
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
func turno() -> void:
	var limite := Time.get_ticks_msec()+12000
	while panel._ocupado and Time.get_ticks_msec()<limite:await process_frame
	verificar(Time.get_ticks_msec()<limite,"animación y respuesta terminan")
func abrir(rival: CharacterBody3D) -> void:
	rival.set_physics_process(false)
	jugador.teletransportar(rival.global_position+Vector3(1.4,.1,0))
	await fisica(20)
	await create_timer(.3).timeout
	await tecla(KEY_E)
	await cuadros(10)
	verificar(panel.visible and not panel._usando_legado,"E abre asaltante en v2")
	await turno()
func ganar() -> void:
	panel.motor.rival.pv = 1
	panel.motor.tirar = func(caras: int) -> int:return caras
	panel._atacar.pressed.emit()
	var limite := Time.get_ticks_msec()+12000
	while panel.visible and Time.get_ticks_msec()<limite:await process_frame
	await create_timer(.3).timeout
	verificar(not panel.visible and not interfaz.ocupada(),"victoria retorna automáticamente")
func detener_grupo() -> void:
	for criatura: CharacterBody3D in current_scene.get_node("Asaltantes").get_children().filter(func(n: Node) -> bool: return n is CharacterBody3D):
		criatura.set_physics_process(false)

func correr() -> void:
	Sonido.silencio = true
	guardado = root.get_node("Guardado")
	guardado.automatico = false
	var ruta := "res://.godot/asaltantes_campana_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	guardado.reiniciar_progreso()
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():salida = args[0]
	DirAccess.make_dir_recursive_absolute(salida)
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await fisica(35)
	jugador = current_scene.get_node("Jugador")
	interfaz = root.get_node("Interfaz")
	panel = interfaz.combate
	guardado.automatico = true
	var encargos: Node = root.get_node("Encargos")
	var antecedentes: Array[Dictionary] = []
	for id in ["puerto_junco_pescador_lomos","puerto_junco_jefe_defensas","puerto_junco_pescador_cuero"]:
		var encargo := load("res://encargos/%s.tres"%id) as Encargo
		antecedentes.append({"id":id,"estado":3,"avance":encargo.cantidad,"elementos":[]})
	encargos.desde_diccionario({"encargos":antecedentes})
	encargos.aceptar(MERMAR)
	await fisica(20)
	var grupo: Node3D = current_scene.get_node("Asaltantes")
	verificar(grupo._vivos()==7,"siete exploradores exclusivos de misión")
	detener_grupo()
	for rival: CharacterBody3D in grupo.get_children().filter(func(n: Node) -> bool: return n is CharacterBody3D):
		verificar(rival.ficha_de_combate!=null and rival.ficha_de_combate.nivel==2 and rival.ficha_de_combate.salud==18 and rival.ficha_de_combate.armadura==1,"ficha reforzada presente en campaña")
	var rival: CharacterBody3D = grupo.get_children().filter(func(n: Node) -> bool: return n is CharacterBody3D)[0]
	var clave: String = rival.clave_de_experiencia
	var referencia: WeakRef = weakref(rival)
	var xp: float = jugador.progreso.porcentaje
	await abrir(rival)
	verificar(panel._retirada.visible and root.get_visible_rect().encloses(panel._retirada.get_global_rect()),"retirada visible y dentro de pantalla")
	panel.motor.tirar = func(caras: int) -> int:return caras
	panel._guardia.pressed.emit()
	panel._retirarse()
	verificar(panel.visible,"no permite retirarse durante la resolución")
	await turno()
	var herida: int = panel.motor.jugador.pv
	await foto("retirada_disponible")
	panel._retirada.pressed.emit()
	await cuadros(10)
	verificar(not panel.visible and is_instance_valid(referencia.get_ref()) and grupo._vivos()==7,"retirada conserva al enemigo")
	verificar(jugador.pv_actuales==herida and herida<jugador.salud_maxima(),"retirada conserva heridas reales")
	var retirado: Dictionary = guardado._leer(ruta)
	verificar(not retirado.is_empty() and retirado.escenarios[current_scene.scene_file_path].Jugador.pv==herida,"retirada guarda automáticamente los PV restantes")
	verificar(jugador.progreso.porcentaje==xp and encargos.avance_de(MERMAR)==0,"retirada sin EXP, avance ni baja")
	jugador.pv_actuales = 2 # Solo para comprobar la derrota sin una batalla prolongada.
	await abrir(rival)
	panel.motor.tirar = func(caras: int) -> int:return caras
	panel._guardia.pressed.emit()
	await turno()
	verificar(panel.motor.fase==MotorDeCombate.Fase.DERROTA and panel._reintentar.visible and not panel._retirada.visible,"derrota conserva reintento y oculta retirada")
	panel._retirarse()
	verificar(panel.visible and is_instance_valid(rival),"no se confunde derrota con victoria o retirada")
	panel._reintentar.pressed.emit()
	await turno()
	verificar(panel.motor.jugador.pv==2 and panel.motor.historial.is_empty(),"reintento conserva PV de entrada y reinicia estados")
	await ganar()
	verificar(not is_instance_valid(referencia.get_ref()) and encargos.avance_de(MERMAR)==1 and grupo._vivos()==6,"victoria registra una baja y un avance")
	verificar(jugador.progreso.porcentaje>xp,"victoria concede EXP")
	xp = jugador.progreso.porcentaje
	verificar(guardado.guardar() and guardado.cargar(),"guardar y continuar con baja y EXP")
	await scene_changed
	await fisica(35)
	jugador = current_scene.get_node("Jugador")
	grupo = current_scene.get_node("Asaltantes")
	detener_grupo()
	verificar(grupo._vivos()==6 and encargos.avance_de(MERMAR)==1 and is_equal_approx(jugador.progreso.porcentaje,xp),"continuar conserva población, misión y experiencia")
	verificar(grupo.get_children().filter(func(n: Node) -> bool: return n is CharacterBody3D).all(func(n: Node) -> bool:return n.clave_de_experiencia!=clave),"punto derrotado sigue vacío")
	jugador.teletransportar(current_scene.get_node("DescansoJunco").punto_de_atencion())
	await fisica(22)
	await tecla(KEY_E)
	verificar(interfaz.dialogo.abierto,"taberna responde con E")
	interfaz.dialogo._terminar_de_escribir()
	await cuadros()
	interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(0).pressed.emit()
	await cuadros(10)
	interfaz.dialogo._terminar_de_escribir()
	interfaz.dialogo._seguir_dialogo()
	await cuadros(12)
	detener_grupo()
	verificar(grupo._vivos()==6 and jugador.pv_actuales==jugador.salud_maxima(),"descanso cura y no repone al reconocimiento")
	var reaparecido: CharacterBody3D
	for criatura: CharacterBody3D in grupo.get_children().filter(func(n: Node) -> bool: return n is CharacterBody3D):
		if reaparecido==null:reaparecido = criatura
	verificar(reaparecido!=null and reaparecido.clave_de_experiencia!=clave and reaparecido.ficha_de_combate.salud==18,"solo quedan otros exploradores con su ficha reforzada")
	verificar(encargos.avance_de(MERMAR)==1 and is_equal_approx(jugador.progreso.porcentaje,xp),"descansar no duplica avance ni experiencia")
	# Agresión por nivel: los demás rivales permanecen quietos para aislar este punto.
	jugador.nivel_de_prueba = 1
	jugador.teletransportar(reaparecido.global_position+Vector3(1.6,.1,0))
	reaparecido.set_physics_process(true)
	await fisica(22)
	verificar(panel.visible and not panel._usando_legado,"agresión de nivel 1 inicia el motor actualizado")
	await turno()
	panel._retirada.pressed.emit()
	await cuadros()
	reaparecido.set_physics_process(false)
	jugador.nivel_de_prueba = 2
	# Precondiciones temporales del encuentro de misión; no se modifican sus requisitos.
	var cadena: CadenaDeEncargos = preload("res://encargos/cadenas/puerto_junco.tres")
	var registros: Array[Dictionary] = []
	for i in 4:
		var encargo := load("res://encargos/%s.tres"%cadena.encargos[i]) as Encargo
		registros.append({"id":String(encargo.id),"estado":3,"avance":encargo.cantidad,"elementos":[]})
	encargos.desde_diccionario({"encargos":registros})
	var emboscada: Node3D = current_scene.get_node("Emboscada")
	verificar(encargos.puede_aceptar(emboscada.encargo),"emboscada respeta desbloqueos")
	encargos.aceptar(emboscada.encargo)
	emboscada.revelacion = "" # La advertencia se comprueba en prueba_correcciones_costa.
	jugador.recuperar_vida()
	jugador.teletransportar(emboscada.global_position+Vector3(0,.3,1))
	for i in 3:
		var limite := Time.get_ticks_msec()+12000
		while (not panel.visible or panel._ocupado) and Time.get_ticks_msec()<limite:await process_frame
		verificar(panel.visible and not panel._usando_legado and interfaz.en_secuencia,"emboscada inicia duelo consecutivo en v2")
		if not panel.visible:break
		var unico: CharacterBody3D = emboscada._rivales[i]
		verificar(unico.ficha_de_combate!=null and not unico.clave_de_derrota_unica.is_empty(),"emboscada hereda ficha y conserva clave única")
		panel.motor.rival.pv = 1
		panel.motor.tirar = func(caras: int) -> int:return caras
		panel._atacar.pressed.emit()
		limite = Time.get_ticks_msec()+12000
		while encargos.avance_de(emboscada.encargo)<i+1 and Time.get_ticks_msec()<limite:await process_frame
		verificar(encargos.avance_de(emboscada.encargo)==i+1,"victoria única suma una vez en emboscada")
	await create_timer(.4).timeout
	verificar(not panel.visible and not interfaz.ocupada(),"regresa a explorar únicamente al terminar los tres duelos")
	await foto("caleta_tras_descanso")
	guardado.automatico = false
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo):DirAccess.remove_absolute(ruta+sufijo)
	current_scene.queue_free()
	await cuadros()
	Sonido._cache.clear()
	print("ASALTANTES_CAMPANA_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
