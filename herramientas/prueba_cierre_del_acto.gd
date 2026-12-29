extends "res://herramientas/prueba_decision_del_constructor.gd"
var cierre: Node3D
func enlazar() -> void:
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	ciudad=mundo.get_node("Riscabruna")
	obra=ciudad.get_node("Reconstruccion")
	cierre=ciudad.get_node("CierreDelActo")
	obra.escenas.assign(["aviso","llegada","plan","convocar","cierre"])
func esperar(condicion: Callable,texto: String,demora := 8000) -> bool:
	var fin := Time.get_ticks_msec()+demora
	while not condicion.call() and Time.get_ticks_msec()<fin:await process_frame
	verificar(condicion.call(),texto)
	return condicion.call()
func elegir(indice: int) -> void:
	interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(indice).pressed.emit()
	await process_frame
func listo_para_misiones() -> void:
	var datos := registros_previos()
	for id: String in obra.IDS:
		var e: Encargo=obra.ficha(id)
		datos.append({"id":str(e.id),"estado":3,"avance":e.cantidad})
	gestor.desde_diccionario({"encargos":datos})
	await cuadros(5)
	await drenar()
	await cuadros(20)
func iniciar_pelea() -> void:
	jugador.teletransportar(cierre.cumbre.to_global(Vector3(-7,1.5,0)))
	await cuadros(20)
	cierre.cumbre.get_node("EncuentroDeSerrabeak").usar(jugador)
	await hasta_opciones()
	await elegir(0)
	await esperar(func() -> bool:return interfaz.combate.visible,"Serrabeak inicia en el combate habitual")
func avanzar_vinetas(cerrar := true) -> void:
	var vista: Control = cierre.pagina_tableta
	vista.set_process(false)
	vista._process(.71)
	while not vista.pagina.todas_aparecieron():
		vista._process(2)
		if not vista.pagina.todas_aparecieron():
			vista.pagina.avanzar.pressed.emit()
	vista._process(.5)
	if cerrar:
		vista.pagina.avanzar.pressed.emit()
		vista._process(.66)
	await process_frame

