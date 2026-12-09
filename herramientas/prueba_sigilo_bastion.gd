extends SceneTree
## Ruta real sin ser visto, detección con obstáculos, combate, retorno y partidas históricas.
const RESCATE := preload("res://encargos/puerto_junco_tablon_rescate.tres")
const MAREA := preload("res://encargos/puerto_junco_ultima_marea.tres")
const JUNCO := preload("res://encargos/cadenas/puerto_junco.tres")
const ESCENA := "res://mundo/salbruma/salbruma.tscn"
var total := 0
var fallos := 0
var jugador: CharacterBody3D
var rama: Node3D
var incursion: Node3D
var gestor: Node
var interfaz: Node
var guardado: Node
var ruta := ""
func _initialize() -> void: correr.call_deferred()
func verificar(v: bool,texto: String) -> void:
	total += 1
	if not v: fallos += 1
	print("SIGILO: ",texto," = ",v)
func fisica(n := 12) -> void:
	for i in n: await physics_frame
func cuadros(n := 5) -> void:
	for i in n: await process_frame
func enlazar() -> void:
	jugador = current_scene.get_node("Jugador")
	rama = current_scene.get_node("RamaKlaimyr")
	incursion = rama.incursion
func mover(d: Vector3) -> void:
	Input.action_press("mover_derecha",maxf(0,d.x))
	Input.action_press("mover_izquierda",maxf(0,-d.x))
	Input.action_press("mover_atras",maxf(0,d.z))
	Input.action_press("mover_adelante",maxf(0,-d.z))
func soltar() -> void:
	for a in ["mover_derecha","mover_izquierda","mover_atras","mover_adelante","correr"]: Input.action_release(a)
func tecla() -> void:
	for estado in [true,false]:
		var e := InputEventKey.new()
		e.keycode = KEY_E
		e.physical_keycode = KEY_E
		e.pressed = estado
		Input.parse_input_event(e)
		await cuadros(3)
func elegir(indice: int) -> void:
	interfaz.dialogo._terminar_de_escribir()
	await cuadros()
	var opciones: Control = interfaz.dialogo.get_node("Caja/Columna/Opciones")
	verificar(opciones.get_child_count()>indice,"opción disponible: %d"%indice)
	if opciones.get_child_count()>indice: opciones.get_child(indice).pressed.emit()
	await cuadros()
func avanzar() -> void:
	interfaz.dialogo._terminar_de_escribir()
	interfaz.dialogo._seguir_dialogo()
	await cuadros()
func anteriores() -> Array[Dictionary]:
	var filas: Array[Dictionary] = []
	for i in 5:
		var e := load("res://encargos/%s.tres"%JUNCO.encargos[i]) as Encargo
		filas.append({"id":str(e.id),"estado":3,"avance":e.cantidad,"elementos":[]})
	return filas
func cargar_escena() -> void:
	change_scene_to_file(ESCENA)
	await scene_changed
	await fisica(30)
	enlazar()
	interfaz.combate.pausa_de_resultado = .01
	interfaz.combate.pausa_de_victoria = .03
func cerca(p: Vector3) -> void:
	jugador.teletransportar(rama.recinto.to_global(p))
	jugador.camara.rotation.y = 0
	await fisica()
func caminar(p: Vector3,texto: String) -> bool:
	var objetivo: Vector3 = rama.recinto.to_global(p)
	var fin := Time.get_ticks_msec()+12000
	Input.action_press("correr")
	while Vector2(jugador.global_position.x-objetivo.x,jugador.global_position.z-objetivo.z).length()>.4 and Time.get_ticks_msec()<fin and not interfaz.combate.visible:
		var d: Vector3 = objetivo-jugador.global_position
		d.y = 0
		mover(d.normalized())
		await physics_frame
	soltar()
	var bien: bool = Time.get_ticks_msec()<fin and not interfaz.combate.visible
	verificar(bien and not jugador.nadando,texto)
	if not bien:
		print("POSICION: ",rama.recinto.to_local(jugador.global_position))
		for vigia in incursion.centinelas:print("PATRULLA: ",vigia.name," ",vigia.position," sospecha=",vigia.sospecha," frente=",-vigia._modelo.global_basis.z)
	return bien
