extends Control
## Presentación de lectura manual con ampliación del último panel y confirmación persistente.
signal terminada(completa: bool)
## Negro inicial antes de revelar el primer panel.
@export_range(.1,3,.1) var silencio_inicial := 1.0
## Pausa mínima antes de habilitar la siguiente interacción.
@export_range(0,2,.05) var pausa_de_lectura := 0.0
## Ampliación de la salvación y fundido de regreso al recorrido.
@export_range(.5,6,.1) var duracion_cierre := 2.5
var confirmar_cierre: Callable
## Deja preparada la toma 3D bajo la imagen ya ampliada. Devuelve si puede fundir con ella.
var preparar_empalme: Callable
var tipo_pagina := "segunda"
var archivo_paginas := ""
var permitir_cancelar := true
var pagina: Control
var fase := "silencio"
var tiempo := 0.0
var _terminada := false
var _empalme_iniciado := false

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	pagina=preload("res://interfaz/narrativa/pagina_de_vinetas.gd").new()
	pagina.tipo=tipo_pagina
	if not archivo_paginas.is_empty():pagina.archivo_paginas=archivo_paginas
	add_child(pagina)
	pagina.solicitar_avance.connect(_avanzar);pagina.avanzar.disabled=true

func _process(delta: float) -> void:
	if get_window().has_focus() or DisplayServer.get_name()=="headless":avanzar_tiempo(delta)

func avanzar_tiempo(delta: float) -> void:
	if _terminada:return
	var transcurrido:=maxf(0,delta)
	tiempo+=transcurrido;pagina.avanzar_tiempo(transcurrido)
	match fase:
		"silencio":
			if tiempo>=silencio_inicial:
				fase="lectura";tiempo=0;pagina.revelar(0)
				pagina.habilitar_avance(pausa_de_lectura<=0)
		"lectura","error":
			pagina.habilitar_avance(tiempo>=pausa_de_lectura)
		"cierre":
			pagina.avanzar.disabled=true
			var p:=clampf(tiempo/duracion_cierre,0,1)
			# Las palabras se retiran antes de ampliar la visión de la salvación.
			pagina.opacidad_dialogos=1-smoothstep(0,.18,p)
			pagina.expansion=smoothstep(.18,.72,p)
			if p>=.72 and preparar_empalme.is_valid() and not _empalme_iniciado:
				_empalme_iniciado=true
				pagina.fondo_transparente=preparar_empalme.call()
			var inicio_del_fundido:=.76 if pagina.fondo_transparente else .72
			pagina.modulate.a=1-smoothstep(inicio_del_fundido,1,p)
			pagina.actualizar_ui();pagina.queue_redraw()
			if p>=1:_confirmar()

func _avanzar() -> void:
	if _terminada or pagina.avanzar.disabled or fase not in ["lectura","error"]:return
	if fase=="error":_confirmar();return
	tiempo=0
	pagina.completar_aparicion()
	if pagina.mostradas<pagina.datos.paneles.size():
		pagina.revelar(pagina.mostradas)
		pagina.habilitar_avance(pausa_de_lectura<=0)
	else:
		fase="cierre"
		pagina.habilitar_avance(false)

func _confirmar() -> void:
	if not confirmar_cierre.is_valid() or not confirmar_cierre.call():
		reintentar_cierre(confirmar_cierre)
		return
	_terminada=true;pagina.avanzar.disabled=true;terminada.emit(true)

func reintentar_cierre(confirmacion: Callable) -> void:
	confirmar_cierre=confirmacion
	_terminada=false;fase="error";tiempo=0;pagina.avanzar.disabled=true
	show()
	pagina.mostrar_error("Volvé a pulsar para reintentar el guardado.")

func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed(&"ui_cancel") and not evento.is_echo() and not _terminada:
		get_viewport().set_input_as_handled()
		if permitir_cancelar:
			_terminada=true;terminada.emit(false)
