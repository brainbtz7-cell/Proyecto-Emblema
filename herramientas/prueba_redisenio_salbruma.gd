extends SceneTree
## Prueba de distribución real, dos caminos, cofres, montaña y guardado revisionado.
const T := preload("res://mundo/salbruma/trazado_salbruma.gd")
var jugador: CharacterBody3D
var terreno: Node3D
var gestor: Node
var guardado: Node
var interfaz: Node
var ruta := ""
var total := 0
var fallos := 0
func _initialize() -> void: correr.call_deferred()
func verificar(v: bool,texto: String) -> void:
	total += 1
	if not v: fallos += 1
	print("REDISENO: ",texto," = ",v)
func fisica(n := 12) -> void:
	for i in n: await physics_frame
func cuadros(n := 5) -> void:
	for i in n: await process_frame
func enlazar() -> void:
	jugador = current_scene.get_node("Jugador")
	terreno = current_scene.get_node("Terreno")
func colocar(p: Vector2) -> void:
	jugador.teletransportar(Vector3(p.x,terreno.altura_en(p.x,p.y)+.15,p.y))
func tecla() -> void:
	for presionado in [true,false]:
		var e := InputEventKey.new()
		e.physical_keycode = KEY_E
		e.keycode = KEY_E
		e.pressed = presionado
		Input.parse_input_event(e)
		await cuadros(3)
func mover(d: Vector2) -> void:
	Input.action_press("mover_derecha",maxf(0,d.x))
	Input.action_press("mover_izquierda",maxf(0,-d.x))
	Input.action_press("mover_atras",maxf(0,d.y))
	Input.action_press("mover_adelante",maxf(0,-d.y))
func caminar(puntos: Array[Vector2],nombre: String) -> void:
	colocar(puntos[0])
	jugador.camara.rotation.y = 0
	await fisica()
	Input.action_press("correr")
	var nado := false
	for p in puntos.slice(1):
		var fin := Time.get_ticks_msec()+int(Vector2(jugador.position.x,jugador.position.z).distance_to(p)*400)+5000
		while Vector2(jugador.position.x,jugador.position.z).distance_to(p)>.65 and Time.get_ticks_msec()<fin:
			mover((p-Vector2(jugador.position.x,jugador.position.z)).normalized())
			await physics_frame
			nado = nado or jugador.nadando
		verificar(Time.get_ticks_msec()<fin,nombre+" · paso físico "+str(p))
		if Time.get_ticks_msec()>=fin:
			print("ATASCO: ",jugador.global_position)
			break
	mover(Vector2.ZERO)
	Input.action_release("correr")
	verificar(not nado,nombre+" · sin nado ni salto obligatorio")
	await fisica()
func progresion_completa() -> void:
	var registros: Array[Dictionary] = []
	for nombre in ["puerto_junco","puerto_albor"]:
		for id in (load("res://encargos/cadenas/%s.tres"%nombre) as CadenaDeEncargos).encargos:
			var e := load("res://encargos/%s.tres"%id) as Encargo
			registros.append({"id":String(id),"estado":3,"avance":e.cantidad})
	registros.append({"id":"la_voz_desenmascara_al_impostor","estado":3,"avance":1})
	registros.append({"id":"la_voz_misterios_de_la_montana","estado":1,"avance":0})
	gestor.desde_diccionario({"encargos":registros})
	jugador._recuperar_recompensas_de_encargos()
