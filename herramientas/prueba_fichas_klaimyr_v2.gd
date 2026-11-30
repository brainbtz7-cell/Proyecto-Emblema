extends SceneTree
## Ficha aprobada provisionalmente, poses y ciclo de campaña; guardado aislado.
const FICHA := preload("res://nucleo/combate/asaltante_prueba.tres")
var total := 0
var fallos := 0
var panel: Control
var jugador: CharacterBody3D
var salida := "../AsaltantesV2"

func _initialize() -> void:call_deferred("correr")

func verificar(valor: bool, texto: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("FICHAS_KLAIMYR: ",texto," = ",valor)

func cuadros(n := 6) -> void:
	for i in n:await process_frame

func turno() -> void:
	var limite := Time.get_ticks_msec()+10000
	while panel.visible and (panel._ocupado or panel.motor.fase == MotorDeCombate.Fase.RIVAL) and Time.get_ticks_msec()<limite:
		await process_frame
	verificar(Time.get_ticks_msec()<limite,"acción termina dentro del plazo")

func foto(nombre: String) -> void:
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))

func dados(valores: Array) -> void:
	var cola := valores.duplicate()
	panel.motor.tirar = func(_caras: int) -> int:return int(cola.pop_front()) if not cola.is_empty() else 1

func correr() -> void:
	Sonido.silencio = true
	var guardado: Node = root.get_node("Guardado")
	guardado.automatico = false
	var ruta := "res://.godot/fichas_klaimyr_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	guardado.reiniciar_progreso()
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():salida = args[0]
	DirAccess.make_dir_recursive_absolute(salida)
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	for i in 35:await physics_frame
	jugador = current_scene.get_node("Jugador")
	panel = root.get_node("Interfaz").combate
	jugador.nivel_de_prueba = 3
	jugador.pv_actuales = jugador.salud_maxima()
	jugador.estilo_de_pelea.elegir_tecnica("punta_palanca")
	jugador.estilo_de_pelea.elegir_pasiva("presion_de_palanca",3)
	var base := FICHA.crear()
	var escena_asaltante: PackedScene = load("res://personajes/asaltante_klaimyr.tscn")
	var ensayo: CharacterBody3D
	for i in 7:
		var rival: CharacterBody3D = escena_asaltante.instantiate()
		rival.clave_de_experiencia = "EnsayoFicha:"+str(i)
		rival.position = Vector3(100+i*3,4,-50)
		current_scene.add_child(rival)
		rival.set_physics_process(false)
		var ficha: Dictionary = rival.ficha_de_combate.crear()
		verificar(rival.ficha_de_combate!=FICHA,"ficha por aparición sin mutación compartida: "+str(i))
		verificar(ficha.attributes==base.attributes and ficha.hpMax==base.hpMax and ficha.weapon.damageDice==base.weapon.damageDice and ficha.armor==base.armor,"misma ficha numérica entre apariencias: "+str(i))
		var arma := "Puños" if i==0 else ("Tridente" if i==1 else "Espada")
		verificar(ficha.weapon.displayName==arma and ficha.weapon.id!="natural" and ficha.disposition=="hostile","arma y disposición correctas: "+str(i))
		if i==1:ensayo = rival
		else:rival.free()
	verificar(FICHA.crear()==base,"la presentación de siete armas no cambia el recurso")
	for ruta_fauna: String in ["res://nucleo/combate/escarion_prueba.tres","res://nucleo/combate/krabchio_prueba.tres"]:
		var ficha: FichaRival = load(ruta_fauna)
		var fauna := ficha.crear()
		verificar(fauna.disposition=="neutral" and fauna.weapon.id=="natural" and fauna.armor[0].displayName=="Protección natural","fauna anterior conserva su contrato: "+ruta_fauna)
	var capitan: CharacterBody3D = load("res://personajes/capitan_klaimyr.tscn").instantiate()
	verificar(capitan.ficha_de_combate==null and capitan.vida_de_combate==22 and capitan.dano_de_combate==7 and capitan.limite_de_turnos==15,"capitán conserva reglas anteriores")
	capitan.free()
	ensayo.global_position = Vector3(100,Suelo.altura_en(jugador,100,-42)+.06,-42)
	jugador.teletransportar(ensayo.global_position+Vector3(0,.1,1.8))
	for i in 18:await physics_frame
	var origen := jugador.global_position
	var modelo_original: Node3D = ensayo.get_node("Modelo")
	var referencia: WeakRef = weakref(ensayo)
	ensayo.entrar_en_combate(jugador)
	await cuadros(15)
	verificar(panel.visible and not panel._usando_legado,"la ficha habilita el motor compartido en encuentro real")
	await turno()
	verificar(panel.motor.jugador.tiene_pasiva("presion_de_palanca"),"pasiva elegida se aplica contra el Klaimyr")
	verificar(panel._habilidades[1].text.begins_with("Punta de Palanca"),"técnica confirmada presente en el HUD del asaltante")
	verificar(panel.arena.modelo_rival!=modelo_original and panel.arena.modelo_rival.esqueleto!=modelo_original.esqueleto,"rig de arena independiente del mundo")
	var propio: Vector2 = panel.arena.camara.unproject_position(panel.arena.modelo_propio.global_position)
	var enemigo: Vector2 = panel.arena.camara.unproject_position(panel.arena.modelo_rival.global_position)
	verificar(propio.x<enemigo.x and propio.y>enemigo.y,"encuadre suroeste–noreste conservado")
	panel.motor.tirar = func(_caras: int) -> int:return 1
	var patron := ["Atacar","Preparar embestida","Embestir","Cubrirse"]
	for i in 4:
		verificar(panel.motor.intencion_rival()==patron[i],"intención anunciada: "+patron[i])
		panel._accion("guardia")
		await turno()
		var modelo: Node3D = panel.arena.modelo_rival
		verificar(is_equal_approx(modelo._carga,1.0 if i==1 else 0.0) and is_equal_approx(modelo._guardia,1.0 if i==3 else 0.0),"pose refleja carga/guardia reales: "+patron[i])
		await foto("patron_"+str(i))
	# PV extra únicamente en este ensayo para observar dos básicos sin cerrar el encuentro.
	panel.motor.rival.pv = 100
	dados([16,2,4])
	panel._accion("atacar")
	verificar(panel.motor.jugador.ultimo_basico_acerto,"primer básico activa condición de Presión")
	await turno()
	dados([3,17,2,4])
	panel._accion("atacar")
	verificar(panel.motor.historial.back().penetracion==1,"segundo básico penetra la armadura con la pasiva compartida")
	await turno()
	verificar(panel.motor.rival.concentrado and panel.arena.modelo_rival._carga==1,"carga anunciada antes de la interrupción")
	# Crítico controlado interrumpe la preparación; sin cambio a las reglas del motor.
	dados([20,2])
	panel._accion("atacar")
	verificar(not panel.motor.rival.concentrado,"crítico interrumpe la carga del asaltante")
	await turno()
	verificar(panel.arena.modelo_rival._carga==0,"la pose no conserva una carga interrumpida")
	var golpes: int = panel.motor.historial.size()
	dados([20,2])
	panel._habilidades[1].pressed.emit()
	verificar(panel.motor.historial.size()==golpes+1 and panel.motor.jugador.espera(2)>0 and panel.motor.historial.back().penetracion>=1,"Punta ataca de inmediato con penetración y enfriamiento")
	await turno()
	await foto("habilidades_guerrero")
	panel.motor.rival.pv = 1
	dados([20,2])
	var emisiones := [0]
	var fin := func(_victoria: bool) -> void:emisiones[0]+=1
	panel.terminado.connect(fin)
	panel._preparar(1)
	var limite := Time.get_ticks_msec()+12000
	while panel.visible and Time.get_ticks_msec()<limite:await process_frame
	await cuadros()
	verificar(not panel.visible and emisiones[0]==1 and not is_instance_valid(referencia.get_ref()),"habilidad gana, retira al rival y vuelve automáticamente una sola vez")
	verificar(jugador.global_position.distance_to(origen)<.25,"vuelve al mismo punto de exploración")
	verificar(jugador.pv_actuales>0 and jugador.progreso.porcentaje>0,"vida y experiencia quedan en el jugador")
	panel.terminado.disconnect(fin)
	verificar(guardado.guardar(),"progreso del ensayo se guarda en archivo aislado")
	var datos_guardados: Dictionary = guardado._leer(ruta)
	verificar(not datos_guardados.is_empty(),"guardado se puede leer")
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo):DirAccess.remove_absolute(ruta+sufijo)
	current_scene.queue_free()
	await cuadros()
	Sonido._cache.clear()
	print("FICHAS_KLAIMYR_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
