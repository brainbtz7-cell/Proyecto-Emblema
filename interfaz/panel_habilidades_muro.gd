class_name PanelHabilidadesMuro
extends VBoxContainer
signal aprendida
var _jugador: Node3D
var _lista: VBoxContainer
var _confirmacion: VBoxContainer
var _aviso: Label
var _pendiente := ""
var _hito := 0
var _cancelar_boton: Button
var _estilo_guerrero := ""

func _ready() -> void:
	_lista = VBoxContainer.new()
	_lista.add_theme_constant_override("separation",8)
	add_child(_lista)
	_confirmacion = VBoxContainer.new()
	add_child(_confirmacion)
	_aviso = Label.new()
	_aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirmacion.add_child(_aviso)
	var fila := HBoxContainer.new()
	_confirmacion.add_child(fila)
	for texto in ["Confirmar elección","Cancelar"]:
		var boton := Button.new()
		boton.text = texto
		fila.add_child(boton)
		boton.pressed.connect(_confirmar if texto == "Confirmar elección" else _cancelar)
		if texto=="Cancelar":_cancelar_boton=boton
	_cancelar()

func actualizar(jugador: Node3D) -> void:
	_jugador = jugador
	_cancelar()
	for hijo in _lista.get_children():
		_lista.remove_child(hijo)
		hijo.queue_free()
	if not jugador.estilo_de_pelea is EstiloConHitos:
		_actualizar_guerrero(jugador)
		return
	var estilo: EstiloConHitos = jugador.estilo_de_pelea
	_rotulo("%s · %s · Nivel %d\nInsignia permanente: %s." % [estilo.clase,estilo.nombre_estilo(),jugador.nivel_de_prueba,estilo.kit.nombres()[estilo.kit.insignia()]])
	if estilo is EstiloDelExplorador:
		_rotulo(estilo.kit.descripcion(estilo.kit.insignia()))
		_rotulo(estilo.cacerias.resumen(jugador.nivel_de_prueba))
		_rotulo("Las flechas aprendidas se equipan automáticamente. Se pueden usar sin En la mira y aprovechan sus bonos si está disponible." if estilo.estilo=="cazador" else "Las órdenes aprendidas por cacería se equipan automáticamente; requieren Rastreado. Veneno queda para una cacería futura.")
		var aprendidas: Array[String]=estilo.cacerias.recompensas_aprendidas(jugador.nivel_de_prueba)
		for ficha: Resource in estilo.kit.definiciones_de_caceria:
			var id: String=str(ficha.recompensa)
			var estado: String=("Pasiva aprendida" if id in estilo.kit.pasivas_caceria() else "Aprendida y equipada") if id in aprendidas else "Cacería: "+str(ficha.titulo)
			if ficha.encargo_de_desbloqueo!=&"" and not estilo.cacerias.visible_en_diario(ficha):estado="Se habilita al avanzar en los encargos."
			elif estilo.cacerias.completada(str(ficha.clave)) and jugador.nivel_de_prueba<int(ficha.nivel_minimo):estado="Aprendida; disponible en nivel %d."%ficha.nivel_minimo
			_rotulo("%s · %s"%[estilo.kit.nombres()[id],estado])
			if id in aprendidas:_rotulo(estilo.kit.descripcion(id))
	if estilo.kit.insignia_automatica():_rotulo(estilo.kit.descripcion(estilo.kit.insignia()))
	if estilo.kit.activas().is_empty() and not estilo is EstiloDelExplorador:_rotulo("Núcleo en prueba. Técnicas de niveles 2 y 4 pendientes de diseño.\n" + estilo.kit.descripcion(estilo.kit.insignia()))
	for hito: int in estilo.kit.activas():
		var elegida := str(estilo.elecciones.get(str(hito),""))
		_rotulo("Nivel %d · %s" % [hito,estilo.kit.nombres()[elegida] if not elegida.is_empty() else "Elegí una técnica" if jugador.nivel_de_prueba >= hito else "Bloqueado"])
		for id: String in estilo.kit.activas()[hito]:
			_opcion(id,hito,estilo.kit.descripcion(id),jugador.nivel_de_prueba < hito or not elegida.is_empty())
	if not estilo is EstiloDelExplorador:_rotulo("Nivel 3 · " + ("Pasivas pendientes de diseño" if estilo.kit.pasivas().is_empty() else estilo.kit.nombres()[estilo.pasiva] if not estilo.pasiva.is_empty() else "Elegí una pasiva"))
	for id: String in estilo.kit.pasivas():
		_opcion(id,3,estilo.kit.descripcion(id),jugador.nivel_de_prueba < 3 or not estilo.pasiva.is_empty())
	_rotulo("Nivel 4 · +1 a un atributo" + (" · " + estilo.atributo_nivel_4.capitalize() if not estilo.atributo_nivel_4.is_empty() else ""))
	var fila := HBoxContainer.new()
	_lista.add_child(fila)
	for id: String in estilo.kit.atributos:
		var boton := Button.new()
		boton.text = id.capitalize()
		boton.disabled = jugador.nivel_de_prueba < 4 or not estilo.atributo_nivel_4.is_empty()
		boton.pressed.connect(_elegir.bind(id,0))
		fila.add_child(boton)

