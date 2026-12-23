extends "res://herramientas/prueba_menu_salvation.gd"
## Entrada/salida del cómic real desde el menú, con destino mínimo y perfil temporal.
func terminar_comic(vision: Control) -> void:
	vision.set_process(false);vision.fondo.set_process(false)
	vision.avanzar_tiempo(vision.ajustes.silencio_inicial);vision.avanzar_tiempo(vision.ajustes.revelacion)
	for i in 3:vision.avanzar_tiempo(2);vision._avanzar()
	if vision.fase==&"nombre":vision.nombre.text="Luz";vision._confirmar_nombre()
	for i in 3:vision.avanzar_tiempo(2);vision._avanzar()
	vision.avanzar_tiempo(vision.ajustes.fundido_final)
func correr() -> void:
	Sonido.silencio=true;guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://menu_comic.json";guardado.reiniciar_progreso()
	var vision_recurso:=load("res://interfaz/narrativa/primera_vision.tscn") as PackedScene
	var menu:=await crear_menu();menu.escena_primera_vision=vision_recurso;menu.duracion_salida_menu=.01;menu.duracion_salida_entorno=.01;menu.pausa_en_negro=.01
	await menu._abrir_menu();menu._pedir_partida_nueva();elegir(menu._seleccion,1,1);await cuadros(8);menu._seleccion.aceptar.pressed.emit()
	for i in 90:
		if menu._vision!=null:break
		await create_timer(.01).timeout
	verificar(menu._vision!=null and current_scene==menu and menu._capa_negra.color.a==1,"menú abre el cómic después del negro completo")
	verificar(guardado.clase_inicial=="Clérigo" and guardado.subclase_inicial=="asedio","clase y estilo elegidos conservados")
	terminar_comic(menu._vision);await scene_changed
	verificar(current_scene.name=="DestinoDeApertura" and guardado.nombre_protagonista=="Luz","última viñeta enlaza automáticamente con la aventura")
	verificar(guardado.primera_vision_completada,"cierre persistente antes de entrar")
	current_scene.free();current_scene=null;guardado.automatico=true
	menu=await crear_menu();menu.escena_primera_vision=vision_recurso;menu._cargar_partida();await scene_changed
	verificar(current_scene.name=="DestinoDeApertura","Continuar no repite un sueño terminado")
	current_scene.free();current_scene=null
	guardado.primera_vision_completada=false;guardado.guardar_inicio()
	menu=await crear_menu();menu.escena_primera_vision=vision_recurso;menu.duracion_salida_menu=.01;menu.duracion_salida_entorno=.01;menu.pausa_en_negro=.01;menu._cargar_partida()
	for i in 90:
		if menu._vision!=null:break
		await create_timer(.01).timeout
	verificar(menu._vision!=null,"Continuar reanuda una visión pendiente")
	menu._vision._terminar(false);await cuadros(8)
	verificar(not menu._cargando_mundo and menu._inicio.visible,"cancelar permite volver al menú")
	menu.free();current_scene=null
	var antiguos:={"version":1,"fecha":"prueba","escenarios":{},"sistemas":{"encargos":{},"fauna_anomala":{}}}
	var archivo:=FileAccess.open(guardado.ruta,FileAccess.WRITE);archivo.store_string(JSON.stringify(antiguos));archivo.close()
	verificar(guardado.cargar() and guardado.primera_vision_completada and not guardado.origen_kharzun,"partidas antiguas conservan Salbruma sin repetir el prólogo")
	guardado.automatico=false;print("PRIMERA_VISION_FINAL controles=",total," fallos=",fallos);quit(fallos)