func ganar() -> void:
	var fin := Time.get_ticks_msec()+8000
	while (not interfaz.combate.visible or interfaz.combate._ocupado) and Time.get_ticks_msec()<fin: await process_frame
	var panel: Control = interfaz.combate
	verificar(panel.visible and not panel._usando_legado,"combate con motor, arena y HUD habituales")
	if not panel.visible: return
	panel.motor.rival.pv = 1
	panel.motor.tirar = func(caras: int) -> int:return caras
	panel._accion("atacar")
	while panel.visible and Time.get_ticks_msec()<fin+6000: await process_frame
	await fisica()
	verificar(not panel.visible,"victoria vuelve a aventura sin confirmar")
func esperar_libre() -> void:
	var fin := Time.get_ticks_msec()+7000
	while interfaz.ocupada() and Time.get_ticks_msec()<fin: await process_frame
func terminar() -> void:
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo): DirAccess.remove_absolute(ruta+sufijo)
	print("SIGILO_BASTION_FINAL: %d comprobaciones · %d fallos"%[total,fallos])
	quit(0 if fallos==0 else 1)

func correr() -> void:
	Sonido.silencio = true
	guardado = root.get_node("Guardado")
	gestor = root.get_node("Encargos")
	interfaz = root.get_node("Interfaz")
	guardado.automatico = false
	ruta = "res://.godot/bastion_sigilo_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	guardado.reiniciar_progreso()
	await cargar_escena()
	verificar(rama.etapas.size()==1 and not current_scene.has_node("CaletaRenegados"),"un recinto compacto, sin nueve salas vacías")
	verificar(not rama.acceso_bastion._zona.disponible and not gestor.puede_aceptar(MAREA),"incursión y desenlace esperan el rescate")
	gestor.desde_diccionario({"encargos":anteriores()})
	gestor.aceptar(RESCATE)
	await fisica()
	verificar(not rama.acceso_bastion._zona.disponible and not gestor.puede_aceptar(MAREA),"aceptar rescate conserva la exigencia de subir a la barca, sin adelantar al Capitán")
	jugador.teletransportar(rama.acceso_bastion.embarcacion.punto_de_embarque())
	await fisica(15)
	await create_timer(.25).timeout
	await tecla()
	verificar(interfaz.dialogo.abierto and interfaz.dialogo.get_node("Caja/Columna/Texto").text.contains("Preparáte bien"),"E advierte peligro antes de embarcar")
	await elegir(1)
	verificar(not interfaz.en_travesia and current_scene.get_node("Junco/Muelle").contiene(jugador.global_position),"cancelar permite prepararse en Junco")
	await create_timer(.3).timeout
	await tecla()
	await elegir(0)
	await esperar_libre()
	verificar(Suelo.region_en(jugador,jugador.global_position)==rama.recinto,"bote directo al Bastión y aparición definida")
	verificar(incursion.centinelas.size()==3 and current_scene.get_node("UltimaMarea")._rivales.is_empty(),"tres patrullas opcionales; Capitán espera encontrar al jefe")
	var prueba_atago := PhysicsRayQueryParameters3D.create(rama.recinto.to_global(Vector3(-20,1.8,11)),rama.recinto.to_global(Vector3(18,1.8,11)),1)
	verificar(not jugador.get_world_3d().direct_space_state.intersect_ray(prueba_atago).is_empty(),"el antiguo atajo sur está cerrado por acopios físicos")
	incursion._gracia = 999
	var vigia: CharacterBody3D = incursion.centinelas[0]
	vigia.ruta_de_patrulla.clear()
	vigia.position = Vector3(-11,1.25,3)
	vigia._modelo.global_rotation.y = 0
	await fisica()
	verificar(vigia.ve_a(rama.recinto.to_global(Vector3(-11,1.25,-3))),"vista frontal detecta sin depender del nivel")
	verificar(not vigia.ve_a(rama.recinto.to_global(Vector3(-11,1.25,8))),"pasar por detrás evita la vista")
	verificar(not vigia.ve_a(rama.recinto.to_global(Vector3(-19,1.25,3))),"estar fuera del ángulo evita detección")
	verificar(not vigia.ve_a(rama.recinto.to_global(Vector3(-11,1.25,-10))),"alcance visual limitado")
	vigia.position = Vector3(-16,1.25,3)
	vigia._modelo.global_rotation.y = PI
	verificar(not vigia.ve_a(rama.recinto.to_global(Vector3(-16,1.25,9))),"cobertura física bloquea la vista, sin detección a través de cajas")
	# Restituir las patrullas reales y recorrer el camino completo sin combatir.
	for c in incursion.centinelas:
		var puesto := rama.recinto.get_node("Puestos").get_node(NodePath(str(c.name))) as Marker3D
		c.transform = puesto.transform
		c.ruta_de_patrulla.assign(puesto.get("ruta"))
		c._modelo.rotation.y = 0
		c._punto = 1
		c._sentido = 1
		c._espera = 0
		c.velocity = Vector3.ZERO
		c.restablecer_sospecha()
	incursion._gracia = 0
	await cerca(Vector3(-22,1.4,8))
	if not await caminar(Vector3(-20,1.3,11),"sigilo: cobertura de desembarco"): terminar(); return
	if not await caminar(Vector3(-20,1.3,-10),"sigilo: rodear el primer acopio por el norte"): terminar(); return
	var primero: CharacterBody3D = incursion.centinelas[0]
	var fin := Time.get_ticks_msec()+20000
	while (primero.velocity.z<.3 or primero.position.z<-2.5) and Time.get_ticks_msec()<fin:await physics_frame
	verificar(Time.get_ticks_msec()<fin,"esperar al primer vigía abre el cruce norte")
	if not await caminar(Vector3(-3.2,1.3,-10),"sigilo: cruzar detrás del primer vigía"): terminar(); return
	var segundo: CharacterBody3D = incursion.centinelas[1]
	fin = Time.get_ticks_msec()+20000
	while (segundo.velocity.x<.3 or segundo.position.x>5 or (-segundo._modelo.global_basis.z).dot(Vector3.RIGHT)<.95) and Time.get_ticks_msec()<fin:await physics_frame
	if not await caminar(Vector3(-3.2,1.3,6.5),"sigilo: buscar el corredor entre acopios"): terminar(); return
	if not await caminar(Vector3(11,1.3,6.5),"sigilo: cobertura baja evita al segundo vigía"): terminar(); return
	var tercero: CharacterBody3D = incursion.centinelas[2]
	fin = Time.get_ticks_msec()+24000
	while (tercero.velocity.z>-.3 or tercero.position.z<4 or (-tercero._modelo.global_basis.z).dot(Vector3.FORWARD)<.95) and Time.get_ticks_msec()<fin:await physics_frame
	if not await caminar(Vector3(17,1.3,6.5),"sigilo: avanzar cuando gira el vigía del cautiverio"): terminar(); return
	fin = Time.get_ticks_msec()+24000
	while (tercero.velocity.z>-.3 or tercero.position.z> -5) and Time.get_ticks_msec()<fin:await physics_frame
	if not await caminar(Vector3(18,1.3,-2.9),"sigilo: seguir el giro y llegar al jefe sin combatir"): terminar(); return
	verificar(incursion.bajas.is_empty() and gestor.avance_de(RESCATE)==0,"sigilo permite omitir todos los combates de patrulla")
	await tecla()
	verificar(interfaz.dialogo.abierto and gestor.contado(RESCATE,&"liberar"),"E encuentra al jefe dentro del mismo recinto")
	verificar(guardado.guardar(),"guardar el hito de encontrar al jefe antes del combate final")
	await avanzar()
	fin = Time.get_ticks_msec()+8000
	while not interfaz.combate.visible and Time.get_ticks_msec()<fin: await process_frame
	# Simula cerrar y continuar: limpia la presentación, pero carga el archivo anterior al Capitán.
	interfaz.combate._finalizar_encuentro(false,false)
	await cuadros(20)
	verificar(guardado.cargar(),"continuar desde el hito de rescate sin repetir la infiltración")
	await scene_changed
	await fisica(35)
	enlazar()
	interfaz.combate.pausa_de_resultado = .01
	interfaz.combate.pausa_de_victoria = .03
	fin = Time.get_ticks_msec()+8000
	while not interfaz.combate.visible and Time.get_ticks_msec()<fin: await process_frame
	verificar(interfaz.combate.visible and gestor.contado(RESCATE,&"liberar"),"el guardado retoma junto al jefe con el Capitán pendiente")
	verificar(gestor.estado_de(MAREA)==1 and interfaz.en_secuencia,"encontrarlo activa La última marea y bloquea acciones libres")
	verificar(current_scene.get_node("UltimaMarea")._rivales.size()==1 and interfaz.combate.motor.rival.datos.species.contains("Capitán"),"solo Capitán: no hay dos soldados forzados")
	verificar(jugador.recuperar_vida()==0 and not jugador.motivo_bloqueo_consumible("curacion_prueba").is_empty(),"sin curarse o usar objetos durante el desenlace")
	await ganar()
	var vida_al_vencer: int = jugador.pv_actuales
	fin = Time.get_ticks_msec()+8000
	while (rama.recinto.contiene(jugador.global_position) or interfaz.en_travesia) and Time.get_ticks_msec()<fin: await process_frame
	await fisica(15)
	verificar(current_scene.get_node("Junco/Muelle").contiene(jugador.global_position) and gestor.estado_de(RESCATE)==3,"victoria regresa con el jefe y entrega el rescate en Junco")
	verificar(jugador.pv_actuales==vida_al_vencer,"el regreso conserva la vida restante sin curación automática")
	verificar(gestor.estado_de(MAREA)==2 and incursion.centinelas.is_empty(),"desenlace cumplido, sin patrullas restantes ni otra incursión necesaria")
	verificar(current_scene.get_node("JefePesquero").visible and not current_scene.get_node("Rescate/Jefe").visible,"jefe restaurado en el pueblo")
	var monedas_antes: int = jugador.monedero.saldo
	gestor.entregar(MAREA)
	await cuadros()
	verificar(jugador.monedero.saldo==monedas_antes+20,"recompensa única anterior de La última marea conservada")
	gestor.entregar(MAREA)
	verificar(jugador.monedero.saldo==monedas_antes+20,"entregar otra vez no duplica monedas")
	await cuadros()
	if interfaz.dialogo.abierto: await avanzar()
	verificar(gestor.cadena_completa(JUNCO),"los siete encargos siguen completos y habilitan la continuación")
	await probar_descubrimiento_y_carga()
	terminar()

