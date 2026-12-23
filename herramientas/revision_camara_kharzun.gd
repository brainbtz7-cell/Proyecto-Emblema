extends "res://herramientas/revision_visual_kharzun.gd"
var controles:=0
var fallos:=0
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("KHARZUN_CAMARA: ",texto," = ",ok)
func detalle(desde: Vector3,hacia: Vector3,nombre: String) -> void:
	var lente:=Camera3D.new();ciudad.add_child(lente);lente.position=desde;lente.look_at(hacia);lente.fov=58;lente.far=500;lente.environment=ciudad.ambiente_exterior;lente.make_current()
	await cuadros(10);await foto(nombre);lente.queue_free();jugador.camara.get_node("Brazo/Lente").make_current();await cuadros(3)
func correr() -> void:
	DirAccess.make_dir_recursive_absolute(salida)
	root.mode=Window.MODE_WINDOWED;root.position=Vector2i(40,40);root.size=Vector2i(1280,720);root.content_scale_size=Vector2i.ZERO
	var guardado:=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://camara_kharzun.json";guardado.reiniciar_progreso();guardado.nombre_protagonista="Portavoz";guardado.primera_vision_completada=true
	Sonido.silencio=true;ui=root.get_node("Interfaz")
	change_scene_to_file("res://mundo/kharzun/kharzun.tscn");await scene_changed
	ciudad=current_scene;jugador=ciudad.jugador;await cuadros(50)
	verificar(ui._nombre_del_lugar.text=="Kharzun" and not ui._seguimiento.visible and not ui.brujula.visible,"HUD propio, sin Isla de pruebas, Junco o minimapa incorrecto")
	for caso: Array in [[Vector3(0,-99.95,3.8),0.0],[Vector3(5.7,-99.95,0),90.0],[Vector3(-5.7,-99.95,0),-90.0],[Vector3(0,-99.95,-4.8),180.0]]:
		jugador.teletransportar(caso[0]);jugador.camara.rotation.y=deg_to_rad(float(caso[1]));jugador.camara.centrar();await cuadros(100)
		var p: Vector3=jugador.camara.get_node("Brazo/Lente").global_position-ciudad.interior.global_position
		verificar(absf(p.x)<6.8 and absf(p.z)<5.8 and p.y<6.8,"lente dentro de la cámara seca: "+str(caso[0]))
		verificar(jugador.camara.brazo.get_hit_length()>3.0,"encuadre sin primer plano forzado en el borde")
		await foto("camara_limite_%d"%controles)
	jugador.teletransportar(Vector3(0,-99.95,-.5));jugador.camara.rotation.y=0;jugador.camara.centrar();await cuadros(55);await foto("02_forja_camara_seca")
	jugador.teletransportar(Vector3(-45,.05,42));jugador.camara.rotation.y=0;jugador.camara.centrar();await cuadros(55);await foto("01_forja_exterior")
	ui.establecer_en_menu_principal(true);await cuadros(3)
	await detalle(Vector3(-64,14,53),Vector3(-45,2.7,30),"20_fachada_forja_vista_arquitectonica")
	await detalle(Vector3(-10,20,41),Vector3(5,0,13),"21_patio_vista_arquitectonica")
	await detalle(Vector3(29,23,44),Vector3(64,1,18),"22_coliseo_vista_arquitectonica")
	await detalle(Vector3(-45,83,105),Vector3(0,0,5),"06_panorama_arquitectonico")
	print("KHARZUN_CAMARA_FINAL controles=",controles," fallos=",fallos);quit(fallos)
