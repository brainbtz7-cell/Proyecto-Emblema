extends "res://herramientas/prueba_riscabruna_bardo.gd"
## Compatibilidad de la ciudad integrada: rutas, servicios, mapa y partidas históricas temporales.

func correr() -> void:
	Sonido.silencio = true
	guardado = root.get_node("Guardado")
	gestor = root.get_node("Encargos")
	interfaz = root.get_node("Interfaz")
	guardado.automatico = false
	guardado.reiniciar_progreso()
	ruta = "res://.godot/integracion_riscabruna_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await fisica(25)
	enlazar()
	var ciudad: Node3D = current_scene.get_node("Riscabruna")
	verificar(ciudad.etapas.size()==2,"aventura construye dos distritos nuevos")
	verificar(not ciudad.acceso._zona.disponible and not ciudad.acceso_gruta._zona.disponible,"accesos conservan las entregas de Albor")
	progresion_completa()
	verificar(not ciudad.etapas[0].get_node("PasoOeste")._zona.disponible,"M7 todavía cierra el distrito alto")
	ciudad.get_node("Reconstruccion").escenas.assign(["aviso","llegada","plan","convocar","cierre"])
	ciudad.get_node("Reconstruccion").apertura_historica=true
	ciudad.get_node("Reconstruccion")._actualizar()
	await fisica()
	for distrito: Node3D in ciudad.etapas:
		verificar(distrito.edificios.size()==14,"catorce edificios individuales: "+str(distrito.name))
		verificar(distrito.get_meta("calles_del_plano").size()>0,"mapa y brújula reciben el trazado real")
		for casa: Node3D in distrito.edificios.values():
			verificar(not casa.generar_habitantes_de_revision,"sin ocupantes o premios duplicados: "+str(casa.ficha.id))
	var vecinos := 0
	for vecino: Node in get_nodes_in_group("personajes_con_nombre"):
		if not vecino.has_method("publicaciones") and ciudad.is_ancestor_of(vecino) and (ciudad.etapas[0].contiene(vecino.global_position) or ciudad.etapas[1].contiene(vecino.global_position)):vecinos+=1
	verificar(vecinos==8,"siete habitantes originales y constructor único conservan identidad y función")
	verificar(ciudad.get_node("PlazaDeTalleres/Herreria").get_child_count()==0,"sin geometría ni colisiones de la herrería anterior")
	var nombres := ["BordesClausurados","TerrazasRotas","FrenteProfundo","BocaDeMina","GaleriasDeRescate","CamaraDelRemanente","VetaHerida","NidalHerido"]
	for i in nombres.size():
		verificar(ciudad.get_node(nombres[i]).global_position==Vector3(-2140-360*i,0,-600),"ruta y coordenada persistente: "+nombres[i])
	for i in 4:
		var antes := {"Geografia":{"revision":5},"Jugador":{"posicion":[-700-360*i,1.4,-600],"inventario":{"prueba":3},"pv_actuales":19},"Riscabruna/CrisisMinera":{"decision":"conservar"}}
		var copia := antes.duplicate(true)
		var despues: Dictionary = current_scene.adaptar_guardado(antes)
		var esperado: Vector2 = ciudad.adaptar_posicion_anterior(Vector2(-700-360*i,-600))
		verificar(Vector2(despues.Jugador.posicion[0],despues.Jugador.posicion[2])==esperado,"migra región urbana histórica %d"%i)
		verificar(antes==copia and despues.Jugador.inventario==copia.Jugador.inventario and despues["Riscabruna/CrisisMinera"]==copia["Riscabruna/CrisisMinera"],"migración no altera inventario, crisis ni entrada original")
		verificar(despues.Geografia.revision==8 and current_scene.adaptar_guardado(despues)==despues,"migración idempotente y revisión 8")
	for punto in [Vector3(-2140,1.4,-600),Vector3(-4660,1.4,-600),jugador.position]:
		var sin_cambio := {"Geografia":{"revision":5},"Jugador":{"posicion":[punto.x,punto.y,punto.z]}}
		verificar(current_scene.adaptar_guardado(sin_cambio).Jugador==sin_cambio.Jugador,"no mueve guardados fuera de los sectores urbanos antiguos")
	var a: Node3D = ciudad.etapas[0]
	var b: Node3D = ciudad.etapas[1]
	var cantera: Node3D = ciudad.get_node("BordesClausurados")
	var paso: Node3D = a.get_node("HaciaCanteras")
	await cruzar(paso,paso.global_position-Vector3(0,-.15,4),cantera)
	paso = cantera.get_node("RegresoEste")
	await cruzar(paso,paso.global_position-Vector3(4,-.15,0),a)
	paso = b.get_node("HaciaCanteras")
	await cruzar(paso,paso.global_position+Vector3(4,.15,0),cantera)
	paso = cantera.get_node("RegresoAlDistritoAlto")
	await cruzar(paso,paso.global_position-Vector3(0,-.15,4),b)
	# El guardado real antiguo se carga una vez y reúne al acompañante después del traslado.
	jugador.teletransportar(a.to_global(Vector3(46,1.5,0)))
	await fisica()
	var bardo: CharacterBody3D = current_scene.get_node("Bardo")
	bardo.unido = true
	bardo.cancion = &"ataque"
	jugador.pv_actuales = 19
	verificar(guardado.guardar(),"partida temporal de aventura escrita")
	var archivo: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ruta))
	var registros: Dictionary = archivo.escenarios[current_scene.scene_file_path]
	registros.Geografia.revision = 5
	registros.Jugador.posicion = [-1060,1.4,-600]
	registros.Bardo.posicion = [-1058,1.4,-600]
	var jugador_antes: Dictionary = registros.Jugador.duplicate(true)
	jugador_antes.erase("posicion")
	var encargos_antes: Dictionary = gestor.a_diccionario().duplicate(true)
	var salida := FileAccess.open(ruta,FileAccess.WRITE)
	salida.store_string(JSON.stringify(archivo))
	salida.close()
	verificar(guardado.cargar(),"Continuar acepta revisión geográfica anterior")
	await scene_changed
	await fisica(35)
	enlazar()
	ciudad = current_scene.get_node("Riscabruna")
	bardo = current_scene.get_node("Bardo")
	verificar(jugador.position.distance_to(ciudad.etapas[0].to_global(Vector3(46,1.25,0)))<1,"Continuar coloca la partida vieja en una calle segura")
	verificar(jugador.is_on_floor() and not jugador.nadando,"partida migrada queda apoyada y transitable")
	var jugador_despues: Dictionary = jugador.a_diccionario()
	jugador_despues.erase("posicion")
	jugador_despues = JSON.parse_string(JSON.stringify(jugador_despues))
	for clave: String in jugador_antes:
		if jugador_despues.get(clave)!=jugador_antes[clave]:print("DIFERENCIA_GUARDADO: ",clave," antes=",jugador_antes[clave]," después=",jugador_despues.get(clave))
	verificar(jugador_despues==jugador_antes,"conserva PV, experiencia, clase, habilidades, inventario y equipo")
	verificar(gestor.a_diccionario()==encargos_antes,"sin completar encargos ni repetir recompensas al migrar")
	verificar(bardo.unido and bardo.cancion==&"ataque" and not bardo.visible and not bardo.get_node("Interactuable").disponible,"Bardo y canción acompañan la migración")
	verificar(guardado.guardar(),"guarda la nueva revisión tras continuar")
	archivo = JSON.parse_string(FileAccess.get_file_as_string(ruta))
	verificar(archivo.escenarios[current_scene.scene_file_path].Geografia.revision==8,"siguiente guardado conserva la revisión actualizada")
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo):DirAccess.remove_absolute(ruta+sufijo)
	print("INTEGRACION_RISCABRUNA_FINAL: %d comprobaciones · %d fallos"%[total,fallos])
	quit(0 if fallos==0 else 1)
