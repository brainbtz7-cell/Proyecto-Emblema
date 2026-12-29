extends "res://herramientas/prueba_tablones_y_accesos.gd"
## Flujo de tablón completo y huida física con carga real durante la secuencia.
const LOMOS := preload("res://encargos/puerto_junco_pescador_lomos.tres")
const CUERO := preload("res://encargos/puerto_junco_pescador_cuero.tres")
const DEFENSAS := preload("res://encargos/puerto_junco_jefe_defensas.tres")
const TESTIGO := preload("res://encargos/puerto_albor_testigo_silenciado.tres")
func cerrar_texto() -> void:
	interfaz.dialogo._terminar_de_escribir()
	await process_frame
	interfaz.dialogo._avanzado.emit()
	await process_frame
func esperar(condicion: Callable,segundos := 15.0) -> bool:
	var fin := Time.get_ticks_msec()+int(segundos*1000)
	while not condicion.call() and Time.get_ticks_msec()<fin:await physics_frame
	return condicion.call()
func seleccionar(encargo: Resource) -> void:
	var indice: int = interfaz.tablon._publicaciones.find(encargo)
	verificar(indice>=0,"anuncio en el grupo actual: "+encargo.titulo)
	if indice>=0:interfaz.tablon._seleccionar(indice)
func pulsar_interactuar() -> void:
	var evento := InputEventAction.new()
	evento.action = &"interactuar"
	evento.pressed = true
	root.push_input(evento)
	evento = InputEventAction.new()
	evento.action = &"interactuar"
	root.push_input(evento)
func datos_investigacion() -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for id: StringName in preload("res://encargos/cadenas/puerto_junco.tres").encargos:
		var encargo: Resource = load("res://encargos/%s.tres"%id)
		lista.append({"id":str(id),"estado":3,"avance":encargo.cantidad})
	for id: String in ["puerto_albor_gruta_olvidada","puerto_albor_arena","puerto_albor_caparazones","puerto_albor_dudas_razonables"]:
		var encargo: Resource = load("res://encargos/%s.tres"%id)
		lista.append({"id":id,"estado":3,"avance":encargo.cantidad})
	lista.append({"id":str(TESTIGO.id),"estado":1,"avance":3,"elementos":["cuerpo","sicario","nota"]})
	lista.append({"id":"la_voz_desenmascara_al_impostor","estado":1,"avance":0})
	return lista
