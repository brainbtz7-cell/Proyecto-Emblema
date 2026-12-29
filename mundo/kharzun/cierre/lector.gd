extends Control
## Dos páginas acumulativas. Cada avance requiere confirmación persistente antes de revelarse.
signal finalizada
var ajustes: Resource
var guardar_paso: Callable
var indice_pagina:=0
var restaurar_mostradas:=0
var pagina: Control
var fase:="espera"
var tiempo:=0.0
var pausada:=false
var _velo_pausa: ColorRect
var _pendiente:=""
var _valor_pendiente:=0
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT);mouse_filter=MOUSE_FILTER_STOP
	pagina=preload("res://interfaz/narrativa/pagina_de_vinetas.gd").new();pagina.archivo_paginas=ajustes.archivo_paginas;pagina.tipo="denuncia" if indice_pagina==0 else "huida";pagina.duracion_aparicion=ajustes.aparicion;add_child(pagina)
	pagina.solicitar_avance.connect(_avanzar);pagina.avanzar.disabled=true
	for i in restaurar_mostradas:pagina.revelar(i);pagina.avanzar_tiempo(ajustes.aparicion)
	if restaurar_mostradas>0:fase="lectura"
	_velo_pausa=ColorRect.new();_velo_pausa.color=Color(0,0,0,.86);_velo_pausa.set_anchors_and_offsets_preset(PRESET_FULL_RECT);add_child(_velo_pausa);_velo_pausa.hide()
	var texto:=Label.new();texto.text="Secuencia en pausa · Esc para continuar";texto.set_anchors_and_offsets_preset(PRESET_FULL_RECT);texto.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;texto.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;texto.add_theme_font_override("font",pagina.FUENTE);texto.add_theme_font_size_override("font_size",24);_velo_pausa.add_child(texto)
func _process(delta: float) -> void:
	if get_window().has_focus() or DisplayServer.get_name()=="headless":avanzar_tiempo(delta)
func avanzar_tiempo(delta: float) -> void:
	if pausada:return
	tiempo+=maxf(0,delta);pagina.avanzar_tiempo(delta)
	match fase:
		"espera":
			if tiempo>=ajustes.espera_inicial:_ejecutar("panel",1)
		"lectura","error_guardado","error_traslado":
			pagina.habilitar_avance(tiempo>=ajustes.pausa_lectura)
		"cambio":
			pagina.avanzar.disabled=true;pagina.modulate.a=1-smoothstep(0,1,clampf(tiempo/ajustes.cambio_pagina,0,1))
			if tiempo>=ajustes.cambio_pagina:
				indice_pagina=1;pagina.cargar_pagina("huida");tiempo=0;fase="espera"
		"cierre":
			pagina.avanzar.disabled=true
			var p:=clampf(tiempo/ajustes.fundido_final,0,1);pagina.expansion=smoothstep(0,.6,p);pagina.modulate.a=1-smoothstep(.6,1,p);pagina.actualizar_ui();pagina.queue_redraw()
			if p>=1:fase="traslado";finalizada.emit()
func _avanzar() -> void:
	if pausada or pagina.avanzar.disabled:return
	if fase=="error_guardado":_ejecutar(_pendiente,_valor_pendiente);return
	if fase=="error_traslado":fase="cierre";tiempo=0;return
	if fase!="lectura":return
	pagina.completar_aparicion()
	if pagina.mostradas<pagina.datos.paneles.size():_ejecutar("panel",pagina.mostradas+1)
	elif indice_pagina==0:_ejecutar("denuncia",0)
	else:fase="cierre";tiempo=0;pagina.avanzar.disabled=true
func _ejecutar(accion: String,valor: int) -> void:
	_pendiente=accion;_valor_pendiente=valor;tiempo=0;pagina.avanzar.disabled=true
	if not guardar_paso.is_valid() or not guardar_paso.call(accion,valor):
		fase="error_guardado";pagina.mostrar_error("No se pudo guardar el avance. Pulsá para reintentar.");return
	pagina._error_visible=false
	if accion=="panel":
		pagina.revelar(valor-1);fase="lectura"
		pagina.habilitar_avance(ajustes.pausa_lectura<=0)
	else:fase="cambio"
func mostrar_error_traslado(texto: String) -> void:
	fase="error_traslado";tiempo=0;pagina.modulate.a=1;pagina.mostrar_error(texto+" Pulsá para reintentar.")
func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_echo():return
	if evento.is_action_pressed(&"ui_cancel") and fase!="traslado":
		pausada=not pausada;_velo_pausa.visible=pausada;pagina.avanzar.disabled=pausada;get_viewport().set_input_as_handled()
