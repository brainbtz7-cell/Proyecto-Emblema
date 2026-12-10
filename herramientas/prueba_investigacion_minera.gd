extends "res://herramientas/prueba_encargos_riscabruna.gd"
const REM := preload("res://encargos/riscabruna_remanente.tres")
const NID := preload("res://encargos/riscabruna_nidal.tres")
const VER := preload("res://encargos/riscabruna_verdad.tres")
const PIEDAD := preload("res://encargos/la_voz_piedad.tres")

func examinar(sector: Node3D,nombre: String) -> void:
	var zona := sector.get_node(nombre)
	jugador.teletransportar(zona.global_position+Vector3(.5,.1,0))
	await fisica(15)
	await tecla()

func correr() -> void:
	Sonido.silencio = true
	guardado = root.get_node("Guardado")
	gestor = root.get_node("Encargos")
	interfaz = root.get_node("Interfaz")
	guardado.automatico = false
	guardado.reiniciar_progreso()
	guardado.ruta = OS.get_environment("TEMP").path_join("emblema_investigacion_%d.json"%OS.get_process_id())
	var ruta_actual: String = guardado.ruta
	var ruta_temprana := ruta_actual+".temprana"
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await fisica(35)
	enlazar()
	progresion_completa()
	# Este ensayo empieza después de los cuatro primeros encargos.
	var datos: Dictionary = gestor.a_diccionario()
	for e in [INSPECCION,CAZA,MINERALES,ECOS]:
		datos.encargos.append({"id":str(e.id),"estado":3,"avance":e.cantidad})
	gestor.desde_diccionario(datos)
	var ciudad := current_scene.get_node("Riscabruna")
	var crisis := ciudad.get_node("CrisisMinera")
	var remanente := ciudad.get_node("CamaraDelRemanente/Remanente")
	var veta := ciudad.get_node("VetaHerida")
	var nidal := ciudad.get_node("NidalHerido")
	var jefe := ciudad.get_node("BarrioDeCanteros/Jefe")
	var campamento := ciudad.get_node("CamaraDelRemanente")
	var galeria := ciudad.get_node("GaleriasDeRescate")
	verificar(gestor.puede_aceptar(REM) and gestor.estado_de(NID)==gestor.Estado.BLOQUEADO,"rescate entregado abre el encuentro con el remanente")
	await cruzar(galeria.get_node("HaciaInvestigacion"),galeria.global_position+Vector3(-27,1.4,0),campamento)
	verificar(not campamento.get_node("HaciaInvestigacion")._zona.disponible,"la Veta espera aceptar el encuentro")
	await hablar(remanente)
	await elegir(0)
	await hablar(remanente)
	await elegir(0)
	await cerrar_dialogo()
	verificar(crisis.escuchado and not crisis.hostil,"el diálogo registra que escuchamos al remanente")
	guardado.ruta = ruta_temprana
	verificar(guardado.guardar(),"guardar antes de encontrar pruebas o auxiliar")
	guardado.ruta = ruta_actual
	await cruzar(campamento.get_node("HaciaInvestigacion"),campamento.global_position+Vector3(-27,1.4,0),veta)
	await examinar(veta,"AnclajeRoto")
	await examinar(veta,"ExcavacionReciente")
	verificar(crisis.pruebas.size()==2 and gestor.estado_de(REM)==gestor.Estado.ACTIVO,"examinar pruebas conserva el auxilio como condición pendiente")
	await cruzar(veta.get_node("RegresoEste"),veta.global_position+Vector3(27,1.4,0),campamento)
	await examinar(ciudad.get_node("CamaraDelRemanente"),"AuxiliarRefugio")
	verificar(gestor.estado_de(REM)==gestor.Estado.CUMPLIDO,"escuchar, auxiliar y considerar pruebas permite entregar")
	await hablar(jefe)
	await cerrar_dialogo()
	verificar(crisis.titulo=="Pacificador" and crisis.comercio_habilitado() and gestor.puede_aceptar(NID),"la entrega pacífica reconoce título, permiso comercial y acceso a Nidal")
	await hablar(jefe)
	await elegir(0)
	verificar(gestor.avance_de(NID)==2,"los indicios ya examinados se conservan al aceptar Nidal")
	await cruzar(veta.get_node("HaciaInvestigacion"),veta.global_position+Vector3(-27,1.4,0),nidal)
	await examinar(nidal,"RastroDelAnclaje")
	verificar(gestor.estado_de(NID)==gestor.Estado.CUMPLIDO,"rastro y plumas completan las pruebas previas a la cumbre")
	await hablar(jefe)
	await cerrar_dialogo()
	await hablar(jefe)
	await elegir(0)
	verificar(gestor.estado_de(VER)==gestor.Estado.CUMPLIDO,"aceptar la presentación reúne las pruebas conservadas")
	await hablar(jefe)
	await cerrar_dialogo()
	var limite := Time.get_ticks_msec()+5000
	while not interfaz.dialogo.abierto and not gestor.iniciada(PIEDAD) and Time.get_ticks_msec()<limite:await physics_frame
	if interfaz.dialogo.abierto:await cerrar_dialogo()
	await fisica(25)
	verificar(crisis.guia_preparado and gestor.iniciada(PIEDAD),"las siete entregas preparan al guía y anuncian la tercera dorada")
	verificar(guardado.guardar() and guardado.cargar(),"guardar y continuar conserva la investigación")
	await scene_changed
	await fisica(35)
	enlazar()
	ciudad = current_scene.get_node("Riscabruna")
	crisis = ciudad.get_node("CrisisMinera")
	verificar(crisis.pruebas.size()==3 and crisis.titulo=="Pacificador" and crisis.guia_preparado,"carga conserva pruebas, título y guía preparado")
	# Contrato histórico preparado. El ataque con confirmación y combate real se prueba en prueba_agresion_al_remanente.
	crisis.declarar_hostilidad()
	verificar(crisis.hostil and crisis.titulo.is_empty() and not crisis.comercio_habilitado(),"hostilidad retira título y permiso comercial")
	var aviso: Dictionary = crisis.a_diccionario()
	crisis.desde_diccionario(aviso)
	verificar(crisis.hostil and ciudad.get_node("CamaraDelRemanente/Remanente/Interactuable").disponible and ciudad.get_node("CamaraDelRemanente/Remanente/Interactuable").accion.contains("defensor"),"la carga permite combatir sin restaurar la conversación pacífica")
	verificar(crisis.pruebas.size()==3,"la vía hostil conserva las pruebas físicas para continuar")
	guardado.ruta = ruta_temprana
	verificar(guardado.cargar(),"cargar el archivo anterior a las pruebas")
	await scene_changed
	await fisica(35)
	crisis = current_scene.get_node("Riscabruna/CrisisMinera")
	verificar(crisis.pruebas.is_empty() and not crisis.auxiliado and not crisis.hostil and gestor.estado_de(REM)==gestor.Estado.ACTIVO and gestor.avance_de(REM)==0,"cargar antes de la investigación no arrastra indicios ni decisiones posteriores")
	print("INVESTIGACION_MINERA: ",total," comprobaciones, ",fallos," fallos")
	quit(1 if fallos else 0)
