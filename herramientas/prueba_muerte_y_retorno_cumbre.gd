extends "res://herramientas/prueba_cierre_del_acto.gd"
func correr() -> void:
	Sonido.silencio=true
	guardado=root.get_node("Guardado")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	guardado.ruta="res://.godot/muerte_cumbre_%d.json"%OS.get_process_id()
	gestor=root.get_node("Encargos")
	interfaz=root.get_node("Interfaz")
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await cuadros(45)
	enlazar()
	await listo_para_misiones()
	var crisis: Node3D=ciudad.get_node("CrisisMinera")
	crisis.declarar_hostilidad()
	await cuadros(10)
	for i in 3:cierre.ascenso.mostrar_paso(i,true)
	cierre.bienvenida=true
	cierre.actualizar()
	await iniciar_pelea()
	verificar(ciudad.get_node("BarrioDeCanteros/Jefe").get_meta("guiando_cumbre",false),"el jefe ayuda también en la rama hostil al remanente")
	var combate: Control=interfaz.combate
	combate.pausa_de_resultado=.01
	combate.pausa_de_victoria=.01
	verificar(is_instance_valid(combate.arena.contexto) and combate.arena.contexto.get_child_count()==2,"el guía y su cuerda se presentan en la arena habitual")
	combate._retirarse()
	await esperar(func() -> bool:return not cierre._ocupado,"retirada sin resolver el encuentro")
	verificar(cierre.resolucion.is_empty() and not jugador.llaves.tiene("recursos_serrabeak"),"retirarse no mata ni entrega premios")
	await cuadros(25)
	await iniciar_pelea()
	combate.motor.jugador.pv=0
	combate.motor._comprobar_final()
	combate._actualizar()
	verificar(combate._reintentar.visible and combate._volver.visible,"derrota conserva reintento y salida habituales")
	combate._reintentar.pressed.emit()
	await cuadros(10)
	verificar(combate.motor.encuentro.rondas==0 and not combate.motor.terminado(),"reintentar limpia ciclos y vuelve a empezar")
	combate.motor.jugador.pv=0
	combate.motor._comprobar_final()
	combate._actualizar()
	combate._volver.pressed.emit()
	await esperar(func() -> bool:return not cierre._ocupado and cierre.resolucion.is_empty(),"salir derrotado no resuelve la misión ni entrega premios")
	await cuadros(25)
	await iniciar_pelea()
	# Solo se prepara el último PV para aislar el flujo narrativo de las cifras de balance.
	var motor: MotorDeCombate=combate.motor
	motor.rival.pv=1
	motor.tirar=func(caras: int) -> int:return caras
	combate._accion("atacar")
	await esperar(func() -> bool:return cierre.resolucion=="muerte" and not cierre._ocupado,"victoria vuelve a la aventura y registra muerte")
	verificar(not cierre.madre.visible and jugador.llaves.tiene("recursos_serrabeak") and not jugador.llaves.tiene("lagrimas_cumbre"),"muerte entrega solo recursos y retira a la Madre")
	await cuadros(20)
	jugador.teletransportar(cierre.cumbre.to_global(Vector3(27,1.5,0)))
	await cuadros(20)
	cierre.cumbre.get_node("LecturaDeLaTableta").usar(jugador)
	await esperar(func() -> bool:return is_instance_valid(cierre.pagina_tableta),"la rama letal también abre el cómic")
	await avanzar_vinetas()
	await drenar(0)
	await drenar(0)
	await esperar(func() -> bool:return cierre.finalizado and not cierre._ocupado,"la otra resolución también completa el Acto 1")
	await esperar(func() -> bool:return ciudad.etapas[1].contiene(jugador.global_position) and not interfaz.en_travesia,"elección final usa fundido y retorna a Riscabruna")
	verificar(jugador.llaves.tiene("estribos_del_risco") and jugador.doble_salto,"Estribos en la ruta de muerte")
	verificar(cierre.preguntar_por_profeta,"se pudo consultar por el falso profeta")
	verificar(not obra.unido and obra.vinculo_roto,"la ceremonia no restaura el vínculo roto con el Maestro")
	verificar(guardado.guardar() and guardado.cargar(),"guarda y carga el desenlace de muerte")
	await scene_changed
	await cuadros(45)
	enlazar()
	verificar(cierre.finalizado and cierre.resolucion=="muerte" and not cierre.madre.visible,"no reaparece el jefe tras cargar")
	verificar(ciudad.etapas[1].contiene(jugador.global_position),"retorno guardado dentro de Riscabruna")
	print("MUERTE_CUMBRE_FINAL: ",fallos==0," · ",total," comprobaciones")
	quit(0 if fallos==0 else 1)
