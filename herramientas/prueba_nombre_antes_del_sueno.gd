extends "res://herramientas/prueba_menu_salvation.gd"
func correr() -> void:
	Sonido.silencio=true;guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://nombre_previo.json";guardado.reiniciar_progreso()
	var menu:=await crear_menu();await menu._abrir_menu();menu._pedir_partida_nueva();elegir(menu._seleccion,3,0);await cuadros(4)
	var fondo: Control=menu._fondo_cueva
	menu._seleccion.aceptar.pressed.emit();await cuadros(4)
	verificar(menu._identidad.visible and not menu._seleccion.visible and not menu._cargando_mundo,"clase y subclase llevan al nombre antes del fundido")
	verificar(menu._fondo_cueva==fondo and menu.get_node("Fondo").visible and menu._capa_negra.color.a==0,"mismo fondo de cueva durante el nombre")
	for invalido: String in ["","  ","<mal>","123"]:
		menu._identidad.campo.text=invalido;menu._identidad.aceptar.pressed.emit();verificar(not menu._cargando_mundo and not guardado.hay_partida(),"nombre inválido no inicia ni escribe: "+invalido)
	menu._identidad.campo.text="NombreConMasDeVeinticuatroCaracteres";verificar(menu._identidad.campo.text.length()==24,"campo limita el nombre a veinticuatro caracteres");menu._identidad.campo.text="Borrador";menu._volver_a_clase();verificar(menu._seleccion.clase_elegida()=="Explorador" and menu._seleccion.subclase_elegida()=="domador","volver conserva las elecciones de clase")
	menu._seleccion.aceptar.pressed.emit();verificar(menu._identidad.campo.text=="Borrador","volver conserva el borrador del nombre")
	for medida: Vector2 in [Vector2(1280,720),Vector2(640,480),Vector2(1920,1080)]:
		menu.size=medida;menu._acomodar_menu();await cuadros(8);verificar(Rect2(Vector2.ZERO,medida).encloses(menu._inicio.get_rect()),"nombre legible dentro de pantalla: "+str(medida))
	var ruta: String=guardado.ruta;guardado.nombre_protagonista="Anterior";guardado._datos={"version":1,"fecha":"antes","escenarios":{"prueba_previa":{"Jugador":{"hito":1}}},"sistemas":{"encargos":{},"fauna_anomala":{}}};guardado.guardar_inicio()
	var anterior: String=FileAccess.get_file_as_string(ruta);var datos_anteriores: Dictionary=guardado._datos.duplicate(true)
	guardado.ruta="user://no_existe/nombre.json";completar_nombre(menu,"  Émil   de Junco  ");await cuadros(4)
	verificar(not menu._cargando_mundo and menu._identidad.visible and not menu._identidad.aviso.text.is_empty(),"fallo de escritura permite corregir o reintentar")
	verificar(guardado.nombre_protagonista=="Anterior" and guardado._datos==datos_anteriores and FileAccess.get_file_as_string(ruta)==anterior,"fallo conserva identidad, progreso y archivo anteriores")
	guardado.ruta=ruta;guardado.automatico=true;completar_nombre(menu,"Émil de Junco")
	verificar(menu._confirmacion.visible and FileAccess.get_file_as_string(ruta)==anterior,"confirmación de reemplazo después del nombre sin modificar la partida")
	menu._cancelar_borrado();verificar(FileAccess.get_file_as_string(ruta)==anterior,"cancelar no reemplaza la partida")
	menu._pedir_partida_nueva();elegir(menu._seleccion,1,1);menu._seleccion.aceptar.pressed.emit();completar_nombre(menu,"  Émil   de Junco  ")
	menu.duracion_salida_menu=.01;menu.duracion_salida_entorno=.01;menu.pausa_en_negro=.01;menu.get_node("Inicio/Columna/Confirmacion/Confirmar").pressed.emit()
	var punto: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(ruta))
	verificar(punto.inicio.nombre=="Émil de Junco" and punto.inicio.clase=="Clérigo" and punto.inicio.subclase=="asedio" and not punto.inicio.vision_completada,"nombre normalizado y clase guardados antes de la primera viñeta")
	verificar(punto.escenarios.is_empty() and FileAccess.get_file_as_string(ruta+".bak")==anterior,"partida nueva limpia con respaldo de la anterior")
	menu._empezar_de_nuevo();verificar(guardado.nombre_protagonista=="Émil de Junco","pulsación repetida no sustituye identidad durante el fundido")
	await scene_changed;verificar(current_scene.name=="DestinoDeApertura","nombre confirmado deja continuar al destino")
	current_scene.free();current_scene=null;guardado.automatico=false
	print("NOMBRE_PREVIO_FINAL controles=",total," fallos=",fallos);quit(fallos)
