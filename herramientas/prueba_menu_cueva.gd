extends SceneTree
## Ilustración aprobada y controles reales, sin renderizar ni cargar aventura.
var comprobaciones := 0
var fallos := 0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	comprobaciones+=1
	if not valor:fallos+=1
	print("MENU_CUEVA: ",texto," = ",valor)

func correr() -> void:
	var guardado:=root.get_node("Guardado")
	guardado.automatico=false
	var pixelado:=root.get_node("Pixelado")
	var alto_anterior: int=pixelado.alto_interno
	var escala_anterior: float=root.scaling_3d_scale
	var menu: Control=load("res://interfaz/menu_principal.tscn").instantiate()
	menu.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	menu.size=Vector2(1280,720)
	root.add_child(menu)
	menu._acomodar_menu()
	var fondo: TextureRect=menu._fondo_cueva
	verificar(fondo!=null and fondo.name=="CuevaDeLaVoz","el menú habitual crea el fondo de la cueva")
	if fondo==null:
		quit(1)
		return
	fondo.set_process(false)
	verificar(FileAccess.get_sha256("res://interfaz/menu/arte/cueva_profunda_aprobada.png")=="0cedb25939133c57cea8a9890c2cd9d0a4c0bc31dd8aa7d60f6ac5e596df5c8a","la ilustración es exactamente la segunda imagen aprobada, sin retoque destructivo")
	verificar(fondo.texture.get_width()==1672 and fondo.texture.get_height()==941,"textura importada a resolución original, sin pixelado grueso")
	verificar(fondo.mouse_filter==Control.MOUSE_FILTER_IGNORE and menu.get_node("Fondo/VeloDeLectura").mouse_filter==Control.MOUSE_FILTER_IGNORE,"el fondo no tapa clics en botones")
	verificar(fondo.find_children("*","Node3D",true,false).is_empty() and fondo.find_children("*","SubViewport",true,false).is_empty() and get_nodes_in_group("protagonista").is_empty(),"sin diorama, física, render 3D o aventura cargada")
	verificar(fondo.material_agua.get_shader_parameter("centro_luz")==Vector2(.510,.578),"el pulso queda localizado en el brillo interior de la imagen")
	verificar(fondo.ajustes.luz_destello<=.02 and fondo.ajustes.radio_luz.x<.04,"luz débil y pequeña, sin iluminación global")
	verificar(fondo.sedimento.puntos.size()==24 and fondo.sedimento.puntos.size()==fondo.ajustes.particulas,"sedimento discreto y acotado")
	fondo.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	fondo.size=Vector2(1920,1080);fondo._dimensionar()
	var posiciones: Array=fondo.sedimento.puntos.duplicate()
	var recorte: Vector2=fondo.material_agua.get_shader_parameter("recorte")
	verificar(recorte.x>.99 and recorte.y>.99,"16:9 conserva casi toda la imagen sin deformarla")
	verificar(fondo.ajustes.cuadros_por_segundo==30,"animación limitada a 30 actualizaciones por segundo")
	fondo.avanzar_animacion(.1)
	verificar(is_zero_approx(fondo.pulso),"el fondo inicia con la iluminación de la imagen aprobada")
	fondo.avanzar_animacion(fondo._proximo_pulso+.01)
	fondo.avanzar_animacion(fondo.ajustes.duracion_pulso*.35)
	verificar(fondo.pulso>0 and fondo.material_agua.get_shader_parameter("pulso")==fondo.pulso,"resplandor interior avanza suavemente")
	verificar(fondo.pulso<=1 and fondo.material_agua.get_shader_parameter("intensidad_luz")==fondo.ajustes.luz_destello,"amplitud acotada por el recurso editable")
	fondo.avanzar_animacion(fondo.ajustes.duracion_pulso)
	verificar(is_zero_approx(fondo.pulso),"el resplandor regresa suavemente al estado base")
	verificar(fondo.sedimento.puntos!=posiciones,"partículas se desplazan lentamente sin física")
	var tiempo_previo: float=fondo.tiempo
	fondo._actualizar_animacion(.5,false)
	verificar(fondo.tiempo==tiempo_previo,"perder foco detiene la animación sin acumular un salto")
	fondo.ajustes=fondo.ajustes.duplicate()
	fondo.ajustes.animado=false;fondo._actualizar_animacion(.5,true)
	verificar(fondo.tiempo==tiempo_previo,"recurso permite dejar la ilustración fija")
	fondo.ajustes.animado=true
	fondo.hide();fondo._actualizar_animacion(.5,true)
	verificar(fondo.tiempo==tiempo_previo,"ocultar el fondo también detiene la animación")
	fondo.show()
	fondo._actualizar_animacion(.01,true)
	verificar(fondo.tiempo==tiempo_previo,"respeta el intervalo mínimo entre actualizaciones")
	fondo._actualizar_animacion(.03,true)
	verificar(fondo.tiempo>tiempo_previo,"animación se reanuda sin reiniciar ni acelerar el pulso")
	verificar(fondo.material_agua.get_shader_parameter("distorsion")<=.001,"distorsión menor a dos píxeles de la imagen, sin oleaje de superficie")
	var inicio: Control=menu.get_node("Inicio")
	verificar(inicio.position.x>=20 and inicio.position.x+inicio.size.x<640,"opciones a un lado, dejando libre la entrada")
	var nueva: Button=menu.get_node("Inicio/Columna/Acciones/Nueva")
	nueva.grab_focus();menu._realzar(nueva)
	verificar(menu._respuestas.has(nueva) and nueva.mouse_default_cursor_shape==Control.CURSOR_POINTING_HAND,"botones responden al foco y al cursor")
	nueva.pressed.emit()
	verificar(menu._seleccion.visible and not menu._acciones.visible,"Nueva partida conserva el selector de clases")
	menu._seleccion.clases.select(3);menu._seleccion.clases.item_selected.emit(3)
	verificar(menu._seleccion.subclases.item_count==2,"siguen disponibles Domador y Cazador")
	menu._cancelar_borrado()
	verificar(menu._acciones.visible and not menu._seleccion.visible,"volver conserva acciones y fondo")
	menu.get_node("Inicio/Columna/Acciones/Controles").pressed.emit()
	verificar(menu._controles.visible and fondo.is_visible_in_tree(),"Controles conserva el fondo sin abrir aventura")
	menu._volver.pressed.emit()
	verificar(menu._inicio.visible and not menu._controles.visible,"volver desde Controles mantiene navegación")
	menu.size=Vector2(640,480);menu._acomodar_menu()
	verificar(inicio.position.x>=0 and inicio.position.x+inicio.size.x<=640 and inicio.position.y+inicio.size.y<=480,"panel legible dentro de una ventana más pequeña")
	fondo.size=Vector2(640,480);fondo._dimensionar()
	recorte=fondo.material_agua.get_shader_parameter("recorte")
	verificar(recorte.x<1 and is_equal_approx(recorte.y,1),"ventana 4:3 recorta lados sin deformar la cueva")
	fondo.size=Vector2(2560,1080);fondo._dimensionar()
	recorte=fondo.material_agua.get_shader_parameter("recorte")
	verificar(is_equal_approx(recorte.x,1) and recorte.y<1,"ultraancho recorta arriba y abajo simétricamente")
	verificar(pixelado.alto_interno==alto_anterior and is_equal_approx(root.scaling_3d_scale,escala_anterior),"no modifica la resolución o gráficos de la aventura")
	menu.free()
	await process_frame
	verificar(root.find_children("CuevaDeLaVoz","TextureRect",true,false).is_empty(),"salir del menú libera el fondo y las partículas")
	print("MENU_CUEVA_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
