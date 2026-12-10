extends "res://herramientas/prueba_tablones_y_accesos.gd"
func esperar_objetivo(condicion: Callable) -> void:
	var fin := Time.get_ticks_msec()+6000
	while not condicion.call() and Time.get_ticks_msec()<fin:await process_frame
func correr() -> void:
	Sonido.silencio=true
	guardado=root.get_node("Guardado")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	interfaz=root.get_node("Interfaz")
	change_scene_to_file("res://mundo/terreno_de_prueba.tscn")
	await scene_changed
	await cuadros(40)
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	var paraje: Script=load("res://mundo/cumbre/paraje_de_cumbre.gd")
	var meseta: Node3D=paraje.new()
	meseta.position=Vector3(600,40,600)
	mundo.add_child(meseta)
	var modelo: Node3D=load("res://fauna/modelos/serrabeak/serrabeak.tscn").instantiate()
	modelo.position=Vector3(0,1.25,0)
	meseta.add_child(modelo)
	jugador.teletransportar(meseta.to_global(Vector3(-6,1.5,3)))
	await cuadros(20)
	var ficha: Resource=load("res://nucleo/combate/ficha_rival.gd").new()
	ficha.nombre="Perfil de ensayo"
	ficha.es_jefe=true
	ficha.permite_retirada=true
	ficha.salud=10000
	ficha.fuerza=1
	ficha.agilidad=0
	ficha.encuentro_ciclico=load("res://nucleo/combate/reglas_de_encuentro_ciclico.gd").new()
	var combate: Control=interfaz.combate
	combate.pausa_de_resultado=.01
	combate.pausa_de_victoria=.01
	combate.iniciar(jugador.modelo,modelo,ficha.nombre,1,1,0,0,ficha,{"incluido_en_hito":true})
	await cuadros(3)
	verificar(combate.visible and combate.motor.encuentro!=null and combate._ciclo.visible,"perfil cíclico usa la arena y el HUD habituales")
	var piezas_rival: Array= modelo.find_children("*","MeshInstance3D",true,false).map(func(p: MeshInstance3D) -> Mesh:return p.mesh)
	verificar(not combate.arena.entorno.get_children().any(func(p: Node) -> bool:return p is MeshInstance3D and p.mesh in piezas_rival),"la arena excluye al rival original del decorado")
	verificar(not combate._anclaje.visible and not combate._despejar.visible,"acciones contextuales no aparecen antes de tiempo")
	verificar(is_equal_approx((combate.arena.camara.position.y-(jugador.modelo.global_position.y+modelo.global_position.y)*.5),10),"encuadre propio del rival grande sin tocar exploración")
	var motor: MotorDeCombate=combate.motor
	for i in 3:
		motor.cubrirse();motor.avanzar();motor.responder();motor.avanzar()
	motor.atacar();motor.avanzar();motor.responder();motor.avanzar()
	combate._actualizar()
	verificar(combate._despejar.visible and combate._atacar.disabled and combate._obstaculo_visual.visible,"el único obstáculo visible coincide con el bloqueo real")
	combate._despejar.pressed.emit()
	await esperar_objetivo(func() -> bool:return not combate._ocupado and motor.fase==MotorDeCombate.Fase.JUGADOR)
	verificar(not motor.encuentro.obstaculo and not combate._despejar.visible,"el botón despeja y devuelve el control tras el turno rival")
	while motor.encuentro.rondas<12:
		motor.cubrirse();motor.avanzar();motor.responder();motor.avanzar()
	combate._actualizar()
	verificar(combate._anclaje.visible and not combate._anclaje.disabled,"piedad aparece en la cuarta inmovilización")
	var salud := motor.rival.pv
	combate._anclaje.pressed.emit()
	await esperar_objetivo(func() -> bool:return not combate.visible)
	verificar(not combate.visible and motor.encuentro.resolucion=="piedad" and motor.rival.pv==salud,"piedad vuelve automáticamente sin matar al modelo")
	verificar(combate._obstaculo_visual==null,"el obstáculo de arena se limpia al salir")
	ficha.encuentro_ciclico=null
	modelo.remove_meta("encuadre_combate")
	combate.iniciar(jugador.modelo,modelo,ficha.nombre,1,1,0,0,ficha,{"incluido_en_hito":true})
	await cuadros(3)
	verificar(combate.motor.encuentro==null and not combate._ciclo.visible and not combate._anclaje.visible and not combate._despejar.visible,"un encuentro normal posterior no hereda estados ni botones")
	verificar(is_equal_approx((combate.arena.camara.position.y-(jugador.modelo.global_position.y+modelo.global_position.y)*.5),combate.arena.posicion_camara.y),"el encuadre grande no se filtra al duelo siguiente")
	combate._retirarse()
	print("INTERFAZ_CICLICA_FINAL: ",fallos==0," · ",total," comprobaciones")
	quit(0 if fallos==0 else 1)
