extends "res://herramientas/prueba_menu_salvation.gd"
## Comprueba posiciones reales del panel y elecciones desde PopupMenu, sin ventanas.
var medidas: Array[Dictionary]=[]
func mismo_rectangulo(a: Rect2,b: Rect2) -> bool:
	return a.position.distance_to(b.position)<.5 and a.size.distance_to(b.size)<1
func observar(menu: Control,antes: Rect2) -> bool:
	var estable:=true
	for i in 10:
		await cuadros(1);estable=estable and mismo_rectangulo(antes,menu._inicio.get_global_rect())
	return estable
func correr() -> void:
	Sonido.silencio=true;guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://selector_estable.json"
	root.mode=Window.MODE_WINDOWED;root.content_scale_size=Vector2i.ZERO
	for medida: Vector2i in [Vector2i(1280,720),Vector2i(1920,1080),Vector2i(960,540),Vector2i(640,480)]:
		root.size=medida
		var menu:=await crear_menu();menu.size=medida;await menu._abrir_menu()
		for indice in 4:
			menu._pedir_partida_nueva();await cuadros(12)
			var panel: SeleccionDeClase=menu._seleccion
			panel.clases.grab_focus();panel.clases.show_popup();panel.clases.get_popup().index_pressed.emit(indice);panel.clases.get_popup().hide();await cuadros(12)
			var antes: Rect2=menu._inicio.get_global_rect();var etiqueta:=str(medida)+" "+panel.clase_elegida()
			panel.subclases.grab_focus();panel.subclases.show_popup()
			verificar(await observar(menu,antes),"abrir Subclase no desplaza el panel: "+etiqueta)
			panel.subclases.get_popup().index_pressed.emit(0);panel.subclases.get_popup().hide()
			verificar(await observar(menu,antes),"primera elección mantiene posición y tamaño: "+etiqueta)
			medidas.append({"pantalla":str(medida),"clase":panel.clase_elegida(),"antes":str(antes),"despues":str(menu._inicio.get_global_rect())})
			verificar(panel.subclases.selected==0 and panel.aceptar.visible and not panel.aceptar.disabled and panel.descripcion.text.contains("\n\n"),"primera opción actualiza ficha y habilita Continuar: "+etiqueta)
			panel.subclases.show_popup();panel.subclases.get_popup().index_pressed.emit(1);panel.subclases.get_popup().hide()
			verificar(await observar(menu,antes),"segunda elección permanece estable: "+etiqueta)
			panel.subclases.show_popup();panel.subclases.get_popup().hide()
			verificar(await observar(menu,antes),"reabrir sin elegir no mueve el panel: "+etiqueta)
		verificar(Rect2(Vector2.ZERO,Vector2(medida)).encloses(menu._inicio.get_rect()),"selector dentro de pantalla: "+str(medida))
		if medida.x==640:
			menu._seleccion.aceptar.grab_focus();await cuadros(12)
			verificar(menu._zona_seleccion.get_global_rect().encloses(menu._seleccion.aceptar.get_global_rect()),"desplazamiento por teclado conserva acceso a Continuar")
		menu.free();current_scene=null;await cuadros(5)
	var archivo:=FileAccess.open("user://medidas_selector.json",FileAccess.WRITE);archivo.store_string(JSON.stringify(medidas,"\t"));archivo.close()
	print("SELECTOR_ESTABLE_FINAL controles=",total," fallos=",fallos);quit.call_deferred(fallos)