func _actualizar_guerrero(jugador: Node3D) -> void:
	var estilo: EstiloDelGuerrero=jugador.estilo_de_pelea
	_estilo_guerrero=estilo.estilo
	var kit: KitGuerrero=preload("res://nucleo/combate/kit_guerrero_prueba.tres")
	_rotulo("Guerrero · %s · Nivel %d\nLas técnicas N2 se eligen con el instructor; las pasivas N3 conservan su pestaña. Buey se equipa en Posturas desde N4."%[estilo.nombre_estilo(),jugador.nivel_de_prueba])
	_rotulo("Nivel 4 · "+(estilo.nombre_tecnica(estilo.tecnica_n4()) if not estilo.tecnica_n4().is_empty() else "Elegí una técnica" if jugador.nivel_de_prueba>=4 else "Bloqueado"))
	for id: String in KitGuerrero.ALTERNATIVAS_N4[estilo.estilo]:
		_opcion_guerrero(id,4,estilo.nombre_tecnica(id),kit.descripcion(id),jugador.nivel_de_prueba<4 or not estilo.tecnica_n4().is_empty())
	_rotulo("Nivel 4 · +1 a un atributo para la clase"+(" · "+estilo.atributo_n4().capitalize() if not estilo.atributo_n4().is_empty() else ""))
	for id: String in ["fuerza","agilidad","arcana","resonancia","elocuencia"]:
		_opcion_guerrero(id,0,id.capitalize(),"+1 a "+id.capitalize(),jugador.nivel_de_prueba<4 or not estilo.atributo_n4().is_empty())

func _opcion_guerrero(id: String,hito: int,nombre: String,descripcion: String,bloqueada: bool) -> void:
	var boton:=preload("res://interfaz/boton_con_ayuda.gd").new()
	boton.text=nombre
	boton.tooltip_text=descripcion
	boton.disabled=bloqueada
	boton.pressed.connect(func() -> void:
		_pendiente=id
		_hito=hito
		_aviso.text=descripcion+"\n¿Confirmás esta elección? No se sustituye en esta versión."
		_confirmacion.show()
		_cancelar_boton.grab_focus())
	_lista.add_child(boton)

func _rotulo(texto: String) -> void:
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.add_theme_font_size_override("font_size",16)
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lista.add_child(rotulo)

func _opcion(id: String, hito: int, descripcion: String, bloqueada: bool) -> void:
	var boton := preload("res://interfaz/boton_con_ayuda.gd").new()
	boton.text = _jugador.estilo_de_pelea.kit.nombres()[id]
	boton.tooltip_text = descripcion
	boton.disabled = bloqueada
	boton.add_theme_font_size_override("font_size",16)
	boton.pressed.connect(_elegir.bind(id,hito))
	_lista.add_child(boton)

func _elegir(id: String, hito: int) -> void:
	_pendiente = id
	_hito = hito
	var estilo: EstiloConHitos = _jugador.estilo_de_pelea
	_aviso.text = (estilo.kit.descripcion(id) if hito > 0 else "+1 a " + id.capitalize()) + "\n¿Confirmás esta elección?"
	_confirmacion.show()
	_cancelar_boton.grab_focus()

func _cancelar() -> void:
	_pendiente = ""
	_confirmacion.hide()

func _confirmar() -> void:
	if not is_visible_in_tree() or not is_instance_valid(_jugador) or _pendiente.is_empty() or get_node("/root/Interfaz").combate.visible:return
	if not _jugador.estilo_de_pelea is EstiloConHitos:
		var guerrero: EstiloDelGuerrero=_jugador.estilo_de_pelea
		if guerrero.estilo!=_estilo_guerrero:
			actualizar(_jugador)
			return
		var aceptada:=guerrero.elegir_tecnica_n4(_pendiente,_jugador.nivel_de_prueba) if _hito==4 else guerrero.elegir_atributo_n4(_pendiente,_jugador.nivel_de_prueba)
		if aceptada:
			get_node("/root/Guardado").solicitar_guardado()
			aprendida.emit()
		else:actualizar(_jugador)
		return
	var estilo: EstiloConHitos = _jugador.estilo_de_pelea
	var elegida := estilo.elegir_pasiva(_pendiente,_jugador.nivel_de_prueba) if _hito == 3 else estilo.elegir_atributo(_pendiente,_jugador.nivel_de_prueba) if _hito == 0 else estilo.elegir_activa(_pendiente,_hito,_jugador.nivel_de_prueba)
	if elegida:
		get_node("/root/Guardado").solicitar_guardado()
		aprendida.emit()
	else:actualizar(_jugador)
