extends SceneTree
var controles:=0
var fallos:=0
var ciudad: Node3D
var guardado: Node
var ui: Node
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	controles+=1
	if not valor:fallos+=1
	print("AMPLIACION: ",texto," = ",valor)
func cuadros(n:=4) -> void:
	for i in n:await process_frame
func cerrar_linea() -> void:
	ui.dialogo._terminar_de_escribir();ui.dialogo._seguir_dialogo();await cuadros()
func correr() -> void:
	guardado=root.get_node("Guardado");ui=root.get_node("Interfaz");Sonido.silencio=true;guardado.automatico=false;guardado.ruta="user://prologo_ampliado.json";guardado.reiniciar_progreso();guardado.nombre_protagonista="Emilio";guardado.primera_vision_completada=true
	ui.establecer_en_menu_principal(false)
	ciudad=load("res://herramientas/dobles/kharzun_vida_acotado.tscn").instantiate();root.add_child(ciudad);current_scene=ciudad;await cuadros(12)
	var vida: Node=ciudad.vida_del_distrito
	verificar(vida!=null and ciudad.estado.requiere_preparacion,"preparación y NPC del distrito conectados")
	verificar(not ciudad.confirmar_accion("equipo_preparado") and not ciudad.estado.puede_duelo(0),"no salta la preparación ni los materiales")
	var veterano: Node3D=ciudad.duelos[2]
	var simbolo:=veterano.get_node("GloboDeDialogo") as Sprite3D
	verificar(simbolo.visible and simbolo.texture.resource_path=="res://personajes/globo_de_encargo.svg","intro pendiente usa el mismo globo que Salbruma")
	ciudad.continuacion.comenzar()
	await cuadros()
	verificar(ui.dialogo.abierto and not simbolo.visible,"el globo desaparece al iniciar la primera conversación")
	var lineas_intro: Array=JSON.parse_string(FileAccess.get_file_as_string(ciudad.ajustes_cierre.archivo_dialogos)).intro
	for i in lineas_intro.size():await cerrar_linea()
	verificar(ui.dialogo._texto.text.contains("¿qué esperas de este día?"),"la elección se presenta en la primera conversación")
	ui.dialogo._terminar_de_escribir()
	await cuadros()
	ui.dialogo._elegido.emit(0)
	await cuadros()
	await cerrar_linea()
	await create_timer(.35).timeout
	verificar(ciudad.estado.origen.hitos.has("veterano_intro") and vida.motivacion=="Quiero servir a mi pueblo.","intro y motivación se guardan juntas")
	verificar(veterano.position==vida.ajustes.ruta_veterano[0] and veterano.visible and not simbolo.visible,"Veterano espera fuera sin pedir otra charla")
	ciudad.jugador.teletransportar(ciudad.ajustes.salida_habitacion)
	for i in 8:await physics_frame
	verificar(veterano.velocidad_narrativa.length()>0.0,"arranca hacia la forja al salir")
	ciudad.jugador.teletransportar(Vector3(-83,0,19))
	for i in 3:await physics_frame
	verificar(veterano.velocidad_narrativa==Vector3.ZERO,"espera si el jugador se aleja")
	for i in 20:
		ciudad.jugador.teletransportar(veterano.position+Vector3(0,.05,1.5))
		vida._physics_process(1.0)
	verificar(veterano.position==vida.ajustes.ruta_veterano[-1] and vida.tramo==vida.ajustes.ruta_veterano.size(),"llega hasta el acceso de la forja")
	var vecino: Node3D=vida.vecino
	verificar(vecino.get_node("GloboDeDialogo").visible,"vecino muestra la primera conversación pendiente")
	vecino.zona.usar(ciudad.jugador)
	await cuadros()
	await cerrar_linea()
	verificar(vecino.zona.disponible and vecino.rotulo.text==vecino.titulo and not vecino.get_node("GloboDeDialogo").visible,"tras hablar, el vecino conserva la charla sin signo")
	var datos_vecino: Dictionary=vecino.a_diccionario()
	vecino.desde_diccionario({"dialogos_vistos":[]})
	await create_timer(.35).timeout
	verificar(vecino.get_node("GloboDeDialogo").visible,"un saludo sin leer muestra el signo")
	vecino.desde_diccionario(datos_vecino)
	verificar(not vecino.get_node("GloboDeDialogo").visible,"la conversación leída sigue sin signo al restaurar")
	vida.desde_diccionario({"version":1,"motivacion":"","tramo":1})
	ciudad.jugador.teletransportar(ciudad.ajustes.salida_habitacion)
	for i in 3:await physics_frame
	verificar(veterano.velocidad_narrativa.length()>0.0,"una partida anterior con la intro completada también inicia la guía")

	verificar(ciudad.confirmar_accion("encargo_forja") and not ciudad.estado.puede_duelo(0),"hablar con el forjador no salta el banco")
	verificar(vida.caja.get_node("Interactuable").disponible and not vida.banco.get_node("Interactuable").disponible,"caja disponible antes que revisión del equipo")
	verificar(ciudad.confirmar_accion("ayuda_taller") and vida.banco.get_node("Interactuable").disponible,"ayuda del trabajador habilita el banco")
	var ruta: String=guardado.ruta;guardado.ruta="user://ausente/prologo.json"
	verificar(not ciudad.confirmar_accion("equipo_preparado") and not ciudad.estado.origen.hitos.has("equipo_preparado") and ciudad.jugador.progreso.porcentaje==0,"fallo de guardado revierte hito y experiencia")
	guardado.ruta=ruta
	verificar(ciudad.confirmar_accion("equipo_preparado") and ciudad.jugador.progreso.porcentaje==10 and ciudad.estado.puede_duelo(0),"preparación entrega 10 EXP una sola vez")
	verificar(not ciudad.confirmar_accion("equipo_preparado") and ciudad.jugador.progreso.porcentaje==10,"repetir la interacción no duplica premios")
	vida.desde_diccionario({"version":1,"motivacion":"Quiero servir a mi pueblo.","tramo":3})
	verificar(ciudad.duelos[2].position==vida.ajustes.ruta_veterano[2],"Veterano reanuda desde una esquina de su ruta, sin atajar edificios")
	for accion: String in ["duelo_0","duelo_1","forjar","coliseo"]:verificar(ciudad.confirmar_accion(accion),"premio confirmado: "+accion)
	verificar(ciudad.jugador.progreso.nivel==1 and ciudad.jugador.progreso.porcentaje==80,"todas las pruebas suman 80 y conservan nivel 1")
	verificar(not vida.permite_vision(),"visión espera reconocimiento y salida del coliseo")
	verificar(ciudad.confirmar_accion("reconocimiento"),"reconocimiento persistente")
	ciudad.jugador.position=Vector3(64,0,18);verificar(not vida.permite_vision(),"se puede permanecer en el coliseo sin cadena automática")
	ciudad.jugador.position=Vector3(40,0,18);verificar(vida.permite_vision(),"visión disponible al retomar el paseo")
	for accion: String in ["segunda_vision","marca_reconocida","encargo_antico"]:ciudad.confirmar_accion(accion)
	var v: Node=ciudad.cueva.viaje_narrado
	var antes: Dictionary=ciudad.estado.a_diccionario().duplicate(true);var posicion: Vector3=ciudad.jugador.position
	await create_timer(.3).timeout;v.iniciar(ciudad.jugador);await cuadros()
	verificar(ui.dialogo.abierto and ui.dialogo._texto.text.contains("Podrías no regresar"),"advertencia antes de comprometer el viaje")
	ui.dialogo._terminar_de_escribir();await cuadros();ui.dialogo._elegido.emit(1);await cuadros()
	verificar(ciudad.estado.a_diccionario()==antes and ciudad.jugador.position==posicion and not v.ocupado,"cancelar no cambia fase, posición ni EXP")
	verificar(ciudad.confirmar_accion("viaje_cueva"),"aceptar puede confirmar el punto de no retorno")
	ciudad.cueva._actualizar();verificar(not ciudad.cueva.retorno._zona.disponible,"no hay regreso libre tras iniciar el viaje")
	v._abrir();await cuadros();var lector: Control=v.lector;lector.set_process(false);lector.tiempo=0
	verificar(lector.pagina.mostradas==0,"viaje entra en negro")
	lector.avanzar_tiempo(.99);verificar(lector.pagina.mostradas==0,"primer panel espera un segundo")
	lector.avanzar_tiempo(.02);verificar(lector.pagina.mostradas==1 and v.mostradas==1,"revela y guarda primer panel")
	lector.avanzar_tiempo(3);verificar(lector.pagina.mostradas==1,"el tiempo solo no avanza viñetas")
	guardado.ruta="user://ausente/prologo.json";lector._avanzar()
	verificar(v.mostradas==1 and lector.fase=="error_guardado" and lector.pagina.mostradas==1,"fallo de escritura no muestra el siguiente panel")
	guardado.ruta=ruta;lector.avanzar_tiempo(3);lector._avanzar()
	verificar(v.mostradas==2 and lector.pagina.mostradas==2,"reintento confirma solo el panel pendiente")
	var archivo_viaje: Dictionary=guardado._leer(guardado.ruta)
	var cursor: Dictionary=archivo_viaje.escenarios[ciudad.scene_file_path]["EncuentroEnLaCueva/ViajeNarrado"]
	var recuperado: Node=load("res://mundo/kharzun/vida/viaje.gd").new();recuperado.desde_diccionario(cursor)
	verificar(recuperado.mostradas==2,"cursor parcial recuperable desde el archivo real");recuperado.free()

	for i in 3:lector.avanzar_tiempo(3);lector._avanzar()
	verificar(v.mostradas==5 and lector.pagina.opacidad_borde()==0,"no hay bordes antes de terminar la aparición")
	lector.avanzar_tiempo(2);lector.avanzar_tiempo(.6);verificar(lector.pagina.opacidad_borde()>0,"entramado final al completar la página")
	var pausa:=InputEventAction.new();pausa.action=&"ui_cancel";pausa.pressed=true;lector._unhandled_input(pausa)
	var tiempo_previo: float=lector.tiempo;lector.avanzar_tiempo(9)
	verificar(lector.pausada and lector.tiempo==tiempo_previo,"Escape pausa sin saltar ni consumir el viaje");lector._unhandled_input(pausa)
	for tamano: Vector2 in [Vector2(1280,720),Vector2(1920,1080),Vector2(1024,768)]:
		lector.pagina.size=tamano;lector.pagina._dimensionar()
		var internos:=true
		for texto: Dictionary in lector.pagina._dialogos:
			var panel: Dictionary=lector.pagina.datos.paneles[int(texto.panel)]
			var marco: Rect2=lector.pagina._rect(panel.marco);var cartela:=Rect2(texto.caja.position,texto.caja.size)
			internos=internos and marco.encloses(cartela)
		verificar(internos,"textos interiores a las viñetas: "+str(tamano))
	var leido: Dictionary=v.a_diccionario();v.mostradas=0;v.desde_diccionario(leido);verificar(v.mostradas==5,"cantidad de paneles recuperable")
	guardado.ruta="user://ausente/prologo.json"
	verificar(not v.confirmar_llegada() and ciudad.jugador.position==posicion and not ciudad.estado.origen.hitos.has("llegada_cueva"),"fallo al llegar restaura la posición y permite reintentar")
	guardado.ruta=ruta;verificar(v.confirmar_llegada() and ciudad.estado.origen.hitos.has("llegada_cueva") and ciudad.en_cueva(ciudad.jugador.position),"llegada persistente en el vestíbulo, sin saltar al Marcado")
	v._limpiar();await cuadros()
	var experiencia: Script=load("res://mundo/kharzun/vida/experiencia.gd")
	for clase: String in CatalogoDeClases.CLASES:
		for variante: String in CatalogoDeClases.CLASES[clase]:
			var estilo: RefCounted=CatalogoDeClases.crear(clase,variante)
			var datos: Dictionary={"nivel":1,"progreso":{"nivel":1,"porcentaje":80},"equipo_guerrero":estilo.a_diccionario(),"armaduras":{"prueba":1},"pv":11}
			var llegada: Dictionary=experiencia.llegada(datos)
			verificar(llegada.nivel==2 and llegada.progreso.nivel==2 and llegada.progreso.porcentaje==0 and llegada.armaduras==datos.armaduras and llegada.pv==11,"nivel 2 conserva equipo y vida: "+variante)
			verificar(experiencia.llegada(llegada)==llegada,"repetir llegada no duplica EXP: "+variante)
			probar_pruebas_de_clase(estilo,variante)
	var alto: Dictionary={"nivel":3,"progreso":{"nivel":3,"porcentaje":45}}
	verificar(experiencia.llegada(alto)==alto,"no degrada una partida de nivel superior")
	var viejo: Dictionary=experiencia.llegada({"nivel":1,"progreso":{"nivel":1,"porcentaje":0,"hitos_unicos":{"origen:kharzun:huida_kharzun":20}}})
	verificar(viejo.nivel==2 and viejo.progreso.nivel==2,"corrige recibo antiguo sin desincronizar nivel y experiencia")
	# Rescue uses empty presentation here; no fauna models or full surface world are loaded.
	var actor: Node3D=ciudad.jugador;actor.estilo_de_pelea=CatalogoDeClases.crear("Explorador","domador");actor.whiskerwolf_reclutado=false
	var datos_antiguos: Dictionary=actor.datos_del_prologo({"equipo_guerrero":actor.estilo_de_pelea.a_diccionario(),"whiskerwolf_reclutado":true})
	verificar(not datos_antiguos.whiskerwolf_reclutado,"un guardado anterior de Kharzun no adelanta el rescate")
	var reglas_hud: ReglasDeCombate=load("res://nucleo/combate/reglas_especialista.tres")
	for rescatado: bool in [false,true]:
		actor.whiskerwolf_reclutado=rescatado
		var datos_hud:=reglas_hud.leer()
		actor.configurar_duelo(datos_hud)
		var motor_hud:=MotorDeCombate.new(reglas_hud,datos_hud,func(caras: int)->int:return mini(caras,12))
		verificar(motor_hud.jugador.domador.tiene_companero(motor_hud.jugador)==rescatado,"estado real del compañero llega al combate "+str(rescatado))
		verificar(motor_hud.jugador.domador.tiene_companero(motor_hud.jugador)==rescatado and "Compañero pasivo" not in motor_hud.estados(motor_hud.jugador),"el estado distingue el rescate sin anunciar el vínculo antes de desbloquearlo "+str(rescatado))
	actor.whiskerwolf_reclutado=false
	var rescate: Node3D=load("res://mundo/salbruma/rescate_whiskerwolf.gd").new();rescate.name="RescateWhiskerwolf";rescate.con_modelos=false;ciudad.add_child(rescate);rescate.set_process(false);rescate.actor=actor
	verificar(rescate.pendiente(actor),"Domador nuevo tiene rescate pendiente")
	actor.estilo_de_pelea=CatalogoDeClases.crear("Explorador","cazador");verificar(not rescate.pendiente(actor),"rescate no se impone al Cazador")
	actor.estilo_de_pelea=CatalogoDeClases.crear("Explorador","domador");rescate._crear();rescate._actualizar()
	verificar(rescate.enemigo.visible and not rescate.companero.get_node("Interactuable").disponible,"no se recluta mientras existe la amenaza")
	var porcentaje: float=actor.progreso.porcentaje;guardado.ruta="user://ausente/prologo.json"
	verificar(not rescate.confirmar_victoria() and rescate.fase=="amenaza","fallo de guardado conserva amenaza pendiente")
	guardado.ruta=ruta;verificar(rescate.confirmar_victoria() and rescate.fase=="vencido","victoria única habilita el acercamiento")
	guardado.ruta="user://ausente/prologo.json"
	verificar(not rescate.confirmar_reclutamiento() and not actor.whiskerwolf_reclutado and rescate.fase=="vencido","fallo de reclutamiento conserva rescate y permite volver a acercarse")
	guardado.ruta=ruta;verificar(rescate.confirmar_reclutamiento() and actor.whiskerwolf_reclutado,"reclutamiento confirmado en archivo real")
	rescate._actualizar();verificar(not rescate.enemigo.visible and not rescate.companero.visible and not rescate.pendiente(actor),"no quedan copias ni respawn del evento")
	verificar(not rescate.confirmar_reclutamiento() and not rescate.confirmar_victoria() and actor.progreso.porcentaje==porcentaje,"rescatar no genera EXP, nivel ni premios repetidos")
	var datos_duelo: Dictionary=load("res://nucleo/combate/reglas_especialista.tres").leer();actor.estilo_de_pelea.aplicar_al_duelo(datos_duelo,2)
	verificar(not datos_duelo.player.vinculo_persecucion and not actor.estilo_de_pelea.cacerias.vinculo,"reclutar no desbloquea ataque coordinado")
	actor.estilo_de_pelea.cacerias.objetivos_vencidos.append("uscita_especial_bajios");datos_duelo=load("res://nucleo/combate/reglas_especialista.tres").leer();actor.estilo_de_pelea.aplicar_al_duelo(datos_duelo,2)
	verificar(datos_duelo.player.vinculo_persecucion,"Uscita especial conserva desbloqueo de ataque coordinado")
	for caras_medias: int in [3,4]:
		var reglas: ReglasDeCombate=load("res://nucleo/combate/reglas_especialista.tres")
		var datos: Dictionary=reglas.leer();CatalogoDeClases.crear("Explorador","domador").aplicar_al_duelo(datos,2)
		datos.enemy=rescate.ajustes.ficha.crear();datos.player.vinculo_persecucion=false
		var motor:=MotorDeCombate.new(reglas,datos,func(caras: int) -> int:return 12 if caras==20 else mini(caras,caras_medias))
		var limite:=0
		while not motor.terminado() and limite<30:
			if motor.fase==MotorDeCombate.Fase.JUGADOR:motor.atacar()
			elif motor.fase==MotorDeCombate.Fase.RIVAL:motor.responder()
			motor.avanzar();limite+=1
		verificar(motor.fase==MotorDeCombate.Fase.VICTORIA and motor.jugador.turno>=3 and motor.jugador.turno<=5,"rescate N2 sin compañero: daño medio "+str(caras_medias)+", turnos "+str(motor.jugador.turno))
	current_scene=null;ciudad.queue_free();await cuadros(10)
	print("PROLOGO_AMPLIADO_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)

## Simula las fichas reales del distrito con tiradas medias, sin cargar Salbruma.
func probar_pruebas_de_clase(estilo: RefCounted,variante: String) -> void:
	var reglas: ReglasDeCombate=preload("res://nucleo/combate/reglas_especialista.tres")
	for ficha: FichaRival in [ciudad.ajustes.aspirante_1,ciudad.ajustes.aspirante_2,ciudad.ajustes.veterano]:
		var datos:=reglas.leer()
		estilo.aplicar_al_duelo(datos,1)
		datos.enemy=ficha.crear()
		if variante=="domador":datos.player["whiskerwolf_reclutado"]=false
		var motor:=MotorDeCombate.new(reglas,datos,func(caras: int)->int:return 11 if caras==20 else ceili(caras*.5))
		for paso in 32:
			if motor.terminado():break
			if motor.fase==MotorDeCombate.Fase.JUGADOR:
				if not motor.atacar():motor.cubrirse()
			elif motor.fase==MotorDeCombate.Fase.RIVAL:motor.responder()
			motor.avanzar()
		verificar(motor.fase==MotorDeCombate.Fase.VICTORIA,"%s supera %s con %d turnos propios y tiradas medias"%[variante,ficha.nombre,motor.jugador.turno])
