extends SceneTree
var fallos := 0
var comprobaciones := 0
var reglas: ReglasDeCombate = preload("res://nucleo/combate/reglas_especialista.tres")

func _initialize() -> void:call_deferred("correr")

func verificar(valor: bool, texto: String) -> void:
	comprobaciones += 1
	print("MURO: ",texto," = ",valor)
	if not valor:fallos += 1

func crear(nivel := 2, tecnica := "guardia_baluarte", pasiva := "", rapido := true) -> MotorDeCombate:
	var datos := reglas.leer()
	# Ficha de referencia para coeficientes; los encuentros reales usan el piso de Uscita.
	datos.enemy.erase("acierto_base_minimo_jugador")
	datos.rules["ajustar_ritmo"]=false
	var estilo := EstiloDelClerigo.new()
	estilo.elegir_activa(tecnica,2,nivel)
	if not pasiva.is_empty():estilo.elegir_pasiva(pasiva,nivel)
	if nivel >= 4:estilo.elegir_activa("aplastamiento",4,nivel)
	estilo.aplicar_al_duelo(datos,nivel)
	# Ficha de referencia para comprobar coeficientes con daños conocidos; el balance usa el arma real aparte.
	datos.player.weapon.damageDice.sides=6
	datos.player.weapon.flatDamage=1
	datos.player.weapon.accuracy=2
	datos.player.hpInitial = datos.player.hpMax
	datos.enemy.hpInitial = 500
	datos.enemy.hpMax = 500
	datos.player.attributes.agilidad = 20 if rapido else 1
	return MotorDeCombate.new(reglas,datos,func(caras: int) -> int:return caras)

func respuesta(m: MotorDeCombate) -> void:
	m.avanzar()
	m.responder()
	m.avanzar()

func dados(m: MotorDeCombate, cola: Array) -> void:
	m.tirar = func(caras: int) -> int:return int(cola.pop_front()) if not cola.is_empty() else caras

