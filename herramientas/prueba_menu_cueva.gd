extends SceneTree
## Controles y parámetros del diorama en modo headless, sin renderizar ni cargar aventura.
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
	verificar(fondo.vista.own_world_3d and fondo.vista.gui_disable_input,"mundo visual independiente y sin interacción de aventura")
	verificar(fondo.mouse_filter==Control.MOUSE_FILTER_IGNORE and menu.get_node("Fondo/VeloDeLectura").mouse_filter==Control.MOUSE_FILTER_IGNORE,"el fondo no tapa clics en botones")
	verificar(fondo.vista.find_children("*","CollisionObject3D",true,false).is_empty() and get_nodes_in_group("protagonista").is_empty(),"sin física, personajes o aventura cargada")
	var exterior: Node3D=fondo.vista.get_node("ExteriorSumergido")
	verificar(exterior.get_node("MacizoExterior").mesh.get_surface_count()==1 and exterior.get_node("TunelOscuro").mesh.get_surface_count()==1,"entrada y túnel construidos con geometría original")
	verificar(fondo.camara.position.z>fondo._centro.z and (-fondo.camara.basis.z).dot(Vector3.FORWARD)>.98,"cámara exterior orientada de frente hacia la cueva")
	verificar(fondo.luz_interior.position.z<fondo._centro.z-5 and not fondo.luz_interior.shadow_enabled,"presencia tenue situada dentro, sin sombras costosas")
	verificar(fondo.sedimento.multimesh.instance_count==fondo.ajustes.particulas,"sedimento acotado, sin partículas físicas")
	fondo.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	fondo.size=Vector2(1920,1080);fondo._dimensionar()
	verificar(fondo.vista.size.y<=fondo.ajustes.alto_maximo and fondo.vista.size.x==1152,"resolución limitada incluso al ampliar la ventana")
	verificar(fondo.ajustes.cuadros_por_segundo==30 and fondo.vista.render_target_update_mode==SubViewport.UPDATE_ONCE,"actualización visual limitada y solicitada por cuadro")
	fondo.avanzar_animacion(.1)
	verificar(is_zero_approx(fondo.pulso) and is_equal_approx(fondo.luz_interior.light_energy,fondo.ajustes.luz_base),"la presencia comienza suave, sin relámpago global")
	fondo.avanzar_animacion(fondo._proximo_pulso+.01)
	fondo.avanzar_animacion(fondo.ajustes.duracion_pulso*.35)
	verificar(fondo.pulso>0 and fondo.luz_interior.light_energy>fondo.ajustes.luz_base,"pulso ilumina la roca desde el interior")
	verificar(fondo.luz_interior.light_energy<=fondo.ajustes.luz_base+fondo.ajustes.luz_destello,"intensidad acotada por el recurso editable")
	fondo.avanzar_animacion(fondo.ajustes.duracion_pulso)
	verificar(is_zero_approx(fondo.pulso),"el resplandor regresa suavemente al estado base")
	var movimiento:=InputEventMouseMotion.new();movimiento.position=Vector2(1920,540)
	fondo._input(movimiento);fondo.avanzar_animacion(.3)
	verificar(fondo._raton.x>0 and fondo.camara.position.distance_to(fondo._posicion_camara)<.20,"mouse produce paralaje leve con cámara todavía frontal")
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
	verificar(pixelado.alto_interno==alto_anterior and is_equal_approx(root.scaling_3d_scale,escala_anterior),"no modifica la resolución o gráficos de la aventura")
	menu.free()
	await process_frame
	verificar(root.find_children("CuevaDeLaVoz","TextureRect",true,false).is_empty(),"salir del menú libera el diorama")
	print("MENU_CUEVA_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
