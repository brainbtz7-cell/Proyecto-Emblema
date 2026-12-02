extends SceneTree
## Modelo, agarres y encuentro real de La última marea. Nunca escribe la partida personal.
const MAREA := preload("res://encargos/puerto_junco_ultima_marea.tres")
const SALBRUMA := "res://mundo/salbruma/salbruma.tscn"
var salida := "../CapitanOcre"
var total := 0
var fallos := 0
var modelo: Node3D
var jugador: CharacterBody3D
var interfaz: Node
var guardado: Node

func _initialize() -> void:call_deferred("correr")
func verificar(valor: bool,texto: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("CAPITAN: ",texto," = ",valor)
func cuadros(n := 6) -> void:
	for i in n:await process_frame
func fisica(n := 10) -> void:
	for i in n:await physics_frame
func foto(nombre: String) -> void:
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
func finitos() -> bool:
	for i in modelo.esqueleto.get_bone_count():
		if not modelo.esqueleto.get_bone_global_pose(i).is_finite():return false
	return true
func pose(nombre: String) -> Transform3D:
	return modelo.esqueleto.get_bone_global_pose(modelo.esqueleto.find_bone(nombre))
func error_agarre(sufijo: String) -> float:
	var esperado: Transform3D = modelo.global_transform.affine_inverse()*modelo.esqueleto.global_transform*pose("Arma")
	if sufijo=="Derecho":esperado *= modelo._agarre_derecho
	else:esperado.origin -= esperado.basis.y.normalized()*modelo.separacion_manos
	var actual: Vector3 = modelo.to_local(modelo.esqueleto.to_global(pose("Mano"+sufijo).origin))
	return esperado.origin.distance_to(actual)
func esperar_panel() -> void:
	var limite := Time.get_ticks_msec()+10000
	while interfaz.combate._ocupado and Time.get_ticks_msec()<limite:await process_frame
func tecla(codigo: Key) -> void:
	for presionado in [true,false]:
		var evento := InputEventKey.new()
		evento.keycode = codigo
		evento.physical_keycode = codigo
		evento.pressed = presionado
		Input.parse_input_event(evento)
		await cuadros(3)

func correr() -> void:
	Sonido.silencio = true
	seed(30112026)
	guardado = root.get_node("Guardado")
	interfaz = root.get_node("Interfaz")
	guardado.automatico = false
	var ruta := "res://.godot/capitan_ocre_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	guardado.reiniciar_progreso()
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():salida = args[0]
	DirAccess.make_dir_recursive_absolute(salida)
	change_scene_to_file(SALBRUMA)
	await scene_changed
	await fisica(35)
	jugador = current_scene.get_node("Jugador")
	var encuentro: Node3D = current_scene.get_node("UltimaMarea")
	verificar(encuentro._rivales.is_empty(),"capitán no aparece antes de su misión")
	var rival: CharacterBody3D = load("res://personajes/capitan_klaimyr.tscn").instantiate()
	current_scene.add_child(rival)
	rival.set_physics_process(false)
	rival.global_position = Vector3(85,Suelo.altura_en(jugador,85,24)+.06,24)
	modelo = rival.get_node("Modelo")
	modelo.global_rotation.y = PI
	verificar(modelo is FiguraCapitanOcre,"jefe ocre instalado en el capitán")
	verificar(rival.vida_de_combate==22 and rival.dano_de_combate==7 and rival.limite_de_turnos==15,"PV, daño y límite originales conservados")
	verificar(rival.experiencia_incluida_en_hito and rival.ficha_de_combate!=null,"premio incluido en misión y ficha del sistema compartido")
	verificar(modelo.esqueleto.get_bone_count()==25,"24 huesos corporales más el tridente")
	verificar(modelo.find_children("*","CollisionObject3D",true,false).is_empty(),"sin colisiones visuales adicionales")
	var armas := 0
	var pieles := 0
	var colores := false
	for pieza: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
		if String(pieza.name).to_lower().contains("tridente"):
			armas += 1
			verificar(pieza.skin!=null,"pieza del tridente articulada: "+pieza.name)
		if pieza.skin!=null:pieles += 1
		for s in pieza.mesh.get_surface_count():
			var material := pieza.mesh.surface_get_material(s) as StandardMaterial3D
			if material and material.vertex_color_use_as_albedo:colores = true
	verificar(armas==5 and pieles>40,"asta, cruz y tres puntas originales presentes")
	verificar(colores,"materiales usan los pigmentos originales de Blender")
	jugador.teletransportar(rival.global_position+Vector3(0,3,9))
	jugador.camara.objetivo = modelo
	jugador.camara.rotation.y = .45
	jugador.camara.distancia = 4.8
	jugador.camara.brazo.rotation.x = -.30
	jugador.camara.brazo.collision_mask = 0
	jugador.camara.centrar()
	await cuadros(25)
	await foto("01_jefe_ocre_reposo")
	verificar(error_agarre("Derecho")<.02 and finitos(),"mano derecha conserva el agarre de reposo")
	modelo.poner_guardia(true)
	await cuadros()
	print("AGARRES_GUARDIA: ",error_agarre("Derecho")," / ",error_agarre("Izquierdo"))
	verificar(error_agarre("Derecho")<.02 and error_agarre("Izquierdo")<.02 and finitos(),"ambas manos acompañan el tridente en guardia")
	await foto("02_guardia")
	modelo.poner_guardia(false)
	modelo._golpe = -.35
	await cuadros()
	var inicio := pose("Arma").origin
	await foto("03_anticipacion")
	modelo._golpe = 1.0
	await cuadros()
	var avance: Vector3 = modelo.to_local(modelo.esqueleto.to_global(pose("Arma").origin))-modelo.to_local(modelo.esqueleto.to_global(inicio))
	verificar(avance.z<-.25 and finitos(),"estocada avanza hacia el rival en lugar de golpear con el puño")
	print("AGARRES_ESTOCADA: ",error_agarre("Derecho")," / ",error_agarre("Izquierdo"))
	verificar(error_agarre("Derecho")<.02 and error_agarre("Izquierdo")<.02,"agarres conservados en la extensión máxima")
	await foto("04_estocada")
	modelo.restaurar_pose()
	var rodilla := pose("PiernaDerecho").basis.get_rotation_quaternion()
	var flexion := 0.0
	modelo.animar_movimiento(0,Vector3(0,0,-1),1,true)
	for i in 45:
		await process_frame
		flexion = maxf(flexion,rodilla.angle_to(pose("PiernaDerecho").basis.get_rotation_quaternion()))
	verificar(flexion>.05 and finitos(),"marcha reutilizada flexiona las piernas")
	await foto("05_marcha")
	modelo.animar_movimiento(0,Vector3.ZERO,1,true)
	modelo.recibir_impacto(3,false)
	await cuadros(2)
	verificar(modelo._impacto>0 and finitos(),"reacción al daño articulada")
	await modelo.animar_caida(.25)
	await cuadros()
	verificar(modelo._caida==1 and finitos(),"derrota completa con tridente")
	await foto("06_derrota")
	modelo.restaurar_pose()
	await cuadros()
	verificar(modelo._caida==0 and error_agarre("Derecho")<.02,"restauración de reposo y arma")
	var copia := modelo.duplicate() as Node3D
	current_scene.add_child(copia)
	verificar(copia.esqueleto!=modelo.esqueleto,"copia con esqueleto independiente")
	copia.free()
	jugador.camara.objetivo = jugador
	rival.queue_free()
	await cuadros()
	# Precondiciones en una partida temporal; la misión final se acepta y dispara por proximidad real.
	var gestor: Node = root.get_node("Encargos")
	var registros: Array[Dictionary] = []
	var cadena: CadenaDeEncargos = preload("res://encargos/cadenas/puerto_junco.tres")
	for i in 6:
		var encargo := load("res://encargos/%s.tres"%cadena.encargos[i]) as Encargo
		registros.append({"id":String(encargo.id),"estado":3,"avance":encargo.cantidad,"elementos":[]})
	gestor.desde_diccionario({"encargos":registros})
	verificar(gestor.puede_aceptar(MAREA),"última marea respeta sus requisitos")
	gestor.aceptar(MAREA)
	jugador.camara.objetivo = jugador
	jugador.camara.brazo.collision_mask = 1
	jugador.teletransportar(encuentro.global_position+Vector3(-1,.1,1))
	jugador.camara.centrar()
	await fisica(35)
	verificar(encuentro._rivales.size()==3 and interfaz.combate.visible,"entrada al núcleo del Bastión activa la secuencia de dos soldados y capitán")
	if not interfaz.combate.visible:
		print("CAPITAN_ABORTADO: no comenzó el combate")
		quit(1)
		return
	for i in 2:
		await esperar_panel()
		var duelo: Control = interfaz.combate
		duelo.motor.rival.pv = 1
		duelo.motor.tirar = func(caras: int) -> int: return caras
		duelo._accion("atacar")
		var plazo := Time.get_ticks_msec()+10000
		while encuentro._vencidos.size()<i+1 and Time.get_ticks_msec()<plazo: await process_frame
		while (not interfaz.combate.visible or interfaz.combate._ocupado) and Time.get_ticks_msec()<plazo: await process_frame
	rival = encuentro._rivales[2]
	modelo = rival.get_node("Modelo")
	verificar(modelo is FiguraCapitanOcre and rival.clave_de_derrota_unica==&"Capitan","aparición de misión usa diseño y clave correctos")
	var panel: Control = interfaz.combate
	await esperar_panel()
	verificar(not panel._usando_legado and panel.motor.datos.rules.limiteTurnosPropios==15,"encuentro real usa motor común y tope de 15 turnos")
	await foto("07_combate_capitan")
	# Ejecuta un turno rival real para comprobar el protocolo del tridente dentro del encuentro.
	panel._accion("guardia")
	await cuadros(3)
	await esperar_panel()
	verificar(finitos(),"gestos de un turno real conservan poses válidas")
	var xp: Dictionary = jugador.progreso.a_diccionario()
	var posicion: Vector3 = jugador.global_position
	var referencia: WeakRef = weakref(rival)
	var emisiones := [0]
	panel.terminado.connect(func(_victoria: bool) -> void:emisiones[0] += 1)
	panel.motor.rival.pv = 1
	panel.motor.tirar = func(caras: int) -> int: return caras
	panel._accion("atacar")
	var limite := Time.get_ticks_msec()+10000
	while interfaz.ocupada() and Time.get_ticks_msec()<limite:await process_frame
	await cuadros()
	verificar(not panel.visible and not interfaz.ocupada() and emisiones[0]==1,"victoria retorna automáticamente una sola vez")
	verificar(not is_instance_valid(referencia.get_ref()),"capitán derrotado desaparece")
	verificar(gestor.avance_de(MAREA)==1 and gestor.contado(MAREA,&"Capitan"),"baja única avanza la misión una vez")
	verificar(jugador.progreso.nivel==xp.nivel and is_equal_approx(jugador.progreso.porcentaje,xp.porcentaje),"sin EXP adicional por un enemigo incluido en el hito")
	verificar(jugador.global_position.distance_to(posicion)<.25,"vuelta a exploración conserva posición")
	await foto("08_ribera_tras_victoria")
	guardado.automatico = true
	verificar(guardado.guardar() and guardado.cargar(),"guardar y continuar en archivo aislado")
	await scene_changed
	await fisica(30)
	jugador = current_scene.get_node("Jugador")
	encuentro = current_scene.get_node("UltimaMarea")
	verificar(encuentro._rivales.is_empty() and gestor.avance_de(MAREA)==1,"continuar conserva al capitán derrotado")
	# Descanso real: cura y repone comunes, sin recrear al jefe único.
	jugador.teletransportar(current_scene.get_node("DescansoJunco").punto_de_atencion())
	await fisica(20)
	await tecla(KEY_E)
	verificar(interfaz.dialogo.abierto,"taberna permite descansar tras la victoria")
	if interfaz.dialogo.abierto:
		interfaz.dialogo._terminar_de_escribir()
		await cuadros()
		interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(0).pressed.emit()
		await cuadros(10)
		interfaz.dialogo._terminar_de_escribir()
		interfaz.dialogo._seguir_dialogo()
		await create_timer(.3).timeout
	verificar(encuentro._rivales.is_empty() and gestor.avance_de(MAREA)==1,"descanso no repone al capitán ni duplica avance")
	guardado.automatico = false
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo):DirAccess.remove_absolute(ruta+sufijo)
	current_scene.queue_free()
	await cuadros()
	Sonido._cache.clear()
	print("CAPITAN_OCRE_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
