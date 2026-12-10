extends "res://herramientas/prueba_tablones_y_accesos.gd"
## Los hitos costeros/caza se preparan; las siete tareas urbanas, ramas y carga se ejecutan realmente.
var obra: Node3D
var ciudad: Node3D

func drenar(opcion := 0) -> void:
	var hasta := Time.get_ticks_msec()+3500
	var quieto:=0
	while Time.get_ticks_msec()<hasta and quieto<8:
		await process_frame
		if interfaz.dialogo.abierto:
			quieto=0
			interfaz.dialogo._terminar_de_escribir()
			var opciones: Control=interfaz.dialogo.get_node("Caja/Columna/Opciones")
			await process_frame
			if opciones.visible and opciones.get_child_count()>opcion:opciones.get_child(opcion).pressed.emit()
			else:interfaz.dialogo._avanzado.emit()
		else:quieto+=1

func preparar(id: String) -> void:
	var e: Encargo=obra.ficha(id)
	verificar(gestor.puede_aceptar(e),"requisito correcto: "+id)
	gestor.aceptar(e)

func cumplir_preparado(id: String) -> void:
	preparar(id)
	var e: Encargo=obra.ficha(id)
	for i in e.cantidad:gestor.contar(e.clave_de_conteo,StringName("ensayo_%d"%i))
	gestor.entregar(e)

func hacer_puestos(id: String) -> void:
	for punto: Node3D in obra.puntos:
		if punto.encargo!=obra.ficha(id):continue
		jugador.teletransportar(punto.global_position+punto.global_basis.z*1.5+Vector3.UP*.15)
		for pausa in 3:
			await cuadros(18)
			if interfaz.dialogo.abierto:await drenar()
		verificar(punto._zona.disponible,"puesto real activo: "+str(punto.name))
		verificar(punto._marca.visible,"marca visible: "+str(punto.name))
		punto._zona.usar(jugador)
		await drenar()
		verificar(gestor.contado(punto.encargo,punto.clave),"objetivo guardado: "+str(punto.clave))
		verificar(not punto._zona.disponible and not punto._marca.visible,"puesto no repetible")

func entregar(id: String,actor: Node3D) -> void:
	verificar(gestor.estado_de(obra.ficha(id))==gestor.Estado.CUMPLIDO,"por entregar: "+id)
	actor._al_hablar(jugador)
	await drenar()
	verificar(obra.entregada(id),"entrega real: "+id)

