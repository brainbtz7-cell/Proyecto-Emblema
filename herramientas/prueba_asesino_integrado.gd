extends "res://herramientas/prueba_asedio_integrado.gd"
## Reutiliza espera/aciertos del ensayo común; guarda únicamente en archivo temporal propio.
func correr() -> void:
	Sonido.silencio=true;root.size=Vector2i(1280,720)
	var guardado:=root.get_node("Guardado");var interfaz:=root.get_node("Interfaz")
	guardado.automatico=false;guardado.reiniciar_progreso()
	guardado.ruta=OS.get_environment("TEMP").path_join("emblema_asesino_%d.json"%OS.get_process_id())
	change_scene_to_file("res://interfaz/menu_principal.tscn");await scene_changed;await cuadros()
	current_scene._pedir_partida_nueva()
	var seleccion: SeleccionDeClase=current_scene._seleccion
	seleccion.clases.select(2);seleccion.clases.item_selected.emit(2)
	seleccion.subclases.select(1);seleccion.subclases.item_selected.emit(1)
	seleccion.aceptar.pressed.emit();await scene_changed
	for i in 25:await physics_frame
	var jugador: CharacterBody3D=current_scene.get_node("Jugador")
	verificar(jugador.estilo_de_pelea.estilo=="asesino" and jugador.pv_actuales==24,"Asesino entra desde Nueva partida normal")
	verificar(jugador._arma_visible.id=="dual_daggers" and jugador._arma_visible.has_node("DagaIzquierda") and jugador._arma_visible.has_node("HojaDagaDerecha"),"dos dagas sin espada larga")
	interfaz.inventario.abrir(jugador);interfaz.inventario.show()
	var panel: PanelHabilidadesMuro=interfaz.inventario.habilidades_muro
	panel._elegir("filo_envenenado",2);panel._confirmar()
	verificar(jugador.estilo_de_pelea.elecciones["2"]=="filo_envenenado","aprende técnica N2 con confirmación real")
	jugador.nivel_de_prueba=4
	panel.actualizar(jugador);panel._elegir("heridas_profundas",3);panel._confirmar()
	panel._elegir("eviscerar",4);panel._confirmar()
	panel._elegir("agilidad",0);panel._confirmar()
	verificar(jugador.estilo_de_pelea.pasiva=="heridas_profundas" and jugador.estilo_de_pelea.elecciones["4"]=="eviscerar","selecciona pasiva y activa N4")
	jugador.pv_actuales=35;interfaz.inventario.hide()
	verificar(guardado.guardar() and guardado.cargar(),"guardar/cargar en archivo aislado")
	await scene_changed
	for i in 25:await physics_frame
	jugador=current_scene.get_node("Jugador")
	verificar(jugador.estilo_de_pelea.estilo=="asesino" and jugador.estilo_de_pelea.atributo_nivel_4=="agilidad" and jugador.pv_actuales==35,"continúa como Asesino con PV y atributo intactos")
	var enemigo: Node3D=load("res://fauna/uscita.tscn").instantiate()
	var ficha:=FichaRival.new();ficha.nombre="Rival de ensayo de Asesino";ficha.nivel=4;ficha.salud=100;ficha.agilidad=1;ficha.fuerza=1;ficha.patron=["golpe"]
	enemigo.ficha_de_combate=ficha;current_scene.add_child(enemigo)
	enemigo.global_position=jugador.global_position+Vector3(2,0,0);await cuadros()
	var combate: Control=interfaz.combate;combate.pausa_de_resultado=.01
	var experiencia: float=jugador.progreso.porcentaje
	enemigo.entrar_en_combate(jugador);await cuadros(15)
	combate.motor.tirar=func(caras: int) -> int:return caras
	verificar(combate.arena.arma_propia.id=="dual_daggers" and not combate._guardia_duelo.visible,"arena con dos dagas y sin Guardias del Duelista")
	var turno: int=combate.motor.jugador.turno;var pv: int=combate.motor.rival.pv;var acierto: float=combate.motor.probabilidad_acierto(2)
	combate._preparar(1)
	verificar(not combate._ocupado and combate.motor.fase==MotorDeCombate.Fase.JUGADOR and combate.motor.jugador.turno==turno,"preparar permite actuar inmediatamente, sin turno/animación bloqueante")
	verificar(combate.motor.rival.pv==pv and combate.motor.historial.is_empty(),"la insignia no dispara un básico oculto")
	verificar(combate._postura.text.contains("Camuflaje listo") and combate._habilidades[0].text.contains("Lista"),"HUD muestra preparación y nombre real de insignia")
	verificar(combate.motor.probabilidad_acierto(2)>acierto and combate._habilidades[1].tooltip_text.contains("Probabilidad de acierto"),"porcentaje de técnica actualizado con Camuflaje")
	combate._preparar(2)
	verificar(combate.motor.historial.size()==1 and combate.motor.jugador.turno==turno,"técnica y Camuflaje consumen una sola principal")
	await esperar_turno(combate,2)
	verificar(combate.motor.rival.veneno_restante==2 and combate.motor.rival.sangrado_restante==1,"ticks y dos estados coexistentes en combate real")
	verificar(not combate.motor.jugador.asesino.camuflado and combate._estado_rival.text.contains("Veneno") and combate._estado_rival.text.contains("Sangrado"),"HUD retira preparación y muestra estados rivales")
	combate._preparar(3);await esperar_turno(combate,3)
	verificar(combate.motor.historial.back().get("propio",false)==false and combate.motor.jugador.turno==3,"Eviscerar conserva acción rival y turno normal")
	combate.motor.rival.pv=1
	combate._accion("guardia")
	for i in 1000:
		await create_timer(.01).timeout
		if not combate.visible:break
	verificar(not combate.visible and combate.motor.ultimo_mensaje.contains("Veneno"),"victoria por Veneno retorna sin pulsar otro botón")
	verificar(jugador.progreso.porcentaje>experiencia and (not is_instance_valid(enemigo) or not enemigo.visible),"victoria da EXP y retira rival una vez")
	var datos: Dictionary=jugador.a_diccionario().equipo_guerrero
	verificar(not datos.has("camuflado") and not datos.has("veneno_restante") and datos.estilo=="asesino","estado temporal no contamina guardado")
	for archivo: String in [guardado.ruta,guardado.ruta+".bak",guardado.ruta+".tmp"]:
		if FileAccess.file_exists(archivo):DirAccess.remove_absolute(archivo)
	print("ASESINO_INTEGRADO_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
