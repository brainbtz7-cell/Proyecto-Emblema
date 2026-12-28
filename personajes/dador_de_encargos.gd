class_name DadorDeEncargos
extends StaticBody3D
## Personaje que ofrece encargos, uno tras otro, y recibe su entrega.
##
## Muestra un globo con un signo de exclamación cuando tiene algo que decir:
## un encargo para ofrecer o uno cumplido para recibir.

## Nombre que aparece en la caja de diálogo.
@export var nombre := "Aldeano"
## Visual opcional: conserva la colisión, interacción, encargos y orientación del habitante.
@export var modelo_visual: PackedScene
@export var girar_al_hablar := true
## Orden de prioridad. Los requisitos de cada recurso determinan el desbloqueo.
@export var encargos: Array[Encargo] = []
## Si la interfaz muestra su nombre sobre la cabeza cuando el protagonista está cerca.
@export var mostrar_nombre := true
## Texto de orientación para personajes cuyos pedidos se gestionan completamente en el tablón.
@export_multiline var orientacion_al_tablon := ""
## Conversación breve cuando el vecino no tiene un encargo ni una reacción pendiente.
@export_multiline var saludo_local := ""

## Reacciones por hitos, de mayor a menor prioridad. Datos de presentación, sin premios.
@export var reacciones: Array[Dictionary] = []

var _accion_base := ""
var _altura_del_globo := 0.0
var _tiempo := 0.0
var _charlas_leidas := PackedStringArray()

@onready var _modelo: Node3D = $Modelo
@onready var _globo: Sprite3D = $Globo
@onready var _zona: Interactuable = $Interactuable


func _ready() -> void:
	if modelo_visual != null:
		for hijo in _modelo.get_children():hijo.free()
		_modelo.add_child(modelo_visual.instantiate())
	_altura_del_globo = _globo.position.y
	_accion_base = _zona.accion
	if _zona.accion == "Hablar":
		_zona.accion = "Hablar · " + nombre
	_zona.usado.connect(_al_hablar)
	Encargos.cambiado.connect(_actualizar)
	# El nombre lo dibuja la interfaz con la fuente pixel (interfaz/rotulos_de_personajes.gd);
	# los rótulos 3D de la escena quedan ocultos.
	add_to_group(&"personajes_con_nombre")
	add_to_group(&"persistentes")
	for hijo in get_children():
		if hijo is Label3D:
			hijo.hide()
	_actualizar()
	_apoyar_en_el_suelo()


func _process(delta: float) -> void:
	_tiempo += delta
	_globo.position.y = _altura_del_globo + sin(_tiempo * 3.0) * 0.06


# Recibir o recordar un encargo iniciado va antes de una oferta nueva.
func _encargo_actual() -> Encargo:
	for estado in [Encargos.Estado.CUMPLIDO, Encargos.Estado.ACTIVO, Encargos.Estado.DISPONIBLE]:
		for encargo in encargos:
			if Encargos.estado_de(encargo) == estado:
				return encargo
	return null


func _actualizar() -> void:
	if not orientacion_al_tablon.is_empty():
		_zona.disponible = is_visible_in_tree()
		_zona.accion = "Hablar · "+nombre
		_mostrar_charla_pendiente(_texto_de_orientacion())
		return
	var encargo := _encargo_actual()
	var reaccion := reaccion_actual()
	_zona.disponible = visible and (encargo != null or not reaccion.is_empty() or not saludo_local.is_empty())
	mostrar_marca(encargo)
	if encargo == null and not reaccion.is_empty():_mostrar_charla_pendiente(reaccion)
	var estado: int = Encargos.estado_de(encargo) if encargo != null else Encargos.Estado.BLOQUEADO
	_zona.accion = "Entregar · " + nombre if estado == Encargos.Estado.CUMPLIDO else (_accion_base + " · " + nombre if _accion_base == "Hablar" else _accion_base)


## La exclamación es una oferta; la marca verde indica un objetivo por entregar.
func mostrar_marca(encargo: Encargo) -> void:
	var estado: int = Encargos.estado_de(encargo) if encargo != null else Encargos.Estado.BLOQUEADO
	_globo.visible = _zona.disponible and estado in [Encargos.Estado.DISPONIBLE, Encargos.Estado.CUMPLIDO]
	_globo.texture = preload("res://personajes/globo_de_entrega.svg") if estado == Encargos.Estado.CUMPLIDO else preload("res://personajes/globo_de_encargo.svg")
	_globo.modulate = Color("edc56a") if encargo != null and encargo.de_la_voz else Color.WHITE


func establecer_presencia(presente: bool) -> void:
	if visible == presente:
		return
	visible = presente
	set_deferred("collision_layer", 1 if presente else 0)
	_actualizar()


