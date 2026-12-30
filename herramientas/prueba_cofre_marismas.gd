extends "res://herramientas/prueba_exploracion_bajios.gd"
## Entrega real del jefe, bloqueo, premio de equipo y compatibilidad con partidas anteriores.
const DEFENSAS := preload("res://encargos/puerto_junco_jefe_defensas.tres")
const LLAVE_ID := "llave_cofre_marismas"
const PIEZA := "brazales_sencillos"
var cofre: Node3D

func enlazar() -> void:
	jugador = current_scene.get_node("Jugador")
	cofre = current_scene.get_node("CofreMarismas")

func hablar_jefe() -> void:
	var jefe: Node3D = current_scene.get_node("JefePesquero")
	jugador.teletransportar(jefe.global_position+Vector3(-1.15,.1,0))
	await fisica(20)
	await create_timer(.25).timeout
	await tecla(KEY_E)
	await cuadros()
	verificar(interfaz.dialogo.abierto,"jefe pesquero responde con E")

func cerrar_dialogo() -> void:
	interfaz.dialogo._terminar_de_escribir()
	await cuadros()
	interfaz.dialogo._seguir_dialogo()
	await cuadros()
	await create_timer(.25).timeout

func acercar_cofre() -> void:
	var p: Vector2 = cofre.desvio[-1]
	var destino := cofre.to_global(Vector3(p.x,0,p.y))
	var terreno: Node3D = current_scene.get_node("Terreno")
	destino.y = terreno.altura_en(destino.x,destino.z)+.08
	jugador.teletransportar(destino)
	await fisica(20)
	await create_timer(.25).timeout

func continuar() -> void:
	verificar(guardado.guardar() and guardado.cargar(),"guardar y continuar")
	await scene_changed
	await fisica(35)
	enlazar()

