extends "res://herramientas/prueba_clerigo_muro.gd"

func esperar_turno(combate: Control, numero: int) -> void:
	for i in 2000:
		await create_timer(.01).timeout
		if not combate.visible:return
		if not combate._ocupado and combate.motor.fase==MotorDeCombate.Fase.JUGADOR and combate.motor.jugador.turno>=numero:return
	verificar(false,"espera acotada de turno propio")

func correr() -> void:
	Sonido.silencio=true
	root.size=Vector2i(1280,720)
	var guardado:=root.get_node("Guardado")
	var interfaz:=root.get_node("Interfaz")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	guardado.ruta=OS.get_environment("TEMP").path_join("emblema_asedio_%d.json"%OS.get_process_id())
	change_scene_to_file("res://interfaz/menu_principal.tscn")
	await scene_changed
	await cuadros()
	current_scene._pedir_partida_nueva()
	current_scene._selector_clase.select(1)
	current_scene._selector_clase.item_selected.emit(1)
	var seleccion: SeleccionDeClase=current_scene._seleccion
	seleccion.subclases.select(1)
	seleccion.subclases.item_selected.emit(1)
	seleccion.aceptar.pressed.emit()
	await scene_changed
	for i in 25:await physics_frame
	var jugador: CharacterBody3D=current_scene.get_node("Jugador")
	verificar(jugador.estilo_de_pelea.estilo=="asedio" and jugador.pv_actuales==30,"Asedio elegido desde menú de aventura")
	verificar(jugador._arma_visible.id=="scepter_shield" and jugador._arma_visible.has_node("CristalDelCetro"),"cetro y escudo originales visibles")
	interfaz.inventario.abrir(jugador)
	interfaz.inventario.show()
	var panel: PanelHabilidadesMuro=interfaz.inventario.habilidades_muro
	panel._elegir("descarga_asedio",2)
	panel._confirmar()
	verificar(jugador.estilo_de_pelea.tecnica_de("asedio")=="descarga_asedio","selector compartido permite aprender técnica de Asedio")
	jugador.nivel_de_prueba=4
	jugador.elegir_pasiva("aura_intensificada")
	var estilo: EstiloDelClerigo=jugador.estilo_de_pelea
	estilo.elegir_activa("detonacion_asedio",4,4)
	estilo.elegir_atributo("resonancia",4)
	jugador.pv_actuales=43
	interfaz.inventario.hide()
	verificar(guardado.guardar() and guardado.cargar(),"guardar y continuar con Asedio en archivo separado")
	await scene_changed
	for i in 25:await physics_frame
	jugador=current_scene.get_node("Jugador")
	verificar(jugador.estilo_de_pelea.estilo=="asedio" and jugador.pv_actuales==43,"no se restaura como Muro ni se pierden PV")
	verificar(jugador.estilo_de_pelea.pasiva_elegida()=="aura_intensificada" and jugador.estilo_de_pelea.atributo_nivel_4=="resonancia","conserva pasiva y atributo elegidos")
	var enemigo: Node3D=load("res://fauna/uscita.tscn").instantiate()
	var ficha:=FichaRival.new()
	ficha.nombre="Rival de prueba"
	ficha.nivel=4
	ficha.salud=100
	ficha.agilidad=1
	ficha.fuerza=3
	ficha.armadura=0
	ficha.permite_retirada=true
	enemigo.ficha_de_combate=ficha
	current_scene.add_child(enemigo)
	enemigo.global_position=jugador.global_position+Vector3(2,0,0)
	await cuadros()
	var combate: Control=interfaz.combate
	combate.pausa_de_resultado=.01
	var experiencia: float=jugador.progreso.porcentaje
	enemigo.entrar_en_combate(jugador)
	await cuadros(15)
	combate.motor.tirar=func(caras: int) -> int:return caras
	verificar(combate.motor.jugador.asedio.cargas==1 and combate.motor.jugador.asedio.aura,"cada combate empieza con aura automática y primera carga")
	verificar(combate._identidad.text==(guardado.nombre_protagonista if not guardado.nombre_protagonista.is_empty() else "Portavoz") and combate._postura.text.contains("Cargas"),"HUD muestra el nombre y las cargas")
	verificar(combate.arena.arma_propia.id=="scepter_shield","arena conserva cetro propio, sin lanza ni maza")
	verificar(not combate._habilidades[0].visible and combate.motor.jugador.habilidad(1).is_empty(),"aura no ocupa botón activo")
	combate._accion("atacar")
	await esperar_turno(combate,2)
	verificar(combate._magia.aura_visual.visible and combate.motor.jugador.asedio.cargas==2,"aura visible desde el inicio y regeneración tras actuar")
	for turno in [3,4]:
		combate._accion("guardia")
		await esperar_turno(combate,turno)
	verificar(combate.motor.jugador.asedio.cargas==4,"puede conservar cargas hasta el máximo real")
	combate.motor.jugador.asedio.cargas=2
	combate.motor.seleccionar_coste(3,4)
	combate._actualizar()
	verificar(not combate._habilidades[2].disabled,"botón sigue disponible si puede gastar menos que el coste anterior")
	combate._preparar(3)
	await cuadros()
	var opcion_dos:=false
	for boton in combate._opciones_coste.get_children():
		if boton is Button and boton.text.begins_with("2 cargas"):opcion_dos=not boton.disabled
	verificar(opcion_dos,"selector habilita la alternativa de dos cargas")
	combate._costes.hide()
	await cuadros()
	combate.motor.jugador.asedio.cargas=4
	combate._preparar(3)
	await cuadros()
	verificar(combate._costes.visible,"técnica variable abre elección explícita de gasto")
	combate._costes.hide()
	await cuadros()
	verificar(combate.motor.jugador.asedio.cargas==4 and combate.motor.jugador.espera(3)==0,"cancelar no consume cargas ni acción")
	combate._preparar(3)
	for boton in combate._opciones_coste.get_children():
		if boton is Button and boton.text.begins_with("4 cargas"):boton.pressed.emit()
	await esperar_turno(combate,5)
	verificar(combate.motor.jugador.asedio.cargas==1 and combate.motor.jugador.asedio.vulnerable_hasta==5,"elegir cuatro gasta cuatro, regenera una y conserva Vulnerable")
	combate._accion("atacar")
	await esperar_turno(combate,6)
	verificar(combate.motor.jugador.asedio.vulnerable_hasta==0,"pulso aumentado cierra Vulnerable al finalizar el siguiente turno")
	verificar(combate._atacar.tooltip_text.contains("Probabilidad de acierto"),"ataque mágico conserva ayuda de porcentaje")
	combate.motor.rival.pv=1
	combate._accion("atacar")
	for i in 1000:
		await create_timer(.01).timeout
		if not combate.visible:break
	verificar(not combate.visible and jugador.progreso.porcentaje>experiencia,"victoria retorna a aventura y otorga experiencia una vez")
	verificar(not is_instance_valid(enemigo) or not enemigo.visible,"victoria retira el rival usando el ciclo compartido")
	var datos: Dictionary=jugador.a_diccionario()
	verificar(not datos.equipo_guerrero.has("cargas") and not datos.equipo_guerrero.has("aura"),"estado temporal de pelea no contamina el guardado")
	for archivo: String in [guardado.ruta,guardado.ruta+".bak",guardado.ruta+".tmp"]:
		if FileAccess.file_exists(archivo):DirAccess.remove_absolute(archivo)
	print("ASEDIO_INTEGRADO_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
