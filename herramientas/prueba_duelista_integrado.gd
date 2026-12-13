extends "res://herramientas/prueba_clerigo_muro.gd"
func esperar_turno(combate: Control, numero: int) -> void:
	for i in 2000:
		await create_timer(.01).timeout
		if not combate.visible:return
		if not combate._ocupado and combate.motor.fase==MotorDeCombate.Fase.JUGADOR and combate.motor.jugador.turno>=numero:return
	verificar(false,"espera acotada del turno")
func correr() -> void:
	Sonido.silencio=true
	root.size=Vector2i(1280,720)
	var guardado:=root.get_node("Guardado")
	var interfaz:=root.get_node("Interfaz")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	guardado.ruta=OS.get_environment("TEMP").path_join("emblema_duelista_%d.json"%OS.get_process_id())
	change_scene_to_file("res://interfaz/menu_principal.tscn")
	await scene_changed
	await cuadros()
	current_scene._pedir_partida_nueva()
	var seleccion: SeleccionDeClase=current_scene._seleccion
	seleccion.clases.select(2);seleccion.clases.item_selected.emit(2)
	seleccion.aceptar.pressed.emit()
	await scene_changed
	for i in 25:await physics_frame
	var jugador: CharacterBody3D=current_scene.get_node("Jugador")
	verificar(jugador.estilo_de_pelea is EstiloDelPicaro and jugador.pv_actuales==24,"Pícaro Duelista elegido en la aventura")
	verificar(jugador._arma_visible.id=="shortsword_dagger" and jugador._arma_visible.has_node("DagaIzquierda"),"espada corta y daga propias")
	interfaz.inventario.abrir(jugador);interfaz.inventario.show()
	verificar(interfaz.inventario.secciones.is_tab_hidden(2) and interfaz.inventario.secciones.is_tab_hidden(5),"no ofrece pasivas ni Posturas de Guerrero")
	verificar(interfaz.inventario.secciones.current_tab==6,"abre Habilidades del núcleo propio")
	jugador.nivel_de_prueba=4
	var panel: PanelHabilidadesMuro=interfaz.inventario.habilidades_muro
	panel.actualizar(jugador);panel._elegir("contrarreplica",2);panel._confirmar()
	panel._elegir("ojo_entrenado",3);panel._confirmar()
	panel._elegir("corte_precision",4);panel._confirmar()
	panel.actualizar(jugador);panel._elegir("agilidad",0);panel._confirmar()
	verificar(jugador.estilo_de_pelea.atributo_nivel_4=="agilidad","atributo N4 usa la confirmación compartida")
	jugador.pv_actuales=35
	interfaz.inventario.hide()
	verificar(guardado.guardar() and guardado.cargar(),"guardar y cargar en archivo separado")
	await scene_changed
	for i in 25:await physics_frame
	jugador=current_scene.get_node("Jugador")
	verificar(jugador.estilo_de_pelea is EstiloDelPicaro and jugador.pv_actuales==35 and jugador.estilo_de_pelea.atributo_nivel_4=="agilidad","conserva clase, vida y elección al continuar")
	verificar(jugador.estilo_de_pelea.elecciones=={"2":"contrarreplica","4":"corte_precision"} and jugador.estilo_de_pelea.pasiva=="ojo_entrenado","continuar conserva las técnicas y pasiva confirmadas")
	verificar(not interfaz._texto_experiencia.text.contains("Elegí pasiva"),"no anuncia elegir una pasiva ya aprendida")
	var enemigo: Node3D=load("res://fauna/uscita.tscn").instantiate()
	var ficha:=FichaRival.new();ficha.nombre="Rival para comprobar Parry";ficha.nivel=4;ficha.salud=80;ficha.agilidad=1;ficha.fuerza=1
	ficha.patron=["golpe"]
	enemigo.ficha_de_combate=ficha
	current_scene.add_child(enemigo);enemigo.global_position=jugador.global_position+Vector3(2,0,0)
	await cuadros()
	var combate: Control=interfaz.combate
	combate.pausa_de_resultado=.01
	var experiencia: float=jugador.progreso.porcentaje
	enemigo.entrar_en_combate(jugador)
	await cuadros(15)
	combate.motor.rival.datos.weapon.accuracy=-100
	combate.motor.tirar=func(_caras: int) -> int:return 2
	verificar(combate.arena.arma_propia.doble() and combate._habilidades[0].text=="Parry","arena y nombre de la insignia correctos")
	verificar(combate._postura.text.contains("Lecturas 0/3") and combate._guardia_duelo.visible,"Guardia y Lecturas visibles fuera de casillas activas")
	var turno: int=combate.motor.jugador.turno
	combate._guardia_duelo.pressed.emit()
	verificar(combate.motor.jugador.turno==turno and combate.motor.fase==MotorDeCombate.Fase.JUGADOR and combate._guardia_duelo.disabled,"cambio gratuito, una vez por turno")
	combate._preparar(1)
	await esperar_turno(combate,2)
	verificar(combate.motor.jugador.duelista.lecturas==1 and not combate.motor.jugador.duelista.parry_activo,"Parry detiene, gana Lectura y vence en el próximo turno")
	combate._guardia_duelo.pressed.emit()
	verificar(combate.motor.jugador.duelista.guardia=="apertura" and combate.motor.jugador.duelista.lecturas==1,"cambiar a apertura conserva Lectura")
	verificar(combate._atacar.tooltip_text.contains("Probabilidad de acierto"),"porcentaje real del básico visible")
	combate.motor.rival.pv=1
	combate._accion("atacar")
	for i in 1000:
		await create_timer(.01).timeout
		if not combate.visible:break
	verificar(not combate.visible and jugador.progreso.porcentaje>experiencia,"victoria retorna automáticamente y da EXP")
	verificar(not is_instance_valid(enemigo) or not enemigo.visible,"victoria retira al rival")
	verificar(jugador._arma_visible.id=="shortsword_dagger","la aventura conserva sus armas")
	for archivo: String in [guardado.ruta,guardado.ruta+".bak",guardado.ruta+".tmp"]:
		if FileAccess.file_exists(archivo):DirAccess.remove_absolute(archivo)
	print("DUELISTA_INTEGRADO_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
