class_name MenuDePausa
extends Control
## Fuente de portada con tamaños de lectura; conserva los paneles de partida.
@export var tipografia: Resource=preload("res://interfaz/menu/tipografia_partida.tres")

signal volver
signal reiniciar
signal pedir_inventario
signal pedir_mapa

const DIARIO := 0
const CONTROLES := 1
const PARTIDA := 2
const COMPANEROS := 3
const FICHA := 4
var _ficha: VBoxContainer
var _boton_ficha: Button
var _companeros: VBoxContainer
var _boton_companeros: Button

var pagina := PARTIDA

@onready var _diario: VBoxContainer = $Caja/Columna/Cuerpo/Interior/Paginas/Diario
@onready var _lista: VBoxContainer = $Caja/Columna/Cuerpo/Interior/Paginas/Diario/Lista
@onready var _controles: PanelDeControles = $Caja/Columna/Cuerpo/Interior/Paginas/Controles
@onready var _interior: ScrollContainer = $Caja/Columna/Cuerpo/Interior
@onready var _boton_diario: Button = $Caja/Columna/Cuerpo/Menu/Diario
@onready var _boton_controles: Button = $Caja/Columna/Cuerpo/Menu/Controles
@onready var _desplazar: Label = $Caja/Columna/Pie/Desplazar
@onready var _partida: VBoxContainer = $Caja/Columna/Cuerpo/Interior/Paginas/Partida
@onready var _boton_partida: Button = $Caja/Columna/Cuerpo/Menu/Partida
@onready var _guardar: Button = _partida.get_node("Acciones/Guardar")
@onready var _borrar: Button = _partida.get_node("Acciones/Borrar")
@onready var _estado_partida: Label = _partida.get_node("Estado")
@onready var _confirmacion: VBoxContainer = _partida.get_node("Confirmacion")
@onready var _cancelar: Button = _confirmacion.get_node("Botones/Cancelar")
@onready var _confirmar: Button = _confirmacion.get_node("Botones/Confirmar")
@onready var _cerrar: Label = $Caja/Columna/Pie/Cerrar


func _ready() -> void:
	theme=tipografia.crear_tema(theme)
	_crear_companeros()
	_crear_ficha()
	var menu: VBoxContainer=$Caja/Columna/Cuerpo/Menu
	for entrada in [{"nombre":"Inventario","senal":pedir_inventario},{"nombre":"Mapa","senal":pedir_mapa}]:
		var boton:=Button.new()
		boton.name=entrada.nombre
		boton.text=entrada.nombre
		menu.add_child(boton)
		boton.pressed.connect(entrada.senal.emit)
	_boton_partida.text="Pausa"
	$Caja/Columna/Cabecera/Volver.pressed.connect(volver.emit)
	_boton_diario.pressed.connect(mostrar_pagina.bind(DIARIO))
	_boton_controles.pressed.connect(mostrar_pagina.bind(CONTROLES))
	Encargos.cambiado.connect(_actualizar_diario)
	_boton_partida.pressed.connect(mostrar_pagina.bind(PARTIDA))
	_guardar.icon = preload("res://interfaz/iconos/guardar.svg")
	_guardar.pressed.connect(_guardar_partida)
	_borrar.pressed.connect(_pedir_borrado)
	_cancelar.pressed.connect(cancelar_borrado)
	_confirmar.pressed.connect(_borrar_partida)
	Guardado.cambiado.connect(_actualizar_partida)


func mostrar_pagina(destino: int) -> void:
	cancelar_borrado()
	pagina = destino
	_diario.visible = pagina == DIARIO
	_controles.visible = pagina == CONTROLES
	_partida.visible = pagina == PARTIDA
	_companeros.visible = pagina == COMPANEROS
	_ficha.visible = pagina == FICHA
	_boton_ficha.set_pressed_no_signal(pagina == FICHA)
	if pagina == FICHA:_actualizar_ficha()
	_boton_companeros.set_pressed_no_signal(pagina == COMPANEROS)
	if pagina == COMPANEROS:_actualizar_companeros()
	_boton_partida.set_pressed_no_signal(pagina == PARTIDA)
	_boton_diario.set_pressed_no_signal(pagina == DIARIO)
	_boton_controles.set_pressed_no_signal(pagina == CONTROLES)
	if pagina == DIARIO:
		_actualizar_diario()
	elif pagina == PARTIDA:
		_actualizar_partida()
	_interior.scroll_vertical = 0
	var botones: Array[Button] = [_boton_diario, _boton_controles, _boton_partida, _boton_companeros, _boton_ficha]
	botones[pagina].grab_focus()
	actualizar_atajos()


