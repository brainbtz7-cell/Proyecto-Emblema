extends SceneTree
## Prueba integrada, sin ventanas y con una partida temporal propia.
const SALBRUMA := "res://mundo/salbruma/salbruma.tscn"
const MERMAR := preload("res://encargos/puerto_junco_guardia_asaltantes.tres")
const EMBOSCADA := preload("res://encargos/puerto_junco_guardia_emboscada.tres")
var total := 0
var fallos := 0
var jugador: CharacterBody3D
var interfaz: Node
var gestor: Node
var guardado: Node
var ruta := ""

func _initialize() -> void: correr.call_deferred()
func verificar(valor: bool, texto: String) -> void:
	total += 1
	if not valor: fallos += 1
	print("COSTA: ",texto," = ",valor)
func fisica(n := 12) -> void:
	for i in n: await physics_frame
func cuadros(n := 5) -> void:
	for i in n: await process_frame
func caminar(destino: Vector3, pasos := 400) -> bool:
	jugador.camara.rotation.y = 0
	for i in pasos:
		var d := destino-jugador.global_position
		d.y = 0
		if d.length()<.28: break
		d = d.normalized()
		Input.action_press("mover_derecha",maxf(0,d.x))
		Input.action_press("mover_izquierda",maxf(0,-d.x))
		Input.action_press("mover_atras",maxf(0,d.z))
		Input.action_press("mover_adelante",maxf(0,-d.z))
		await physics_frame
	for a in ["mover_derecha","mover_izquierda","mover_atras","mover_adelante"]: Input.action_release(a)
	await fisica(4)
	var llego := Vector2(destino.x,destino.z).distance_to(Vector2(jugador.global_position.x,jugador.global_position.z))<.45
	if not llego:
		print("RECORRIDO_DETENIDO: ",jugador.global_position," destino=",destino)
		for i in jugador.get_slide_collision_count(): print("COLISION: ",jugador.get_slide_collision(i).get_collider().get_path())
	return llego

func probar_posturas() -> void:
	var reglas: ReglasDeCombate = preload("res://nucleo/combate/reglas_especialista.tres")
	var estilo := EstiloDelGuerrero.new()
	verificar(estilo.postura_equipada(1).is_empty() and estilo.postura_equipada(2)=="escorpion","desbloqueo N2 y postura equipada por defecto")
	verificar(not estilo.equipar_postura("escorpion",1) and not estilo.equipar_postura("inventada",2),"no equipa posturas bloqueadas o inexistentes")
	estilo.elegir_tecnica("contencion")
	var datos := reglas.leer()
	estilo.aplicar_al_duelo(datos,2)
	datos.enemy.attributes.agilidad = 99
	var motor := MotorDeCombate.new(reglas,datos)
	verificar(motor.fase==MotorDeCombate.Fase.RIVAL and motor.jugador.postura,"postura activa incluso si el enemigo comienza")
	verificar(datos.player.abilities.size()==2 and datos.player.abilities[1].id=="contencion","postura no ocupa la casilla de técnica")
	var copia := EstiloDelGuerrero.new()
	copia.restaurar(estilo.a_diccionario())
	verificar(copia.postura_equipada(2)=="escorpion" and copia.tecnica_de("especialista")=="contencion","guardado conserva postura y técnica separadas")
	copia.restaurar({"clase":"Guerrero","tecnicas":{"especialista":"escorpion"},"confirmados":["especialista"]})
	verificar(copia.postura_equipada(2)=="escorpion" and not copia.tecnica_confirmada("especialista"),"migración libera la elección activa histórica de Escorpión")
	var capitan: FichaRival = preload("res://nucleo/combate/capitan_klaimyr_prueba.tres")
	datos.enemy = capitan.crear()
	datos.enemy.patron = ["guardia"]
	datos.player.hpInitial = 1000
	datos.player.hpMax = 1000
	datos.player.attributes.agilidad = 99
	datos.rules["limiteTurnosPropios"] = 15
	motor = MotorDeCombate.new(reglas,datos)
	for i in 15:
		motor.cubrirse()
		motor.avanzar()
		motor.responder()
		motor.avanzar()
	verificar(motor.fase==MotorDeCombate.Fase.DERROTA and motor.jugador.turno==15,"capitán v2 termina al agotar 15 turnos sin dar victoria ni recompensa")

func probar_edificio_y_defensas() -> void:
	var herreria: Node3D = current_scene.get_node("HerreriaJunco")
	var herrero: Node3D = current_scene.get_node("HerreroJunco")
	verificar(herreria.contiene(herrero.global_position) and herrero.has_node("Yunque"),"herrero y yunque dentro de su Herrería")
	jugador.teletransportar(herreria.to_global(Vector3(0,.4,-5)))
	await fisica(20)
	verificar(await caminar(herreria.to_global(Vector3(0,.3,-1))),"entrada física en la Herrería, sin salto ni teletransporte")
	verificar(herreria._dentro and not herreria._exterior.visible,"recorta techo y muros al entrar")
	verificar(await caminar(herreria.to_global(Vector3(0,.3,-5))),"salida física sin quedar trabado en el umbral")
	for defensa: Node3D in current_scene.get_node("Defensas").get_children():
		var p := Vector2(defensa.global_position.x,defensa.global_position.z)
		verificar(TrazadoSalbruma.distancia_a_camino(p)>3.4,"empalizada deja libre el camino: "+defensa.name)
	verificar(TrazadoSalbruma.peso_costero(Vector2(90,27),1.4)>.9 and TrazadoSalbruma.peso_costero(Vector2(0,-20),5)<.01,"arena cerca de la costa, vegetación hacia el interior")
	verificar(TrazadoSalbruma.peso_costero(TrazadoSalbruma.MARISMAS,1)<.05,"el ajuste costero preserva las marismas")

