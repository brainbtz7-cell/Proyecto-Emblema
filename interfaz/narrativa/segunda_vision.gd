extends Control
## Segunda visión aprobada: seis viñetas, lectura manual y confirmación persistente.
signal terminada(completa: bool)
## Negro inicial antes de revelar el primer panel.
@export_range(.1,3,.1) var silencio_inicial := 1.0
## Pausa mínima antes de habilitar la siguiente interacción.
@export_range(.1,2,.05) var pausa_de_lectura := .9
## Ampliación y fundido de regreso al coliseo.
@export_range(.5,6,.1) var duracion_cierre := 2.5
var confirmar_cierre: Callable
var pagina: Control
var fase := "silencio"
var tiempo := 0.0
var _terminada := false

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	pagina=preload("res://interfaz/narrativa/pagina_de_vinetas.gd").new()
	pagina.tipo="segunda";add_child(pagina)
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
		"lectura","error":
			var estaba_bloqueado: bool=pagina.avanzar.disabled
			pagina.avanzar.disabled=tiempo<pausa_de_lectura or not pagina.terminada_aparicion()
			if estaba_bloqueado and not pagina.avanzar.disabled:pagina.avanzar.grab_focus()
		"cierre":
			pagina.avanzar.disabled=true
			var p:=clampf(tiempo/duracion_cierre,0,1)
			# Las palabras se retiran antes de que el coliseo cubra sus antiguos paneles.
			pagina.opacidad_dialogos=1-smoothstep(0,.18,p)
			pagina.expansion=smoothstep(.18,.72,p);pagina.modulate.a=1-smoothstep(.72,1,p)
			pagina.actualizar_ui();pagina.queue_redraw()
			if p>=1:_confirmar()

func _avanzar() -> void:
	if _terminada or pagina.avanzar.disabled or fase not in ["lectura","error"]:return
	if fase=="error":_confirmar();return
	tiempo=0;pagina.avanzar.disabled=true
	if pagina.mostradas<pagina.datos.paneles.size():pagina.revelar(pagina.mostradas)
	else:fase="cierre"

func _confirmar() -> void:
	if not confirmar_cierre.is_valid() or not confirmar_cierre.call():
		fase="error";tiempo=0;pagina.avanzar.disabled=true
		pagina.mostrar_error("Volvé a pulsar para reintentar el guardado.");return
	_terminada=true;pagina.avanzar.disabled=true;terminada.emit(true)

func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed(&"ui_cancel") and not evento.is_echo() and not _terminada:
		_terminada=true;terminada.emit(false);get_viewport().set_input_as_handled()
