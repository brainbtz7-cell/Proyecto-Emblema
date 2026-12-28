extends "res://herramientas/prueba_tablones_y_accesos.gd"
var combate: Control

func esperar(condicion: Callable,texto: String,demora := 8000) -> bool:
	var fin := Time.get_ticks_msec()+demora
	while not condicion.call() and Time.get_ticks_msec()<fin:await process_frame
	verificar(condicion.call(),texto)
	return condicion.call()

func enlazar() -> void:
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	combate=interfaz.combate
	combate.pausa_de_resultado=.01
	combate.pausa_de_victoria=.01

func abrir(rival: Node3D) -> void:
	await cuadros(20)
	jugador.teletransportar(rival.global_position+Vector3(2,.2,0))
	await cuadros(15)
	rival.entrar_en_combate(jugador)
	await esperar(func() -> bool:return combate.visible and combate.motor!=null,"abre en el motor y HUD habituales")
	combate.motor.tirar=func(caras: int) -> int:return caras

func ganar() -> void:
	var fin := Time.get_ticks_msec()+16000
	while combate.visible and Time.get_ticks_msec()<fin:
		if not combate._ocupado and combate.motor.fase==MotorDeCombate.Fase.JUGADOR:
			if combate.motor.puede_usar(1):combate._preparar(1)
			else:combate._accion("atacar")
		await create_timer(.01).timeout
	verificar(not combate.visible,"victoria vuelve automáticamente a exploración")
	await cuadros(20)