func probar_descubrimiento_y_carga() -> void:
	await esperar_libre()
	guardado.reiniciar_progreso()
	await cargar_escena()
	gestor.desde_diccionario({"encargos":anteriores()})
	gestor.aceptar(RESCATE)
	await fisica()
	await cerca(Vector3(-11,1.4,-3))
	var c: CharacterBody3D = incursion.centinelas[0]
	c.ruta_de_patrulla.clear()
	c.position = Vector3(-11,1.3,3)
	c._modelo.global_rotation.y = 0
	c.nivel_hostil = 0
	incursion._gracia = 0
	await fisica(18)
	verificar(c.sospecha>0 and c.sospecha<1 and not interfaz.combate.visible,"sospecha gradual avisa antes de iniciar combate")
	jugador.teletransportar(rama.recinto.to_global(Vector3(-11,1.4,9)))
	await fisica(75)
	verificar(c.sospecha<.01 and not interfaz.combate.visible,"romper la vista disipa la sospecha")
	jugador.teletransportar(rama.recinto.to_global(Vector3(-11,1.4,-3)))
	var fin := Time.get_ticks_msec()+5000
	while not interfaz.combate.visible and Time.get_ticks_msec()<fin: await process_frame
	verificar(interfaz.combate.visible and incursion._combatiendo,"exposición sostenida inicia combate aunque no use agresión por nivel")
	await ganar()
	verificar(&"Soldado01" in incursion.bajas and incursion.centinelas.size()==2,"victoria retira al vigía y permite continuar el sigilo")
	var vida := int(jugador.pv_actuales)
	var exp: Dictionary = jugador.progreso.a_diccionario()
	verificar(guardado.guardar() and guardado.cargar(),"guardar y continuar después de ser descubierto")
	await scene_changed
	await fisica(35)
	enlazar()
	verificar(&"Soldado01" in incursion.bajas and incursion.centinelas.size()==2 and jugador.pv_actuales==vida,"continuar conserva baja única y PV")
	verificar(jugador.progreso.a_diccionario()==exp,"continuar no vuelve a premiar al vigía")
	call_group("manadas","_physics_process",180.0)
	await fisica()
	verificar(incursion.centinelas.size()==2,"vencer las cuentas de fauna no resucita vigías de misión")
	await probar_guardado_anterior()