func correr() -> void:
	Sonido.silencio=true
	guardado=root.get_node("Guardado")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	guardado.ruta="res://.godot/cierre_del_acto_%d.json"%OS.get_process_id()
	gestor=root.get_node("Encargos")
	interfaz=root.get_node("Interfaz")
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await cuadros(45)
	enlazar()
	verificar(not jugador.doble_salto,"partida nueva reserva doble salto para los Estribos")
	var anterior: Dictionary=jugador.a_diccionario()
	anterior.erase("doble_salto")
	jugador.desde_diccionario(anterior)
	verificar(jugador.doble_salto,"partida histórica sin bandera conserva el doble salto")
	jugador.doble_salto=false
	var albor: Node3D=mundo.get_node("Albor")
	var salida: Node3D=albor.get_node("SenderoDeSalidaAPraderas")
	verificar(albor.get_node("SalidaAPraderas").position.z<albor.distribuir(Vector3(0,0,-180)).z,"salida norte alejada de las fachadas")
	verificar(not salida.bloqueo.get_child(0).disabled and salida.guardia.is_visible_in_tree(),"guardia corta el paso antes de completar Albor")
	verificar(not ciudad.get_node("NidalHerido/HaciaLaCumbre")._zona.disponible,"la cumbre exige los catorce encargos")
	await listo_para_misiones()
	await cuadros(4)
	verificar(salida.bloqueo.get_child(0).disabled and not salida.valla.visible,"el guardia abre al cumplir Albor")
	verificar(ciudad.get_node("NidalHerido/HaciaLaCumbre")._zona.disponible,"cadena completa habilita el ascenso")
	await andar(salida.punto_en(-160)+Vector3.UP*.15,salida.punto_en(-170),"nuevo sendero de Albor, sin saltar")
	await andar(salida.punto_en(-171)+Vector3.UP*.15,salida.punto_en(-181),"puesto abierto de Praderas, sin saltar")
	jugador.teletransportar(ciudad.get_node("NidalHerido").to_global(Vector3(15,1.5,4)))
	await cuadros(20)
	ciudad.get_node("NidalHerido/HaciaLaCumbre")._al_usar(jugador)
	await esperar(func() -> bool:return cierre.ascenso.contiene(jugador.global_position),"fundido real desde el Nidal al ascenso")
	await cuadros(90)
	await drenar()
	await esperar(func() -> bool:return cierre.bienvenida and not cierre._ocupado,"bienvenida del guía terminada")
	await cuadros(20)
	verificar(ciudad.get_node("BarrioDeCanteros/Jefe").get_meta("guiando_cumbre",false),"el jefe real abandona temporalmente su puesto")
	verificar(not cierre.paso_cumbre._zona.disponible,"no se saltea la preparación de pasos")
	for i in 3:
		var zona: Area3D=cierre.ascenso.consultas[i]
		jugador.teletransportar(zona.global_position+Vector3(.2,.15,1))
		await cuadros(20)
		zona.usar(jugador)
		await drenar()
		await esperar(func() -> bool:return not cierre._ocupado,"instalación asistida %d"%(i+1))
		verificar(cierre.ascenso.puentes[i].visible,"pasarela visible %d"%(i+1))
		if i==0:
			verificar(guardado.guardar(),"guarda durante el ascenso")
			verificar(guardado.cargar(),"carga real durante el ascenso")
			await scene_changed
			await cuadros(45)
			enlazar()
			verificar(cierre.ascenso.puentes[0].visible and not cierre.ascenso.puentes[1].visible,"solo se restaura el paso instalado")
	verificar(cierre.paso_cumbre._zona.disponible,"tres pasos habilitan la meseta")
	jugador.teletransportar(cierre.ascenso.to_global(Vector3(29,15.3,0)))
	await cuadros(20)
	cierre.paso_cumbre._al_usar(jugador)
	await esperar(func() -> bool:return cierre.cumbre.contiene(jugador.global_position),"fundido interno a la meseta sin rótulo")
	await cuadros(75)
	await iniciar_pelea()
	var combate: Control=interfaz.combate
	combate.pausa_de_resultado=.01
	combate.pausa_de_victoria=.01
	var motor: MotorDeCombate=combate.motor
	motor.tirar=func(_caras: int) -> int:return 1
	for i in 12:
		motor.cubrirse();motor.avanzar();motor.responder();motor.avanzar()
	combate._actualizar()
	verificar(combate._anclaje.visible,"cuarta inmovilización ofrece piedad")
	combate._anclaje.pressed.emit()
	await esperar(func() -> bool:return cierre.resolucion=="piedad" and not cierre._ocupado,"piedad vuelve a exploración y registra el desenlace")
	verificar(jugador.llaves.tiene("lagrimas_cumbre") and not jugador.llaves.tiene("recursos_serrabeak"),"premio pacífico único y excluyente")
	verificar(cierre.madre.visible and not jugador.doble_salto,"la Madre vive y los Estribos esperan la visión")
	verificar(not mundo.get_node("Bardo").unido,"testigo no se recluta automáticamente")
	jugador.teletransportar(cierre.cumbre.to_global(Vector3(27,1.5,0)))
	await cuadros(20)
	cierre.cumbre.get_node("LecturaDeLaTableta").usar(jugador)
	await esperar(func() -> bool:return cierre.vision_paso==1 and is_instance_valid(cierre.pagina_tableta),"la Tableta inicia su visión")
	verificar(interfaz.dialogo.manifestacion_publica,"la manifestación de la Tableta no se rotula como voz privada")
	await avanzar_vinetas(false)
	verificar(cierre.pagina_tableta.pagina.todas_aparecieron(),"cinco viñetas visibles antes de salir de la visión")
	verificar(guardado.guardar(),"guarda en mitad de la visión")
	verificar(guardado.cargar(),"carga real dentro de la visión")
	await scene_changed
	await cuadros(45)
	enlazar()
	await esperar(func() -> bool:return is_instance_valid(cierre.pagina_tableta),"reabre la página guardada")
	await avanzar_vinetas()
	# La ceremonia vuelve al diálogo habitual.
	var limite_vision := Time.get_ticks_msec()+20000
	while not cierre.finalizado and Time.get_ticks_msec()<limite_vision:
		await drenar(1)
	verificar(cierre.finalizado,"visión completa tras reanudar")
	await drenar(1)
	await cuadros(30)
	verificar(jugador.doble_salto and jugador.llaves.tiene("estribos_del_risco"),"Estribos únicos habilitan capacidad permanente")
	verificar(gestor.estado_de(cierre.PIEDAD)==gestor.Estado.COMPLETADO,"misión dorada entregada sin buscar un cuerpo de La Voz")
	verificar(not interfaz.dialogo.manifestacion_publica,"la Voz vuelve a su presentación privada después de la ceremonia")
	verificar(not mundo.get_node("Bardo").unido,"Bardo testigo no altera elección ni bonos")
	verificar(not ciudad.get_node("BarrioDeCanteros/Jefe").get_meta("guiando_cumbre",false),"el jefe regresa a su ciudad al terminar")
	var avance: Dictionary=jugador.progreso.a_diccionario()
	var llaves: Array=jugador.llaves.a_diccionario()
	cierre.actualizar()
	verificar(jugador.llaves.a_diccionario()==llaves and jugador.progreso.a_diccionario()==avance,"actualizar o revisitar no duplica recompensas ni EXP")
	verificar(guardado.guardar() and guardado.cargar(),"guarda y recarga el Acto 1 cerrado")
	await scene_changed
	await cuadros(45)
	enlazar()
	verificar(cierre.finalizado and jugador.doble_salto and cierre.resolucion=="piedad","persisten cierre, resolución y capacidad")
	print("CIERRE_ACTO_FINAL: ",fallos==0," · ",total," comprobaciones")
	quit(0 if fallos==0 else 1)
