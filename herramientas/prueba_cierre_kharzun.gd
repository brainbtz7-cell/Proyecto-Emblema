extends SceneTree
var controles:=0
var fallos:=0
var ciudad: Node3D
var guardado: Node
var ui: Node
var escena: PackedScene
func _initialize() -> void:correr.call_deferred()
func cuadros(n:=8) -> void:
	for i in n:await process_frame
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("CIERRE: ",texto," = ",ok)
func completar_dialogo(cierre: Node) -> void:
	for i in 60:
		await cuadros(2)
		if ui.dialogo.abierto:ui.dialogo._terminar_de_escribir();ui.dialogo._seguir_dialogo()
		if not cierre.ocupado or is_instance_valid(cierre.lector):break
	await cuadros(5)
func avanzar(lector: Control) -> void:
	lector.avanzar_tiempo(3);lector._avanzar();await cuadros(3)
func esperar_viaje(cierre: Node) -> void:
	for i in 100:
		await create_timer(.01).timeout
		if not is_instance_valid(cierre) or (is_instance_valid(cierre.lector) and cierre.lector.fase=="error_traslado"):break
	await cuadros(5)
func correr() -> void:
	guardado=root.get_node("Guardado");ui=root.get_node("Interfaz");Sonido.silencio=true;guardado.automatico=false;guardado.ruta="user://cierre_kharzun.json";guardado.reiniciar_progreso();guardado.nombre_protagonista="Emilio";guardado.primera_vision_completada=true
	ui.establecer_en_menu_principal(false);escena=load("res://herramientas/dobles/kharzun_cierre_acotado.tscn")
	ciudad=escena.instantiate();root.add_child(ciudad);current_scene=ciudad;await cuadros(12)
	var c: Node=ciudad.continuacion
	c.automatico=true;await create_timer(.4).timeout
	verificar(c.ocupado and ui.dialogo.abierto,"el Veterano inicia la intro al despertar, sin un botón extra");c.automatico=false
	verificar(c.activa() and c.requiere_intervencion() and not ciudad.salida_de_prueba.disponible(),"continuación activa e intro disponible, sin salida temporal")
	verificar(ciudad.duelos[2].visible and ciudad.duelos[2].position==ciudad.ajustes_cierre.posicion_veterano,"mismo Veterano del coliseo junto al lecho")
	verificar(ciudad.duelos[2].titulo=="Veterano de Guerra","identidad del Veterano coherente")
	verificar(not guardado.guardar_fin_del_origen(ciudad.jugador.a_diccionario()),"no permite terminar el origen antes de la secuencia")
	await create_timer(.3).timeout;c.comenzar();await cuadros();verificar(ui.dialogo.abierto and ui.dialogo._texto.text.contains("Emilio"),"intro empieza con el nombre elegido")
	ui.dialogo._terminar_de_escribir();ui.dialogo._seguir_dialogo();await cuadros(6)
	verificar(c.linea==1 and guardado._leer(guardado.ruta).escenarios[ciudad.scene_file_path].RelatoFinalDelOrigen.linea==1,"primera línea confirmada en archivo real")
	# Salir y reconstruir con el mismo guardado, sin forzar una carga del mundo completo.
	current_scene=null;ciudad.queue_free();await cuadros();verificar(guardado.cargar(),"archivo parcial de intro recuperable")
	change_scene_to_packed(escena);await scene_changed;ciudad=current_scene;await cuadros(12);c=ciudad.continuacion
	await create_timer(.3).timeout;c.comenzar();await cuadros();verificar(ui.dialogo._texto.text=="Sí… Solo estaba soñando.","intro reanuda en la segunda línea, sin repetir la primera")
	await completar_dialogo(c)
	verificar(ciudad.estado.origen.hitos.has("veterano_intro") and not c.ocupado and not ciudad.duelos[2].visible,"intro se confirma y el Veterano abandona la habitación")
	verificar(ciudad.estado.origen.paso=="armamento" and not ciudad.estado.origen.hitos.has("encargo_forja"),"intro no entrega materiales ni salta la forja")
	for accion: String in ["encargo_forja","duelo_0","duelo_1"]:ciudad.estado.aplicar(accion)
	ciudad.estado.cambiado.emit();verificar(ciudad.duelos[2].visible and ciudad.duelos[2].position==Vector3(64,0,18),"el mismo Veterano aparece después en el coliseo")
	for accion: String in ["forjar","coliseo","segunda_vision","marca_reconocida","encargo_antico","derrota_marcado","salvacion_marca"]:ciudad.estado.aplicar(accion)
	ciudad.estado.cambiado.emit();ciudad.jugador.teletransportar(ciudad.ajustes_cueva.despertar);await cuadros()
	verificar(ciudad.duelos[2].visible and c.requiere_intervencion() and not ciudad.estado.permite_salida_provisional(),"al despertar el Veterano reemplaza al puente de pruebas")
	var personaje: Dictionary=ciudad.jugador.a_diccionario().duplicate(true);personaje.erase("posicion")
	await create_timer(.3).timeout;c.comenzar();await completar_dialogo(c)
	verificar(ciudad.estado.origen.hitos.has("veterano_aviso") and is_instance_valid(c.lector),"advertencia aprobada da paso a las viñetas")
	var l: Control=c.lector;l.set_process(false);l.tiempo=0
	verificar(l.pagina.mostradas==0,"primera viñeta no aparece inmediatamente")
	l.avanzar_tiempo(.9);verificar(l.pagina.mostradas==0,"se respeta la espera inicial de un segundo")
	l.avanzar_tiempo(.2);verificar(l.pagina.mostradas==1 and c.mostradas==1,"primera viñeta guardada y revelada")
	verificar(l.pagina.opacidad_borde()==0 and l.pagina.datos.dialogos[0].texto=="Su presencia pone en peligro a Kharzun.","denuncia genérica, sin bordes anticipados")
	l.avanzar_tiempo(3);l._unhandled_input(pausa());var antes: float=l.tiempo;l.avanzar_tiempo(3);verificar(l.pausada and l.tiempo==antes,"Escape pausa la secuencia, no la omite");l._unhandled_input(pausa())
	var ruta: String=guardado.ruta;guardado.ruta="user://ausente/cierre.json";await avanzar(l)
	verificar(l.fase=="error_guardado" and c.mostradas==1 and l.pagina.mostradas==1,"fallo al guardar no revela ni pierde una viñeta")
	guardado.ruta=ruta;await avanzar(l);verificar(c.mostradas==2 and l.pagina.mostradas==2,"reintento revela solo la viñeta pendiente")
	await avanzar(l);await avanzar(l);l.avanzar_tiempo(2);l.avanzar_tiempo(.6)
	verificar(l.pagina.todas_aparecieron() and l.pagina.opacidad_borde()>0,"bordes aparecen después de las cuatro partes")
	var carga: RefCounted=load("res://herramientas/prueba_salida_provisional_kharzun.gd").CargaAcotada.new()
	carga.escena=load("res://herramientas/dobles/destino_salida_acotado.tscn")
	c.crear_preparacion=func(_d: String)->RefCounted:return carga
	await avanzar(l);l.avanzar_tiempo(2)
	verificar(is_instance_valid(c._traslado) and c._traslado._preparacion==carga and not c._traslado.ocupado,"la lectura de la huida adelanta solo la carga")
	verificar(ciudad.estado.origen.paso=="huida" and ciudad.estado.origen.hitos.has("denuncia_antico") and c.pagina_actual==1,"lectura de la denuncia confirma el comienzo de la huida")
	# Otro cierre/reanudación conserva la segunda página, sin volver a la denuncia.
	current_scene=null;ciudad.queue_free();await cuadros();verificar(guardado.cargar(),"checkpoint de huida recuperable")
	change_scene_to_packed(escena);await scene_changed;ciudad=current_scene;await cuadros(12);c=ciudad.continuacion
	carga.falla=true
	c.crear_preparacion=func(_d: String)->RefCounted:return carga
	await create_timer(.3).timeout;c.comenzar();await cuadros();l=c.lector;l.set_process(false);l.tiempo=0
	verificar(l.indice_pagina==1 and l.pagina.tipo=="huida" and not ui.dialogo.abierto,"reanudar no repite la intro, advertencia ni denuncia")
	verificar(not guardado.guardar_fin_del_origen(ciudad.jugador.a_diccionario()) and ciudad.estado.origen.paso=="huida","no se puede cerrar el origen sin terminar de leer la huida")
	l.avanzar_tiempo(2)
	for i in 3:await avanzar(l)
	await avanzar(l);l.avanzar_tiempo(2);await esperar_viaje(c)
	verificar(l.fase=="error_traslado" and ciudad.estado.origen.paso=="huida" and guardado.origen_kharzun,"fallo de carga conserva la huida pendiente y permite reintentar")
	var antes_destino: Dictionary=guardado._datos.duplicate(true)
	guardado._datos.escenarios["res://mundo/salbruma/salbruma.tscn"]={"Jugador":{"nivel":7}}
	var protegidos: Dictionary=guardado._datos.duplicate(true);carga.falla=false
	await avanzar(l);l.avanzar_tiempo(2);await esperar_viaje(c)
	verificar(l.fase=="error_traslado" and guardado._datos==protegidos and ciudad.estado.origen.paso=="huida","no sobrescribe una partida existente en Salbruma")
	guardado._datos=antes_destino
	carga.falla=false;guardado.ruta="user://ausente/cierre.json";await avanzar(l);l.avanzar_tiempo(2);await esperar_viaje(c)
	verificar(l.fase=="error_traslado" and ciudad.estado.origen.paso=="huida" and not c.finalizado and guardado.origen_kharzun,"fallo de escritura revierte el cierre y destino de llegada")
	guardado.ruta=ruta;await avanzar(l);l.avanzar_tiempo(2);await esperar_viaje(c)
	verificar(current_scene!=ciudad and current_scene.scene_file_path=="res://mundo/salbruma/salbruma.tscn","final enlaza automáticamente con Salbruma")
	var archivo: Dictionary=guardado._leer(guardado.ruta);var origen: Dictionary=archivo.escenarios["res://mundo/kharzun/kharzun.tscn"].ProgresoDelOrigen
	verificar(origen.paso=="completado" and origen.hitos.has_all(["veterano_intro","veterano_aviso","denuncia_antico","huida_kharzun"]),"cierre completo escrito junto con el traslado")
	var recibidos: Dictionary=current_scene.get_node("Jugador").recibidos.duplicate(true)
	verificar(recibidos.nivel==2 and recibidos.progreso.nivel==2,"cierre llega a Salbruma en nivel 2")
	for clave: String in ["nivel","progreso"]:recibidos.erase(clave);personaje.erase(clave)
	verificar(JSON.parse_string(JSON.stringify(recibidos))==JSON.parse_string(JSON.stringify(personaje)),"clase, vida y equipo conservados al subir de nivel")
	verificar(current_scene.get_node("Jugador").position==Vector3(-35,.05,33) and not guardado.origen_kharzun,"Bajíos usa su llegada normal y Continuar apunta a Salbruma")
	verificar(not ui.en_secuencia and not ui.has_node("EsperaSalidaDePrueba"),"cierre libera controles y pantalla de carga")
	var destino:=current_scene;current_scene=null;destino.queue_free();await cuadros()
	verificar(guardado.cargar() and guardado.escena_de_entrada()=="res://mundo/salbruma/salbruma.tscn","carga desde el menú conserva el destino final")
	print("CIERRE_KHARZUN_FINAL controles=",controles," fallos=",fallos);quit(fallos)
func pausa() -> InputEventAction:
	var e:=InputEventAction.new();e.action=&"ui_cancel";e.pressed=true;return e
