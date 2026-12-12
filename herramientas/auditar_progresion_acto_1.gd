extends "res://herramientas/prueba_coherencia_regional.gd"
## Auditoría de contratos: objetivos/victorias se aportan por API; EXP, premios, cofres y guardado son reales.
var cronologia: Array[Dictionary]=[]
var ruta_salida := "user://auditoria_progresion_acto_1.json"
var todos: Dictionary[String,Encargo]={}
var combates: Array[Dictionary]=[]
func ficha_de(id: String) -> Encargo:
	return load("res://encargos/"+id+".tres") as Encargo
func foto_estado(hito: String) -> void:
	cronologia.append({"hito":hito,"nivel":jugador.progreso.nivel,"experiencia":jugador.progreso.porcentaje,"defensa":jugador.equipo.defensa_total(),"equipo":jugador.equipo.a_diccionario(),"llaves":jugador.llaves.a_diccionario(),"ofertas":gestor.ofertas_habilitadas().map(func(e: Encargo) -> String:return str(e.id))})
func comenzar(id: String) -> Encargo:
	var e := ficha_de(id)
	verificar(gestor.requisitos_cumplidos(e),"requisitos satisfechos: "+id)
	if not e.contacto_previo.is_empty() and not e.inicio_en_evento:
		verificar(gestor.solicitar_contacto(e) and gestor.consulta_pendiente(e),"consulta registrada antes de confirmar: "+id)
	gestor.aceptar(e)
	verificar(gestor.estado_de(e)==gestor.Estado.ACTIVO,"aceptación real: "+id)
	return e
func terminar(e: Encargo) -> void:
	verificar(gestor.estado_de(e)==gestor.Estado.CUMPLIDO,"objetivo cumplido antes de entregar: "+str(e.id))
	gestor.entregar(e)
	verificar(gestor.estado_de(e)==gestor.Estado.COMPLETADO,"entrega real: "+str(e.id))
	var antes: Dictionary=jugador.progreso.a_diccionario()
	gestor.entregar(e)
	verificar(jugador.progreso.a_diccionario()==antes,"entrega repetida no da EXP: "+str(e.id))
	foto_estado(str(e.id))
func objetivo(e: Encargo,clave := "auditoria") -> void:
	for i in e.cantidad:gestor.contar(e.clave_de_conteo,StringName(clave+"_%d"%i))
func victoria(especie: String,indice: int,incluida := false,grupo := "") -> void:
	var rival: Dictionary=load("res://nucleo/combate/reglas_especialista.tres").leer().enemy if especie=="uscita" else (load("res://nucleo/combate/"+especie+"_prueba.tres") as FichaRival).crear()
	var nivel_antes: int=jugador.progreso.nivel
	# Las emboscadas son otros individuos; los Krabchio sí reutilizan la población del Cayo.
	var origen: String=grupo if not grupo.is_empty() else especie
	var exp: float=jugador.progreso.por_combate(int(rival.level),false,false,"ruta/%s/%d"%[origen,indice],incluida)
	combates.append({"especie":especie,"nivel_jugador":nivel_antes,"nivel_rival":rival.level,"experiencia":exp,"incluido_en_hito":incluida})
func curso(id: String,especie := "",incluida := false) -> void:
	var e := comenzar(id)
	if not especie.is_empty():
		for i in e.cantidad:victoria(especie,i,incluida,id if especie=="asaltante" else "")
	objetivo(e)
	terminar(e)
func bloqueado(id: String) -> void:
	var e := ficha_de(id)
	verificar(gestor.estado_de(e)==gestor.Estado.BLOQUEADO,"bloqueado antes de tiempo: "+id)
	gestor.aceptar(e)
	verificar(not gestor.iniciada(e),"no se acepta saltando requisitos: "+id)
