extends "res://herramientas/prueba_primera_vision.gd"
var carpeta:="res://arte_fuente/primera_vision_20261218"
func foto(nombre_archivo: String) -> void:
	await cuadros(6);await RenderingServer.frame_post_draw
	verificar(root.get_texture().get_image().save_png(carpeta.path_join(nombre_archivo+".png"))==OK,"captura "+nombre_archivo)
func correr() -> void:
	VISION=load("res://interfaz/narrativa/primera_vision.tscn")
	DirAccess.make_dir_recursive_absolute(carpeta)
	root.mode=Window.MODE_WINDOWED;root.position=Vector2i(40,40);root.size=Vector2i(1280,720);root.content_scale_size=Vector2i.ZERO
	Sonido.silencio=true;guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://vision_visual.json";borrar_archivos();guardado.reiniciar_progreso()
	var menu:=await crear_menu();menu._fondo_cueva.set_process(false);await foto("01_titulo_reducido")
	menu.hide()
	var vision:=nueva_vision();await foto("02_negro_inicial")
	vision.avanzar_tiempo(vision.ajustes.silencio_inicial)
	vision.avanzar_tiempo(vision.pagina.duracion_aparicion*.6);await foto("03_revelacion")
	vision.avanzar_tiempo(vision.pagina.duracion_aparicion*.4);vision.avanzar_tiempo(2)
	vision.fondo._azar_luz.seed=86137;vision.fondo.avanzar_animacion(.9);vision.fondo.avanzar_animacion(1.3);await foto("04_escucha")
	for i in 3:
		vision.avanzar_tiempo(vision.ajustes.pausa_de_lectura);vision._avanzar()
	await foto("05_nombre")
	root.size=Vector2i(640,480);vision.size=Vector2(640,480);await foto("09_ventana_pequena")
	root.size=Vector2i(1280,720);vision.size=Vector2(1280,720)
	vision.nombre.text="";vision._confirmar_nombre();await foto("06_validacion_del_nombre")
	vision.nombre.text="Émil";vision._confirmar_nombre();vision.avanzar_tiempo(2);await foto("07_respuesta")
	vision._avanzar();vision.avanzar_tiempo(2);await foto("08_invitacion")
	vision._avanzar();vision.avanzar_tiempo(vision.ajustes.fundido_final);await foto("10_cierre_y_continuidad")
	vision.free();menu.free();current_scene=null;borrar_archivos()
	print("PRIMERA_VISION_VISUAL_FINAL controles=",total," fallos=",fallos);quit(fallos)
