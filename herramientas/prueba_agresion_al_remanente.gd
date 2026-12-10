extends "res://herramientas/prueba_decision_del_constructor.gd"
## Elección física del representante, cancelación, combate v2, retirada y carga real.
var crisis: Node3D
var representante: Node3D
func esperar(condicion: Callable, texto: String, demora := 7000) -> bool:
	var fin:=Time.get_ticks_msec()+demora
	while not condicion.call() and Time.get_ticks_msec()<fin:await physics_frame
	var bien: bool=condicion.call()
	verificar(bien,texto)
	return bien
func opciones_elegir(i: int) -> void:
	interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(i).pressed.emit()
	await process_frame
func proponer_agresion() -> void:
	jugador.teletransportar(representante.global_position+Vector3(0,.15,1.1))
	await cuadros(20)
	representante.get_node("Interactuable").usar(jugador)
	await hasta_opciones()
	await opciones_elegir(1)
	await esperar(func() -> bool:return interfaz.dialogo.abierto and interfaz.dialogo._nombre.text=="Maestro de obras","el Maestro advierte antes de la confirmación")
	verificar(not crisis.hostil and not obra.vinculo_roto,"leer la advertencia no compromete la agresión")
	await hasta_opciones()
	verificar(interfaz.dialogo._nombre.text=="Atacar al remanente" and not crisis.hostil,"confirmación explícita todavía permite cancelar")
func enlazar_nuevo() -> void:
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	ciudad=mundo.get_node("Riscabruna")
	obra=ciudad.get_node("Reconstruccion")
	crisis=ciudad.get_node("CrisisMinera")
	representante=ciudad.get_node("CamaraDelRemanente/Remanente")