func correr() -> void:
	var argumentos := OS.get_cmdline_user_args()
	if not argumentos.is_empty():ruta_salida=argumentos[0]
	Sonido.silencio=true
	guardado=root.get_node("Guardado")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	guardado.ruta="res://.godot/auditoria_progresion_%d.json"%OS.get_process_id()
	gestor=root.get_node("Encargos")
	interfaz=root.get_node("Interfaz")
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await cuadros(45)
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	ciudad=mundo.get_node("Riscabruna")
	obra=ciudad.get_node("Reconstruccion")
	# Se aíslan los contratos numéricos del resto de escenas: no es una partida manual.
	mundo.process_mode=Node.PROCESS_MODE_DISABLED
	for senal: Signal in [gestor.hito,gestor.cambiado,gestor.nuevas_ofertas]:
		for conexion: Dictionary in senal.get_connections():
			var llamada: Callable=conexion.callable
			if llamada.get_object()!=jugador:senal.disconnect(llamada)
	var catalogo: Resource=load("res://encargos/cadenas/catalogo_salbruma.tres")
	for cadena: CadenaDeEncargos in catalogo.cadenas:
		for id: StringName in cadena.encargos:
			verificar(not todos.has(str(id)),"ID único en catálogo: "+str(id))
			todos[str(id)]=ficha_de(str(id))
	for id in ["la_voz_desenmascara_al_impostor","la_voz_misterios_de_la_montana","la_voz_piedad"]:todos[id]=ficha_de(id)
	for e: Encargo in todos.values():
		var requisitos: Array[StringName]=e.requisitos.duplicate()
		if e.cadena_previa!=null:requisitos.append_array(e.cadena_previa.encargos)
		if e.encargo_del_hito!=&"":requisitos.append(e.encargo_del_hito)
		for requisito: StringName in requisitos:verificar(todos.has(str(requisito)),"referencia válida: "+str(requisito))
	verificar(gestor.ofertas_habilitadas().size()==1 and gestor.ofertas_habilitadas()[0].id==&"puerto_junco_pescador_lomos","solo el primer encargo al comenzar")
	foto_estado("inicio")
	bloqueado("puerto_albor_gruta_olvidada")
	bloqueado("riscabruna_mandamas")
	bloqueado("la_voz_piedad")
	var cofre: Node3D=mundo.get_node("CofreMarismas")
	jugador.teletransportar(cofre.global_position+Vector3(0,.1,1.4))
	cofre._interactuar(jugador)
	verificar(not cofre.revelado and not jugador.equipo.propiedad.has("brazales_sencillos"),"cofre cerrado sin la llave")
	curso("puerto_junco_pescador_lomos","uscita")
	verificar(jugador.equipo.propiedad.has("casco_sencillo") and not jugador.equipo.equipados.has("cabeza"),"protección de cabeza recibida sin equiparse automáticamente")
	verificar(jugador.equipo.equipar("casco_sencillo",jugador.nivel_de_prueba),"equipa cabeza obtenida")
	verificar(gestor.ofertas_habilitadas().size()==2,"primera entrega abre defensas y cuero")
	bloqueado("puerto_junco_guardia_asaltantes")
	curso("puerto_junco_jefe_defensas")
	verificar(cofre._tiene_llave(jugador),"la entrega de defensas entrega su llave")
	cofre._actualizar()
	cofre._interactuar(jugador)
	cofre._interactuar(jugador)
	verificar(jugador.equipo.propiedad.get("brazales_sencillos",0)==1,"premio real del cofre")
	cofre._interactuar(jugador)
	verificar(jugador.equipo.propiedad.get("brazales_sencillos",0)==1,"cofre no repite brazales")
	verificar(jugador.equipo.equipar("brazales_sencillos",jugador.nivel_de_prueba),"equipa brazos obtenidos")
	curso("puerto_junco_pescador_cuero","escarion")
	verificar(jugador.equipo.equipar("protector_cola",jugador.nivel_de_prueba),"equipa cola recibida")
	verificar(jugador.equipo.equipados.size()==4 and jugador.equipo.defensa_total()==4,"primer conjunto completo disponible antes del reconocimiento")
	foto_estado("conjunto_completo")
	for clase in ["Guerrero","Clérigo","Pícaro"]:
		for id: String in jugador.equipo.equipados.values():verificar(jugador.equipo.puede_equipar(id,jugador.nivel_de_prueba,clase),"pieza compatible con "+clase+": "+id)
	curso("puerto_junco_guardia_asaltantes","asaltante")
	curso("puerto_junco_guardia_emboscada","asaltante")
	var rescate := comenzar("puerto_junco_tablon_rescate")
	bloqueado("puerto_junco_ultima_marea")
	gestor.contar(rescate.clave_de_conteo,&"liberar")
	verificar(gestor.puede_aceptar(ficha_de("puerto_junco_ultima_marea")),"última marea abre al liberar, antes de entregar rescate")
	curso("puerto_junco_ultima_marea","capitan_klaimyr",true)
	bloqueado("puerto_albor_gruta_olvidada")
	gestor.contar(rescate.clave_de_conteo,&"regresar")
	terminar(rescate)
	verificar(gestor.cadena_completa(load("res://encargos/cadenas/puerto_junco.tres")),"Junco completo sin omitir encargos")
	var dorada := comenzar("la_voz_desenmascara_al_impostor")
	curso("puerto_albor_gruta_olvidada")
	curso("puerto_albor_arena")
	bloqueado("puerto_albor_dudas_razonables")
	curso("puerto_albor_caparazones","krabchio")
	curso("puerto_albor_dudas_razonables")
	var testigo := comenzar("puerto_albor_testigo_silenciado")
	victoria("sicario",0)
	objetivo(testigo)
	terminar(testigo)
	curso("puerto_albor_echa_luz")
	bloqueado("riscabruna_mandamas")
	curso("puerto_albor_rostro_del_engano","profeta",true)
	objetivo(dorada)
	terminar(dorada)
	verificar(gestor.cadena_completa(load("res://encargos/cadenas/puerto_albor.tres")),"siete encargos de Albor completos")
	var montana := comenzar("la_voz_misterios_de_la_montana")
	objetivo(montana)
	terminar(montana)
	for id: String in obra.IDS:
		if id=="union":verificar(not obra.abierta(),"distrito alto aún cerrado antes del séptimo encargo")
		curso("riscabruna_"+id,"desgarracarnes" if id=="cazadores" else "krabchio" if id=="minerales" else "")
		if id=="union":verificar(obra.abierta(),"séptimo encargo abre el distrito alto")
		if id=="taller":bloqueado("la_voz_piedad")
	verificar(jugador.nivel_de_prueba==3,"se alcanza nivel objetivo 3 sin cacerías extra")
	verificar(jugador.equipo.equipados.size()==4,"conserva el conjunto al llegar al jefe")
	var cierre: Node3D=ciudad.get_node("CierreDelActo")
	var piedad := comenzar("la_voz_piedad")
	# El resultado del jefe se prepara; el flujo de Tableta y su hito de EXP sí se ejecutan.
	cierre.resolucion="piedad"
	cierre._colocar_jefe(true)
	cierre.actualizar()
	jugador.teletransportar(cierre.cumbre.to_global(Vector3(27,1.5,0)))
	cierre.iniciar_vision()
	await drenar(1)
	await drenar(1)
	verificar(cierre.finalizado and gestor.estado_de(piedad)==gestor.Estado.COMPLETADO,"Tableta entrega la dorada en la ruta acumulada")
	foto_estado("acto_1_completado")
	var progreso: Dictionary=jugador.progreso.a_diccionario()
	var equipo: Dictionary=jugador.equipo.a_diccionario()
	verificar(guardado.guardar() and guardado.cargar(),"guarda y carga la progresión acumulada")
	await scene_changed
	await cuadros(45)
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	verificar(jugador.progreso.nivel==int(progreso.nivel) and is_equal_approx(jugador.progreso.porcentaje,float(progreso.porcentaje)),"EXP acumulada persiste")
	verificar(jugador.equipo.defensa_total()==4 and jugador.equipo.propiedad.size()==equipo.propiedad.size(),"conjunto y recibos persisten")
	var antes: float=jugador.progreso.porcentaje
	jugador._recuperar_recompensas_de_encargos()
	verificar(is_equal_approx(antes,jugador.progreso.porcentaje),"recuperar premios antiguos no repite EXP")
	var salida := {"comprobaciones":total,"fallos":fallos,"cronologia":cronologia,"victorias_presupuestadas":combates,"alcance":"Auditoría de contratos y recibos reales; objetivos y desenlace del jefe preparados, no partida manual completa."}
	var f := FileAccess.open(ruta_salida,FileAccess.WRITE)
	f.store_string(JSON.stringify(salida,"  "))
	print("PROGRESION_ACTO_1_FINAL: ",fallos==0," · ",total," comprobaciones")
	quit(0 if fallos==0 else 1)