func actualizar_atajos() -> void:
	if not visible:
		return
	_cerrar.text = "%s  Volver" % Interfaz.tecla(&"pausar", Interfaz.con_mando)
	_desplazar.text = "Palanca derecha para desplazar" if Interfaz.con_mando else "Rueda o Re Pág / Av Pág para desplazar"


func _process(delta: float) -> void:
	if visible and Interfaz.con_mando:
		var eje := Input.get_axis(&"camara_arriba", &"camara_abajo")
		_interior.scroll_vertical += roundi(eje * delta * 470.0)


func _unhandled_input(evento: InputEvent) -> void:
	if not visible:
		return
	if evento.is_action_pressed(&"ui_page_down"):
		_interior.scroll_vertical += roundi(_interior.size.y * 0.85)
		get_viewport().set_input_as_handled()
	elif evento.is_action_pressed(&"ui_page_up"):
		_interior.scroll_vertical -= roundi(_interior.size.y * 0.85)
		get_viewport().set_input_as_handled()


func _actualizar_diario() -> void:
	if not visible or pagina != DIARIO:
		return
	var desplazamiento := _interior.scroll_vertical
	_vaciar(_lista)
	var protagonista := get_tree().get_first_node_in_group("protagonista") as Node3D
	if protagonista!=null and protagonista.estilo_de_pelea is EstiloDelExplorador:
		var explorador: EstiloDelExplorador=protagonista.estilo_de_pelea
		_lista.add_child(_rotulo("Cacerías de clase · Explorador",&"Enfasis"))
		for completadas in [false,true]:
			var fichas: Array[Resource]=[]
			for ficha: Resource in explorador.kit.definiciones_de_caceria:
				if explorador.cacerias.completada(str(ficha.clave))!=completadas:continue
				if explorador.cacerias.visible_en_diario(ficha):fichas.append(ficha)
			if not fichas.is_empty():_lista.add_child(_rotulo("Completadas" if completadas else "Pendientes",&"Etiqueta"))
			for ficha: Resource in fichas:_lista.add_child(_rotulo(explorador.cacerias.resumen_de(ficha,protagonista.nivel_de_prueba),&"Confirmado" if completadas else &"Secundario"))
		_lista.add_child(_rotulo("Las victorias cuentan también para los encargos activos. La recompensa de clase se aprende automáticamente; no entrega EXP adicional.",&"Secundario"))
	var previa: CadenaDeEncargos
	for cadena: CadenaDeEncargos in Encargos.catalogo.cadenas:
		var habilitada := previa==null or Encargos.cadena_completa(previa)
		var iniciada := false
		for id: StringName in cadena.encargos:
			if Encargos.iniciada(load("res://encargos/%s.tres"%id)):iniciada = true
		if habilitada or iniciada:
			_lista.add_child(_rotulo("%s · %d/%d encargos entregados" % [cadena.nombre,Encargos.entregados_de(cadena),cadena.encargos.size()],&"Enfasis"))
			_lista.add_child(_rotulo("Las nuevas tandas aparecen al entregar la anterior. Completá las siete entregas para acceder a Puerto Albor." if previa==null else "Las nuevas ofertas aparecen al entregar los encargos de su tanda. Cada anuncio indica el solicitante y su lugar de entrega.",&"Secundario"))
			for oferta: Encargo in Encargos.ofertas_de(cadena):
				if oferta.oculto_hasta_iniciar or oferta.inicio_en_evento:continue
				_lista.add_child(_rotulo(("Consulta pendiente · %s — Hablá con %s."%[oferta.titulo,oferta.contacto_previo]) if Encargos.consulta_pendiente(oferta) else "Disponible en el tablón · %s"%oferta.titulo,&"Confirmado"))
		previa = cadena
	var historial := Encargos.historial()
	if historial.is_empty():
		_lista.add_child(_rotulo("Todavía no aceptaste encargos. Consultá el tablón del pueblo: los anuncios indican si hace falta hablar con el solicitante.", &"Secundario"))
		return
	var en_curso := Encargos.en_curso()
	if not en_curso.is_empty():
		_lista.add_child(_rotulo("En curso · %d" % en_curso.size(), &"Etiqueta"))
	for encargo in en_curso:
		_agregar_encargo(encargo)
	var entregados := historial.size() - en_curso.size()
	if entregados > 0:
		_lista.add_child(_rotulo("Entregados · %d" % entregados, &"Etiqueta"))
	for encargo in historial:
		if Encargos.estado_de(encargo) == Encargos.Estado.COMPLETADO:
			_agregar_encargo(encargo)
	_interior.set_deferred("scroll_vertical", desplazamiento)