func probar_motor() -> void:
	var estilo := EstiloDelClerigo.new()
	verificar(estilo.salud_maxima(1)==20 and estilo.salud_maxima(2)==30 and estilo.salud_maxima(4)==50,"Salud de Clérigo según documento")
	verificar(not estilo.elegir_activa("guardia_baluarte",2,1),"técnicas bloqueadas antes de nivel 2")
	verificar(estilo.elegir_activa("guardia_baluarte",2,2) and not estilo.elegir_activa("rebote_escudo",2,2),"una elección activa por hito, sin respec gratuito")
	verificar(not estilo.equipar("greatsword") and not estilo.entrenar("barbaro") and estilo.clase=="Clérigo","armas y entrenamiento no permiten cambiar de clase")
	verificar(estilo.posturas_disponibles(4).is_empty(),"Muro no hereda posturas de Guerrero")
	var m := crear(3,"guardia_baluarte","guardia_paciente")
	var defensa := m.jugador.defensa()
	verificar(not m.puede_usar(2) and m.usar(1),"solo escudo durante Represalia, insignia disponible desde el inicio")
	verificar(m.jugador.defensa()==defensa+1 and m.jugador.muro.edad==1,"activación concede primer punto de Guardia Paciente")
	verificar(not m.atacar() and not m.usar(1),"activar consume acción principal")
	dados(m,[15,1,2])
	respuesta(m)
	verificar(m.jugador.muro.edad==2 and m.jugador.defensa()==defensa+2,"segundo turno de preparación concede +2 Defensa")
	verificar(m.jugador.muro.almacenado>0 and not m.puede_atacar(),"recibe daño efectivo y bloquea básico durante preparación")
	verificar(m.usar(2),"técnica de escudo disponible durante preparación")
	dados(m,[2,20])
	respuesta(m)
	verificar(m.jugador.muro.edad==3 and m.jugador.muro.bloqueos==1 and m.jugador.defensa()==defensa+3,"tercer turno, bloqueo real y Guardia Paciente +3")
	verificar(m.jugador.espera(2)==2,"CD2 bloquea dos turnos propios después de usar escudo")
	m.cubrirse()
	var antes := m.historial.size()
	dados(m,[15,1,2,20,1])
	respuesta(m)
	verificar(m.historial.size()==antes+2 and not m.historial[antes].propio and m.historial[antes+1].evento=="Represalia","tercera respuesta rival ocurre antes de la descarga")
	verificar(m.historial[antes+1].ataque==20+m.jugador.ataque()+m.jugador.muro.kit.precision_descarga,"precisión adicional de descarga se aplica sin afectar al básico")
	verificar(not m.jugador.muro.activa and m.jugador.defensa()==defensa,"descargar retira Defensa de preparación")
	verificar(m.jugador.espera(1)==1 and not m.puede_usar(1),"Represalia entra en CD al descargar, no al activar")
	m.cubrirse()
	respuesta(m)
	verificar(m.puede_usar(1),"Represalia disponible después de un turno de CD")
	m = crear()
	dados(m,[20,1])
	verificar(m.atacar(),"básico fuera de preparación")
	respuesta(m)
	verificar(not m.puede_atacar(),"básico tiene un turno de enfriamiento")
	m.cubrirse()
	respuesta(m)
	verificar(m.puede_atacar(),"Guardia permite esperar hasta recuperar básico")
	m = crear(2,"rebote_escudo","",false)
	verificar(m.fase==MotorDeCombate.Fase.JUGADOR and m.usar(1),"Muro lento puede activar Represalia antes del enemigo")
	respuesta(m)
	var n := m.historial.size()
	verificar(m.usar(2) and m.historial.size()==n,"acción de escudo ordinaria respeta iniciativa, queda diferida")
	respuesta(m)
	verificar(m.jugador.muro.respuesta==.5,"Rebote conserva respuesta hasta el próximo ataque antes de actuar Muro")
	m.cubrirse()
	n = m.historial.size()
	dados(m,[2,20,20,1,20,1])
	respuesta(m)
	verificar(m.historial.size()==n+3 and m.historial[n+1].evento=="Escudo" and m.historial[n+2].evento=="Represalia","fallo rival produce rebote y después descarga, sin turno extra")
	m = crear(2,"quebrantaguardia","",false)
	dados(m,[1,1,20,1])
	verificar(m.atacar() and m.historial.is_empty(),"básico de Muro lento no roba la iniciativa rival")
	respuesta(m)
	verificar(m.historial.size()==2 and not m.historial[0].propio and m.historial[1].propio,"enemigo más ágil actúa antes del básico elegido")
	m.cubrirse()
	respuesta(m)
	var guardia := m.jugador.defensa()
	m.cubrirse()
	dados(m,[10,10])
	respuesta(m)
	verificar(m.historial.back().defensa==10+guardia,"Guardia del Muro lento protege contra el ataque previo a su siguiente acción")
	m = crear(2,"quebrantaguardia")
	dados(m,[20,1])
	m.usar(2)
	verificar(m.rival.debilidad_defensa==1,"Quebrantaguardia aplica reducción única de Defensa")
	respuesta(m)
	verificar(m.rival.debilidad_defensa==0,"reducción termina al siguiente turno propio")
	m = crear(2,"golpe_campana")
	m.rival.concentrado = true
	dados(m,[15,1,4])
	m.usar(2)
	verificar(not m.rival.concentrado and m.historial.back().dano==5,"Campana no crítica causa 0,75 básicos e interrumpe preparación")
	m = crear(3,"guardia_baluarte","peso_maza")
	m.cubrirse()
	respuesta(m)
	dados(m,[15,1,4])
	m.atacar()
	verificar(m.historial.back().dano==7,"Peso de la Maza refuerza primer básico acertado tras esperar")
	m = crear(4)
	verificar(m.jugador.habilidad(3).id=="aplastamiento","activa de nivel 4 usa tercera casilla")
	dados(m,[15,1,4])
	m.usar(3)
	verificar(m.historial.back().dano==9,"Aplastamiento inflige 1,5 básicos")
	for tecnica: String in KitMuro.ACTIVAS[4]:
		var datos := reglas.leer()
		var equipo := EstiloDelClerigo.new()
		equipo.elegir_activa(tecnica,4,4)
		equipo.aplicar_al_duelo(datos,4)
		datos.player.attributes.agilidad=20
		datos.enemy.hpInitial=500
		m = MotorDeCombate.new(reglas,datos,func(caras: int) -> int:return caras)
		if tecnica in ["escudo_resonancia","contragolpe_baluarte"]:
			m.usar(1)
			respuesta(m)
		else:m.rival.concentrado = true
		m.usar(3)
		verificar(m.fase==MotorDeCombate.Fase.RESOLVIENDO,"ejecución de nivel 4: "+tecnica)
		if tecnica=="derribo_maza":
			verificar(m.rival.acciones_anuladas==1,"Derribo interrumpe y anula próxima acción solo ante preparación")
			respuesta(m)
			verificar(not m.puede_usar(3),"Derribo limitado a un uso por combate")
		if tecnica=="escudo_resonancia":
			m.rival.datos.weapon["tipo"]="magico"
			m.avanzar()
			dados(m,[2,10])
			var normal := m.jugador.defensa()
			m.responder()
			verificar(m.historial[1].defensa==10+normal+2 and m.jugador.muro.defensa_magica==0,"Escudo de Resonancia aporta +2 solo al ataque mágico y se consume")
	m = crear()
	m.jugador.pv = 1
	m.usar(1)
	m.avanzar()
	dados(m,[20,1])
	m.responder()
	verificar(m.fase==MotorDeCombate.Fase.DERROTA and m.historial.size()==1,"morir durante preparación impide descargar o contraatacar")
	m.reiniciar()
	verificar(not m.jugador.muro.activa and m.jugador.muro.almacenado==0,"reintentar comienza sin cargas ni estados de Represalia")
	m=crear()
	dados(m,[1,1])
	m.atacar()
	respuesta(m)
	verificar(not m.jugador.muro.primer_acierto and m.rival.acciones_anuladas==0,"primer intento fallido no consume aturdimiento de primer acierto")
	m.cubrirse()
	respuesta(m)
	dados(m,[15,1,4])
	m.atacar()
	verificar(m.rival.acciones_anuladas==1,"primer básico acertado aturde una sola acción")
	var n_antes := m.historial.size()
	respuesta(m)
	verificar(m.historial.size()==n_antes and m.rival.acciones_anuladas==0,"aturdimiento realmente evita acción rival sin ataque adicional")
	m.cubrirse()
	respuesta(m)
	dados(m,[15,1,4])
	m.atacar()
	verificar(m.rival.acciones_anuladas==0,"los siguientes aciertos no repiten el aturdimiento")
	m=crear()
	m.jugador.muro.siguiente_reforzado=true
	dados(m,[15,1,4])
	m.atacar()
	verificar(m.historial.back().dano==8 and not m.jugador.muro.siguiente_reforzado,"básico posterior a descarga recibe +25 por ciento y consume refuerzo")

