extends SceneTree
## Flujo real de Junco, admisión por entregas, arsenal y modelos. No utiliza la partida personal.
var fallos := 0
var total := 0
var mundo: Node3D
var jugador: CharacterBody3D
var interfaz: Node
var salida := "../RevisionJugabilidad/Capturas"

func _initialize() -> void:call_deferred("_correr")
func verificar(valor: bool,texto: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("REVISION: ",texto," = ",valor)
func cuadros(n := 5) -> void:
	for i in n:await process_frame
func foto(nombre: String) -> void:
	if DisplayServer.get_name() == "headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
func mover_mouse(p: Vector2) -> void:
	var evento := InputEventMouseMotion.new()
	evento.position = p
	evento.global_position = p
	Input.parse_input_event(evento)
func foto_ayuda(boton: Button,nombre: String,p: Vector2) -> void:
	# Ventanas ocultas de QA no siempre reciben hover nativo: se renderiza el mismo widget.
	var ayuda: Control = boton._make_custom_tooltip(boton.tooltip_text)
	interfaz.add_child(ayuda)
	ayuda.position = p
	await cuadros(3)
	verificar(ayuda.size.x<=600 and ayuda.size.y>30,"descripción legible dentro de la ventana")
	await foto(nombre)
	ayuda.free()
func posicion(p: Vector2) -> Vector3:
	return Vector3(p.x,mundo.get_node("Terreno").altura_en(p.x,p.y)+.1,p.y)
func entregar(encargo: Encargo) -> void:
	var gestor := root.get_node("Encargos")
	gestor.aceptar(encargo)
	for i in encargo.cantidad:gestor.contar(encargo.clave_de_conteo,StringName("revision_"+str(i)))
	gestor.entregar(encargo)
func opcion(indice: int) -> void:
	interfaz.dialogo._terminar_de_escribir()
	await cuadros()
	interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(indice).pressed.emit()
	await cuadros()
func _correr() -> void:
	Sonido.silencio = true # La prueba mide jugabilidad; no deja reproducciones activas al cerrar.
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():salida = args[0]
	DirAccess.make_dir_recursive_absolute(salida)
	root.size = Vector2i(1440,900)
	var guardado := root.get_node("Guardado")
	guardado.automatico = false
	guardado.reiniciar_progreso()
	interfaz = root.get_node("Interfaz")
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await cuadros(35)
	mundo = current_scene
	jugador = mundo.get_node("Jugador")
	var gestor := root.get_node("Encargos")
	var cadena: CadenaDeEncargos = preload("res://encargos/cadenas/puerto_junco.tres")
	verificar(gestor.ofertas_de(cadena).size()==1,"solo lomos se ofrece al llegar")
	verificar(mundo.get_node("Guardia").position.x>85 and mundo.get_node("Pescador").position.x<65,"encargo Klaimyr al puerto y Uscita a su lugar anterior")
	verificar(mundo.get_node("Asaltantes")._vivos()==0,"sin exploradores antes de la misión de reconocimiento")
	var acceso: Node3D = mundo.get_node("AccesoAlbor")
	verificar(not acceso.abierto,"Albor cerrado en partida inicial")
	# La colisión cubre la ciudad y no permite entrar por el agua; una carga antigua se recupera fuera.
	jugador.teletransportar(posicion(TrazadoSalbruma.PUERTO_ALBOR))
	await physics_frame
	await physics_frame
	verificar(not acceso.recinto.has_point(Vector2(jugador.position.x,jugador.position.z)),"no permite entrar ni reaparecer dentro antes de entregar Junco")
	jugador.teletransportar(posicion(acceso.entrada))
	jugador.get_node("Camara").rotation.y = -.85
	await cuadros(12)
	await foto("01_acceso_bloqueado")
	jugador.set_physics_process(false)
	jugador.teletransportar(posicion(Vector2(acceso.recinto.position.x-1.2,-154)))
	for i in 40:
		jugador.velocity = Vector3(5,0,0)
		jugador.move_and_slide()
		await physics_frame
	verificar(jugador.position.x<acceso.recinto.position.x,"colisión física cierra el camino de entrada")
	jugador.teletransportar(Vector3(acceso.recinto.end.x+1,-.65,-161))
	for i in 40:
		jugador.velocity = Vector3(-5,0,0)
		jugador.move_and_slide()
		await physics_frame
	verificar(jugador.position.x>acceso.recinto.end.x,"no se evade la admisión por el borde inundado")
	jugador.set_physics_process(true)
	var instructor: Node3D = mundo.get_node("InstructorJunco")
	jugador.teletransportar(instructor.global_position+Vector3(0,.1,1.5))
	await cuadros(6)
	verificar(not jugador.equipar_arma("trident"),"ni siquiera otra arma del estilo inicial sin elegir técnica")
	verificar(not jugador.equipar_arma("greatsword"),"arma de rol no aprendido bloqueada")
	verificar(not jugador.entrenar_estilo(instructor,"barbaro"),"sin elección no se aprende ni equipa un estilo")
	verificar(not jugador.entrenar_estilo(mundo.get_node("InstructorAlbor"),"barbaro","segundo_aliento"),"instructor remoto rechazado")
	# Se recorre la elección real, con información al pasar el ratón y cancelación sin efectos.
	instructor.get_node("Interactuable").usar(jugador)
	await cuadros()
	await opcion(1)
	await opcion(0)
	interfaz.dialogo._terminar_de_escribir()
	await cuadros()
	var opciones: HBoxContainer = interfaz.dialogo.get_node("Caja/Columna/Opciones")
	verificar(not opciones.get_child(0).tooltip_text.is_empty() and opciones.get_child(2).tooltip_text.contains("PV"),"descripción de cada técnica en opciones de instructor")
	if DisplayServer.get_name()!="headless":
		mover_mouse(opciones.get_child(2).get_global_rect().get_center())
		await create_timer(.9).timeout
	await foto_ayuda(opciones.get_child(2),"02_eleccion_habilidades",Vector2(620,530))
	await opcion(2)
	await opcion(1)
	verificar(not jugador.estilo_de_pelea.aprendido("barbaro"),"cancelar la confirmación no aprende el rol")
	await opcion(3)
	verificar(not interfaz.dialogo.abierto,"diálogo cierra correctamente")
	verificar(jugador.entrenar_estilo(instructor,"especialista","punta_palanca"),"aprende y confirma Especialista")
	verificar(jugador.entrenar_estilo(instructor,"barbaro","segundo_aliento"),"aprende y confirma Bárbaro")
	var inventario: InventarioDeExploracion = interfaz.inventario
	inventario.actualizar(jugador)
	verificar(inventario.armas.item_count==4,"inventario muestra las cuatro armas")
	inventario._seleccionar_arma(1)
	inventario._equipar_arma()
	verificar(jugador.estilo_de_pelea.arma=="trident" and jugador.estilo_de_pelea.estilo=="especialista","inventario alterna al Especialista aprendido")
	verificar(jugador.estilo_de_pelea.tecnica_de("especialista")=="punta_palanca","recupera la técnica propia del estilo")
	inventario._seleccionar_arma(3)
	inventario._equipar_arma()
	verificar(jugador.estilo_de_pelea.arma=="war_axe" and jugador.estilo_de_pelea.clase=="Guerrero","inventario alterna al Bárbaro sin cambiar clase")
	inventario.show()
	inventario.secciones.current_tab = 1
	await cuadros()
	await foto("03_inventario_armas")
	inventario.hide()
	var datos: Dictionary = jugador.estilo_de_pelea.a_diccionario()
	var restaurado := EstiloDelGuerrero.new()
	restaurado.restaurar(datos)
	verificar(restaurado.equipar("war_spear") and restaurado.equipar("war_axe") and restaurado.tecnica_de("barbaro")=="segundo_aliento","guardado restaura aprendizajes y ambas técnicas")
	restaurado.restaurar({"clase":"Mago","estilo":"barbaro","arma":"war_axe"})
	verificar(restaurado.clase=="Guerrero" and restaurado.arma=="war_spear","guardado inválido no cambia la clase")
	restaurado.restaurar({"clase":"Guerrero","estilo":"barbaro","arma":"war_axe","tecnicas":{"barbaro":"segundo_aliento"}})
	verificar(restaurado.arma=="war_axe" and not restaurado.equipar("greatsword"),"partida anterior conserva arma y exige confirmar antes de cambiar")
	var perfil := (load("res://nucleo/combate/reglas_especialista.tres") as ReglasDeCombate).leer()
	restaurado.aplicar_al_duelo(perfil)
	verificar(perfil.player.abilities.size()==2 and perfil.player.abilities[1].id=="segundo_aliento","partida anterior conserva su técnica activa sin habilitar cambios de arma")
	var heredado := EstiloDelGuerrero.new()
	heredado.restaurar(restaurado.a_diccionario())
	heredado.aplicar_al_duelo(perfil)
	verificar(perfil.player.abilities.size()==2 and not heredado.equipar("greatsword"),"volver a guardar conserva técnica heredada y bloqueo de cambios")
	jugador.equipar_arma("trident")
	var rival: CharacterBody3D = load("res://fauna/uscita.tscn").instantiate()
	mundo.add_child(rival)
	rival.set_physics_process(false)
	rival.global_position = jugador.global_position+Vector3(3,0,0)
	var combate: Control = interfaz.combate
	combate.iniciar(jugador.modelo,rival.get_node("Modelo"),"Uscita",12,4,ManiobrasDeCombate.Estilo.USCITA)
	var limite := Time.get_ticks_msec()+8000
	while combate._ocupado and Time.get_ticks_msec()<limite:await process_frame
	verificar(combate._atacar.tooltip_text.contains("%") and combate._habilidades[1].tooltip_text.contains("%"),"ataque y técnica muestran probabilidad real de impacto")
	if DisplayServer.get_name()!="headless":
		mover_mouse(combate._habilidades[1].get_global_rect().get_center())
		await create_timer(.9).timeout
	await foto_ayuda(combate._habilidades[1],"08_acierto_habilidad",Vector2(650,540))
	combate.motor.rival.pv = 1
	combate.motor.tirar = func(caras: int) -> int:return caras
	combate._accion("atacar")
	limite = Time.get_ticks_msec()+8000
	while combate.visible and Time.get_ticks_msec()<limite:await process_frame
	verificar(not combate.visible,"la prueba vuelve a explorar después del duelo")
	rival.queue_free()
	await create_timer(.3).timeout
	var previos: Array[Dictionary] = []
	for id in [cadena.encargos[0],cadena.encargos[2],cadena.encargos[3]]:
		var e := load("res://encargos/%s.tres"%id) as Encargo
		previos.append({"id":id,"estado":3,"avance":e.cantidad})
	gestor.desde_diccionario({"encargos":previos})
	gestor.aceptar(preload("res://encargos/puerto_junco_guardia_asaltantes.tres"))
	jugador.teletransportar(posicion(TrazadoSalbruma.RECONOCIMIENTO_JUNCO))
	jugador.get_node("Camara").rotation.y = 0
	jugador.get_node("Camara").distancia = 9
	await cuadros(20)
	verificar(mundo.get_node("Asaltantes")._vivos()==7,"aparecen los siete exploradores exclusivos de misión en Junco")
	await foto("06_reconocimiento_junco")
	gestor.desde_diccionario({})
	var orden := [cadena.encargos[0],cadena.encargos[2],cadena.encargos[3],cadena.encargos[1],cadena.encargos[4],cadena.encargos[5],cadena.encargos[6]]
	for indice in orden.size():
		var encargo := load("res://encargos/%s.tres" % orden[indice]) as Encargo
		verificar(gestor.puede_aceptar(encargo),"cadena ofrece encargo en su orden: "+encargo.titulo)
		entregar(encargo)
		await cuadros(2)
		verificar(gestor.entregados_de(cadena)==indice+1,"entrega incrementa avance regional")
		if indice==0:
			verificar(gestor.ofertas_de(cadena).size()==2,"defensas y cuero aparecen al entregar lomos")
			interfaz._pausa.show()
			interfaz._pausa.mostrar_pagina(0)
			await cuadros()
			await foto("07_diario_segunda_tanda")
			interfaz._pausa.hide()
		if indice<6:verificar(not acceso.abierto,"ciudad sigue cerrada hasta completar las siete entregas")
	verificar(acceso.abierto and not acceso._barrera.visible,"las siete entregas abren ciudad y retiran barricada")
	interfaz.dialogo.cerrar()
	jugador.teletransportar(posicion(TrazadoSalbruma.PUERTO_ALBOR))
	await cuadros(8)
	verificar(acceso.recinto.has_point(Vector2(jugador.position.x,jugador.position.z)),"Albor accesible después de cumplir Junco")
	var progreso: Dictionary = gestor.a_diccionario()
	gestor.desde_diccionario({})
	verificar(not acceso.abierto,"reinicio vuelve a bloquear acceso")
	gestor.desde_diccionario(progreso)
	verificar(acceso.abierto,"cargar entregas restaura acceso abierto")
	# Capturas de los habitantes desde el mundo real, con la cámara del jugador.
	for id: String in ["Pescador","JefePesquero","DescansoJunco"]:
		var npc: Node3D = mundo.get_node(id)
		verificar(npc.modelo_visual != null,"referencia propia integrada en "+id)
		jugador.teletransportar(npc.punto_de_atencion() if npc.has_method("punto_de_atencion") else npc.global_position+Vector3(0,.1,2.7))
		jugador.get_node("Camara").rotation.y = 0
		jugador.get_node("Camara").distancia = 4.8
		await cuadros(24)
		await foto("04_"+id)
	# Apoyo de los pies y orientación estable: sin rodillas invertidas ni plantas giradas.
	jugador.teletransportar(posicion(Vector2(70,30)))
	await cuadros(12)
	jugador.set_physics_process(false)
	var figura := jugador.modelo as FiguraPortavoz
	# Primero termina el aterrizaje anterior; la prueba de apoyo comienza en tierra.
	for i in 24:
		figura.animar(1.0/60,Vector3.ZERO,3,true,Vector3.ZERO)
		await process_frame
	for i in 90:
		figura.animar(1.0/60,Vector3(0,0,-3),3,true,Vector3.FORWARD)
		await process_frame
		for sufijo: String in ["Derecho","Izquierdo"]:
			var pie := figura.esqueleto.find_bone("Pie"+sufijo)
			var pose := figura.esqueleto.get_bone_global_pose(pie)
			if i%15==0:verificar(pose.origin.is_finite() and pose.basis.orthonormalized().get_rotation_quaternion().angle_to(figura._reposos[pie].basis.orthonormalized().get_rotation_quaternion())<.02,"pie conserva orientación de apoyo")
		if i%15==0:await foto("05_paso_%02d"%i)
	print("REVISION_FINAL: %d comprobaciones · %d fallos" % [total,fallos])
	interfaz.dialogo._terminar_de_escribir()
	interfaz.dialogo._avanzado.emit()
	await cuadros(5)
	interfaz.dialogo.cerrar()
	mundo.queue_free()
	await cuadros()
	Sonido._cache.clear()
	quit(0 if fallos==0 else 1)
