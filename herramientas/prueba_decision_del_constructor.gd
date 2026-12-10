extends "res://herramientas/prueba_coherencia_regional.gd"
## Rama pública real, protección de Escape e invitación automática al terminar el desenlace.
func hasta_opciones() -> void:
	var fin:=Time.get_ticks_msec()+6000
	while Time.get_ticks_msec()<fin:
		await process_frame
		if not interfaz.dialogo.abierto:continue
		interfaz.dialogo._terminar_de_escribir()
		await process_frame
		var opciones: Control=interfaz.dialogo.get_node("Caja/Columna/Opciones")
		if opciones.visible and opciones.get_child_count()>0:return
		interfaz.dialogo._avanzado.emit()
	verificar(false,"la escena llega a una elección")
func correr() -> void:
	Sonido.silencio=true
	guardado=root.get_node("Guardado")
	gestor=root.get_node("Encargos")
	interfaz=root.get_node("Interfaz")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await cuadros(40)
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	ciudad=mundo.get_node("Riscabruna")
	obra=ciudad.get_node("Reconstruccion")
	obra.escenas.assign(["aviso","llegada","plan","convocar"])
	var datos:=registros_previos()
	for id: String in obra.IDS.slice(0,10):
		var e: Encargo=obra.ficha(id)
		datos.append({"id":str(e.id),"estado":3,"avance":e.cantidad})
	gestor.desde_diccionario({"encargos":datos})
	gestor.aceptar(obra.ficha("cobros"))
	gestor.contar(obra.ficha("cobros").clave_de_conteo,&"herramientas")
	gestor.contar(obra.ficha("cobros").clave_de_conteo,&"raciones")
	await cuadros(18)
	jugador.teletransportar(obra.constructor.global_position+Vector3(0,.15,2))
	await cuadros(18)
	obra.constructor._al_hablar(jugador)
	await hasta_opciones()
	verificar(interfaz.dialogo._salida==-1,"Escape no elige una ruptura permanente")
	var evento:=InputEventAction.new()
	evento.action=&"ui_cancel"
	evento.pressed=true
	interfaz.dialogo._input(evento)
	await cuadros(2)
	verificar(obra.respaldo==-1 and interfaz.dialogo.get_node("Caja/Columna/Opciones").visible,"cancelar deja la decisión abierta")
	interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(0).pressed.emit()
	await drenar()
	verificar(obra.respaldo==0 and gestor.estado_de(obra.ficha("cobros"))==2,"respaldo elegido completa el hito una sola vez")
	datos=gestor.a_diccionario().encargos
	for id: String in ["cobros","nidal","taller"]:
		datos=datos.filter(func(d: Dictionary) -> bool:return str(d.id)!="riscabruna_"+id)
		var e: Encargo=obra.ficha(id)
		datos.append({"id":str(e.id),"estado":3,"avance":e.cantidad})
	gestor.desde_diccionario({"encargos":datos})
	ciudad.get_node("CrisisMinera").pruebas.assign(["anclaje","excavacion","nidal"])
	ciudad.get_node("BarrioDeCanteros/Jefe")._al_hablar(jugador)
	await hasta_opciones()
	verificar(obra.escenas.has("cierre") and obra.puede_invitar(),"el desenlace ofrece compañía sin otra misión")
	interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(1).pressed.emit()
	await cuadros(20)
	verificar(not obra.unido and obra.puede_invitar(),"Más adelante conserva la invitación")
	obra.constructor._al_hablar(jugador)
	await hasta_opciones()
	interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(0).pressed.emit()
	await cuadros(20)
	verificar(obra.unido and not obra.constructor.visible,"aceptar incorpora al compañero sin otro cuerpo seguidor")
	print("DECISION_CONSTRUCTOR_FINAL: %d comprobaciones · %d fallos"%[total,fallos])
	quit(0 if fallos==0 else 1)
