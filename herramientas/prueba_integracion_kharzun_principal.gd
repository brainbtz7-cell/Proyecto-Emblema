extends SceneTree
## Entrada real sin sustituir la precarga. La partida heredada se lee solo desde una copia temporal.
var controles:=0
var fallos:=0
var ui: Node
var guardado: Node
func _initialize() -> void:correr.call_deferred()
func cuadros(n:=5) -> void:
	for i in n:await physics_frame
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("INTEGRACION_KHARZUN: ",texto," = ",ok)
func esperar(condicion: Callable,segundos:=90.0) -> bool:
	var limite:=Time.get_ticks_msec()+roundi(segundos*1000)
	while not condicion.call():
		if Time.get_ticks_msec()>limite:return false
		await process_frame
	return true
func elegir(control: OptionButton,texto: String) -> bool:
	for i in control.item_count:
		if control.get_item_text(i).contains(texto):control.select(i);control.item_selected.emit(i);return true
	return false
func terminar_comic(vision: Control) -> void:
	vision.set_process(false);vision.fondo.set_process(false);vision.avanzar_tiempo(vision.ajustes.silencio_inicial)
	for i in 6:vision.avanzar_tiempo(2);vision._avanzar()
	vision.avanzar_tiempo(vision.ajustes.cambio_de_pagina)
	for i in 5:vision.avanzar_tiempo(2);vision._avanzar()
	vision.avanzar_tiempo(vision.ajustes.fundido_final)
func interactuar() -> void:
	var e:=InputEventAction.new();e.action=&"interactuar";e.pressed=true;root.push_input(e);await cuadros(2)
	e=InputEventAction.new();e.action=&"interactuar";root.push_input(e)
func cerrar_actual() -> void:
	var escena:=current_scene;current_scene=null
	if is_instance_valid(escena):escena.queue_free()
	await cuadros(10)