func _agregar_encargo(encargo: Encargo) -> void:
	var ficha := PanelContainer.new()
	ficha.name = String(encargo.id)
	ficha.theme_type_variation = &"PanelBitacoraDeLaVoz" if encargo.de_la_voz else &"PanelBitacora"
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override(&"separation", 5)
	var estado := Encargos.estado_de(encargo)
	var nombre := _rotulo(encargo.titulo, &"EnfasisDeLaVoz" if encargo.de_la_voz else &"Enfasis")
	var resumen := _rotulo("", &"Secundario")
	var nota := ""
	match estado:
		Encargos.Estado.ACTIVO:
			resumen.text = "%s  ·  %d/%d" % [encargo.objetivo, Encargos.avance_de(encargo), encargo.cantidad]
			nota = Encargos.siguiente_paso(encargo)
		Encargos.Estado.CUMPLIDO:
			resumen.text = "Objetivo cumplido  ·  "+encargo.texto_de_entrega()
			resumen.theme_type_variation = &"Confirmado"
		Encargos.Estado.COMPLETADO:
			resumen.text = "Entregado"
			resumen.theme_type_variation = &"Confirmado"
			nota = encargo.cierre
	columna.add_child(nombre)
	columna.add_child(resumen)
	if estado == Encargos.Estado.ACTIVO:
		var progreso := ProgressBar.new()
		if encargo.de_la_voz:
			progreso.theme_type_variation = &"ProgresoDeLaVoz"
		progreso.custom_minimum_size.y = 5.0
		progreso.mouse_filter = Control.MOUSE_FILTER_IGNORE
		progreso.show_percentage = false
		progreso.max_value = encargo.cantidad
		progreso.value = Encargos.avance_de(encargo)
		columna.add_child(progreso)
	if not nota.is_empty():
		columna.add_child(_rotulo(nota, &"Secundario"))
	ficha.add_child(columna)
	_lista.add_child(ficha)


func _rotulo(texto: String, estilo: StringName) -> Label:
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.theme_type_variation = estilo
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return rotulo


func _vaciar(contenedor: Container) -> void:
	for hijo in contenedor.get_children():
		contenedor.remove_child(hijo)
		hijo.queue_free()


func _guardar_partida() -> void:
	Guardado.guardar()
	_actualizar_partida()


func _actualizar_partida() -> void:
	_estado_partida.text = Guardado.ultimo_mensaje
	if not Guardado.fecha.is_empty():
		_estado_partida.text += "\nÚltimo guardado: " + Guardado.fecha
	_borrar.disabled = not Guardado.hay_partida()


func _pedir_borrado() -> void:
	_confirmacion.show()
	_guardar.disabled = true
	_borrar.disabled = true
	_cancelar.grab_focus()


## Esc primero cancela el borrado; otro toque vuelve al juego.
func cancelar_borrado() -> bool:
	if not is_node_ready() or not _confirmacion.visible:
		return false
	_confirmacion.hide()
	_guardar.disabled = false
	_actualizar_partida()
	_borrar.grab_focus()
	return true


func _borrar_partida() -> void:
	if Guardado.borrar():
		cancelar_borrado()
		reiniciar.emit()
	else:
		cancelar_borrado()

func _crear_ficha() -> void:
	_boton_ficha=Button.new()
	_boton_ficha.name="Ficha"
	_boton_ficha.text="Ficha"
	_boton_ficha.toggle_mode=true
	_boton_ficha.custom_minimum_size.y=44
	$Caja/Columna/Cuerpo/Menu.add_child(_boton_ficha)
	_boton_ficha.pressed.connect(mostrar_pagina.bind(FICHA))
	_ficha=VBoxContainer.new()
	_ficha.name="Ficha"
	_ficha.add_theme_constant_override("separation",7)
	_ficha.hide()
	$Caja/Columna/Cuerpo/Interior/Paginas.add_child(_ficha)

func _actualizar_ficha() -> void:
	_vaciar(_ficha)
	var jugador := get_tree().get_first_node_in_group("protagonista")
	if jugador==null or not jugador.has_method("configurar_duelo"):return
	var atributos: Script=load("res://interfaz/ficha_de_atributos.gd")
	var actor: RefCounted=atributos.preparar(jugador,get_tree())
	var nombre := Guardado.nombre_protagonista if not Guardado.nombre_protagonista.is_empty() else "Portavoz"
	_ficha.add_child(_rotulo(nombre,&"Enfasis"))
	_ficha.add_child(_rotulo("%s · %s · Nivel %d"%[actor.datos.get("class","Guerrero"),actor.datos.variant,actor.datos.level],&"Secundario"))
	for dato: Dictionary in atributos.filas(actor):
		var fila := _rotulo("%s   %s"%[dato.titulo,dato.valor],&"Etiqueta")
		fila.name=str(dato.id).capitalize()
		if dato.id==actor.datos.offensiveAttribute:fila.text+="  ·  Principal"
		fila.mouse_filter=Control.MOUSE_FILTER_PASS
		fila.tooltip_text=atributos.descripcion(dato.id,actor)
		_ficha.add_child(fila)