func correr() -> void:
	guardado = root.get_node("Guardado")
	guardado.automatico = false
	guardado.ruta = "res://.godot/flujo_acusacion_%d.json"%OS.get_process_id()
	guardado.reiniciar_progreso()
	gestor = root.get_node("Encargos")
	interfaz = root.get_node("Interfaz")
	Sonido.silencio = true
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await cuadros(45)
	mundo = current_scene
	jugador = mundo.get_node("Jugador")
	var pocion: Resource = load("res://objetos/consumibles/curacion_prueba.tres")
	verificar(pocion.nombre=="Poción de curación" and pocion.id=="curacion_prueba" and pocion.curacion==6,"poción renombrada sin cambiar ID ni efecto")
	var pescador: Node3D = mundo.get_node("Pescador")
	pescador._al_hablar(jugador)
	await process_frame
	verificar(interfaz.dialogo.abierto and interfaz.dialogo.get_node("Caja/Columna/Texto").text.contains("tablón"),"pescador explica aceptar y entregar en tablón")
	verificar(not gestor.iniciada(LOMOS),"hablar con el pescador no acepta el encargo")
	await cerrar_texto()
	await create_timer(.25).timeout
	var bardo: CharacterBody3D = mundo.get_node("Bardo")
	var apariciones: Node = bardo.get_node("Apariciones")
	apariciones.saludo_junco = true
	apariciones._actualizar_momento()
	verificar(not bardo.visible and not apariciones._voz.playing,"bardo espera fuera del bosque antes de la primera entrega")
	var tablon: Node3D = mundo.get_node("Tablon")
	verificar(tablon.get_node("Globo").visible,"tablón con un anuncio nuevo muestra exclamación")
	interfaz.abrir_tablon(tablon)
	seleccionar(LOMOS)
	pulsar_interactuar()
	verificar(gestor.estado_de(LOMOS)==1 and not tablon.get_node("Globo").visible,"aceptar único anuncio apaga exclamación")
	verificar(not bardo.visible,"aceptar la primera misión no adelanta al bardo")
	for i in 7:gestor.contar(LOMOS.clave_de_conteo,StringName("lomo%d"%i))
	verificar(not bardo.visible and tablon.get_node("Globo").visible and tablon.get_node("Globo").modulate==Color("ffda57"),"cumplir sin entregar señala la entrega sin adelantar al Bardo")
	pulsar_interactuar()
	verificar(gestor.estado_de(LOMOS)==3,"primera misión se entrega desde el tablón sin volver al pescador")
	verificar(bardo.visible and apariciones.momento==apariciones.Momento.BOSQUE and apariciones._musical.visible,"entrega habilita al bardo tocando en el bosque")
	verificar(interfaz.tablon._publicaciones.size()==2 and not interfaz.tablon._publicaciones.has(LOMOS),"grupo de pendientes no mezcla completados")
	interfaz.tablon.mostrar_grupo(true)
	verificar(interfaz.tablon._publicaciones==[LOMOS],"historial separado conserva primera entrega")
	interfaz.tablon._activar()
	verificar(gestor.estado_de(LOMOS)==3,"historial no vuelve a entregar premios")
	interfaz.tablon.mostrar_grupo(false)
	seleccionar(DEFENSAS)
	verificar(interfaz.tablon.accion.text.ends_with("Hablar con el jefe pesquero"),"acción nombra al contacto concreto")
	pulsar_interactuar()
	verificar(gestor.consulta_pendiente(DEFENSAS),"la consulta sigue requiriendo al jefe pesquero")
	verificar(interfaz.tablon._publicaciones[interfaz.tablon._seleccion]==CUERO,"aceptar señala el siguiente anuncio disponible")
	pulsar_interactuar()
	verificar(not tablon.get_node("Globo").visible,"sin anuncios por tomar no queda exclamación aunque haya consultas")
	interfaz._cerrar_tablon()
	await create_timer(.25).timeout
	mundo.get_node("JefePesquero")._al_hablar(jugador)
	await process_frame
	interfaz.dialogo._terminar_de_escribir()
	await process_frame
	interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(0).pressed.emit()
	await process_frame
	var senales := 0
	for defensa: Node3D in get_nodes_in_group("defensas_de_junco"):
		if defensa.get_node("ObjetivoPendiente").visible:senales+=1
	verificar(senales==3,"tres defensas pendientes con exclamación amarilla")
	var seguimiento: Control = interfaz.get_node("Seguimiento")
	verificar(gestor.en_curso().size()==2 and seguimiento.get_node("Columna/OtrosEncargosActivos").get_children().filter(func(n: Node) -> bool:return n is VBoxContainer).size()==1,"las dos misiones activas se muestran en HUD")
	var defensa: Node3D = get_nodes_in_group("defensas_de_junco")[0]
	defensa._levantar(jugador)
	verificar(not defensa.get_node("ObjetivoPendiente").visible and gestor.avance_de(DEFENSAS)==1,"levantar valla retira solo su marcador")
	for i in 7:gestor.contar(CUERO.clave_de_conteo,StringName("cuero%d"%i))
	await create_timer(.25).timeout
	interfaz.abrir_tablon(tablon)
	seleccionar(CUERO)
	interfaz.tablon._activar()
	verificar(gestor.estado_de(CUERO)==3,"segundo pedido del pescador también se entrega en tablón")
	interfaz._cerrar_tablon()
	gestor.desde_diccionario({"encargos":datos_investigacion()})
	await cuadros()
	var bote: Node3D = mundo.get_node("BoteAAlbor")
	jugador.teletransportar(bote.global_position+Vector3.UP*.15)
	await cuadros()
	await create_timer(.25).timeout
	bote.get_node("Interactuable").usar(jugador)
	verificar(await esperar(func() -> bool:return interfaz.dialogo.abierto,12),"regreso real en bote activa acusación sin interacción adicional")
	var escena: Node3D = mundo.get_node("IntrigaAlbor/AcusacionYHuida")
	verificar(interfaz.dialogo.get_node("Caja/Columna/Nombre").text=="Profeta","el Profeta acusa personalmente")
	verificar(interfaz.dialogo._retrato.visible and interfaz.dialogo._retrato.texture.resource_path=="res://interfaz/retrato_profeta.tres","viñeta usa el retrato aprobado del Profeta")
	verificar(mundo.get_node("IntrigaAlbor")._habitantes.all(func(n: Node3D) -> bool:return not n.visible),"vecinos del grupo no se duplican en sus puestos habituales")
	verificar(escena._grupo.get_child_count()==4 and escena._vecinos.size()==3,"Profeta y tres habitantes forman el grupo acusador")
	verificar(escena._vecinos.all(func(n: Node3D) -> bool:return n.global_position.x>escena._profeta.global_position.x),"habitantes detrás del Profeta, opuestos a la salida")
	var antes := jugador.global_position
	Input.action_press("mover_derecha")
	await cuadros(12)
	verificar(jugador.global_position.distance_to(antes)<.05,"durante acusación no responde al movimiento manual")
	await cerrar_texto()
	await cuadros(18)
	Input.action_release("mover_derecha")
	verificar(jugador.global_position.x<antes.x-.5 and jugador.recorrido_guiado,"terminar diálogo inicia carrera automática hacia el oeste")
	verificar(gestor.contado(TESTIGO,&"acusacion") and gestor.avance_de(TESTIGO)==4,"acusación cuenta una sola vez")
	var guardado_secuencia: Dictionary = escena.a_diccionario()
	verificar(guardado.guardar() and guardado.cargar(),"guardar y continuar durante la carrera")
	await scene_changed
	await cuadros(50)
	mundo = current_scene
	jugador = mundo.get_node("Jugador")
	escena = mundo.get_node("IntrigaAlbor/AcusacionYHuida")
	verificar(escena.fase>=guardado_secuencia.fase and not interfaz.dialogo.abierto,"continuar retoma la huida sin repetir acusación")
	verificar(await esperar(func() -> bool:return escena.fase==3 and not interfaz.en_travesia,20),"ruta completa termina en la salida con el fundido existente")
	await cuadros(25)
	verificar(not interfaz.en_secuencia and not jugador.recorrido_guiado,"la salida devuelve el control del personaje")
	verificar(jugador.global_position.distance_to(mundo.get_node("RetornoDeAlbor").global_position)<1.5,"huida termina en el sendero, no en un sitio arbitrario")
	verificar(mundo.get_node("IntrigaAlbor")._habitantes.all(func(n: Node3D) -> bool:return n.visible),"tras la huida se restauran vecinos e interacciones del pueblo")
	verificar(gestor.avance_de(TESTIGO)==4 and not is_instance_valid(escena._grupo),"sin contar dos veces ni dejar acusadores duplicados")
	for sufijo: String in ["",".bak",".tmp"]:
		if FileAccess.file_exists(guardado.ruta+sufijo):DirAccess.remove_absolute(guardado.ruta+sufijo)
	print("FLUJO_ANUNCIOS_ACUSACION_FINAL: %d comprobaciones · %d fallos"%[total,fallos])
	quit(0 if fallos==0 else 1)