func correr() -> void:
	Sonido.silencio=true
	root.size=Vector2i(1280,720)
	guardado=root.get_node("Guardado")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	guardado.ruta="res://.godot/domador_integrado_%d.json"%OS.get_process_id()
	gestor=root.get_node("Encargos")
	interfaz=root.get_node("Interfaz")
	change_scene_to_file("res://interfaz/menu_principal.tscn")
	await scene_changed
	await cuadros(5)
	current_scene._pedir_partida_nueva()
	var seleccion: SeleccionDeClase=current_scene._seleccion
	seleccion.clases.select(3)
	seleccion.clases.item_selected.emit(3)
	verificar(seleccion.clase_elegida()=="Explorador" and seleccion.subclases.item_count==2 and seleccion.subclase_elegida()=="domador","selector conserva Domador y agrega el Cazador aprobado")
	seleccion.aceptar.pressed.emit()
	await scene_changed
	await cuadros(45)
	enlazar()
	var estilo: EstiloDelExplorador=jugador.estilo_de_pelea
	verificar(estilo.clase=="Explorador" and jugador.pv_actuales==22 and jugador._arma_visible.id=="whip","aventura con Salud y látigo propios")
	verificar(jugador._arma_visible.latigo.segmentos.size()==16,"arma flexible construida sin modificar el cuerpo actual")
	var observador: Node=jugador.get_node("AvistamientoDeFauna")
	observador.set_physics_process(false)
	estilo.cacerias.restaurar({})
	await cuadros(45)
	var puesto: Node3D=mundo.get_node("CaceriaDeClase")
	verificar(not is_instance_valid(puesto.criatura),"el especial no aparece antes de descubrir la cacería")
	var ordinario: Node3D=load("res://fauna/uscita.tscn").instantiate()
	ordinario.name="UscitaDeVerificacion"
	ordinario.radio_de_paseo=0
	mundo.add_child(ordinario)
	var sitio := Vector3(-10,0,29)
	sitio.y=mundo.get_node("Terreno").altura_en(sitio.x,sitio.z)+.1
	ordinario.global_position=sitio
	for otra: Node3D in get_nodes_in_group("criaturas_de_caza"):
		if otra!=ordinario:otra.hide()
	jugador.teletransportar(sitio+Vector3(2,.2,0))
	var anterior := jugador.get_viewport().get_camera_3d()
	var camara := Camera3D.new()
	mundo.add_child(camara)
	camara.global_position=sitio+Vector3(0,5,6)
	camara.look_at(sitio+Vector3.UP*.65)
	camara.make_current()
	await cuadros(5)
	var pared := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size=Vector3(5,5,1)
	forma.shape=caja
	pared.add_child(forma)
	mundo.add_child(pared)
	pared.global_position=camara.global_position.lerp(sitio+Vector3.UP*.65,.5)
	await cuadros(3)
	observador._espera=0
	observador._physics_process(1)
	verificar(not "uscita" in estilo.cacerias.avistadas,"el avistamiento respeta obstáculos físicos")
	pared.queue_free()
	await cuadros(3)
	observador._espera=0
	observador._physics_process(1)
	verificar(estilo.cacerias.disponible(2),"ver la especie cercana descubre su cacería")
	camara.queue_free()
	anterior.make_current()
	await esperar(func() -> bool:return is_instance_valid(puesto.criatura),"aparece un ejemplar en su lugar fijo")
	verificar(puesto.criatura.caceria_de_clase==&"uscita_especial_bajios" and not puesto.criatura.anomala and puesto.criatura.encuentro_unico,"especial único, sin Fichas Anómalas ni temporizador de fauna")
	verificar(puesto.criatura.ficha_de_combate.salud==15 and puesto.criatura.ficha_de_combate.agilidad==13,"atributos moderadamente superiores a la especie")
	verificar(puesto.criatura.global_position.distance_to(Vector3(-2,mundo.get_node("Terreno").altura_en(-2,35),35))<3,"posición fija en Bajíos")
	puesto.criatura._pausa=100
	await andar(Vector3(-2,mundo.get_node("Terreno").altura_en(-2,29)+.15,29),Vector3(-2,mundo.get_node("Terreno").altura_en(-2,32)+.15,32),"desvío corto hacia el ejemplar especial")
	var encargo: Encargo=load("res://encargos/puerto_junco_pescador_lomos.tres")
	gestor.aceptar(encargo)
	await abrir(ordinario)
	verificar(combate.arena.arma_propia.id=="whip" and combate.motor.jugador.domador!=null and not combate.motor.jugador.datos.vinculo_persecucion,"primera pelea con compañero pasivo")
	verificar(combate._habilidades[0].text.begins_with("Marca de Rastreo") and combate._habilidades[0].tooltip_text.contains("Probabilidad de acierto"),"nombre y porcentaje de la insignia")
	await ganar()
	verificar(not estilo.cacerias.vinculo and gestor.avance_de(encargo)==1,"la baja común cuenta para el pueblo pero no reemplaza al especial")
	await abrir(puesto.criatura)
	var rasgos: Array[Node]=combate.arena.modelo_rival.find_children("CornamentaDeCaceria","BoneAttachment3D",true,false)
	verificar(rasgos.size()==1 and rasgos[0].get_child_count()==2,"cornamenta diferenciada también en la copia de combate, sin duplicarla")
	combate._retirarse()
	await cuadros(30)
	verificar(not estilo.cacerias.vinculo and is_instance_valid(puesto.criatura),"retirarse no entrega recompensa ni elimina el desafío")
	await abrir(puesto.criatura)
	await ganar()
	verificar(estilo.cacerias.vinculo and gestor.avance_de(encargo)==2,"una victoria especial aprende Vínculo y cuenta también para el pescador")
	verificar(is_equal_approx(jugador.progreso.porcentaje,.2),"solo EXP de los dos combates, sin premio extra por cacería")
	var progreso: Dictionary=jugador.progreso.a_diccionario()
	combate._registrar_victoria()
	verificar(jugador.progreso.a_diccionario()==progreso and estilo.cacerias.objetivos_vencidos.size()==1,"presentador repetido no duplica premio ni EXP")
	interfaz._pausa.show()
	interfaz._pausa.mostrar_pagina(interfaz._pausa.DIARIO)
	var rotulos: Array[String]=[]
	for rotulo: Label in interfaz._pausa._lista.find_children("*","Label",true,false):rotulos.append(rotulo.text)
	verificar(rotulos.any(func(t: String) -> bool:return "Rastros de Salbruma" in t and "Completada" in t),"Diario conserva la cacería completada")
	interfaz._pausa.hide()
	interfaz.inventario.abrir(jugador)
	var textos: Array[String]=[]
	for rotulo: Label in interfaz.inventario.habilidades_muro.find_children("*","Label",true,false):textos.append(rotulo.text)
	verificar(textos.any(func(t: String) -> bool:return "Vínculo de Persecución aprendido" in t),"inventario muestra la mejora obtenida por cacería")
	interfaz.inventario.hide()
	var siguiente: Node3D=load("res://fauna/uscita.tscn").instantiate()
	var ficha: FichaRival=load("res://nucleo/combate/uscita_especial_prueba.tres").duplicate(true)
	ficha.nombre="Uscita"
	ficha.nivel=2
	ficha.salud=35
	ficha.agilidad=1
	siguiente.ficha_de_combate=ficha
	siguiente.radio_de_paseo=0
	mundo.add_child(siguiente)
	siguiente.global_position=jugador.global_position+Vector3(2,0,0)
	await abrir(siguiente)
	verificar(combate.motor.jugador.datos.vinculo_persecucion and "Vínculo activo" in combate._postura.text,"Vínculo disponible y visible en la pelea siguiente")
	combate._accion("atacar")
	verificar(combate.motor.historial.size()==2 and combate.motor.historial[1].evento=="Acoso","una acción genera látigo y respuesta en el presentador real")
	await ganar()
	verificar(estilo.cacerias.objetivos_vencidos.size()==1,"las cacerías completadas no progresan otra vez")
	verificar(guardado.guardar() and guardado.cargar(),"guarda y continúa la clase en un archivo aislado")
	await scene_changed
	await cuadros(60)
	enlazar()
	estilo=jugador.estilo_de_pelea
	verificar(estilo.cacerias.vinculo and not is_instance_valid(mundo.get_node("CaceriaDeClase").criatura),"continuar conserva Vínculo y no repone al ejemplar vencido")
	var datos: Dictionary=load("res://nucleo/combate/reglas_especialista.tres").leer()
	jugador.configurar_duelo(datos)
	verificar(datos.player.vinculo_persecucion and datos.player.passives[0].id=="vinculo_persecucion" and datos.player.abilities.is_empty(),"la siguiente pelea recibe Vínculo sin ocupar una activa")
	for ruta: String in [guardado.ruta,guardado.ruta+".bak",guardado.ruta+".tmp"]:
		if FileAccess.file_exists(ruta):DirAccess.remove_absolute(ruta)
	print("DOMADOR_INTEGRADO_FINAL: ",fallos==0," · ",total," comprobaciones")
	quit(0 if fallos==0 else 1)