func probar_bote() -> void:
	verificar(not current_scene.has_node("BoteAsaltantes"),"misión de Junco sin viaje a Albor")
	var caleta: Node3D = current_scene.get_node("CaletaRenegados")
	verificar(str(caleta.get_meta("nombre_escenario")).begins_with("Caleta"),"recorte identificado como Caleta, sin nuevo refugio canónico")
	# Compatibilidad: una partida guardada en el recorte anterior puede regresar a Junco.
	jugador.teletransportar(caleta.get_node("Entrada").global_position)
	jugador.pv_actuales = 17
	await fisica(15)
	verificar(guardado.guardar() and guardado.cargar(),"continuar una partida guardada en el recorte anterior")
	await scene_changed
	await fisica(30)
	jugador = current_scene.get_node("Jugador")
	verificar(TrazadoSalbruma.en_refugio(Vector2(jugador.global_position.x,jugador.global_position.z)) and jugador.pv_actuales==17,"continuación conserva entrada y salud")
	var paso: Node3D = current_scene.get_node("RamaKlaimyr").etapas[0].get_node("SalidaOeste")
	jugador.camara.rotation.y = 0
	jugador.teletransportar(paso.global_position+paso.global_basis.z*3+Vector3.UP*.15)
	await fisica(12)
	Input.action_press("mover_izquierda")
	var limite := Time.get_ticks_msec()+6000
	while not interfaz.en_travesia and Time.get_ticks_msec()<limite: await physics_frame
	Input.action_release("mover_izquierda")
	while interfaz.ocupada() and Time.get_ticks_msec()<limite: await process_frame
	verificar(Vector2(jugador.global_position.x,jugador.global_position.z).distance_to(Vector2(95,-51))<1,"partida anterior puede salir de Caleta por el límite automático")


func probar_emboscada() -> void:
	var registros: Array[Dictionary] = []
	var cadena: CadenaDeEncargos = preload("res://encargos/cadenas/puerto_junco.tres")
	for i in 4:
		var encargo := load("res://encargos/%s.tres"%cadena.encargos[i]) as Encargo
		registros.append({"id":str(encargo.id),"estado":3,"avance":encargo.cantidad,"elementos":[]})
	gestor.desde_diccionario({"encargos":registros})
	verificar(gestor.puede_aceptar(EMBOSCADA) and "Descansá" in EMBOSCADA.indicacion,"desbloqueo y diario recomiendan curarse antes de los tres duelos")
	gestor.aceptar(EMBOSCADA)
	var encuentro: Node3D = current_scene.get_node("Emboscada")
	encuentro.revelacion = "" # La advertencia está probada; evita pulsaciones artificiales de diálogo.
	jugador.teletransportar(encuentro.global_position+Vector3(0,.3,1))
	jugador.pv_actuales = 25
	interfaz.combate.pausa_de_resultado = .01
	interfaz.combate.pausa_de_victoria = .02
	for i in 3:
		var fin := Time.get_ticks_msec()+12000
		while (not interfaz.combate.visible or interfaz.combate._ocupado) and Time.get_ticks_msec()<fin: await process_frame
		var panel: Control = interfaz.combate
		verificar(panel.visible and interfaz.en_secuencia,"duelo automático y exploración bloqueada: "+str(i+1))
		if not panel.visible: break
		verificar(panel.motor.jugador.pv==(25 if i==0 else 21-i),"conserva la vida al pasar al rival "+str(i+1))
		verificar(jugador.recuperar_vida()==0 and not jugador.equipar_arma("trident"),"sin curación ni cambio de equipo entre duelos")
		verificar(not panel._permite_retirada,"emboscada obligatoria sin retirada gratuita a mitad de la cadena")
		verificar(panel._postura.visible and "Escorpión" in panel._postura.text,"postura visible bajo el turno")
		panel.motor.jugador.pv = 20-i
		panel.motor.rival.pv = 1
		panel.motor.tirar = func(caras: int) -> int: return caras
		panel._accion("atacar")
		fin = Time.get_ticks_msec()+12000
		while gestor.avance_de(EMBOSCADA)<i+1 and Time.get_ticks_msec()<fin: await process_frame
	await create_timer(.4).timeout
	verificar(gestor.avance_de(EMBOSCADA)==3 and not interfaz.en_secuencia and not interfaz.combate.visible,"tres victorias seguidas y retorno automático al terminar la cadena")
	verificar(jugador.pv_actuales==18,"la emboscada no cura gratuitamente")

func correr() -> void:
	Sonido.silencio = true
	seed(2122026)
	guardado = root.get_node("Guardado")
	guardado.automatico = false
	ruta = "res://.godot/correcciones_costa_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	guardado.reiniciar_progreso()
	interfaz = root.get_node("Interfaz")
	gestor = root.get_node("Encargos")
	probar_posturas()
	change_scene_to_file(SALBRUMA)
	await scene_changed
	await fisica(30)
	jugador = current_scene.get_node("Jugador")
	await probar_edificio_y_defensas()
	if "edificio" in OS.get_cmdline_user_args():
		print("COSTA_EDIFICIO: %d comprobaciones · %d fallos"%[total,fallos])
		quit(0 if fallos==0 else 1)
		return
	await probar_bote()
	await probar_emboscada()
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo): DirAccess.remove_absolute(ruta+sufijo)
	print("COSTA_FINAL: %d comprobaciones · %d fallos"%[total,fallos])
	quit(0 if fallos==0 else 1)
