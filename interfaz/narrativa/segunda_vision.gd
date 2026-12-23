extends Control
## Segunda visión: mismo lector, composición propia y confirmación persistente al cerrar.
signal terminada(completa: bool)
## Pausa mínima de lectura antes de habilitar la siguiente interacción.
@export_range(.1,2,.05) var pausa_de_lectura := .9
## Duración de la ampliación y fundido de regreso al coliseo.
@export_range(.5,6,.1) var duracion_cierre := 2.5
var confirmar_cierre: Callable
var pagina: Control
var fase := "lectura"
var tiempo := 0.0
var _terminada := false
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	pagina=preload("res://interfaz/narrativa/pagina_de_vinetas.gd").new();pagina.tipo="segunda";add_child(pagina);pagina.solicitar_avance.connect(_avanzar);pagina.revelar(0);pagina.avanzar.disabled=true
func _process(delta: float) -> void:
	if get_window().has_focus() or DisplayServer.get_name()=="headless":avanzar_tiempo(delta)
func avanzar_tiempo(delta: float) -> void:
	if _terminada:return
	tiempo+=maxf(0,delta);pagina.avanzar_tiempo(delta)
	var estaba_bloqueado: bool=pagina.avanzar.disabled
	pagina.avanzar.disabled=tiempo<pausa_de_lectura or not pagina.terminada_aparicion()
	if estaba_bloqueado and not pagina.avanzar.disabled:pagina.avanzar.grab_focus()
	if fase=="cierre":
		pagina.avanzar.disabled=true
		var p:=clampf(tiempo/duracion_cierre,0,1);pagina.expansion=smoothstep(0,.6,p);pagina.modulate.a=1-smoothstep(.6,1,p);pagina.actualizar_ui();pagina.queue_redraw()
		if p>=1:_confirmar()
func _avanzar() -> void:
	if _terminada or pagina.avanzar.disabled or fase=="cierre":return
	if fase=="error":_confirmar();return
	tiempo=0;pagina.avanzar.disabled=true
	if pagina.mostradas<5:pagina.revelar(pagina.mostradas)
	else:fase="cierre"
func _confirmar() -> void:
	if not confirmar_cierre.is_valid() or not confirmar_cierre.call():
		fase="error";tiempo=0;pagina.mostrar_error("Volvé a pulsar para reintentar el guardado.");return
	_terminada=true;terminada.emit(true)
func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed(&"ui_cancel") and not evento.is_echo() and not _terminada:
		_terminada=true;terminada.emit(false);get_viewport().set_input_as_handled()
