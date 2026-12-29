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
	jugador.nivel_de_prueba=3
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
	var motor: MotorDeCombate=combate.motor
	var vida_inicial := motor.rival.pv
	verificar(vida_inicial==cierre.FICHA.salud,"la Madre empieza la pelea con toda su vida")
	# Dados reproducibles para verificar el flujo completo con el Especialista de nivel 3.
	var tirada_normal := motor.tirar
	motor.tirar=func(caras: int) -> int:
		return caras if motor.fase==MotorDeCombate.Fase.RESOLVIENDO and not motor._siguiente_jugador else 1
	var ataques := 0
	for i in motor.encuentro.reglas.rondas_maximas:
		if not await esperar(func() -> bool:
			return motor.terminado() or (motor.fase==MotorDeCombate.Fase.JUGADOR and not combate._ocupado),
			"turno de la rama letal %d"%(i+1)):
			break
		if motor.terminado(): break
		if motor.puede_despejar():
			combate._despejar.pressed.emit()
		else:
			combate._accion("atacar")
			ataques+=1
	motor.tirar=tirada_normal
	verificar(motor.rival.pv==0 and ataques>1,"victoria letal por daño desde la vida completa")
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
	var jefe := ciudad.get_node("BarrioDeCanteros/Jefe") as Node3D
	var puesto := jefe.global_position
	var nidal := ciudad.get_node("NidalHerido") as Node3D
	# Incluye un guardado anterior que terminaría con una de las pasarelas ausente.
	cierre.ascenso.mostrar_paso(1,false)
	cierre.actualizar()
	await cuadros(2)
	for puente: Node3D in cierre.ascenso.puentes:
		var forma := puente.get_node("Piso").get_child(0) as CollisionShape3D
		verificar(puente.visible and not forma.disabled,"pasarela permanente tras el cierre: "+str(puente.name))
	if not await llegar_al_nidal() or not await cruzar_a_pie(nidal.get_node("HaciaLaCumbre"),cierre.ascenso,false,-1.0):
		quit(1)
		return
	verificar(not jefe.get_meta("guiando_cumbre",false) and not interfaz.dialogo.abierto,
		"la segunda subida empieza sin guía ni diálogo")
	if not await cruzar_a_pie(cierre.paso_cumbre,cierre.cumbre,true):
		quit(1)
		return
	verificar(jefe.global_position.is_equal_approx(puesto) and not jefe.get_meta("guiando_cumbre",false),
		"el jefe se queda en Riscabruna al cruzar las tres pasarelas a pie")
	verificar(not cierre.cumbre.get_node("EncuentroDeSerrabeak").disponible,"la meseta se puede visitar sin repetir la pelea")
	var llaves: Array = jugador.llaves.a_diccionario()
	var progreso: Dictionary = jugador.progreso.a_diccionario()
	jugador.teletransportar(cierre.cumbre.to_global(Vector3(27,1.5,0)))
	await cuadros(20)
	cierre.cumbre.get_node("LecturaDeLaTableta").usar(jugador)
	await esperar(func() -> bool:return interfaz.dialogo.abierto,"la Tableta reconoce una segunda visita")
	await drenar()
	await cuadros(12)
	verificar(not is_instance_valid(cierre.pagina_tableta) and jugador.llaves.a_diccionario()==llaves
		and jugador.progreso.a_diccionario()==progreso,"revisitar la Tableta no reinicia viñetas ni duplica recompensas")
	print("MUERTE_CUMBRE_FINAL: ",fallos==0," · ",total," comprobaciones")
	quit(0 if fallos==0 else 1)