func correr() -> void:
	Sonido.silencio=true
	guardado=root.get_node("Guardado")
	gestor=root.get_node("Encargos")
	interfaz=root.get_node("Interfaz")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	guardado.ruta="res://.godot/agresion_remanente_%d.json"%OS.get_process_id()
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await cuadros(40)
	enlazar_nuevo()
	obra.escenas.assign(["aviso","llegada","plan","convocar","cierre"])
	var datos:=registros_previos()
	for id: String in obra.IDS.slice(0,9):
		var e: Encargo=obra.ficha(id)
		datos.append({"id":str(e.id),"estado":3,"avance":e.cantidad})
	gestor.desde_diccionario({"encargos":datos})
	gestor.aceptar(obra.ficha("remanente"))
	var ficha: Resource=load("res://nucleo/combate/defensor_remanente_prueba.tres")
	verificar(ficha.nivel==2 and ficha.salud==14 and ficha.fuerza==10 and ficha.agilidad==8 and ficha.armadura==1 and ficha.dado_dano==4,"ficha provisional aprobada, sin otra cifra de daño")
	verificar(obra.violencia_rompe_vinculo,"regla de ruptura activada")
	await proponer_agresion()
	# Escape elige No atacar; no se concede ni se quita nada al cancelar.
	var evento:=InputEventAction.new()
	evento.action=&"ui_cancel"
	evento.pressed=true
	interfaz.dialogo._input(evento)
	await cuadros(20)
	verificar(not crisis.hostil and not obra.vinculo_roto and not interfaz.combate.visible,"cancelar conserva vínculo y evita combate")
	await proponer_agresion()
	verificar(root.gui_get_focus_owner().text=="No atacar","la opción enfocada por defecto es la segura")
	await opciones_elegir(0)
	await cuadros(20)
	verificar(not crisis.hostil and not obra.vinculo_roto,"No atacar también conserva el vínculo")
	# Antes de la agresión todavía se puede escuchar y ayudar.
	representante.get_node("Interactuable").usar(jugador)
	await hasta_opciones()
	await opciones_elegir(0)
	await drenar()
	verificar(crisis.escuchado and representante.get_node("Interactuable").disponible,"la vía pacífica sigue disponible tras cancelar")
	obra.respaldo=0
	obra.unido=true
	await cuadros(20)
	await proponer_agresion()
	verificar(obra.unido,"la confirmación todavía no expulsó al compañero")
	await opciones_elegir(1)
	verificar(crisis.hostil and obra.vinculo_roto and not obra.unido,"solo confirmar rompe el vínculo, también si ya viajaba con nosotros")
	if not await esperar(func() -> bool:return interfaz.combate.visible and interfaz.combate.motor!=null,"agresión abre el combate actual"):quit(1);return
	verificar(interfaz.combate.arena.modelo_rival!=null and interfaz.combate.arena.modelo_rival.visible,"figura caprina visible en la arena")
	await esperar(func() -> bool:return not interfaz.combate._ocupado and interfaz.combate.motor.fase==MotorDeCombate.Fase.JUGADOR,"turno disponible para retirada")
	interfaz.combate._retirarse()
	await esperar(func() -> bool:return not interfaz.combate.visible,"retirada devuelve a exploración")
	await cuadros(20)
	verificar(crisis.hostil and obra.vinculo_roto and not crisis.defensor_vencido,"retirarse no deshace la agresión ni finge victoria")
	verificar(representante.get_node("Interactuable").disponible,"defensor pendiente puede enfrentarse de nuevo")
	verificar(guardado.guardar() and guardado.cargar(),"guardar y continuar tras retirarse")
	await scene_changed
	await cuadros(45)
	enlazar_nuevo()
	verificar(crisis.hostil and obra.vinculo_roto and not obra.unido,"carga conserva ruptura y ausencia de compañía")
	verificar(not interfaz.combate.visible and representante.visible,"Continuar no inicia otro combate automáticamente")
	var antes: Dictionary=jugador.progreso.a_diccionario()
	jugador.teletransportar(representante.global_position+Vector3(0,.15,1.1))
	await cuadros(20)
	representante.get_node("Interactuable").usar(jugador)
	if not await esperar(func() -> bool:return interfaz.combate.visible,"E reanuda el enfrentamiento pendiente sin repetir la decisión"):quit(1);return
	var panel: Control=interfaz.combate
	panel.motor.tirar=func(caras: int) -> int:return caras
	for i in 10:
		await esperar(func() -> bool:return not panel.visible or not panel._ocupado,"resolución del turno",12000)
		if not panel.visible:break
		if panel.motor.fase==MotorDeCombate.Fase.JUGADOR:panel._accion("atacar")
		await cuadros(20)
	await esperar(func() -> bool:return not panel.visible,"victoria retorna automáticamente",12000)
	await cuadros(20)
	verificar(crisis.defensor_vencido and not representante.visible and not representante.get_node("Interactuable").disponible,"victoria única retira al defensor")
	verificar(jugador.progreso.nivel==int(antes.nivel) and is_equal_approx(jugador.progreso.porcentaje,float(antes.porcentaje)),"el defensor no concede EXP duplicada fuera del encargo")
	var veta: Node3D=ciudad.get_node("VetaHerida")
	veta.get_node("AnclajeRoto").usar(jugador)
	veta.get_node("ExcavacionReciente").usar(jugador)
	verificar(gestor.estado_de(obra.ficha("remanente"))==2,"derrotar al defensor y reunir pruebas conserva la continuidad")
	ciudad.get_node("BarrioDeCanteros/Jefe")._al_hablar(jugador)
	await drenar()
	verificar(obra.entregada("remanente") and not crisis.comercio_habilitado() and crisis.titulo.is_empty(),"entrega hostil conserva avance sin título o permiso pacífico")
	obra.respaldo=0
	var finales: Dictionary=gestor.a_diccionario()
	finales.encargos.append({"id":"riscabruna_verdad","estado":3,"avance":1})
	gestor.desde_diccionario(finales)
	verificar(not obra.puede_invitar(),"el respaldo posterior no restaura la compañía")
	interfaz._pausa._actualizar_companeros()
	verificar(interfaz._pausa._companeros.get_children().any(func(n: Node) -> bool:return n is Label and n.text.contains("Agrediste al remanente")),"Tab recuerda la causa de la ruptura")
	verificar(guardado.guardar() and guardado.cargar(),"segundo guardado tras victoria")
	await scene_changed
	await cuadros(45)
	enlazar_nuevo()
	verificar(crisis.defensor_vencido and not representante.visible and not obra.puede_invitar(),"baja única y exclusión permanecen al continuar")
	for sufijo: String in ["",".bak",".tmp"]:
		if FileAccess.file_exists(guardado.ruta+sufijo):DirAccess.remove_absolute(guardado.ruta+sufijo)
	print("AGRESION_REMANENTE_FINAL: %d comprobaciones · %d fallos"%[total,fallos])
	quit(0 if fallos==0 else 1)