func finalizar() -> void:
	await cerrar_actual();load("res://interfaz/menu/niebla_de_opcion.gd")._texturas.clear()
	print("INTEGRACION_KHARZUN_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
func correr() -> void:
	Engine.max_fps=120;Sonido.silencio=true
	ui=root.get_node("Interfaz");guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://integracion_kharzun.json";guardado.reiniciar_progreso()
	var menu: Control=load("res://interfaz/menu_principal.tscn").instantiate();root.add_child(menu);current_scene=menu
	menu.duracion_salida_menu=.01;menu.duracion_salida_entorno=.01;menu.pausa_en_negro=.01
	await menu._abrir_menu();menu._pedir_partida_nueva();await cuadros()
	var opciones: bool=elegir(menu._seleccion.clases,"Explorador") and elegir(menu._seleccion.subclases,"Domador")
	verificar(opciones,"selección real de clase y subclase disponible")
	if not opciones:await finalizar();return
	menu._seleccion.aceptar.pressed.emit();await cuadros();menu._identidad.campo.text="Prueba Kharzun";menu._identidad.aceptar.pressed.emit()
	if not await esperar(func()->bool:return is_instance_valid(menu) and menu._vision!=null,30):verificar(false,"inicio de la visión");await finalizar();return
	verificar(guardado.origen_kharzun and guardado.escena_de_entrada()=="res://mundo/kharzun/kharzun.tscn","nueva partida elige Kharzun sin alterar el acceso")
	verificar(menu._preparacion.ruta==guardado.escena_de_entrada(),"precarga real dirigida al prólogo, sin doble ni destino de prueba")
	verificar(menu._vision.pagina._texturas[0]!=null,"ilustración de la visión disponible sin importación global")
	terminar_comic(menu._vision)
	if not await esperar(func()->bool:return is_instance_valid(current_scene) and current_scene.scene_file_path=="res://mundo/kharzun/kharzun.tscn"):verificar(false,"llegada a Kharzun");await finalizar();return
	var ciudad: Node3D=current_scene;var jugador: CharacterBody3D=ciudad.jugador;await cuadros(25)
	verificar(ciudad.preparados and ciudad.en_habitacion(jugador.global_position) and jugador.is_on_floor(),"visión desemboca en habitación jugable con apoyo físico")
	verificar(guardado.primera_vision_completada and guardado.nombre_protagonista=="Prueba Kharzun","identidad y cierre de visión persistidos")
	verificar(guardado.clase_inicial=="Explorador" and guardado.subclase_inicial=="domador" and jugador.nivel_de_prueba==1,"Domador seleccionado entra en nivel uno")
	var datos: Dictionary=ui.combate.reglas.leer();jugador.configurar_duelo(datos)
	verificar(datos.player.level==1 and datos.player.abilities.all(func(h: Dictionary)->bool:return h.id!="marca_rastreo"),"combate real de N1 no equipa Rastreo")
	verificar(jugador.modelo.nado_horizontal and ui.brujula.proveedor_local.is_valid() and ciudad.datos_minimapa().objetivo.nombre=="Salida","nado corregido y guía local conectados")
	verificar(ciudad.interior.has_node("PuertaSalida") and ciudad.ambiente_sumergido.has_node("PecesPequenos") and ciudad.ambiente_sumergido.has_node("SuperficieDelAgua"),"puerta, peces y superficie incluidos en la escena principal")
	verificar(not ciudad.duelos[2].visible and ciudad.ajustes.aspirante_1.nivel==1 and ciudad.ajustes.aspirante_2.nivel==1 and ciudad.ajustes.veterano.nivel==1,"rivales N1 y veterano condicionado")
	jugador.teletransportar(Vector3(0,-49.95,4.4));await cuadros(15);await interactuar()
	var salio:=await esperar(func()->bool:return not ciudad.en_habitacion(jugador.global_position) and not ui.en_travesia,10)
	verificar(salio and jugador.global_position.distance_to(ciudad.ajustes.salida_habitacion)<.4,"E permite salir de la habitación a las calles de Kharzun")
	verificar(ciudad.confirmar_accion("encargo_forja"),"hito del prólogo se confirma mediante guardado real")
	var origen_guardado: Dictionary=ciudad.estado.a_diccionario().duplicate(true);var posicion:=jugador.global_position
	var id_anterior:=ciudad.get_instance_id()
	verificar(guardado.cargar(),"solicitud de Continuar recupera la partida del prólogo")
	if not await esperar(func()->bool:return is_instance_valid(current_scene) and current_scene.get_instance_id()!=id_anterior):verificar(false,"recarga del prólogo");await finalizar();return
	ciudad=current_scene;jugador=ciudad.jugador;await cuadros(25)
	verificar(ciudad.scene_file_path=="res://mundo/kharzun/kharzun.tscn" and ciudad.estado.a_diccionario()==origen_guardado,"Continuar conserva escenario e hitos sin repetir la visión")
	verificar(jugador.global_position.distance_to(posicion)<.4 and jugador.nivel_de_prueba==1 and guardado.nombre_protagonista=="Prueba Kharzun","Continuar conserva posición, identidad y nivel")
	await cerrar_actual();ciudad=null;jugador=null
	menu=load("res://interfaz/menu_principal.tscn").instantiate();root.add_child(menu);current_scene=menu;await cuadros()
	var heredada:=OS.get_environment("EMBLEMA_PARTIDA_HEREDADA")
	var anterior: Dictionary
	if not heredada.is_empty() and FileAccess.file_exists(heredada):anterior=JSON.parse_string(FileAccess.get_file_as_string(heredada))
	else:anterior={"version":1,"fecha":"prueba heredada","escenarios":{},"sistemas":{"encargos":{},"fauna_anomala":{}}}
	anterior=JSON.parse_string(JSON.stringify(anterior))
	guardado.ruta="user://partida_heredada_copiada.json";var archivo:=FileAccess.open(guardado.ruta,FileAccess.WRITE);archivo.store_string(JSON.stringify(anterior));archivo.close()
	verificar(guardado.cargar(),"partida anterior se puede leer desde una copia temporal")
	var origen_previo: bool=bool(anterior.get("inicio",{}).get("origen_kharzun",false))
	verificar(guardado.origen_kharzun==origen_previo and guardado.escena_de_entrada()==("res://mundo/kharzun/kharzun.tscn" if origen_previo else "res://mundo/salbruma/salbruma.tscn"),"partidas anteriores mantienen su recorrido, sin forzar el prólogo")
	verificar(guardado._datos==anterior,"lectura conserva el contenido completo de la partida anterior")
	await finalizar()
