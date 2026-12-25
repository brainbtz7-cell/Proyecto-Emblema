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
	var silencio_previo:=Sonido.silencio
	Sonido.silencio=true
	var guardado:=root.get_node("Guardado")
	guardado.automatico=false
	var pixelado:=root.get_node("Pixelado")
	var alto_anterior: int=pixelado.alto_interno
	var escala_anterior: float=root.scaling_3d_scale
	var menu: Control=load("res://interfaz/menu_principal.tscn").instantiate()
	# Esta prueba revisa solo la portada: evita dejar cargas de la aventura pendientes al cerrar.
	menu._preparacion=load("res://herramientas/prueba_menu_salvation.gd").PreparacionLigera.new()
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
	fondo._azar_luz.seed=86137
	verificar(menu._en_portada and not menu._inicio.visible and not menu._controles.visible,"la portada muestra la cueva sin el panel del menú")
	verificar(menu._comenzar.visible and menu._comenzar.text=="Comenzar aventura" and menu._comenzar.has_focus(),"único acceso con texto exacto y foco de teclado")
	var sin_marco:=true
	for estado: String in ["normal","hover","pressed","disabled","focus"]:
		sin_marco=sin_marco and menu._comenzar.get_theme_stylebox(estado) is StyleBoxEmpty
	verificar(sin_marco and not menu._velo_lectura.visible,"sin marco incluso al enfocar y sin velo lateral sobre la portada")
	verificar(FileAccess.get_sha256("res://interfaz/menu/arte/cueva_profunda_aprobada.png")=="0cedb25939133c57cea8a9890c2cd9d0a4c0bc31dd8aa7d60f6ac5e596df5c8a","la ilustración es exactamente la segunda imagen aprobada, sin retoque destructivo")
	verificar(fondo.texture.resource_path=="res://interfaz/menu/arte/cueva_abisal_siluetas_v3.png" and FileAccess.get_sha256(fondo.texture.resource_path)=="13f5efa796252728ecca49dac7339c2055ebeff5e62cbf63e77d4c6bb5b8fa0a","la portada usa la nueva vista distante y nocturna; conserva la anterior")
	var imagen:=fondo.texture.get_image()
	var brillo_primer_plano:=0.0
	for y in range(roundi(imagen.get_height()*.75),imagen.get_height(),32):
		for x in range(0,imagen.get_width(),32):
			var pixel:=imagen.get_pixel(x,y)
			brillo_primer_plano=maxf(brillo_primer_plano,maxf(pixel.r,maxf(pixel.g,pixel.b)))
	verificar(brillo_primer_plano<.04,"el cuarto inferior de la nueva imagen es casi negro, sin suelo iluminado")
	verificar(fondo.texture.get_width()==1672 and fondo.texture.get_height()==941,"textura importada a resolución original, sin pixelado grueso")
	verificar(fondo.mouse_filter==Control.MOUSE_FILTER_IGNORE and menu.get_node("Fondo/VeloDeLectura").mouse_filter==Control.MOUSE_FILTER_IGNORE,"el fondo no tapa clics en botones")
	verificar(fondo.find_children("*","Node3D",true,false).is_empty() and fondo.find_children("*","SubViewport",true,false).is_empty() and get_nodes_in_group("protagonista").is_empty(),"sin diorama, física, render 3D o aventura cargada")
	verificar(fondo.material_agua.get_shader_parameter("centro_luz")==Vector2(.510,.578),"el pulso queda localizado en el brillo interior de la imagen")
	verificar(fondo.material_agua.get_shader_parameter("color_nucleo")==fondo.ajustes.identidad.color_nucleo and fondo.ajustes.identidad.color_nucleo.r>fondo.ajustes.identidad.color_nucleo.b,"núcleo marfil y reflejo frío definidos en una identidad reutilizable")
	verificar(fondo.resonancia.stream.get_length()>3 and fondo.resonancia.stream.loop_mode==AudioStreamWAV.LOOP_DISABLED and not fondo.resonancia.playing,"resonancia original breve, sin bucle ni reproducción al abrir")
	var datos_audio: PackedByteArray=fondo.resonancia.stream.data
	verificar(abs(datos_audio.decode_s16(0))<=1 and abs(datos_audio.decode_s16(datos_audio.size()-2))<=1,"resonancia comienza y termina en silencio sin un corte brusco de la cola")
	verificar(fondo.ajustes.luz_ambiente>.36 and fondo.ajustes.luz_ambiente<.5 and fondo.material_agua.get_shader_parameter("luz_ambiente")==fondo.ajustes.luz_ambiente,"silueta de roca apenas más clara, manteniendo la noche")
	verificar(fondo.ajustes.luz_fondo>.1 and fondo.ajustes.luz_fondo<.2 and fondo.material_agua.get_shader_parameter("luz_fondo")==fondo.ajustes.luz_fondo,"los alrededores tienen exposición propia sin aclarar la cueva")
	var imagen_exterior: Image=fondo.ajustes.textura_alrededores.get_image()
	verificar(imagen_exterior.get_size()==imagen.get_size() and imagen_exterior.get_pixel(1320,270).g>imagen.get_pixel(1320,270).g*3 and fondo.material_agua.get_shader_parameter("textura_alrededores")==fondo.ajustes.textura_alrededores,"la capa exterior conserva detalle que ya no existe en la imagen nocturna")
	verificar(fondo.material_agua.get_shader_parameter("gamma_alrededores")==fondo.ajustes.gamma_alrededores and fondo.ajustes.gamma_alrededores<1 and fondo.material_agua.get_shader_parameter("ocultar_suelo_alrededores")==Vector2(.56,.64),"sombras del exterior recuperables y su piso oculto por separado")
	var mapa_planos: Image=fondo.ajustes.planos_roca.get_image()
	var fondo_roca: Color=mapa_planos.get_pixel(852,544)
	var pared_roca: Color=mapa_planos.get_pixel(675,500)
	var boca_roca: Color=mapa_planos.get_pixel(885,250)
	verificar(mapa_planos.get_size()==imagen.get_size() and fondo_roca.r>.95 and pared_roca.g>.95 and boca_roca.b>.95 and mapa_planos.get_pixel(80,80).get_luminance()<.01,"los planos trazados separan túnel, pared y entrada sin clasificar el agua exterior")
	var transicion_planos:=false
	for x in range(680,810):
		var muestra:=mapa_planos.get_pixel(x,520)
		transicion_planos=transicion_planos or (muestra.r>.05 and muestra.g>.05)
	verificar(transicion_planos and fondo.material_agua.get_shader_parameter("planos_roca")==fondo.ajustes.planos_roca,"los planos se mezclan en el borde de las rocas y comparten coordenadas con el fondo")
	var ambiente: Vector3=fondo.ajustes.ambiente_planos
	verificar(ambiente.x<ambiente.y and ambiente.y<ambiente.z and ambiente.z<=1 and fondo.material_agua.get_shader_parameter("ambiente_planos")==ambiente,"en reposo el túnel pierde detalle frente a la silueta cercana, sin subir la luz global")
	verificar(fondo.ajustes.recuperacion_relieve>0 and fondo.ajustes.recuperacion_relieve<1 and fondo.material_agua.get_shader_parameter("recuperacion_relieve")==fondo.ajustes.recuperacion_relieve,"el relieve recuperado para los reflejos tiene una intensidad propia acotada")
	verificar(fondo.material_agua.get_shader_parameter("ocultar_primer_plano")==Vector2(.64,.84),"el primer plano sigue oculto también durante el destello")
	verificar(fondo.ajustes.luz_destello>.30 and fondo.ajustes.radio_luz.x>.10 and fondo.ajustes.radio_luz.x<.25,"el destello revela una zona mayor de las paredes sin iluminar toda la pantalla")
	verificar(fondo.material_agua.get_shader_parameter("apagado_luz")>=.85 and fondo._proximo_pulso<=1,"foco pintado se apaga entre descargas, con primer destello próximo")
	verificar(fondo.sedimento.puntos.size()==24 and fondo.sedimento.puntos.size()==fondo.ajustes.particulas,"sedimento discreto y acotado")
	fondo.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	fondo.size=Vector2(1920,1080);fondo._dimensionar()
	var posiciones: Array=fondo.sedimento.puntos.duplicate()
	var reloj_burbujas: float=fondo.tiempo
	fondo.tiempo=5.8;fondo._actualizar_burbujas()
	var burbuja_inicial: Vector2=fondo.burbujas.puntos[0]
	verificar(fondo.burbujas.puntos.size()==5 and fondo.burbujas.radios[0]>3,"primer respiradero con burbujas de contorno, tras cinco segundos")
	fondo.tiempo=5.85;fondo._actualizar_burbujas()
	verificar(fondo.burbujas.puntos[0].y<burbuja_inicial.y and fondo.burbujas.opacidades.max()>.03,"las burbujas del grupo ascienden sin depender de la máscara de roca")
	fondo.tiempo=reloj_burbujas;fondo._actualizar_burbujas();fondo.avanzar_animacion(.05)
	verificar(is_zero_approx(fondo._visibilidad_cueva(Vector2(.02,.1))) and fondo._visibilidad_cueva(Vector2(.51,.54))>.9 and is_zero_approx(fondo._visibilidad_cueva(Vector2(.5,.95))),"exterior y piso ocultos también para las partículas, interior visible")
	verificar(fondo._imagen_mascara.get_size()==imagen.get_size() and fondo.material_agua.get_shader_parameter("mascara_cueva")==fondo.ajustes.mascara_cueva,"imagen y partículas comparten la máscara alineada con la ilustración")
	verificar(is_zero_approx(fondo._visibilidad_cueva(Vector2(.27,.34))) and fondo._visibilidad_cueva(Vector2(.68,.40))>.9 and fondo._visibilidad_cueva(Vector2(.53,.25))>.9,"el recorte respeta salientes y entrantes de roca, en lugar de un óvalo")
	var recorte: Vector2=fondo.material_agua.get_shader_parameter("recorte")
	verificar(recorte.x*fondo.ajustes.acercamiento>.99 and recorte.y*fondo.ajustes.acercamiento>.99,"16:9 mantiene proporciones al acercar el encuadre")
	verificar(.30/recorte.x>.36 and .30/recorte.x<.39 and fondo._recorte==recorte,"la cueva crece otro poco y las partículas comparten el encuadre")
	var alga_imagen: Image=fondo.ajustes.textura_algas.get_image()
	verificar(alga_imagen.get_pixel(0,0).a<.01 and alga_imagen.get_pixel(600,600).a>.9,"alga original con fondo transparente y frondas definidas")
	verificar(fondo.algas.grupos.size()==3 and fondo.algas.get_children().size()==3,"algas agrupadas en tres zonas de roca, sin ocupar el paso central")
	var alga: Sprite2D=fondo.algas.grupos[0]
	verificar(is_equal_approx(alga.scale.x,alga.scale.y),"las algas conservan su proporción sin ensancharse en la pantalla")
	var raiz:=alga.position+alga.texture.get_size()*alga.scale*Vector2(.5,1)
	var raiz_esperada: Vector2=((Vector2(.32,.59)-Vector2(.5,.5))/recorte+Vector2(.5,.5))*fondo.size
	verificar(raiz.distance_to(raiz_esperada)<.1,"la raíz de las algas permanece anclada a la roca al ampliar")
	var tiempo_alga: float=alga.material.get_shader_parameter("tiempo")
	fondo.avanzar_animacion(.05)
	verificar(float(alga.material.get_shader_parameter("tiempo"))>tiempo_alga and (alga.position+alga.texture.get_size()*alga.scale*Vector2(.5,1)).distance_to(raiz)<.1,"el balanceo avanza sin deslizar la raíz")
	verificar(fondo.material_agua.get_shader_parameter("velocidad_agua")==fondo.ajustes.velocidad_agua and fondo.ajustes.velocidad_agua<=.15 and fondo.ajustes.distorsion<=.001,"corrientes ópticas muy leves y lentas, sin oleaje de superficie")
	verificar(fondo.ajustes.cuadros_por_segundo==30,"animación limitada a 30 actualizaciones por segundo")
	fondo.avanzar_animacion(.1)
	verificar(is_zero_approx(fondo.pulso),"la cueva comienza oscura antes del relámpago")
	fondo.avanzar_animacion(fondo._proximo_pulso+.01)
	var primero: Dictionary=fondo._destellos[0]
	fondo.avanzar_animacion(float(primero.duracion)*.35)
	verificar(fondo.pulso>=.65 and fondo.material_agua.get_shader_parameter("pulso")==fondo.pulso,"el destello elegido llega al pico después de una subida más lenta")
	var fin_grupo: float=fondo._duracion_grupo
	var separaciones_oscuras:=true
	for i in range(1,fondo._destellos.size()):
		var fin_previo: float=fondo._destellos[i-1].inicio+fondo._destellos[i-1].duracion
		separaciones_oscuras=separaciones_oscuras and is_zero_approx(fondo._intensidad_descarga((fin_previo+float(fondo._destellos[i].inicio))*.5))
	verificar(separaciones_oscuras and is_zero_approx(fondo._intensidad_descarga(fin_grupo+.01)),"oscuridad real entre destellos y al terminar cada grupo")
	verificar(fondo.material_agua.get_shader_parameter("intensidad_reflejos")==fondo.ajustes.intensidad_reflejos,"el fogonazo ilumina el relieve con una intensidad editable")
	verificar(fondo.material_agua.get_shader_parameter("pulso_medio")==fondo.pulso_medio and fondo.material_agua.get_shader_parameter("pulso_boca")==fondo.pulso_boca and fondo.pulso_boca<fondo.pulso,"la luz revela el fondo antes que la boca, sin mover la cámara")
	var demora_pared: float=fondo.ajustes.retardo_medio
	var demora_boca: float=fondo.ajustes.retardo_boca
	verificar(demora_pared>=.4 and demora_boca>demora_pared and fondo._intensidad_descarga(.2)>0 and is_zero_approx(fondo._intensidad_descarga(.2-demora_pared)) and is_zero_approx(fondo._intensidad_descarga(.2-demora_boca)),"el primer encendido todavía no alcanza las paredes cercanas")
	var edad_pared: float=(demora_pared+demora_boca)*.5
	verificar(fondo._intensidad_descarga(edad_pared-demora_pared)>0 and is_zero_approx(fondo._intensidad_descarga(edad_pared-demora_boca)) and fondo._duracion_grupo>=float(fondo._destellos[-1].inicio)+float(fondo._destellos[-1].duracion)+demora_boca-.001,"la pared aparece antes que la boca y la pausa espera el último reflejo")
	verificar(fondo.pulso<=1 and fondo.material_agua.get_shader_parameter("intensidad_luz")==fondo.ajustes.luz_destello,"amplitud acotada por el recurso editable")
	fondo.avanzar_animacion(fin_grupo)
	verificar(is_zero_approx(fondo.pulso) and is_zero_approx(fondo.pulso_medio) and is_zero_approx(fondo.pulso_boca),"los tres planos vuelven a oscuridad antes de la pausa")
	var cantidades: Dictionary={}
	var pausas: Dictionary={}
	var duraciones: Dictionary={}
	var intensidades: Dictionary={}
	var limites_correctos:=true
	for i in 12:
		fondo.avanzar_animacion(fondo._proximo_pulso-fondo.tiempo+.001)
		cantidades[fondo._destellos.size()]=true
		fin_grupo=fondo._duracion_grupo
		var pausa: float=fondo._proximo_pulso-fondo._inicio_pulso-fin_grupo
		pausas[snappedf(pausa,.001)]=true
		limites_correctos=limites_correctos and pausa>=fondo.ajustes.pausa_grupos.x-.001 and pausa<=fondo.ajustes.pausa_grupos.y+.001 and fondo._repeticiones_cantidad<=2
		for destello: Dictionary in fondo._destellos:
			limites_correctos=limites_correctos and float(destello.duracion)>=2.8 and float(destello.duracion)<=4.6
			duraciones[snappedf(float(destello.duracion),.001)]=true
			intensidades[snappedf(float(destello.intensidad),.001)]=true
	verificar(cantidades.has(1) and cantidades.has(2),"aparecen grupos simples y dobles en lugar del doble fogonazo fijo")
	verificar(pausas.size()>1 and duraciones.size()>1 and intensidades.size()>1,"pausa, duración e intensidad cambian entre destellos")
	verificar(limites_correctos,"destellos más largos, pausas dentro del rango y sin largas repeticiones")
	fondo._resonar()
	verificar(not fondo.resonancia.playing and fondo._ultima_resonancia<0,"la resonancia respeta el silencio general durante la prueba")
	Sonido.silencio=false
	fondo._resonar()
	var ultima_resonancia: float=fondo._ultima_resonancia
	verificar(fondo.resonancia.playing and fondo.resonancia.volume_db<=-30,"resonancia habilitada a volumen muy discreto y sin cambiar el sistema")
	fondo._resonar()
	verificar(fondo._ultima_resonancia==ultima_resonancia,"no reinicia la resonancia durante su pausa mínima")
	verificar(fondo.sedimento.puntos!=posiciones,"partículas se desplazan lentamente sin física")
	var tiempo_previo: float=fondo.tiempo
	tiempo_alga=alga.material.get_shader_parameter("tiempo")
	var burbujas_previas: Array=fondo.burbujas.puntos.duplicate()
	fondo._actualizar_animacion(.5,false)
	verificar(fondo.tiempo==tiempo_previo,"perder foco detiene la animación sin acumular un salto")
	verificar(float(alga.material.get_shader_parameter("tiempo"))==tiempo_alga,"perder foco también congela el movimiento de las algas")
	verificar(fondo.resonancia.stream_paused,"perder foco pausa también el sonido")
	verificar(fondo.burbujas.puntos==burbujas_previas,"perder foco pausa también las burbujas")
	fondo.ajustes=fondo.ajustes.duplicate()
	fondo.ajustes.animado=false;fondo._actualizar_animacion(.5,true)
	verificar(fondo.tiempo==tiempo_previo,"recurso permite dejar la ilustración fija")
	fondo.ajustes.animado=true
	fondo.ajustes.resonancia_habilitada=false
	fondo._actualizar_animacion(0,true)
	verificar(not fondo.resonancia.playing,"la resonancia se puede desactivar desde el recurso")
	Sonido.silencio=true
	fondo.hide();fondo._actualizar_animacion(.5,true)
	verificar(fondo.tiempo==tiempo_previo,"ocultar el fondo también detiene la animación")
	fondo.show()
	fondo._actualizar_animacion(.01,true)
	verificar(fondo.tiempo==tiempo_previo,"respeta el intervalo mínimo entre actualizaciones")
	fondo._actualizar_animacion(.03,true)
	verificar(fondo.tiempo>tiempo_previo,"animación se reanuda sin reiniciar ni acelerar el pulso")
	verificar(fondo.material_agua.get_shader_parameter("distorsion")<=.0014,"distorsión acotada y limitada a la pasada de corriente")
	var inicio: Control=menu.get_node("Inicio")
	verificar(inicio.position.x>=20 and inicio.position.x+inicio.size.x<640,"opciones a un lado, dejando libre la entrada")
	menu._comenzar.pressed.emit()
	verificar(menu._transicion_entrada and menu._comenzar.disabled,"pulsar el acceso inicia una sola transición sin cargar aventura")
	await create_timer(.3).timeout
	verificar(not menu._en_portada and menu._inicio.visible and not menu._comenzar.visible and menu._velo_lectura.visible,"las opciones de partida aparecen solo después de Comenzar aventura")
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
	verificar(recorte.x*fondo.ajustes.acercamiento<1 and is_equal_approx(recorte.y*fondo.ajustes.acercamiento,1),"ventana 4:3 recorta lados sin deformar la cueva ampliada")
	fondo.size=Vector2(2560,1080);fondo._dimensionar()
	recorte=fondo.material_agua.get_shader_parameter("recorte")
	verificar(is_equal_approx(recorte.x*fondo.ajustes.acercamiento,1) and recorte.y*fondo.ajustes.acercamiento<1,"ultraancho conserva el acercamiento y recorta simétricamente")
	verificar(pixelado.alto_interno==alto_anterior and is_equal_approx(root.scaling_3d_scale,escala_anterior),"no modifica la resolución o gráficos de la aventura")
	var escape:=InputEventAction.new();escape.action=&"ui_cancel";escape.pressed=true
	menu._unhandled_input(escape)
	verificar(menu._en_portada and menu._comenzar.visible and not menu._inicio.visible,"Escape desde las opciones vuelve a la portada")
	menu._acomodar_menu()
	verificar(menu._comenzar.position.x>=0 and menu._comenzar.position.x+menu._comenzar.size.x<=640,"botón sin marco permanece dentro de la ventana pequeña")
	menu.free()
	Sonido.silencio=silencio_previo
	await process_frame
	verificar(root.find_children("CuevaDeLaVoz","TextureRect",true,false).is_empty(),"salir del menú libera el fondo y las partículas")
	print("MENU_CUEVA_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
