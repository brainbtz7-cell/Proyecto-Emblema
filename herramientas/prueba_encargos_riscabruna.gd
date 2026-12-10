extends "res://herramientas/prueba_riscabruna_bardo.gd"
const INSPECCION := preload("res://encargos/riscabruna_mandamas.tres")
const CAZA := preload("res://encargos/riscabruna_cazadores.tres")
const MINERALES := preload("res://encargos/riscabruna_minerales.tres")
const ECOS := preload("res://encargos/riscabruna_ecos.tres")

func hablar(npc: Node3D) -> void:
	jugador.teletransportar(npc.global_position+Vector3(0,0,1.2))
	await fisica(15)
	npc.get_node("Interactuable").usar(jugador)
	await cuadros()

func cerrar_dialogo() -> void:
	interfaz.dialogo._terminar_de_escribir()
	await cuadros()
	interfaz.dialogo._avanzado.emit()
	await cuadros()

func esperar_duelo(panel: Control) -> void:
	var limite := Time.get_ticks_msec()+12000
	while panel.visible and (panel._ocupado or panel.motor.fase==MotorDeCombate.Fase.RIVAL):
		await physics_frame
		if Time.get_ticks_msec()>limite:
			verificar(false,"el turno termina dentro del margen")
			return

func cazar_desgarracarnes(ciudad: Node3D) -> void:
	var rivales: Array[Node] = []
	for nombre in ["BordesClausurados","TerrazasRotas","FrenteProfundo"]:
		var manada := ciudad.get_node(nombre+"/Desgarracarnes")
		verificar(manada.get_child_count()==2,"dos Desgarracarnes disponibles en "+nombre)
		rivales.append_array(manada.get_children())
	var panel: Control = interfaz.combate
	for i in 5:
		var rival: CharacterBody3D = rivales[i]
		rival.set_physics_process(false)
		jugador.teletransportar(rival.global_position+Vector3(1.2,.1,0))
		jugador.pv_actuales = jugador.salud_maxima()
		await fisica(12)
		await tecla()
		verificar(panel.visible and panel.motor!=null,"E abre el combate real del Desgarracarnes")
		if not panel.visible or panel.motor==null:return
		panel.motor.tirar = func(caras: int) -> int: return caras
		await esperar_duelo(panel)
		for intento in 12:
			if not panel.visible or panel.motor.terminado():break
			panel._accion("atacar")
			await esperar_duelo(panel)
		var limite := Time.get_ticks_msec()+6000
		while panel.visible and Time.get_ticks_msec()<limite:await physics_frame
		verificar(not panel.visible and gestor.avance_de(CAZA)==i+1,"victoria automática entrega una garra")
		await fisica(8)
		verificar(not is_instance_valid(rival),"la victoria retira al Desgarracarnes")
	verificar(gestor.estado_de(CAZA)==gestor.Estado.CUMPLIDO,"cinco combates reales cumplen la caza")
	var vivos := 0
	for nombre in ["BordesClausurados","TerrazasRotas","FrenteProfundo"]:
		vivos += ciudad.get_node(nombre+"/Desgarracarnes").get_child_count()
	verificar(vivos==1,"las cinco bajas permanecen retiradas")