func correr() -> void:
	Sonido.silencio = true
	guardado = root.get_node("Guardado")
	interfaz = root.get_node("Interfaz")
	guardado.automatico = false
	ruta = "user://cofre_marismas_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	guardado.reiniciar_progreso()
	var llaves := LlavesJugador.new()
	verificar(not llaves.tiene(LLAVE_ID) and not llaves.recibir("inexistente"),"sin llave inicial ni objetos desconocidos")
	verificar(llaves.recibir(LLAVE_ID) and not llaves.recibir(LLAVE_ID),"llave única sin apilado duplicado")
	llaves.restaurar([LLAVE_ID,LLAVE_ID,1,"inexistente"])
	verificar(llaves.propiedad.size()==1 and llaves.tiene(LLAVE_ID),"restauración filtra claves y duplicados")
	llaves.restaurar([])
	verificar(llaves.propiedad.is_empty(),"partida anterior sin llaves empieza vacía")
	change_scene_to_file(ESCENA)
	await scene_changed
	await fisica(35)
	enlazar()
	guardado.automatico = true
	var encargos: Node = root.get_node("Encargos")
	verificar(DEFENSAS.recompensa_llave.id==LLAVE_ID and cofre.llave_requerida.id==LLAVE_ID,"misión y cofre comparten llave configurable")
	verificar(cofre.pieza.id==PIEZA and cofre.pieza.defensa==1 and cofre.pieza.ranura=="brazos","premio aprobado y editable")
	verificar(not cofre.revelado and not cofre._premio.visible and is_zero_approx(cofre._figura._tapa.rotation.x),"tapa cerrada, interior y premio ocultos")
	verificar(not cofre.get_node("Interactuable").accion.contains("Brazales"),"cofre cerrado no revela contenido en el aviso")
	var terreno: Node3D = current_scene.get_node("Terreno")
	var inicio: Vector2 = cofre.desvio[0]
	var p := cofre.to_global(Vector3(inicio.x,0,inicio.y))
	p.y = terreno.altura_en(p.x,p.z)+.08
	jugador.teletransportar(p)
	jugador.camara.rotation.y = 0
	await fisica()
	for punto: Vector2 in cofre.desvio:
		verificar(await caminar_hasta(cofre.to_global(Vector3(punto.x,0,punto.y))),"acceso real al cofre: "+str(punto))
	verificar(not jugador.nadando and jugador.get_node("Alcance")._a_mano==cofre.get_node("Interactuable"),"accesible por tierra firme y E")
	var antes: Vector3 = jugador.global_position
	await tecla(KEY_E)
	verificar(not cofre.revelado and not cofre._premio.visible and not jugador.equipo.propiedad.has(PIEZA),"sin llave no abre ni otorga premio")
	verificar(jugador.global_position.distance_to(antes)<.15,"examinar no desplaza al jugador")
	# Solo se preparan las dos entregas previas; defensas se acepta, construye y entrega realmente.
	var registros: Array[Dictionary] = []
	for id: String in ["puerto_junco_pescador_lomos","puerto_junco_guardia_asaltantes"]:
		var encargo := load("res://encargos/%s.tres"%id) as Encargo
		registros.append({"id":id,"estado":3,"avance":encargo.cantidad,"elementos":[]})
	encargos.desde_diccionario({"encargos":registros})
	await hablar_jefe()
	interfaz.dialogo._terminar_de_escribir()
	await cuadros()
	interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(0).pressed.emit()
	await cuadros()
	verificar(encargos.estado_de(DEFENSAS)==1 and not jugador.llaves.tiene(LLAVE_ID),"aceptar no entrega la llave")
	for acopio: Node3D in get_nodes_in_group("defensas_de_junco"):
		acopio.get_node("Interactuable").usado.emit(jugador)
		await cuadros()
	verificar(encargos.estado_de(DEFENSAS)==2 and not jugador.llaves.tiene(LLAVE_ID),"construir las tres defensas no sustituye la entrega")
	await acercar_cofre()
	await tecla(KEY_E)
	verificar(not cofre.revelado,"objetivo cumplido pero no entregado mantiene el cierre")
	await hablar_jefe()
	verificar(encargos.estado_de(DEFENSAS)==3 and jugador.llaves.tiene(LLAVE_ID),"entregar al jefe concede la llave")
	verificar(interfaz.dialogo.get_node("Caja/Columna/Texto").text.to_lower().contains("llave"),"jefe explica la recompensa en su cierre")
	await cerrar_dialogo()
	var xp: float = jugador.progreso.porcentaje
	encargos.entregar(DEFENSAS)
	verificar(jugador.llaves.propiedad.size()==1 and is_equal_approx(jugador.progreso.porcentaje,xp),"repetir entrega no duplica llave ni EXP")
	await tecla(KEY_I)
	interfaz.inventario.secciones.current_tab = 4
	verificar(interfaz.inventario.objetos_clave.lista.item_count==1 and interfaz.inventario.objetos_clave.lista.get_item_metadata(0)==LLAVE_ID,"llave visible en I, Objetos clave")
	await tecla(KEY_I)
	await acercar_cofre()
	verificar(cofre.get_node("Interactuable").accion=="Abrir cofre","llave actualiza el aviso sin revelar el premio")
	await tecla(KEY_E)
	await create_timer(.45).timeout
	verificar(cofre.revelado and cofre._premio.visible and cofre._figura._tapa.rotation.x < -1.0,"llave abre y revela sin entregar automáticamente")
	verificar(is_equal_approx(cofre._figura._tapa.rotation.x,deg_to_rad(-105)),"tapa termina su apertura")
	verificar(not jugador.equipo.propiedad.has(PIEZA),"abrir no equipó ni entregó todavía")
	await continuar()
	verificar(cofre.revelado and cofre._premio.visible and jugador.llaves.tiene(LLAVE_ID),"cofre abierto con premio pendiente persiste")
	await tecla(KEY_E)
	await cuadros()
	verificar(jugador.equipo.propiedad.get(PIEZA,0)==1 and jugador.equipo.recogido(cofre.clave),"recoger entrega pieza y recibo juntos")
	verificar(not jugador.equipo.equipados.has("brazos") and not cofre._premio.visible,"pieza disponible sin equipamiento automático")
	cofre.get_node("Interactuable").usado.emit(jugador)
	cofre.desde_diccionario({})
	cofre._regenerar()
	verificar(jugador.equipo.propiedad[PIEZA]==1 and not cofre.get_node("Interactuable").disponible,"repetir o reconstruir no duplica el premio")
	await tecla(KEY_I)
	interfaz.inventario.secciones.current_tab = 0
	var inventario: Control = interfaz.inventario
	var defensa: int = jugador.equipo.defensa_total()
	for i in inventario.lista.item_count:
		if inventario.lista.get_item_metadata(i)==PIEZA:
			inventario.lista.select(i)
			inventario.lista.item_selected.emit(i)
	inventario.equipar.pressed.emit()
	verificar(jugador.equipo.equipados.get("brazos")==PIEZA and jugador.equipo.defensa_total()==defensa+1,"equipar desde I aporta un punto de Defensa")
	var datos := (load("res://nucleo/combate/reglas_especialista.tres") as ReglasDeCombate).leer()
	jugador.configurar_duelo(datos)
	var motor := MotorDeCombate.new(load("res://nucleo/combate/reglas_especialista.tres"),datos)
	verificar(motor.jugador.armadura()==defensa+1 and jugador.estilo_de_pelea.clase=="Guerrero","combate recibe Defensa de la pieza sin cambiar clase")
	await tecla(KEY_I)
	await create_timer(.25).timeout
	await continuar()
	verificar(jugador.equipo.equipados.get("brazos")==PIEZA and jugador.equipo.propiedad[PIEZA]==1 and not cofre._premio.visible,"equipo y cofre vacío persisten al continuar")
	verificar(jugador.llaves.tiene(LLAVE_ID),"llave se conserva al utilizarla")
	call_group("manadas","_physics_process",180.0)
	jugador.recuperar_vida()
	await cuadros()
	verificar(not cofre._premio.visible and jugador.equipo.propiedad[PIEZA]==1,"descansar no repone el cofre")
	verificar(guardado.guardar(),"guardar antes de simular partida anterior")
	var anterior: Dictionary = guardado._leer(ruta)
	var jugador_anterior: Dictionary = anterior.escenarios[ESCENA].Jugador
	jugador_anterior.erase("llaves")
	jugador_anterior.armaduras.erase("origenes")
	jugador_anterior.armaduras.propiedad.erase(PIEZA)
	jugador_anterior.armaduras.equipados.erase("brazos")
	anterior.escenarios[ESCENA].erase("CofreMarismas")
	guardado.automatico = false
	var fichero := FileAccess.open(ruta,FileAccess.WRITE)
	fichero.store_string(JSON.stringify(anterior))
	fichero.close()
	guardado.automatico = true
	verificar(guardado.cargar(),"carga versión anterior con defensas ya entregadas")
	await scene_changed
	await fisica(35)
	enlazar()
	verificar(jugador.llaves.tiene(LLAVE_ID) and jugador.llaves.propiedad.size()==1,"partida anterior recibe llave pendiente sin repetir misión")
	var antes_del_intervalo: Dictionary = guardado._leer(ruta)
	verificar(not antes_del_intervalo.escenarios[ESCENA].Jugador.get("llaves",[]).has(LLAVE_ID),"la llave recuperada respeta el intervalo de autoguardado")
	guardado._process(guardado.intervalo_autoguardado)
	var actualizado: Dictionary = guardado._leer(ruta)
	verificar(actualizado.escenarios[ESCENA].Jugador.get("llaves",[]).has(LLAVE_ID),"la llave histórica se conserva en el siguiente autoguardado")
	verificar(is_equal_approx(jugador.progreso.porcentaje,xp),"recuperar llave histórica no repite EXP")
	verificar(not cofre.revelado and not cofre._premio.visible and not jugador.equipo.propiedad.has(PIEZA),"compatibilidad no abre ni regala los brazales")
	guardado.automatico = false
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo):DirAccess.remove_absolute(ruta+sufijo)
	current_scene.queue_free()
	await cuadros()
	Sonido._cache.clear()
	print("COFRE_MARISMAS_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
