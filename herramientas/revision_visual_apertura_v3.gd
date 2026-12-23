extends SceneTree
## Revisión gráfica autorizada: menú real, once viñetas y recorrido físico de habitación/forja.
var controles:=0
var fallos:=0
var capturas: Array[String]=[]
var observaciones: Array[Dictionary]=[]
var salida:="res://arte_fuente/revision_apertura_llamado_v3"
var vision_actual: Control
var reloj_asistido := false
var ui: Node
var ciudad: Node3D
var jugador: CharacterBody3D
func _initialize() -> void:correr.call_deferred()
func cuadros(n: int) -> void:
	for i in n:await process_frame
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("APERTURA_VISUAL: ",texto," = ",ok)
func esperar(condicion: Callable,segundos:=25.0) -> bool:
	var inicio:=Time.get_ticks_msec()
	while not condicion.call():
		if is_instance_valid(vision_actual) and not root.has_focus():
			reloj_asistido=true;vision_actual.avanzar_tiempo(minf(.1,root.get_process_delta_time()))
		if (Time.get_ticks_msec()-inicio)/1000.0>segundos:return false
		await process_frame
	return true
func foto(nombre: String) -> Image:
	await cuadros(3);await RenderingServer.frame_post_draw
	var imagen:=root.get_texture().get_image();verificar(imagen.save_png(salida.path_join(nombre+".png"))==OK,"captura "+nombre);capturas.append(nombre+".png");return imagen
func clic(control: Control) -> void:
	var p:=control.get_global_rect().get_center();var evento:=InputEventMouseButton.new();evento.position=p;evento.button_index=MOUSE_BUTTON_LEFT;evento.pressed=true;root.push_input(evento,true)
	await cuadros(1);evento=InputEventMouseButton.new();evento.position=p;evento.button_index=MOUSE_BUTTON_LEFT;root.push_input(evento,true);await cuadros(2)
func aceptar() -> void:
	var e:=InputEventAction.new();e.action=&"ui_accept";e.pressed=true;root.push_input(e);await cuadros(1);e=InputEventAction.new();e.action=&"ui_accept";root.push_input(e);await cuadros(2)
func interactuar() -> void:
	var e:=InputEventAction.new();e.action=&"interactuar";e.pressed=true;root.push_input(e);await cuadros(1);e=InputEventAction.new();e.action=&"interactuar";root.push_input(e);await cuadros(2)
func claridad(imagen: Image,indice: int) -> float:
	var total:=0.0;var n:=0
	for y in range(25,260,10):
		for x in range(30,770,20):
			var p:=Vector2((indice%2)*800+x,floori(indice/2.0)*1400.0/3+y)
			var c:=imagen.get_pixel(clampi(int(p.x/1600*imagen.get_width()),0,imagen.get_width()-1),clampi(int(p.y/1400*imagen.get_height()),0,imagen.get_height()-1));total+=c.r*.2126+c.g*.7152+c.b*.0722;n+=1
	return total/maxi(1,n)
func caminar(destino: Vector3,etiqueta: String) -> bool:
	var inicio:=Time.get_ticks_msec();var logrado:=false
	while Time.get_ticks_msec()-inicio<20000:
		var diferencia:=destino-jugador.global_position;diferencia.y=0
		if diferencia.length()<.23:logrado=true;break
		var direccion:=diferencia.normalized().rotated(Vector3.UP,-jugador.camara.rotation.y)
		Input.action_press("mover_derecha",maxf(0,direccion.x));Input.action_press("mover_izquierda",maxf(0,-direccion.x));Input.action_press("mover_atras",maxf(0,direccion.z));Input.action_press("mover_adelante",maxf(0,-direccion.z))
		await physics_frame
	for a in ["mover_derecha","mover_izquierda","mover_atras","mover_adelante"]:Input.action_release(a)
	await cuadros(8);verificar(logrado,"marcha física: "+etiqueta);return logrado
