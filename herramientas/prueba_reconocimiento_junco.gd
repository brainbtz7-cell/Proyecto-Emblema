extends SceneTree
## Misión real de siete exploradores, continuidad de partidas anteriores y descanso sin reposición.
const ESCENA := "res://mundo/salbruma/salbruma.tscn"
const MERMAR := preload("res://encargos/puerto_junco_guardia_asaltantes.tres")
const EMBOSCADA := preload("res://encargos/puerto_junco_guardia_emboscada.tres")
var total := 0
var fallos := 0
var gestor: Node
var interfaz: Node
var guardado: Node
var jugador: CharacterBody3D
var grupo: Node3D
var ruta := ""

func _initialize() -> void: correr.call_deferred()
func verificar(valor: bool, texto: String) -> void:
	total += 1
	if not valor: fallos += 1
	print("RECONOCIMIENTO: ",texto," = ",valor)
func fisica(n := 12) -> void:
	for i in n: await physics_frame
func cuadros(n := 6) -> void:
	for i in n: await process_frame
func enlazar() -> void:
	jugador = current_scene.get_node("Jugador")
	grupo = current_scene.get_node("Asaltantes")
func vivos() -> Array[Node]:
	return grupo.get_children().filter(func(n: Node) -> bool: return n is CharacterBody3D and not n.is_queued_for_deletion())
func antecedentes(avance := -1, estado := 1) -> Dictionary:
	var filas: Array[Dictionary] = []
	for id in ["puerto_junco_pescador_lomos","puerto_junco_jefe_defensas","puerto_junco_pescador_cuero"]:
		var encargo := load("res://encargos/%s.tres"%id) as Encargo
		filas.append({"id":id,"estado":3,"avance":encargo.cantidad,"elementos":[]})
	if avance>=0: filas.append({"id":str(MERMAR.id),"estado":estado,"avance":avance,"elementos":[]})
	return {"encargos":filas}
func recargar() -> void:
	verificar(guardado.guardar() and guardado.cargar(),"guardar y continuar en archivo aislado")
	await scene_changed
	await fisica(30)
	enlazar()
func vencer(rival: CharacterBody3D) -> void:
	jugador.teletransportar(rival.global_position+Vector3(0,.1,1.8))
	await fisica(15)
	await create_timer(.22).timeout
	rival.entrar_en_combate(jugador)
	var limite := Time.get_ticks_msec()+10000
	while (not interfaz.combate.visible or interfaz.combate._ocupado) and Time.get_ticks_msec()<limite: await process_frame
	var panel: Control = interfaz.combate
	verificar(panel.visible and not panel._usando_legado,"explorador usa el combate compartido")
	verificar(panel.arena.stretch_shrink==1 and panel.arena.entorno.nombre.begins_with("Puerto Junco"),"combate conserva acabado definido y entorno de Junco")
	if not panel.visible: return
	panel.motor.rival.pv = 1
	panel.motor.tirar = func(caras: int) -> int: return caras
	var posicion := jugador.global_position
	panel._accion("atacar")
	limite = Time.get_ticks_msec()+10000
	while interfaz.ocupada() and Time.get_ticks_msec()<limite: await process_frame
	await cuadros()
	verificar(not panel.visible and jugador.global_position.distance_to(posicion)<.15,"victoria vuelve al mismo lugar de Junco")
func ubicacion_libre(rival: CharacterBody3D) -> bool:
	var capsula := CapsuleShape3D.new()
	capsula.radius = .31
	capsula.height = 1.5
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = capsula
	consulta.transform.origin = rival.global_position+Vector3.UP*.8
	consulta.collision_mask = Suelo.CAPA_DEL_MUNDO
	consulta.exclude = [rival.get_rid(),jugador.get_rid()]
	return rival.get_world_3d().direct_space_state.intersect_shape(consulta).is_empty()