func probar_guardado_anterior() -> void:
	var filas := anteriores()
	filas.append({"id":str(RESCATE.id),"estado":3,"avance":2,"elementos":["liberar","regresar"]})
	filas.append({"id":str(MAREA.id),"estado":1,"avance":0,"elementos":[]})
	gestor.desde_diccionario({"encargos":filas})
	await fisica()
	guardado.guardar()
	var datos: Dictionary = guardado._leer(ruta)
	var nodos: Dictionary = datos.escenarios[ESCENA]
	nodos.Geografia.revision = 2
	nodos.Jugador.posicion = [3580,1.3,0]
	nodos.UltimaMarea = {"vencidos":["Soldado01"],"en_secuencia":true}
	nodos.erase("RamaKlaimyr/BastionCompacto/Incursion")
	var archivo := FileAccess.open(ruta,FileAccess.WRITE)
	archivo.store_string(JSON.stringify(datos))
	archivo.close()
	verificar(guardado.cargar(),"cargar una partida de la antigua segunda visita")
	await scene_changed
	await fisica(35)
	enlazar()
	verificar(Suelo.region_en(jugador,jugador.global_position)==rama.recinto and jugador.is_on_floor(),"posición de sala antigua migra al desembarco del recinto nuevo")
	verificar(gestor.estado_de(RESCATE)==3 and gestor.estado_de(MAREA)==1 and &"Soldado01" in incursion.bajas,"rescate entregado y soldado vencido no se repiten")
	incursion._gracia = 999
	await cerca(Vector3(18,1.4,-2.9))
	var fin := Time.get_ticks_msec()+6000
	while not interfaz.combate.visible and Time.get_ticks_msec()<fin: await process_frame
	verificar(interfaz.combate.visible and interfaz.combate.motor.rival.datos.species.contains("Capitán"),"partida anterior permite resolver solo el Capitán pendiente")
	await ganar()
	fin = Time.get_ticks_msec()+7000
	while (rama.recinto.contiene(jugador.global_position) or interfaz.en_travesia) and Time.get_ticks_msec()<fin: await process_frame
	verificar(gestor.estado_de(RESCATE)==3 and gestor.estado_de(MAREA)==2 and current_scene.get_node("Junco/Muelle").contiene(jugador.global_position),"retorno histórico conserva el rescate sin otro premio o viaje obligatorio")