func _crear_companeros() -> void:
	_boton_companeros = Button.new()
	_boton_companeros.text = "Compañeros"
	_boton_companeros.toggle_mode = true
	_boton_companeros.custom_minimum_size.y = 44
	$Caja/Columna/Cuerpo/Menu.add_child(_boton_companeros)
	_boton_companeros.pressed.connect(mostrar_pagina.bind(COMPANEROS))
	_companeros = VBoxContainer.new()
	_companeros.name = "Companeros"
	_companeros.hide()
	$Caja/Columna/Cuerpo/Interior/Paginas.add_child(_companeros)

func _actualizar_companeros() -> void:
	_vaciar(_companeros)
	_companeros.add_child(_rotulo("Compañeros de viaje",&"Enfasis"))
	var encontrados := false
	for animal: Node in get_tree().get_nodes_in_group("acompanantes_domador"):
		encontrados = true
		var cacerias: CaceriasDelExplorador = animal.jugador.estilo_de_pelea.cacerias
		var nombre: String = animal.jugador.nombre_whiskerwolf
		_companeros.add_child(_rotulo(nombre if not nombre.is_empty() else "Compañero sin nombre",&"Enfasis"))
		_companeros.add_child(_rotulo("Te acompaña en tierra y en el agua. No tiene un turno ni una barra de vida propios.",&"Secundario"))
		_companeros.add_child(_rotulo("Vínculo activo: acompaña Rastreo, tus básicos —que renuevan la marca— y las órdenes aprendidas." if cacerias.vinculo else "Compañero pasivo. Completá Rastros de Salbruma para desbloquear Vínculo de Persecución.",&"Secundario"))
	for companero: Node in get_tree().get_nodes_in_group("acompanantes"):
		if not companero.get("unido"):continue
		encontrados = true
		var retrato := TextureRect.new()
		retrato.texture = preload("res://interfaz/retrato_bardo.tres")
		retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		retrato.custom_minimum_size = Vector2(100,108)
		_companeros.add_child(retrato)
		_companeros.add_child(_rotulo(companero.nombre,&"Enfasis"))
		_companeros.add_child(_rotulo("Una sola canción activa. Se conserva al guardar y se aplica al próximo combate.",&"Secundario"))
		for id: StringName in [&"iniciativa",&"ataque"]:
			var boton := Button.new()
			boton.text = ("✓ " if companero.cancion==id else "")+companero.canciones.nombre_de(id)
			boton.tooltip_text = companero.canciones.descripcion_de(id)
			boton.disabled = companero.cancion==id or Interfaz.combate.visible or Interfaz.en_secuencia or Interfaz.en_travesia
			boton.pressed.connect(_cambiar_cancion.bind(companero,id))
			_companeros.add_child(boton)
			_companeros.add_child(_rotulo(companero.canciones.descripcion_de(id),&"Secundario"))
	for companero: Node in get_tree().get_nodes_in_group("companeros_narrativos"):
		if not companero.get("unido"):continue
		encontrados=true
		_companeros.add_child(_rotulo(companero.nombre,&"Enfasis"))
		_companeros.add_child(_rotulo("Ayudó a reconstruir Riscabruna y ahora comparte tu camino.",&"Secundario"))
	for obra: Node in get_tree().get_nodes_in_group("companeros_narrativos"):
		if obra.vinculo_roto:_companeros.add_child(_rotulo("Agrediste al remanente. El Maestro de obras no viajará con vos durante este acto.",&"Secundario"))
		if obra.respaldo>=0:_companeros.add_child(_rotulo("Riscabruna: respaldaste públicamente el reclamo." if obra.respaldo==0 else "Riscabruna: pediste aplazar el reclamo. El constructor se queda con su pueblo.",&"Secundario"))
	if not encontrados:_companeros.add_child(_rotulo("No hay compañeros viajando con vos.",&"Secundario"))

func _cambiar_cancion(companero: Node,id: StringName) -> void:
	if is_instance_valid(companero) and companero.equipar_cancion(id):_actualizar_companeros()
