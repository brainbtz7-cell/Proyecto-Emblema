extends SceneTree
var controles:=0
var fallos:=0
var ciudad: Node3D
func _initialize() -> void:correr.call_deferred()
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("SALVACION: ",texto," = ",ok)
func cuadros(n:=6) -> void:
	for i in n:await process_frame

func leer_salvacion(lector: Control) -> void:
	lector.set_process(false)
	lector.avanzar_tiempo(.5)
	for i in lector.pagina.datos.paneles.size():
		lector._avanzar()
	lector.avanzar_tiempo(lector.duracion_cierre)

func correr() -> void:
	var guardado:=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://cueva.json";guardado.reiniciar_progreso();guardado.nombre_protagonista="Ensayo cueva";guardado.primera_vision_completada=true;Sonido.silencio=true
	var ui:=root.get_node("Interfaz");ui.establecer_en_menu_principal(false)
	var escena: PackedScene=load("res://herramientas/dobles/kharzun_cueva_acotado.tscn")
	verificar(escena!=null,"controlador y recinto compilados en alojamiento ligero")
	if escena==null:print("SALVACION_FINAL controles=",controles," fallos=1");quit(1);return
	ciudad=escena.instantiate();ciudad.usar_modelo_real=true;root.add_child(ciudad);current_scene=ciudad;await cuadros()
	var cueva: Node=ciudad.cueva
	verificar(not cueva.acceso._zona.disponible and not cueva.rival.visible,"acceso y encuentro cerrados antes de la misión")
	verificar(not ciudad.en_camara_seca(Vector3(0,-130,0)) and ciudad.en_camara_seca(Vector3(0,-100,0)),"cueva inundada no se confunde con forja seca")
	for accion: String in ["encargo_forja","duelo_0","duelo_1","forjar","coliseo","segunda_vision","marca_reconocida","encargo_antico"]:ciudad.estado.aplicar(accion)
	ciudad.estado.cambiado.emit();await cuadros()
	verificar(cueva.acceso._zona.disponible and cueva.zona.disponible and cueva.rival.visible,"misión habilita acceso y rival")
	var minimapa: Dictionary=ciudad.datos_minimapa()
	verificar(minimapa.objetivo.nombre=="Presencia en la cámara" and minimapa.calles.size()>20,"brújula de cueva usa coordenadas locales y paredes")
	cueva._registrar_ambiente();await cuadros()
	var perfil: Dictionary=load("res://mundo/perfil_visual_regional.gd").perfil_en(ciudad.jugador,ciudad.jugador.position)
	verificar(not perfil.is_empty() and perfil.propietario==cueva.recinto,"cueva tiene perfil submarino propio y cámara válida")
	ciudad.jugador.teletransportar(cueva.ajustes.retorno_ciudad)
	await create_timer(.25).timeout
	cueva.viaje_narrado.automatico=false
	cueva.acceso._zona.usado.emit(ciudad.jugador);await cuadros()
	ui.dialogo._terminar_de_escribir();await cuadros();ui.dialogo._elegido.emit(0);await cuadros()
	var lectura: Control=cueva.viaje_narrado.lector;lectura.set_process(false);lectura.tiempo=0
	lectura.avanzar_tiempo(1.1)
	for i in 4:lectura.avanzar_tiempo(3);lectura._avanzar()
	lectura.avanzar_tiempo(3);lectura._avanzar();lectura.avanzar_tiempo(3);await cuadros()
	verificar(ciudad.jugador.global_position.is_equal_approx(cueva.recinto.to_global(cueva.ajustes.llegada)),"entrada real E, aceptación y cinco viñetas llegan al vestíbulo")
	verificar(not cueva.retorno._zona.disponible,"el acceso no permite regresar libremente después del viaje")

	ciudad.jugador.teletransportar(Vector3(16,-129.95,9))
	var originales: Dictionary=ciudad.jugador.a_diccionario().duplicate(true)
	verificar(guardado.guardar(),"checkpoint real antes del encuentro")
	var ruta: String=guardado.ruta;guardado.ruta="user://ausente/cueva.json"
	verificar(not ciudad.confirmar_accion("derrota_marcado") and ciudad.estado.origen.paso=="cueva","fallo de escritura no confirma la derrota")
	guardado.ruta=ruta
	await create_timer(.35).timeout
	cueva._encontrar(ciudad.jugador);await cuadros()
	verificar(ui.dialogo.abierto and ui.dialogo._texto.text.begins_with("He visto generaciones"),"el Desconocido inicia el diálogo antes del combate")
	verificar(cueva.figura.has_node("BrasaBajoElPeto"),"el foco se monta para el diálogo del Marcado")
	var plano:=cueva.recinto.get_node_or_null("PlanoDelMarcado") as Camera3D
	verificar(plano!=null and plano.current and not plano.is_position_behind(cueva.figura.to_global(cueva.ajustes.mira_dialogo_marcado)),"primer plano frontal activo durante la conversación")
	for i in 5:
		if i==2:verificar(ui.dialogo._texto.text=="Antico cumplió su parte. Te trajo hasta mí.","el Marcado implica a Antico sin revelar su identidad")
		ui.dialogo._terminar_de_escribir();ui.dialogo._seguir_dialogo();await cuadros()
	await create_timer(.3).timeout
	verificar(ui.combate.visible and ciudad.combatiendo,"diálogo abre el encuentro en la interfaz habitual")
	verificar(not cueva.figura.has_node("BrasaBajoElPeto") and not cueva.recinto.has_node("PlanoDelMarcado"),"la luz y el encuadre se retiran antes de combatir")
	verificar(not cueva.abrir_encuentro(ciudad.jugador),"doble interacción no crea otro encuentro")
	ui.combate._finalizar_encuentro(false,false)
	verificar(ciudad.estado.origen.paso=="cueva" and not ciudad.combatiendo,"cancelación externa no simula tres rondas ni salva al personaje")
	verificar(cueva.abrir_encuentro(ciudad.jugador),"encuentro interrumpido puede reanudarse sin premios")
	verificar(ui.combate.motor.has_method("resumen_narrativo") and not ui.combate._usando_legado and not ui.combate._permite_retirada,"motor compartido, perfil de tres rondas y sin retirada")
	cueva.ajustes.tiempo_resplandor=.02;cueva.ajustes.tiempo_plano_salvacion=.21;cueva.ajustes.tiempo_fundido=.02;ui.combate.pausa_de_resultado=.01;ui.combate.pausa_de_victoria=.01
	var antes_encargos: Dictionary=root.get_node("Encargos").a_diccionario().duplicate(true)
	# Acciones del motor real; la interfaz conserva su respuesta automática y su cierre.
	for i in 700:
		await create_timer(.01).timeout
		if ui.combate.visible and not ui.combate._ocupado and ui.combate.motor.fase==MotorDeCombate.Fase.JUGADOR:ui.combate._accion("guardia")
		if is_instance_valid(cueva._lector_salvacion):break
	var lector: Control=cueva._lector_salvacion
	verificar(is_instance_valid(lector) and ui.en_secuencia and ciudad.estado.origen.paso=="salvacion","el último golpe abre las viñetas y bloquea la exploración")
	if not is_instance_valid(lector):print("SALVACION_FINAL controles=",controles," fallos=",fallos);quit(1);return
	var golpe: Dictionary=ui.combate.motor.historial.back()
	verificar(golpe.instancia=="remate_narrativo" and golpe.pv_jugador==0,"la espada asesta un solo golpe narrativo al terminar las tres rondas")
	var cuadros_del_comic: Array=lector.pagina.datos.paneles
	verificar(cuadros_del_comic.size()==4 and cuadros_del_comic.back().imagen.ends_with("04_la_elevacion.png") and lector.pagina._texturas.all(func(t: Texture2D)->bool:return t!=null),"carga los cuatro cuadros propios del encuentro")
	verificar(lector.pagina.datos.dialogos.front().panel==2,"la promesa de la Voz permanece dentro del tercer cuadro")
	lector.set_process(false)
	lector.pagina.size=Vector2(1280,720)
	var marco: Rect2=lector.pagina._rect(cuadros_del_comic.back().marco)
	verificar(is_equal_approx(marco.size.aspect(),16.0/9.0) and marco.size.x<1280,"la página centrada conserva el encuadre panorámico de la última imagen")
	lector.avanzar_tiempo(.5)
	verificar(lector.pagina.mostradas==1 and ciudad.estado.origen.paso=="salvacion","la primera viñeta espera el avance del jugador")
	lector._avanzar()
	verificar(lector.pagina.mostradas==2 and ciudad.estado.origen.paso=="salvacion","una interacción revela exactamente otra viñeta")
	lector._avanzar()
	verificar(lector.pagina.mostradas==3 and lector.fase=="lectura","el tercer cuadro conserva las ilustraciones previas")
	lector._avanzar()
	verificar(lector.pagina.mostradas==4 and lector.fase=="lectura" and not is_instance_valid(cueva._plano_salvacion),"la cuarta viñeta queda visible hasta que el jugador continúa")
	lector._avanzar()
	var ruta_valida: String=guardado.ruta
	guardado.ruta="user://ausente/cueva.json"
	lector.avanzar_tiempo(lector.duracion_cierre*.85)
	var plano_salvacion: Node3D=cueva._plano_salvacion
	verificar(is_instance_valid(plano_salvacion) and plano_salvacion.camara.current and ciudad.estado.origen.paso=="salvacion","el plano 3D ya está detrás de la ilustración durante el fundido")
	verificar(lector.pagina.expansion>=1.0 and lector.pagina.fondo_transparente and lector.pagina.modulate.a>0.0 and lector.pagina.modulate.a<1.0 and cueva._negro.color.a==0.0,"el dibujo y el plano 3D se funden sin pasar por negro")
	if is_instance_valid(plano_salvacion):
		var pecho_arriba: float=(-plano_salvacion.figura.global_basis.z).dot(Vector3.UP)
		var pelvis: Vector3=plano_salvacion.posicion_hueso("Pelvis")
		var manos_caidas: bool=plano_salvacion.posicion_hueso("ManoDerecho").y<plano_salvacion.posicion_hueso("BrazoDerecho").y-.2 and plano_salvacion.posicion_hueso("ManoIzquierdo").y<plano_salvacion.posicion_hueso("BrazoIzquierdo").y-.2
		var piernas_caidas: bool=plano_salvacion.posicion_hueso("PieDerecho").y<pelvis.y-.2 and plano_salvacion.posicion_hueso("PieIzquierdo").y<pelvis.y-.2
		verificar(pecho_arriba>.95 and manos_caidas and piernas_caidas and not ciudad.jugador.modelo.visible,"Portavoz suspendido boca arriba, con manos y pies relajados")
		for lado: String in ["Derecho","Izquierdo"]:
			var hombro: Vector3=plano_salvacion.posicion_hueso("Brazo"+lado)
			var codo: Vector3=plano_salvacion.posicion_hueso("Antebrazo"+lado)
			var mano: Vector3=plano_salvacion.posicion_hueso("Mano"+lado)
			var dedo: Vector3=plano_salvacion.posicion_hueso("PuntaMano"+lado)
			var eje:=codo.direction_to(mano)
			var flexion:=rad_to_deg(hombro.direction_to(codo).angle_to(eje))
			var muneca:=rad_to_deg(eje.angle_to(mano.direction_to(dedo)))
			var costado: Vector3=plano_salvacion.figura.global_basis.x*(1.0 if lado=="Derecho" else -1.0)
			verificar(flexion>10 and flexion<37 and muneca<18 and (mano-hombro).dot(costado)>.12,
				"brazo %s cuelga por fuera · codo %.1f° · muñeca %.1f°"%[lado,flexion,muneca])
		verificar(is_instance_valid(plano_salvacion._halo) and plano_salvacion._halo.visible and float(plano_salvacion._material_del_halo.get_shader_parameter("intensidad"))>.5,"el plano crea un resplandor visible separado de la luz del pecho")
		var posicion_del_empalme: Vector3=plano_salvacion.figura.global_position
		await cuadros(4)
		verificar(plano_salvacion.figura.global_position.is_equal_approx(posicion_del_empalme),"el cuerpo sostiene la postura mientras la ilustración se desvanece")
	lector.avanzar_tiempo(lector.duracion_cierre*.16)
	await create_timer(.28).timeout
	verificar(lector.fase=="error" and ciudad.estado.origen.paso=="salvacion","fallar el guardado de la posada conserva la secuencia para reintentar")
	guardado.ruta=ruta_valida
	lector.avanzar_tiempo(.1)
	lector._avanzar()
	await create_timer(.12).timeout
	verificar(ciudad.estado.origen.paso=="posada" and ciudad.estado.origen.hitos.has_all(["derrota_marcado","salvacion_marca"]),"completar las viñetas despierta al Portavoz en la posada")
	verificar(ui.combate.motor.ronda==4 and ui.combate.motor.fase==MotorDeCombate.Fase.DERROTA,"resolución narrativa exacta tras las tres rondas")
	verificar(not ui.combate.visible and not ui.combate._reintentar.visible and not ui.combate._volver.visible,"derrota narrativa no pide reintento ni confirmación")
	verificar(ciudad.jugador.global_position.is_equal_approx(cueva.ajustes.despertar),"llegada a la habitación de la posada")
	var finales: Dictionary=ciudad.jugador.a_diccionario();originales.erase("posicion");finales.erase("posicion")
	verificar(finales==originales and root.get_node("Encargos").a_diccionario()==antes_encargos,"salvación conserva vida previa, clase, EXP, equipo y misiones")
	verificar(not ui.en_secuencia and not ciudad.conversando and not ciudad.combatiendo and not cueva.ocupado,"control e interfaz liberados al despertar")
	var archivo: Dictionary=guardado._leer(guardado.ruta)
	verificar(archivo.escenarios[ciudad.scene_file_path].ProgresoDelOrigen.paso=="posada" and not archivo.escenarios[ciudad.scene_file_path].ProgresoDelOrigen.hitos.has("huida"),"guardado escribe posada sin completar denuncia o huida")
	# Reanudar una salvación interrumpida evita repetir la pelea y revierte posición si falla escribir.
	ciudad.estado.origen.paso="salvacion";ciudad.estado.origen.hitos.erase("salvacion_marca");ciudad.jugador.teletransportar(Vector3(16,-129.95,9));cueva._recuperacion_intentada=true
	var antes_posicion: Vector3=ciudad.jugador.position;guardado.ruta="user://ausente/cueva.json"
	verificar(not cueva.confirmar_despertar() and ciudad.estado.origen.paso=="salvacion" and ciudad.jugador.position==antes_posicion,"fallo del despertar conserva fase y devuelve la posición anterior")
	guardado.ruta=ruta
	verificar(cueva.confirmar_despertar() and ciudad.estado.origen.paso=="posada","reintento del despertar sin repetir combate")
	ciudad.estado.origen.paso="salvacion";ciudad.estado.origen.hitos.erase("salvacion_marca");cueva._recuperacion_intentada=false
	await cuadros(12)
	verificar(is_instance_valid(cueva._lector_salvacion),"fase de salvación vuelve al cómic sin repetir el duelo")
	if is_instance_valid(cueva._lector_salvacion):leer_salvacion(cueva._lector_salvacion)
	await create_timer(.30).timeout
	verificar(ciudad.estado.origen.paso=="posada" and ciudad.jugador.modelo.visible and not is_instance_valid(cueva._plano_salvacion),"la salvación recuperada limpia el plano y devuelve al Portavoz")
	cueva._limpiar();current_scene=null;ciudad.queue_free();await cuadros()
	verificar(guardado.cargar() and guardado.escena_de_entrada()=="res://mundo/kharzun/kharzun.tscn","Continuar conserva el prólogo sin adelantar Salbruma")
	change_scene_to_packed(escena);await scene_changed;ciudad=current_scene;await cuadros()
	verificar(ciudad.estado.origen.paso=="posada" and ciudad.jugador.position.distance_to(ciudad.cueva.ajustes.despertar)<.1 and not ciudad.cueva.ocupado,"lectura real del archivo recupera posada sin repetir el encuentro")
	var recuperados: Dictionary=ciudad.jugador.a_diccionario();recuperados.erase("posicion")
	verificar(recuperados==originales,"inventario, identidad y EXP sobreviven a la recarga real")
	current_scene=null;ciudad.queue_free();await cuadros()
	verificar(not ui.en_secuencia,"cerrar la escena no deja bloqueos")
	print("SALVACION_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