func correr() -> void:
	Sonido.silencio=true
	guardado=root.get_node("Guardado")
	gestor=root.get_node("Encargos")
	interfaz=root.get_node("Interfaz")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	guardado.ruta="res://.godot/coherencia_%d.json"%OS.get_process_id()
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await cuadros(40)
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	ciudad=mundo.get_node("Riscabruna")
	obra=ciudad.get_node("Reconstruccion")
	verificar(not obra.abierta() and not ciudad.etapas[0].get_node("PasoOeste")._zona.disponible,"distrito alto cerrado al comenzar")
	verificar(not ciudad.get_node("BordesClausurados/RegresoAlDistritoAlto")._zona.disponible,"sin atajo para saltar M7")
	gestor.desde_diccionario({"encargos":registros_previos()})
	jugador.teletransportar(ciudad.etapas[0].to_global(Vector3(120,1.45,0)))
	await cuadros(20)
	await drenar()
	verificar(obra.escenas.has("aviso"),"La Voz orienta al llegar sin conversación remota")
	jugador.teletransportar(obra.constructor.global_position+Vector3(0,.15,2))
	await cuadros(22)
	await drenar()
	verificar(obra.escenas.has("llegada"),"La Voz y constructor protagonizan la llegada")
	verificar(gestor.catalogo.cadenas[2].encargos.size()==14,"catorce encargos en catálogo")
	var peso:=0.0
	for id: String in obra.IDS:peso+=obra.ficha(id).peso_experiencia
	verificar(is_equal_approx(peso,7),"presupuesto EXP igual a los siete encargos anteriores")
	cumplir_preparado("mandamas")
	await cuadros(18)
	jugador.teletransportar(obra.constructor.global_position+Vector3(0,.15,2))
	await cuadros(18)
	await drenar()
	verificar(obra.escenas.has("plan"),"plan y aliento de La Voz tras las inspecciones")
	var maestro: Node3D=obra.constructor
	var almacen: Encargo=obra.ficha("almacenes")
	gestor.solicitar_contacto(almacen)
	maestro._al_hablar(jugador)
	await drenar()
	verificar(gestor.estado_de(almacen)==gestor.Estado.ACTIVO,"consulta real al constructor inicia almacenes")
	await hacer_puestos("almacenes")
	await entregar("almacenes",maestro)
	await cuadros(18)
	await drenar()
	var consulta: Node3D=obra.get_node("ConsultarRaciones")
	jugador.teletransportar(consulta.global_position+Vector3(0,.1,.6))
	await cuadros(20)
	verificar(consulta.disponible,"tabernera ofrece raciones sin alterar el descanso")
	consulta.usar(jugador)
	await drenar()
	await hacer_puestos("relevo")
	jugador.teletransportar(consulta.global_position+Vector3(0,.1,.6))
	await cuadros(20)
	consulta.usar(jugador)
	await drenar()
	verificar(obra.entregada("relevo"),"tabernera recibe el encargo")
	var artesano: Node3D=ciudad.get_node("CaminoMinero/Artesano")
	artesano._al_hablar(jugador)
	await drenar()
	await hacer_puestos("manos")
	await entregar("manos",artesano)
	cumplir_preparado("cazadores")
	cumplir_preparado("minerales")
	preparar("union")
	await hacer_puestos("union")
	verificar(obra.puede_resolver_maniobra(),"dos apoyos requieren todavía al constructor")
	maestro._al_hablar(jugador)
	await drenar()
	await entregar("union",maestro)
	await cuadros(12)
	verificar(obra.cuadrilla.all(func(n: Node3D) -> bool:return not n.visible),"reapertura retira la cuadrilla del pasaje")
	verificar(obra.abierta() and ciudad.etapas[0].get_node("PasoOeste")._zona.disponible,"M7 abre el pasaje")
	verificar(ciudad.etapas[1].get_node("PasoEste")._zona.disponible and ciudad.get_node("BordesClausurados/RegresoAlDistritoAlto")._zona.disponible,"apertura bidireccional y del atajo")
	verificar(ciudad.etapas[1].contiene(ciudad.get_node("BarrioDeCanteros/Jefe").global_position),"jefe único trasladado al distrito alto")
	cumplir_preparado("ecos")
	preparar("regreso")
	await hacer_puestos("regreso")
	await entregar("regreso",maestro)
	cumplir_preparado("remanente")
	preparar("cobros")
	await hacer_puestos("cobros")
	verificar(obra.puede_decidir_respaldo(),"registros llevan a decisión explícita")
	maestro._al_hablar(jugador)
	await drenar(1)
	verificar(obra.respaldo==1,"pedir silencio conserva la rama sin compañía")
	await entregar("cobros",maestro)
	verificar(not obra.puede_invitar(),"decisión tiene consecuencia de vínculo")
	cumplir_preparado("nidal")
	preparar("taller")
	await hacer_puestos("taller")
	await entregar("taller",artesano)
	var crisis: Node3D=ciudad.get_node("CrisisMinera")
	crisis.pruebas.assign(["anclaje","excavacion","nidal"])
	var jefe: Node3D=ciudad.get_node("BarrioDeCanteros/Jefe")
	jefe._al_hablar(jugador)
	await drenar()
	verificar(obra.entregada("verdad"),"cierre histórico conserva entrega y premios únicos")
	await cuadros(20)
	jugador.teletransportar(obra.constructor.global_position+Vector3(0,.15,2))
	await cuadros(20)
	await drenar()
	verificar(obra.escenas.has("cierre") and not obra.unido,"constructor permanece con el pueblo en rama de silencio")
	# Rama alternativa preparada explícitamente para comprobar invitación/compañía sin repetir premios.
	obra.respaldo=0
	maestro._al_hablar(jugador)
	await drenar()
	verificar(obra.unido and not maestro.visible,"invitación aceptada sin seguidor físico")
	interfaz._pausa._actualizar_companeros()
	verificar(interfaz._pausa._companeros.get_child_count()>2,"constructor disponible en Tab sin canciones ajenas")
	verificar(guardado.guardar(),"guardado real de las catorce entregas")
	var previo: Dictionary=jugador.a_diccionario()
	verificar(guardado.cargar(),"Continuar acepta estado nuevo")
	await scene_changed
	await cuadros(45)
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	ciudad=mundo.get_node("Riscabruna")
	obra=ciudad.get_node("Reconstruccion")
	verificar(obra.unido and obra.respaldo==0 and obra.abierta(),"vínculo y apertura persistentes")
	verificar(jugador.a_diccionario().progreso==previo.progreso,"Continuar no repite experiencia")
	verificar(gestor.entregados_de(load("res://encargos/cadenas/riscabruna.tres"))==14,"las catorce entregas se conservan")
	for sufijo: String in ["",".bak",".tmp"]:
		if FileAccess.file_exists(guardado.ruta+sufijo):DirAccess.remove_absolute(guardado.ruta+sufijo)
	print("COHERENCIA_REGIONAL_FINAL: %d comprobaciones · %d fallos"%[total,fallos])
	quit(0 if fallos==0 else 1)
