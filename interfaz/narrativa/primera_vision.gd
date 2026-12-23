extends Control
## Dos páginas acumulativas; la identidad llega confirmada desde el menú.
signal terminada(continuar_aventura: bool)
signal fase_cambiada(fase: StringName)
## Tiempos editables de lectura, cambio de página y cierre.
@export var ajustes: Resource=preload("res://interfaz/narrativa/ajustes_primera_vision.tres")
var pagina: Control
var fondo: TextureRect
var avanzar: Button
var fase: StringName=&"silencio"
var tiempo_fase:=0.0
var _despachada:=false
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT);mouse_filter=MOUSE_FILTER_STOP
	fondo=load("res://interfaz/menu/fondo_cueva.gd").new();fondo.ajustes=preload("res://interfaz/menu/ajustes_cueva.tres").duplicate();fondo.ajustes.titulo_habilitado=false;add_child(fondo);fondo.titulo.hide();fondo.modulate.a=0
	pagina=preload("res://interfaz/narrativa/pagina_de_vinetas.gd").new();add_child(pagina);avanzar=pagina.avanzar
	pagina.solicitar_avance.connect(_avanzar);avanzar.disabled=true;fase_cambiada.emit(fase)
	if Guardado.nombre_protagonista.is_empty():_terminar.call_deferred(false)
func _process(delta: float) -> void:
	if get_window().has_focus() or DisplayServer.get_name()=="headless":avanzar_tiempo(delta)
func _cambiar_fase(nueva: StringName) -> void:fase=nueva;tiempo_fase=0;fase_cambiada.emit(fase)
func avanzar_tiempo(delta: float) -> void:
	if _despachada:return
	tiempo_fase+=maxf(0,delta);pagina.avanzar_tiempo(delta)
	match fase:
		&"silencio":
			if tiempo_fase>=ajustes.silencio_inicial:_cambiar_fase(&"revelacion")
		&"revelacion":
			if tiempo_fase>=ajustes.revelacion:_mostrar_siguiente()
		&"dialogo",&"reintentar_cierre":
			var bloqueado:=avanzar.disabled;avanzar.disabled=tiempo_fase<ajustes.pausa_de_lectura or not pagina.terminada_aparicion()
			if bloqueado and not avanzar.disabled:avanzar.grab_focus()
		&"cambio_pagina":
			pagina.modulate.a=1-smoothstep(0,1,clampf(tiempo_fase/ajustes.cambio_de_pagina,0,1))
			if tiempo_fase>=ajustes.cambio_de_pagina:pagina.cargar_pagina("despertar");_mostrar_siguiente()
		&"cierre":
			var p:=clampf(tiempo_fase/maxf(.001,ajustes.fundido_final),0,1)
			pagina.expansion=smoothstep(0,.6,p);pagina.modulate.a=1-smoothstep(.6,1,p);pagina.actualizar_ui();pagina.queue_redraw()
			if p>=1:_finalizar_vision()
func _mostrar_siguiente() -> void:
	_cambiar_fase(&"dialogo");pagina.revelar(pagina.mostradas);avanzar.disabled=true
func _avanzar() -> void:
	if avanzar.disabled or _despachada:return
	if fase==&"reintentar_cierre":_finalizar_vision();return
	if fase!=&"dialogo":return
	if pagina.mostradas<pagina.datos.paneles.size():_mostrar_siguiente()
	elif pagina.tipo=="primera":_cambiar_fase(&"cambio_pagina");avanzar.disabled=true
	else:_cambiar_fase(&"cierre");avanzar.disabled=true;fondo.ajustes.probabilidad_resonancia=0;fondo._grupo_ya_sono=true
func _finalizar_vision() -> void:
	var anterior:=Guardado.primera_vision_completada;Guardado.primera_vision_completada=true
	if not Guardado.guardar_inicio():
		Guardado.primera_vision_completada=anterior;_cambiar_fase(&"reintentar_cierre");pagina.mostrar_error("Volvé a pulsar para reintentar el cierre.");avanzar.disabled=true;return
	_cambiar_fase(&"final");_terminar(true)
func _terminar(continuar_aventura: bool) -> void:
	if _despachada or (continuar_aventura and fase!=&"final"):return
	_despachada=true;set_process(false);fondo.resonancia.stop();terminada.emit(continuar_aventura)
func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_echo():return
	if evento.is_action_pressed(&"ui_cancel"):_terminar(false);get_viewport().set_input_as_handled()
