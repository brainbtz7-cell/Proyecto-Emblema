extends "res://herramientas/prueba_menu_salvation.gd"
## Revisión gráfica autorizada del menú, sin crear el mundo 3D.
var salida:="res://arte_fuente/menu_salvation_20261218"
func foto(nombre: String) -> void:
	await cuadros(6);await RenderingServer.frame_post_draw
	verificar(root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))==OK,"captura "+nombre)
func correr() -> void:
	DirAccess.make_dir_recursive_absolute(salida)
	root.mode=Window.MODE_WINDOWED;root.position=Vector2i(40,40);root.size=Vector2i(1280,720)
	root.content_scale_size=Vector2i.ZERO
	Sonido.silencio=true;guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://salvation_visual.json"
	var menu:=await crear_menu()
	menu._fondo_cueva.set_process(false);menu._fondo_cueva._azar_luz.seed=86137
	menu._fondo_cueva.avanzar_animacion(.25)
	await foto("01_portada_salvation")
	await menu._abrir_menu();await cuadros(10);await foto("02_opciones_esquina")
	menu._pedir_partida_nueva();await cuadros(10);await foto("03_elegir_clase")
	var panel: SeleccionDeClase=menu._seleccion
	panel.clases.select(1);panel.clases.item_selected.emit(1);await create_timer(.4).timeout
	await foto("04_clase_y_ficha")
	panel.subclases.show_popup();await foto("05_desplegable_subclase");panel.subclases.get_popup().hide()
	panel.subclases.select(1);panel.subclases.item_selected.emit(1);await create_timer(.4).timeout
	await foto("06_subclase_completa")
	root.size=Vector2i(640,480);menu.size=Vector2(640,480);menu._acomodar_menu();await cuadros(10)
	panel.aceptar.grab_focus();await cuadros(10);await foto("07_ventana_pequena")
	root.size=Vector2i(1280,720);menu.size=Vector2(1280,720);menu._acomodar_menu();await cuadros(10)
	menu._fondo_cueva.avanzar_animacion(1.3)
	panel.aceptar.pressed.emit()
	await create_timer(.72).timeout;await foto("08_fundido_del_menu")
	await menu.fase_de_apertura
	await create_timer(.72).timeout;await foto("09_fundido_del_entorno")
	await menu.pantalla_en_negro;await foto("10_negro_de_apertura")
	await scene_changed
	print("SALVATION_VISUAL_FINAL controles=",total," fallos=",fallos);quit(fallos)