func correr() -> void:
	Sonido.silencio = true
	guardado = root.get_node("Guardado")
	gestor = root.get_node("Encargos")
	interfaz = root.get_node("Interfaz")
	guardado.automatico = false
	guardado.reiniciar_progreso()
	ruta = "res://.godot/rediseno_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await fisica(30)
	enlazar()
	verificar(T.LLEGADA.distance_to(T.PUERTO)<120,"primer camino compacto respecto de la referencia")
	verificar(T.MARISMAS.x<T.PUERTO.x-100 and absf(T.MARISMAS.y-T.PUERTO.y)<90,"Marismas al oeste, con menor separación vertical")
	verificar(T.PUERTO_ALBOR.x-T.FAROS.x>90,"Faros se interna hacia el oeste antes de Albor")
	verificar(terreno.altura_en(16,25)<-.15 and terreno.altura_en(T.MARISMAS.x,T.MARISMAS.y)<-.15,"agua real bajo ambas pasarelas, sin secar los humedales")
	verificar(current_scene.get_node("Krabchios")._vivos()==7,"siete Krabchio conservados")
	verificar(current_scene.get_node("ManadaOeste")._vivos()==5 and current_scene.get_node("ManadaEste")._vivos()==5,"Uscita en ambos sectores del primer camino")
	verificar(current_scene.get_node("LagartosPoniente")._vivos()>=4 and current_scene.get_node("LagartosOriente")._vivos()>=4,"Escariones accesibles antes de Albor")
	verificar(not current_scene.get_node("Bardo").visible and not current_scene.get_node("AccesoMontana").abierto,"montaña y encuentro esperan el cierre de Albor")
	verificar(not current_scene.get_node("RamaKlaimyr").acceso_caleta._zona.disponible,"bote a renegados espera el rescate")
	var cofre: Node3D = current_scene.get_node("CofreBajios")
	var otro: Node3D = current_scene.get_node("CofreMarismas")
	verificar(not cofre.requiere_llave and otro.requiere_llave and otro.pieza.id=="brazales_sencillos","un cofre por camino, premio y llave de Marismas conservados")
	verificar(not cofre._premio.visible and not cofre.revelado,"curativo del cofre oculto antes de abrir")
	colocar(T.COFRE_BAJIOS+Vector2(0,1.2))
	await fisica(18)
	await create_timer(.25).timeout
	await tecla()
	verificar(cofre.revelado and cofre._premio.visible,"E abre el cofre inicial sin llave")
	await create_timer(.25).timeout
	await tecla()
	verificar(jugador.consumibles.recogido(cofre.clave) and not cofre._premio.visible,"E recoge un único consumible")
	var bolsa: Dictionary = jugador.consumibles.a_diccionario()
	await tecla()
	verificar(jugador.consumibles.a_diccionario()==bolsa and not otro.revelado,"repetir no duplica y no abre el otro cofre")
	progresion_completa()
	await fisica()
	verificar(current_scene.get_node("AccesoMontana").abierto and current_scene.get_node("Bardo").visible,"cierre de Albor abre la conexión montañosa y el Bardo")
	if not "sistemas" in OS.get_cmdline_user_args():
		await caminar(T.CAMINO.slice(0,-1),"Inicio–Junco")
		await caminar(T.HACIA_MARISMAS,"Junco–Marismas")
		await caminar(T.HACIA_ALBOR,"Faros–Albor")
		var visita_gruta: Array[Vector2] = T.DESVIO_GRUTA.slice(0,-1)
		visita_gruta.append(T.GRUTA+Vector2(0,-6))
		await caminar(visita_gruta,"Gruta antes del nuevo pasaje a Riscabruna")
		await caminar(T.RIBERA,"Muelle de Junco")
		await caminar(T.HACIA_MONTANA.slice(0,6),"Albor–Bardo")
	var bardo: Node3D = current_scene.get_node("Bardo")
	colocar(T.BARDO+Vector2(1,0))
	await fisica(20)
	await create_timer(.25).timeout
	await tecla()
	verificar(interfaz.dialogo.abierto,"Bardo ofrece el encuentro por E en Praderas")
	interfaz.dialogo._terminar_de_escribir()
	await cuadros()
	interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(0).pressed.emit()
	await fisica()
	verificar(bardo.unido,"Bardo se incorpora al aceptar")
	interfaz.dialogo._terminar_de_escribir()
	await cuadros()
	interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(2).pressed.emit()
	await cuadros()
	colocar(T.BARDO+Vector2(6,0))
	await fisica(60)
	verificar(bardo.global_position.distance_to(jugador.global_position)<5,"acompañante sigue sobre el terreno")
	jugador.pv_actuales = 19
	verificar(guardado.guardar() and guardado.cargar(),"guardar y continuar recorrido, cofre y Bardo")
	await scene_changed
	await fisica(30)
	enlazar()
	verificar(current_scene.get_node("Bardo").unido and jugador.pv_actuales==19 and jugador.consumibles.recogido("bajios_cofre_01"),"continuar conserva compañero, PV y premio único")
	var base: Dictionary = jugador.a_diccionario()
	for par in [[Vector2(-137,25),T.LLEGADA],[Vector2(80,-161),Vector2(-4,-142)],[Vector2(115,-190),T.CAYO+Vector2(3,4)]]:
		var original := {"Jugador":base.duplicate(true)}
		original.Jugador.posicion = [par[0].x,2,par[0].y]
		var nuevo: Dictionary = current_scene.adaptar_guardado(original)
		verificar(Vector2(nuevo.Jugador.posicion[0],nuevo.Jugador.posicion[2]).distance_to(par[1])<1,"partida original se adapta una vez: "+str(par[0]))
		verificar(current_scene.adaptar_guardado(nuevo)==nuevo,"revisión impide segundo desplazamiento")
	var historico: Dictionary = guardado._leer(ruta)
	var registros: Dictionary = historico.escenarios[current_scene.scene_file_path]
	registros.Geografia.revision = 1
	registros.Jugador.posicion = [-58,1.6,-88]
	var archivo := FileAccess.open(ruta,FileAccess.WRITE)
	archivo.store_string(JSON.stringify(historico))
	archivo.close()
	verificar(guardado.cargar(),"cargar guardado de la pasarela anterior a este rediseño")
	await scene_changed
	await fisica(25)
	enlazar()
	verificar(jugador.is_on_floor() and not jugador.nadando and jugador.position.y>1 and Vector2(jugador.position.x,jugador.position.z).distance_to(T.MARISMAS)<1,"la migración apoya al jugador sobre la pasarela, no debajo")
	verificar(jugador.pv_actuales==19 and jugador.consumibles.recogido("bajios_cofre_01"),"migrar entre humedales conserva PV y premios")
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo): DirAccess.remove_absolute(ruta+sufijo)
	print("REDISENO_FINAL: %d comprobaciones · %d fallos"%[total,fallos])
	quit(0 if fallos==0 else 1)