func correr() -> void:
	Sonido.silencio = true
	guardado = root.get_node("Guardado")
	gestor = root.get_node("Encargos")
	interfaz = root.get_node("Interfaz")
	guardado.automatico = false
	guardado.reiniciar_progreso()
	ruta = OS.get_environment("TEMP").path_join("emblema_misiones_riscabruna_%d.json"%OS.get_process_id())
	guardado.ruta = ruta
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await fisica(35)
	enlazar()
	var ciudad: Node3D = current_scene.get_node("Riscabruna")
	# Aísla las inspecciones. La caza usa E y el mismo perfil hostil del juego.
	for nombre in ["BordesClausurados","TerrazasRotas","FrenteProfundo"]:
		for rival in ciudad.get_node(nombre+"/Desgarracarnes").get_children():rival.nivel_hostil = 0
	verificar(gestor.estado_de(INSPECCION)==gestor.Estado.BLOQUEADO,"Riscabruna espera las siete entregas de Albor")
	progresion_completa()
	var jefe := ciudad.get_node("BarrioDeCanteros/Jefe")
	verificar(jefe._encargo_actual()==INSPECCION,"jefe ofrece la inspección como primer encargo")
	await hablar(jefe)
	await elegir(0)
	verificar(gestor.estado_de(INSPECCION)==gestor.Estado.ACTIVO,"aceptación real en el diálogo del jefe")
	var dinero: int = jugador.monedero.saldo
	for nombre in ["BordesClausurados","TerrazasRotas","FrenteProfundo"]:
		var sector := ciudad.get_node(nombre)
		var zona := sector.get_node("InspeccionDelDerrumbe")
		jugador.teletransportar(zona.global_position+Vector3(.5,.1,0))
		await fisica(15)
		await tecla()
		var avance: int = gestor.avance_de(INSPECCION)
		await tecla()
		verificar(gestor.avance_de(INSPECCION)==avance,"inspección repetida no duplica el derrumbe "+nombre)
	verificar(gestor.estado_de(INSPECCION)==gestor.Estado.CUMPLIDO,"los tres derrumbes cumplen el objetivo")
	verificar(gestor.estado_de(CAZA)==gestor.Estado.BLOQUEADO,"cumplir sin entregar conserva la siguiente tanda bloqueada")
	await hablar(jefe)
	await cerrar_dialogo()
	verificar(gestor.estado_de(INSPECCION)==gestor.Estado.COMPLETADO and jugador.monedero.saldo==dinero+5,"entregar concede cinco monedas")
	jugador._recuperar_recompensas_de_encargos()
	verificar(jugador.monedero.saldo==dinero+5,"recuperar recompensas no vuelve a pagar")
	verificar(gestor.puede_aceptar(CAZA) and gestor.puede_aceptar(MINERALES),"garras y minerales se ofrecen simultáneamente")
	gestor.aceptar(MINERALES)
	var manada := current_scene.get_node("Krabchios")
	verificar(manada!=null,"se conserva la población original de Cayo")
	for i in 7:gestor.contar(MINERALES.clave_de_conteo)
	verificar(gestor.estado_de(MINERALES)==gestor.Estado.CUMPLIDO and gestor.estado_de(CAZA)==gestor.Estado.DISPONIBLE,"minerales no completan ni aceptan la caza")
	gestor.entregar(MINERALES)
	verificar(jugador.monedero.saldo==dinero+15,"el pago de minerales se suma una sola vez")
	gestor.aceptar(CAZA)
	await cazar_desgarracarnes(ciudad)
	gestor.entregar(CAZA)
	var id_curativo: String = CAZA.recompensas_consumibles[0].id
	verificar(jugador.consumibles.cantidad(id_curativo)>0,"la entrega de garras concede el curativo acordado")
	var despues: int = jugador.consumibles.cantidad(id_curativo)
	jugador._recuperar_recompensas_de_encargos()
	verificar(jugador.consumibles.cantidad(id_curativo)==despues,"curativo de encargo no se duplica")
	# Fixture de las tareas urbanas: el recorrido nuevo se prueba en prueba_coherencia_regional.
	preparar_obra_urbana(["almacenes","relevo","manos","union"])
	var entrada := ciudad.get_node("FrenteProfundo/HaciaGalerias")
	verificar(gestor.puede_aceptar(ECOS) and not entrada._zona.disponible,"Galerías espera aceptar el rescate")
	gestor.aceptar(ECOS)
	await fisica(5)
	verificar(entrada._zona.disponible,"aceptar el rescate abre Galerías")
	var boca := ciudad.get_node("BocaDeMina")
	var galeria := ciudad.get_node("GaleriasDeRescate")
	await cruzar(entrada,ciudad.get_node("FrenteProfundo").global_position+Vector3(-27,1.4,0),boca)
	await recorrer_sector(boca)
	await cruzar(boca.get_node("HaciaGalerias"),boca.global_position+Vector3(-27,1.4,0),galeria)
	await recorrer_sector(galeria)
	verificar(jugador.get_node("Camara/Brazo/Lente").environment==load("res://mundo/riscabruna/ambiente_galerias.tres"),"ambiente propio de caverna aplicado al entrar")
	for i in 3:
		var obrero := galeria.get_node("Obrero%d"%(i+1))
		await hablar(obrero)
		await cerrar_dialogo()
		verificar(gestor.avance_de(ECOS)==i+1 and not obrero.visible,"auxiliar cuenta una sola vez y retira al obrero")
	verificar(gestor.estado_de(ECOS)==gestor.Estado.CUMPLIDO,"tres obreros permiten regresar a entregar")
	verificar(guardado.guardar() and guardado.cargar(),"guardar y continuar después del rescate")
	await scene_changed
	await fisica(35)
	enlazar()
	ciudad = current_scene.get_node("Riscabruna")
	verificar(not ciudad.get_node("GaleriasDeRescate/Obrero1").visible and gestor.avance_de(ECOS)==3,"carga conserva obreros auxiliados")
	var vivos := 0
	for nombre in ["BordesClausurados","TerrazasRotas","FrenteProfundo"]:
		var grupo := ciudad.get_node(nombre+"/Desgarracarnes")
		vivos += grupo.get_child_count()
		grupo._physics_process(180.0)
	verificar(vivos==1,"cargar conserva las bajas de la caza")
	await fisica(10)
	vivos = 0
	for nombre in ["BordesClausurados","TerrazasRotas","FrenteProfundo"]:
		vivos += ciudad.get_node(nombre+"/Desgarracarnes").get_child_count()
	verificar(vivos==6 and gestor.avance_de(CAZA)==5,"tres minutos reponen fauna y conservan las garras entregadas")
	jefe = ciudad.get_node("BarrioDeCanteros/Jefe")
	await hablar(jefe)
	await cerrar_dialogo()
	verificar(jugador.get_node("Camara/Brazo/Lente").environment!=load("res://mundo/riscabruna/ambiente_galerias.tres"),"salir de Galerías restaura el ambiente exterior")
	verificar(gestor.estado_de(ECOS)==gestor.Estado.COMPLETADO and jugador.consumibles.cantidad(id_curativo)==despues+1,"entrega del rescate concede un curativo único")
	print("ENCARGOS_RISCABRUNA: ",total," comprobaciones, ",fallos," fallos")
	quit(1 if fallos else 0)

func preparar_obra_urbana(ids: Array[String]) -> void:
	var datos: Dictionary=gestor.a_diccionario()
	for id: String in ids:
		var e: Encargo=load("res://encargos/riscabruna_%s.tres"%id)
		if not gestor.iniciada(e):datos.encargos.append({"id":str(e.id),"estado":3,"avance":e.cantidad})
	gestor.desde_diccionario(datos)
	var obra: Node3D=current_scene.get_node("Riscabruna/Reconstruccion")
	obra.escenas.assign(["aviso","llegada","plan","convocar","cierre"])