func _al_hablar(jugador: Jugador) -> void:
	if not orientacion_al_tablon.is_empty():
		await _conversar_sin_encargo(jugador,_texto_de_orientacion())
		return
	var encargo := _encargo_actual()
	if encargo == null:
		var texto := reaccion_actual()
		if texto.is_empty():texto = saludo_local
		if not texto.is_empty():await _conversar_sin_encargo(jugador,texto)
		return
	if girar_al_hablar:
		_mirar_a(jugador.global_position)

	var dialogo := Interfaz.dialogo
	if encargo.cierre_en_conversacion and Encargos.puede_aceptar(encargo):
		await dialogo.decir(nombre,encargo.texto_de_oferta())
		Encargos.aceptar(encargo)
		if Encargos.estado_de(encargo)==Encargos.Estado.CUMPLIDO:await _entregar_con_aviso(encargo)
		dialogo.cerrar()
		return
	match Encargos.estado_de(encargo):
		Encargos.Estado.DISPONIBLE:
			var eleccion: int = await dialogo.preguntar(nombre, oferta_con_reaccion(encargo), ["Aceptar", "Ahora no"], 1)
			if eleccion == 0:
				Encargos.aceptar(encargo)
		Encargos.Estado.ACTIVO:
			await dialogo.decir(nombre, "%s: %d de %d.\n%s" % [encargo.objetivo, Encargos.avance_de(encargo), encargo.cantidad,Encargos.siguiente_paso(encargo)])
		Encargos.Estado.CUMPLIDO:
			await _entregar_con_aviso(encargo)
	dialogo.cerrar()


func _texto_de_orientacion() -> String:
	var reaccion := reaccion_actual()
	return orientacion_al_tablon if reaccion.is_empty() else reaccion


func _mostrar_charla_pendiente(texto: String) -> void:
	mostrar_conversacion(not texto.is_empty() and not _charlas_leidas.has(texto.sha256_text()))


func _conversar_sin_encargo(jugador: Jugador,texto: String) -> void:
	if Interfaz.dialogo.abierto:return
	if girar_al_hablar:_mirar_a(jugador.global_position)
	var clave := texto.sha256_text()
	if not _charlas_leidas.has(clave):
		_charlas_leidas.append(clave)
		_actualizar()
		Guardado.solicitar_guardado()
	await Interfaz.dialogo.decir(nombre,texto)
	Interfaz.dialogo.cerrar()


func a_diccionario() -> Dictionary:
	return {"charlas_leidas":Array(_charlas_leidas)}


func desde_diccionario(datos: Dictionary) -> void:
	var leidas: Variant=datos.get("charlas_leidas",[])
	if leidas is Array and leidas.all(func(clave: Variant) -> bool:return clave is String):
		_charlas_leidas=PackedStringArray(leidas)
		_actualizar()


func _mirar_a(punto: Vector3) -> void:
	var hacia := punto - global_position
	if Vector2(hacia.x, hacia.z).length() > 0.1:
		_modelo.global_rotation.y = atan2(-hacia.x, -hacia.z)


# Lo baja o lo sube hasta tocar el suelo, esté donde esté en la escena.
func _apoyar_en_el_suelo() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var altura := Suelo.altura_en(self, global_position.x, global_position.z, [get_rid()])
	if not is_nan(altura):
		global_position.y = altura


func mostrar_conversacion(activa: bool) -> void:
	_globo.visible = visible and activa
	_globo.texture = preload("res://personajes/globo_de_conversacion.svg")
	_globo.modulate = Color.WHITE

func _entregar_con_aviso(encargo: Encargo) -> void:
	var cadena: CadenaDeEncargos = Encargos.cadena_de(encargo)
	var anteriores := Encargos.ofertas_habilitadas()
	Encargos.entregar(encargo)
	var nuevas := PackedStringArray()
	for oferta: Encargo in Encargos.ofertas_habilitadas():
		if oferta not in anteriores and not oferta.oculto_hasta_iniciar and not oferta.inicio_en_evento:nuevas.append("%s · %s" % [oferta.titulo,oferta.entregar_a])
	var aviso := "Encargo completado: %s." % encargo.titulo
	if not encargo.cierre.is_empty():
		aviso += "\n" + encargo.cierre
	if not nuevas.is_empty():aviso += "\nNuevos encargos: " + "; ".join(nuevas) + ". Consultá el tablón del pueblo."
	elif cadena!=null and not Encargos.cadena_completa(cadena):
		var disponibles := Encargos.ofertas_de(cadena)
		if not disponibles.is_empty():
			aviso += "\nTodavía hay encargos disponibles en %s. Consultá el tablón para saber con quién hablar."%cadena.nombre
		else:aviso += "\nEntregá también los encargos en curso del pueblo para habilitar la siguiente tanda."
	await Interfaz.dialogo.decir("", aviso)

func reaccion_actual() -> String:
	for reaccion: Dictionary in reacciones:
		var recurso := load("res://encargos/%s.tres"%str(reaccion.get("encargo",""))) as Encargo
		if recurso!=null and Encargos.estado_de(recurso)>=int(reaccion.get("estado",Encargos.Estado.COMPLETADO)):
			return str(reaccion.get("texto",""))
	return ""

func oferta_con_reaccion(encargo: Encargo) -> String:
	var reaccion := reaccion_actual()
	return (reaccion+"\n\n" if not reaccion.is_empty() else "")+encargo.texto_de_oferta()