func cuadros(n := 8) -> void:
	for i in n:await process_frame

func correr() -> void:
	probar_motor()
	var guardado := root.get_node("Guardado")
	guardado.automatico = false
	guardado.reiniciar_progreso()
	guardado.ruta = OS.get_environment("TEMP").path_join("emblema_muro_%d.json"%OS.get_process_id())
	Sonido.silencio = true
	change_scene_to_file("res://interfaz/menu_principal.tscn")
	await scene_changed
	await cuadros()
	current_scene._pedir_partida_nueva()
	current_scene._selector_clase.select(1)
	current_scene._selector_clase.item_selected.emit(1)
	current_scene._seleccion.aceptar.pressed.emit()
	await scene_changed
	for i in 35:await physics_frame
	var jugador: CharacterBody3D = current_scene.get_node("Jugador")
	verificar(jugador.estilo_de_pelea is EstiloDelClerigo and jugador.pv_actuales==30,"Nueva partida selecciona Clérigo y vida real de Muro")
	verificar(jugador._arma_visible.id=="mace_shield" and jugador._arma_visible.has_node("EscudoGrande"),"maza y escudo físicos montados sobre modelo existente")
	var interfaz := root.get_node("Interfaz")
	interfaz.inventario.abrir(jugador)
	interfaz.inventario.show()
	await cuadros()
	verificar(interfaz.inventario.armas.item_count==1 and interfaz.inventario.secciones.is_tab_hidden(5),"inventario usa armas de Clérigo, sin posturas de Guerrero")
	var panel: PanelHabilidadesMuro = interfaz.inventario.habilidades_muro
	panel._elegir("quebrantaguardia",2)
	panel._confirmar()
	verificar(jugador.estilo_de_pelea.tecnica_de("muro")=="quebrantaguardia","elegir y confirmar técnica desde inventario real")
	jugador.nivel_de_prueba = 4
	jugador.elegir_pasiva("guardia_paciente")
	var estilo: EstiloDelClerigo = jugador.estilo_de_pelea
	estilo.elegir_activa("aplastamiento",4,4)
	estilo.elegir_atributo("fuerza",4)
	jugador.pv_actuales = 43
	interfaz.inventario.hide()
	var guardada: Dictionary = jugador.a_diccionario()
	verificar(guardado.guardar(),"archivo de guardado aislado escrito")
	jugador.desde_diccionario({"nivel":2,"pv":12})
	verificar(jugador.estilo_de_pelea.clase=="Guerrero" and jugador.pv_actuales==12,"guardado histórico sin clase conserva Guerrero")
	jugador.desde_diccionario(guardada)
	verificar(jugador.estilo_de_pelea.clase=="Clérigo" and jugador.pv_actuales==43 and jugador.salud_maxima()==50,"restaurar clase antes de limitar vida, sin truncar a Guerrero")
	var datos := reglas.leer()
	jugador.configurar_duelo(datos)
	verificar(datos.player.weapon.damageDice.sides==8 and datos.player.weapon.flatDamage==6 and datos.player.weapon.accuracy==8,"arma real usa cifras calibradas para el objetivo de cinco turnos")
	verificar(datos.player.attributes.fuerza==14 and datos.player.passives[0].id=="guardia_paciente" and datos.player.abilities.size()==3,"atributo N4, pasiva y ambas técnicas llegan al motor")
	verificar(guardado.cargar(),"Continuar carga archivo propio de Clérigo")
	await scene_changed
	for i in 30:await physics_frame
	jugador=current_scene.get_node("Jugador")
	verificar(jugador.estilo_de_pelea.clase=="Clérigo" and jugador.pv_actuales==43,"clase y PV sobreviven recarga de escena completa")
	var enemigo: Node3D = load("res://fauna/uscita.tscn").instantiate()
	current_scene.add_child(enemigo)
	enemigo.global_position=jugador.global_position+Vector3(2,0,0)
	await cuadros()
	var combate = interfaz.combate
	combate.pausa_de_resultado=.01
	var experiencia_antes: float = jugador.progreso.porcentaje
	enemigo.entrar_en_combate(jugador)
	await cuadros(20)
	verificar(combate.motor.jugador.datos.get("class")=="Clérigo" and combate._identidad.text.contains("Clérigo"),"combate real presenta clase, habilidades y vida propias")
	combate.motor.tirar=func(caras: int) -> int:return caras
	combate._abrir_ficha(true)
	combate._cambiar_pestana(2)
	verificar(combate._texto_ficha.text.contains("Guardia Paciente"),"ficha de combate muestra pasiva sin errores")
	combate._ficha.hide()
	combate._preparar(3)
	for i in 500:
		await process_frame
		if not combate.visible:break
		await create_timer(.01).timeout
	verificar(not combate.visible,"victoria de Muro regresa automáticamente a exploración")
	verificar(not is_instance_valid(enemigo) or not enemigo.visible,"enemigo vencido se retira por el flujo común")
	verificar(jugador.progreso.porcentaje>experiencia_antes,"victoria de Clérigo conserva experiencia en la aventura")
	for ruta: String in [guardado.ruta,guardado.ruta+".bak",guardado.ruta+".tmp"]:
		if FileAccess.file_exists(ruta):DirAccess.remove_absolute(ruta)
	print("MURO_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