func comprobar_camara(etiqueta: String) -> void:
	var lente: Camera3D=jugador.camara.get_node("Brazo/Lente");var local: Vector3=lente.global_position-ciudad.habitacion.global_position
	var objetivo: Vector2=lente.unproject_position(jugador.global_position+Vector3.UP*1.2)
	verificar(absf(local.x)<6.8 and absf(local.z)<5.8 and local.y<6.9 and local.y>.1,"lente dentro de los muros: "+etiqueta)
	verificar(jugador.camara.brazo.get_hit_length()>3.0 and not lente.is_position_behind(jugador.global_position+Vector3.UP) and root.get_visible_rect().has_point(objetivo),"personaje legible sin primer plano forzado: "+etiqueta)
	observaciones.append({"camara":etiqueta,"posicion":str(local),"brazo":jugador.camara.brazo.get_hit_length()})
func finalizar() -> void:
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	var f:=FileAccess.open(salida.path_join("resultado.json"),FileAccess.WRITE);f.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"capturas":capturas,"observaciones":observaciones,"revision_grafica":true,"reloj_asistido_por_perdida_de_foco":reloj_asistido,"ritmo_de_prueba_acelerado":"--revision-rapida" in OS.get_cmdline_user_args()},"\t"));f.close()
	var escena:=current_scene;current_scene=null;ciudad=null;jugador=null
	if is_instance_valid(escena):escena.queue_free()
	await cuadros(10)
	load("res://interfaz/menu/niebla_de_opcion.gd")._texturas.clear()
	print("APERTURA_VISUAL_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
func correr() -> void:
	DirAccess.make_dir_recursive_absolute(salida);Engine.max_fps=60
	root.mode=Window.MODE_WINDOWED;root.position=Vector2i(40,40);root.size=Vector2i(1280,720);root.content_scale_size=Vector2i.ZERO;root.title="Emblema · revisión autorizada de apertura";root.show();root.grab_focus()
	Sonido.silencio=true;ui=root.get_node("Interfaz")
	var guardado:=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://apertura_visual.json";guardado.reiniciar_progreso()
	var menu: Control=load("res://interfaz/menu_principal.tscn").instantiate();root.add_child(menu);current_scene=menu
	menu._preparacion=load("res://interfaz/menu/preparacion_de_escena.gd").new("res://mundo/kharzun/kharzun.tscn")
	var precarga: RefCounted=menu._preparacion
	menu.fabrica_de_preparacion=func(_destino: String) -> RefCounted:return precarga
	await cuadros(20);await clic(menu._comenzar)
	if not await esperar(func() -> bool:return menu._acciones.is_visible_in_tree()):verificar(false,"menú inicial visible");finalizar();return
	await clic(menu._nueva);await cuadros(12)
	menu._seleccion.clases.select(0);menu._seleccion.clases.item_selected.emit(0);menu._seleccion.subclases.select(0);menu._seleccion.subclases.item_selected.emit(0);await cuadros(24);await foto("01_clase_y_estilo")
	await clic(menu._seleccion.aceptar);await cuadros(15);menu._identidad.campo.text="Émil";await foto("02_nombre_sobre_la_cueva")
	verificar(menu._identidad.visible and menu.get_node("Fondo").visible,"nombre elegido antes del sueño sobre el mismo fondo")
	await clic(menu._identidad.aceptar)
	if not await esperar(func() -> bool:return menu._vision!=null):verificar(false,"apertura del sueño tras los fundidos");finalizar();return
	var vision: Control=menu._vision;vision_actual=vision
	if "--revision-rapida" in OS.get_cmdline_user_args():
		vision.ajustes=vision.ajustes.duplicate();vision.ajustes.silencio_inicial=.1;vision.ajustes.revelacion=.1;vision.ajustes.pausa_de_lectura=.05;vision.ajustes.fundido_final=.3;vision.ajustes.cambio_de_pagina=.1;vision.pagina.duracion_aparicion=.03
	await foto("03_negro_antes_del_llamado")
	if not await esperar(func() -> bool:return vision.pagina.mostradas==1 and not vision.avanzar.disabled):verificar(false,"primer llamado disponible");finalizar();return
	for i in 6:
		if i>0:
			if i%2==0:await aceptar()
			else:await clic(vision.avanzar)
			if not await esperar(func() -> bool:return vision.pagina.mostradas==i+1 and not vision.avanzar.disabled):verificar(false,"lectura del panel "+str(i+1));finalizar();return
		await foto("%02d_llamado_%d"%[4+i,i+1])
	var imagen:=await foto("10_primera_pagina_completa")
	var uno:=claridad(imagen,0);var dos:=claridad(imagen,2);var tres:=claridad(imagen,4)
	verificar(uno>0 and dos>uno*1.2 and tres>dos*1.1,"luz creciente comprobada en píxeles de la cueva")
	for i in [1,3,5]:verificar(claridad(imagen,i)<.00001,"negro puro comprobado en respuesta "+str(i+1))
	observaciones.append({"luz_llamados":[uno,dos,tres]})
	await aceptar()
	if not await esperar(func() -> bool:return vision.pagina.tipo=="despertar" and not vision.avanzar.disabled):verificar(false,"cambio a la página de despertar");finalizar();return
	for i in 5:
		if i>0:await aceptar();await esperar(func() -> bool:return vision.pagina.mostradas==i+1 and not vision.avanzar.disabled)
		if i in [1,2,3,4]:await foto("%02d_despertar_%d"%[11+i,i+7])
	verificar(not vision._despachada and not guardado.primera_vision_completada,"página once espera interacción final")
	await aceptar()
	if not await esperar(func() -> bool:return is_instance_valid(current_scene) and current_scene.has_node("HabitacionDelProtagonista"),25):verificar(false,"entrada a la habitación");finalizar();return
	ciudad=current_scene;jugador=ciudad.jugador;await cuadros(60)
	verificar(guardado.primera_vision_completada and ciudad.en_habitacion(jugador.global_position) and jugador.is_on_floor(),"el sueño termina en la habitación con apoyo físico")
	comprobar_camara("despertar");await foto("17_habitacion_camara_inicial")
	var casos: Array=[Vector3(-5.6,-49.95,-4.6),Vector3(5.6,-49.95,-4.6),Vector3(5.6,-49.95,4.4)]
	for i in casos.size():
		jugador.teletransportar(casos[i]);jugador.camara.rotation.y=deg_to_rad([-90.0,90.0,180.0][i]);jugador.camara.centrar();await cuadros(85);comprobar_camara("borde "+str(i+1));await foto("%02d_habitacion_borde_%d"%[18+i,i+1])
	jugador.teletransportar(ciudad.ajustes.aparicion_habitacion);jugador.camara.rotation.y=0;jugador.camara.centrar();await cuadros(55)
	if not await caminar(Vector3(0,-50,4.4),"lecho a puerta de habitación"):finalizar();return
	await foto("21_puerta_habitacion")
	await interactuar();await esperar(func() -> bool:return not ciudad.en_habitacion(jugador.global_position) and not ui.en_travesia);await cuadros(50)
	verificar(jugador.is_on_floor() and jugador.global_position.distance_to(ciudad.ajustes.salida_habitacion)<.3 and ciudad._sala_de_camara==null,"salida E a Kharzun y recuperación de cámara exterior")
	await foto("22_salida_a_kharzun")
	await interactuar();await esperar(func() -> bool:return ciudad.en_habitacion(jugador.global_position) and not ui.en_travesia);await cuadros(40)
	verificar(ciudad.en_habitacion(jugador.global_position) and jugador.is_on_floor(),"regreso por la puerta de la posada")
	await caminar(Vector3(0,-50,4.4),"salida repetida de habitación");await interactuar();await esperar(func() -> bool:return not ciudad.en_habitacion(jugador.global_position) and not ui.en_travesia)
	if not await caminar(Vector3(-72,0,42),"calle desde la posada"):finalizar();return
	if not await caminar(Vector3(-45,0,41),"avenida hacia la forja"):finalizar();return
	await foto("23_hacia_la_forja");await interactuar();await esperar(func() -> bool:return ciudad.en_camara_seca(jugador.global_position) and not ui.en_travesia);await cuadros(65)
	verificar(ciudad.en_camara_seca(jugador.global_position) and jugador.is_on_floor(),"forja seca y circuito posterior conservados");await foto("24_forja_camara_seca")
	finalizar()