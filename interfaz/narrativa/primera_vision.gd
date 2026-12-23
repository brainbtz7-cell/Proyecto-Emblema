extends Control
## Conserva identidad, guardado y señal del menú; cambia la presentación a cómic acumulativo.
signal terminada(continuar_aventura: bool)
signal fase_cambiada(fase: StringName)
@export var ajustes: Resource=preload("res://interfaz/narrativa/ajustes_primera_vision.tres")
const NOMBRE=preload("res://interfaz/narrativa/nombre_de_personaje.gd")
var pagina: Control
var fondo: TextureRect
var nombre: LineEdit
var confirmar: Button
var aviso: Label
var avanzar: Button
var fase: StringName=&"silencio"
var tiempo_fase:=0.0
var _indice:=0
var _nombre_confirmado:=false
var _despachada:=false

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT);mouse_filter=MOUSE_FILTER_STOP
	fondo=load("res://interfaz/menu/fondo_cueva.gd").new();fondo.ajustes=preload("res://interfaz/menu/ajustes_cueva.tres").duplicate();fondo.ajustes.titulo_habilitado=false;add_child(fondo);fondo.titulo.hide();fondo.modulate.a=0
	pagina=preload("res://interfaz/narrativa/pagina_de_vinetas.gd").new();add_child(pagina)
	nombre=pagina.nombre;confirmar=pagina.confirmar;aviso=pagina.aviso;avanzar=pagina.avanzar
	pagina.solicitar_avance.connect(_avanzar);pagina.confirmar_identidad.connect(_confirmar_nombre.bind())
	_nombre_confirmado=not Guardado.nombre_protagonista.is_empty();avanzar.disabled=true
	fase_cambiada.emit(fase)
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
			if tiempo_fase>=ajustes.revelacion:_mostrar_linea(0)
		&"dialogo",&"respuesta",&"invitacion",&"despertar",&"reintentar_cierre":
			var estaba_bloqueado:=avanzar.disabled
			avanzar.disabled=tiempo_fase<ajustes.pausa_de_lectura or not pagina.terminada_aparicion()
			if estaba_bloqueado and not avanzar.disabled:avanzar.grab_focus()
		&"cierre":
			var p:=clampf(tiempo_fase/maxf(.001,ajustes.fundido_final),0,1)
			pagina.expansion=smoothstep(0,.6,p);pagina.modulate.a=1-smoothstep(.6,1,p);pagina.actualizar_ui();pagina.queue_redraw()
			if p>=1:_finalizar_vision()
func _mostrar_linea(indice: int) -> void:
	_indice=indice;_cambiar_fase(&"dialogo");pagina.revelar(indice);avanzar.disabled=true;avanzar.grab_focus()
func _avanzar() -> void:
	if avanzar.disabled or _despachada:return
	match fase:
		&"dialogo":
			if _indice<2:_mostrar_linea(_indice+1)
			elif _nombre_confirmado:_mostrar_respuesta()
			else:_pedir_nombre()
		&"respuesta":_cambiar_fase(&"invitacion");pagina.revelar(3);avanzar.disabled=true
		&"invitacion":_cambiar_fase(&"despertar");pagina.revelar(4);avanzar.disabled=true
		&"despertar":_iniciar_cierre()
		&"reintentar_cierre":_finalizar_vision()
func _pedir_nombre() -> void:
	_cambiar_fase(&"nombre");pagina.pedir_nombre();aviso.text="Hasta 24 caracteres."
func _confirmar_nombre(texto := "") -> void:
	if fase!=&"nombre" or _nombre_confirmado or _despachada:return
	var elegido:=NOMBRE.normalizar(nombre.text if texto.is_empty() else texto)
	if not NOMBRE.es_valido(elegido):aviso.text="Usá un nombre que empiece con una letra, de hasta 24 caracteres.";nombre.grab_focus();return
	var anterior:=Guardado.nombre_protagonista;Guardado.nombre_protagonista=elegido
	if not Guardado.guardar_inicio():Guardado.nombre_protagonista=anterior;aviso.text="No se pudo guardar tu nombre. Volvé a intentar.";return
	_nombre_confirmado=true;_mostrar_respuesta()
func _mostrar_respuesta() -> void:
	_cambiar_fase(&"respuesta");pagina.responder(Guardado.nombre_protagonista);avanzar.disabled=true
func _iniciar_cierre() -> void:
	if not _nombre_confirmado or fase==&"cierre" or _despachada:return
	_cambiar_fase(&"cierre");avanzar.disabled=true;fondo.ajustes.probabilidad_resonancia=0;fondo._grupo_ya_sono=true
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