func correr() -> void:
	Sonido.silencio = true
	seed(20261202)
	gestor = root.get_node("Encargos")
	interfaz = root.get_node("Interfaz")
	guardado = root.get_node("Guardado")
	guardado.automatico = false
	ruta = "res://.godot/reconocimiento_junco_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	guardado.reiniciar_progreso()
	change_scene_to_file(ESCENA)
	await scene_changed
	await fisica(30)
	enlazar()
	interfaz.combate.pausa_de_resultado = .01
	interfaz.combate.pausa_de_victoria = .01
	verificar(grupo._vivos()==0 and gestor.estado_de(MERMAR)==-1,"sin exploradores ni oferta antes de la preparación del pueblo")
	verificar(not current_scene.has_node("BoteAsaltantes") and not current_scene.get_node("AccesoAlbor").abierto,"el reconocimiento no requiere barca ni acceso anticipado a Albor")
	gestor.desde_diccionario(antecedentes())
	verificar(gestor.puede_aceptar(MERMAR) and not gestor.puede_aceptar(EMBOSCADA),"reconocimiento se ofrece inmediatamente antes de la emboscada")
	await cuadros()
	verificar(grupo._vivos()==0,"desbloquear la oferta todavía no crea enemigos")
	gestor.aceptar(MERMAR)
	await fisica(20)
	verificar(grupo._vivos()==MERMAR.cantidad and MERMAR.cantidad==7,"aparecen exactamente los siete necesarios")
	verificar(not grupo.is_in_group("manadas"),"encuentro de misión separado de fauna que repone el descanso")
	var claves: Array[StringName] = []
	var unicas: Dictionary = {}
	for rival: CharacterBody3D in vivos():
		claves.append(rival.clave_de_derrota_unica)
		unicas[rival.clave_de_derrota_unica] = true
		verificar(current_scene.get_node("Junco/Muelle").contiene(rival.global_position),"explorador ubicado dentro del sector de Junco")
		verificar(rival.global_position.y>.15,"explorador sobre tierra firme fuera de agua y charcos")
		verificar(ubicacion_libre(rival),"explorador fuera de paredes, rocas y empalizadas")
	verificar(claves.size()==7 and unicas.size()==7,"siete puntos distintos para guardar sus bajas")
	await vencer(vivos()[0])
	verificar(gestor.avance_de(MERMAR)==1 and grupo._vivos()==6,"la primera baja avanza una vez y deja seis")
	await recargar()
	verificar(grupo._vivos()==6 and gestor.avance_de(MERMAR)==1,"continuar no repone al derrotado")
	call_group("manadas","_physics_process",180.0)
	await fisica(10)
	verificar(grupo._vivos()==6,"descansar no repone al reconocimiento")
	for i in 6: await vencer(vivos()[0])
	verificar(gestor.estado_de(MERMAR)==2 and grupo._vivos()==0,"misión cumplida sin exploradores sobrantes")
	verificar(not gestor.puede_aceptar(EMBOSCADA),"hay que informar al guardia antes de la emboscada")
	gestor.entregar(MERMAR)
	verificar(gestor.puede_aceptar(EMBOSCADA),"entregar el reconocimiento habilita la emboscada")
	var progreso: Dictionary = jugador.progreso.a_diccionario()
	await recargar()
	call_group("manadas","_physics_process",180.0)
	await fisica(10)
	verificar(grupo._vivos()==0 and jugador.progreso.a_diccionario()==progreso,"entrega, experiencia y ausencia de exploradores persisten")
	gestor.desde_diccionario(antecedentes(3))
	await fisica(15)
	verificar(grupo._vivos()==4,"partida histórica con tres victorias sin claves crea solo cuatro restantes")
	await vencer(vivos()[0])
	await recargar()
	verificar(grupo._vivos()==3 and gestor.avance_de(MERMAR)==4,"avance histórico y bajas nuevas conviven al continuar")
	gestor.desde_diccionario(antecedentes(7,3))
	await cuadros()
	verificar(grupo._vivos()==0 and gestor.estado_de(MERMAR)==3,"partida antigua ya entregada conserva la misión y no vuelve a crear objetivos")
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo): DirAccess.remove_absolute(ruta+sufijo)
	print("RECONOCIMIENTO_FINAL: %d comprobaciones · %d fallos"%[total,fallos])
	quit(0 if fallos==0 else 1)
