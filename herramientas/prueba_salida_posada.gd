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
func leer_salvacion(cueva: Node) -> void:
	var lector: Control=cueva._lector_salvacion
	if not is_instance_valid(lector):return
	lector.set_process(false)
	lector.avanzar_tiempo(.5)
	for i in lector.pagina.datos.paneles.size():lector._avanzar()
	lector.avanzar_tiempo(lector.duracion_cierre)
	await create_timer(.31).timeout
func correr() -> void:
	var guardado:=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://cueva.json";guardado.reiniciar_progreso();guardado.nombre_protagonista="Ensayo cueva";guardado.primera_vision_completada=true;Sonido.silencio=true
	var ui:=root.get_node("Interfaz");ui.establecer_en_menu_principal(false)
	var escena: PackedScene=load("res://herramientas/dobles/kharzun_cueva_acotado.tscn")
	verificar(escena!=null,"controlador y recinto compilados en alojamiento ligero")
	if escena==null:print("SALIDA_POSADA_FINAL controles=",controles," fallos=1");quit(1);return
	ciudad=escena.instantiate();root.add_child(ciudad);current_scene=ciudad;await cuadros()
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
	cueva.acceso._al_usar(ciudad.jugador)
	for i in 120:
		await create_timer(.02).timeout
		if not cueva.acceso._viajando:break
	verificar(ciudad.jugador.global_position.is_equal_approx(cueva.recinto.to_global(cueva.ajustes.llegada)),"entrada real E con fundido llega al vestíbulo")
	await create_timer(.25).timeout
	cueva.retorno._al_usar(ciudad.jugador)
	for i in 120:
		await create_timer(.02).timeout
		if not cueva.retorno._viajando:break
	verificar(ciudad.jugador.global_position.is_equal_approx(cueva.ajustes.retorno_ciudad),"retorno E devuelve a la calzada sin atravesar muros")
	ciudad.jugador.teletransportar(Vector3(16,-129.95,9))
	var originales: Dictionary=ciudad.jugador.a_diccionario().duplicate(true)
	verificar(guardado.guardar(),"checkpoint real antes del encuentro")
	var ruta: String=guardado.ruta;guardado.ruta="user://ausente/cueva.json"
	verificar(not ciudad.confirmar_accion("derrota_marcado") and ciudad.estado.origen.paso=="cueva","fallo de escritura no confirma la derrota")
	guardado.ruta=ruta
	verificar(cueva.abrir_encuentro(ciudad.jugador),"abre el encuentro en la interfaz habitual")
	verificar(not cueva.abrir_encuentro(ciudad.jugador),"doble interacción no crea otro encuentro")
	ui.combate._finalizar_encuentro(false,false)
	verificar(ciudad.estado.origen.paso=="cueva" and not ciudad.combatiendo,"cancelación externa no simula tres rondas ni salva al personaje")
	verificar(cueva.abrir_encuentro(ciudad.jugador),"encuentro interrumpido puede reanudarse sin premios")
	verificar(ui.combate.motor.has_method("resumen_narrativo") and not ui.combate._usando_legado and not ui.combate._permite_retirada,"motor compartido, perfil de tres rondas y sin retirada")
	cueva.ajustes.tiempo_resplandor=.02;cueva.ajustes.tiempo_plano_salvacion=.20;cueva.ajustes.tiempo_fundido=.02;ui.combate.pausa_de_resultado=.01;ui.combate.pausa_de_victoria=.01
	var antes_encargos: Dictionary=root.get_node("Encargos").a_diccionario().duplicate(true)
	# Acciones del motor real; la interfaz conserva su respuesta automática y su cierre.
	for i in 700:
		await create_timer(.01).timeout
		if ui.combate.visible and not ui.combate._ocupado and ui.combate.motor.fase==MotorDeCombate.Fase.JUGADOR:ui.combate._accion("guardia")
		if is_instance_valid(cueva._lector_salvacion):break
	await leer_salvacion(cueva)
	verificar(ciudad.estado.origen.paso=="posada" and ciudad.estado.origen.hitos.has_all(["derrota_marcado","salvacion_marca"]),"tres rondas, último golpe y cómic llevan a la posada")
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
	await leer_salvacion(cueva)
	verificar(ciudad.estado.origen.paso=="posada","la salvación recuperada completa el despertar")
	cueva._limpiar();current_scene=null;ciudad.queue_free();await cuadros()
	verificar(guardado.cargar() and guardado.escena_de_entrada()=="res://mundo/kharzun/kharzun.tscn","Continuar conserva el prólogo sin adelantar Salbruma")
	change_scene_to_packed(escena);await scene_changed;ciudad=current_scene;await cuadros()
	verificar(ciudad.estado.origen.paso=="posada" and ciudad.jugador.position.distance_to(ciudad.cueva.ajustes.despertar)<.1 and not ciudad.cueva.ocupado,"lectura real del archivo recupera posada sin repetir el encuentro")
	var recuperados: Dictionary=ciudad.jugador.a_diccionario();recuperados.erase("posicion")
	verificar(recuperados==originales,"inventario, identidad y EXP sobreviven a la recarga real")
	var servicio: Node=load("res://mundo/kharzun/salida_de_prueba.gd").new();servicio.ciudad=ciudad;ciudad.add_child(servicio);ciudad.salida_de_prueba=servicio
	ciudad._crear_viaje(Vector3(0,-50,4.5),ciudad.ajustes.salida_habitacion,"Salir de la habitación")
	var puerta: Node3D=ciudad.get_node("Salir de la habitación")
	verificar(servicio.disponible() and puerta._zona.accion.contains("Salbruma"),"salida disponible y visible en la puerta tras el despertar")
	var carga: RefCounted=load("res://herramientas/prueba_salida_provisional_kharzun.gd").CargaAcotada.new();carga.escena=load("res://herramientas/dobles/destino_salida_acotado.tscn")
	servicio.crear_preparacion=func(_destino: String)->RefCounted:return carga
	var paso_guardado: Dictionary=ciudad.estado.a_diccionario().duplicate(true)
	var datos_previos: Dictionary=guardado._datos.duplicate(true)
	ciudad.estado.origen.hitos.erase("salvacion_marca")
	verificar(not servicio.disponible() and not guardado.guardar_salida_provisional_del_origen(ciudad.jugador.a_diccionario()),"no basta declarar posada sin haber registrado la salvación")
	ciudad.estado.desde_diccionario(paso_guardado)
	ciudad.estado.origen.paso="salvacion"
	verificar(not servicio.disponible(),"salvación aún en curso no habilita el puente")
	ciudad.estado.desde_diccionario(paso_guardado)
	await abrir_puerta(puerta,ciudad.jugador)
	verificar(ui.dialogo._opciones.get_child_count()==3 and ui.dialogo._opciones.get_child(0).text=="Continuar a Salbruma (prueba)","puerta ofrece prueba, salida a Kharzun y quedarse")
	verificar(ui.dialogo._texto.text.contains("salvación queda registrada") and ui.dialogo._texto.text.contains("huida siguen pendientes"),"aviso diferencia la salvación real de la huida pendiente")
	ui.dialogo._opciones.get_child(2).pressed.emit();await cuadros(12)
	verificar(current_scene==ciudad and guardado._datos==datos_previos and not servicio.ocupado and not ui.en_secuencia,"quedarse no toca progreso ni deja bloqueo")
	await abrir_puerta(puerta,ciudad.jugador);ui.dialogo._opciones.get_child(1).pressed.emit()
	for i in 180:
		await create_timer(.01).timeout
		if ciudad.jugador.position.distance_to(ciudad.ajustes.salida_habitacion)<.1 and not puerta._viajando:break
	verificar(ciudad.jugador.position.distance_to(ciudad.ajustes.salida_habitacion)<.1 and guardado.origen_kharzun,"salir a Kharzun conserva el viaje original de la puerta")
	ciudad.jugador.teletransportar(ciudad.cueva.ajustes.despertar);guardado.guardar();datos_previos=guardado._datos.duplicate(true)
	carga.falla=true;await abrir_puerta(puerta,ciudad.jugador);ui.dialogo._opciones.get_child(0).pressed.emit();await esperar_traslado(servicio)
	verificar(current_scene==ciudad and guardado._datos==datos_previos and not servicio.ocupado and not ui.en_secuencia,"fallo de carga desde posada permite reintentar sin perder datos")
	carga.falla=false
	var ruta_salida: String=guardado.ruta;guardado.ruta="user://ausente/posada.json"
	await abrir_puerta(puerta,ciudad.jugador);ui.dialogo._opciones.get_child(0).pressed.emit();await esperar_traslado(servicio)
	verificar(current_scene==ciudad and guardado._datos==datos_previos and guardado.origen_kharzun and ciudad.estado.a_diccionario()==paso_guardado,"fallo de escritura conserva el despertar y destino original")
	guardado.ruta=ruta_salida
	await abrir_puerta(puerta,ciudad.jugador);ui.dialogo._opciones.get_child(0).pressed.emit();await esperar_traslado(servicio)
	verificar(current_scene!=ciudad and current_scene.scene_file_path=="res://mundo/salbruma/salbruma.tscn","puerta de posada abre Salbruma al confirmar")
	var almacenado: Dictionary=guardado._leer(guardado.ruta)
	var origen_conservado: Dictionary=almacenado.escenarios["res://mundo/kharzun/kharzun.tscn"].ProgresoDelOrigen
	verificar(JSON.parse_string(JSON.stringify(origen_conservado))==JSON.parse_string(JSON.stringify(paso_guardado)) and origen_conservado.paso=="posada" and not origen_conservado.hitos.has("huida") and not origen_conservado.hitos.has("completado"),"archivo conserva todo el prólogo hasta posada, sin completar la huida")
	var recibido: Dictionary=current_scene.get_node("Jugador").recibidos
	verificar(JSON.parse_string(JSON.stringify(recibido))==JSON.parse_string(JSON.stringify(originales)),"llegada conserva identidad, vida, nivel, EXP, estilo, inventario y equipo")
	verificar(current_scene.get_node("Jugador").position.is_equal_approx(Vector3(-35,.05,33)),"llegada a Bajíos usa su punto normal y no las coordenadas de la posada")
	verificar(not guardado.origen_kharzun and guardado.escena_de_entrada()=="res://mundo/salbruma/salbruma.tscn","destino de Continuar apunta a Salbruma")
	verificar(not ui.en_secuencia and not ui.has_node("EsperaSalidaDePrueba"),"salida deja libre la interfaz")
	ciudad=current_scene
	current_scene=null;ciudad.queue_free();await cuadros()
	verificar(guardado.cargar() and guardado.escena_de_entrada()=="res://mundo/salbruma/salbruma.tscn","carga desde el menú recupera el archivo y el destino sin abrir el mundo")
	verificar(not ui.en_secuencia,"cerrar la escena no deja bloqueos")
	print("SALIDA_POSADA_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)

func abrir_puerta(puerta: Node3D,actor: Node3D) -> void:
	await create_timer(.3).timeout;puerta._al_usar(actor);await cuadros(8)
	root.get_node("Interfaz").dialogo._terminar_de_escribir();await cuadros(2)
func esperar_traslado(servicio: Node) -> void:
	for i in 220:
		await create_timer(.01).timeout
		if not is_instance_valid(servicio) or not servicio.ocupado:break
	await cuadros(8)
