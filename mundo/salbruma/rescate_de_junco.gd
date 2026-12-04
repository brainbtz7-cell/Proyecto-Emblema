extends Node3D
## El jefe vuelve siguiendo las huellas del protagonista hasta que entran en Junco.

const EMBOSCADA := preload("res://encargos/puerto_junco_guardia_emboscada.tres")
const RESCATE := preload("res://encargos/puerto_junco_tablon_rescate.tres")

@export var jugador: Jugador
@export var jefe_de_junco: DadorDeEncargos
@export var poblado: Area3D
@export var posicion_del_cautivo := Vector3(0,0,-.88)
## Control de una incursión compacta; vacío conserva el rescate independiente de otras escenas.
@export var desenlace: Node3D

var _huellas: Array[Vector3] = []
var _ultima := Vector3.ZERO
var _siguiendo := false

@onready var _jefe: Node3D = $Jefe
@onready var _aviso: Label3D = $Aviso
@onready var _zona: Interactuable = $Interactuable
var _volumen: BoxShape3D:
	get:return poblado.get_node("Forma").shape as BoxShape3D


func _ready() -> void:
	add_to_group(&"persistentes")
	_zona.usado.connect(_liberar)
	Encargos.cambiado.connect(_actualizar)
	_actualizar()


func _actualizar() -> void:
	var secuestrado := Encargos.avance_de(EMBOSCADA) > 0 and Encargos.estado_de(RESCATE) != Encargos.Estado.COMPLETADO
	var activo := Encargos.estado_de(RESCATE) == Encargos.Estado.ACTIVO
	var libre := Encargos.contado(RESCATE, &"liberar")
	var salida_segura := desenlace==null or bool(desenlace.puede_regresar())
	if not libre or not salida_segura: _jefe.position = posicion_del_cautivo
	jefe_de_junco.establecer_presencia(not secuestrado)
	_jefe.visible = secuestrado
	_zona.disponible = activo and (not libre or not salida_segura)
	_aviso.visible = _zona.disponible
	if activo and libre and salida_segura and not _siguiendo:
		_ultima = jugador.global_position
		_huellas.clear()
		_huellas.append(_ultima)
		_siguiendo = true
	elif not activo or not salida_segura:
		_siguiendo = false


func _liberar(_quien: Jugador) -> void:
	if not _zona.disponible:
		return
	if desenlace!=null:
		await desenlace.resolver_rescate()
		return
	Encargos.contar(RESCATE.clave_de_conteo, &"liberar")
	await Interfaz.dialogo.decir("Jefe pesquero", "Volvamos a Puerto Junco. Te sigo.")
	Interfaz.dialogo.cerrar()


func _physics_process(delta: float) -> void:
	if not _siguiendo:
		return
	var posicion := jugador.global_position
	var paso := _ultima.distance_to(posicion)
	if paso > 7.0:
		# El retorno desde el agua honda y la recarga reinician el rastro.
		_jefe.global_position = posicion + jugador.global_basis.z * 1.8
		_huellas.clear()
		_ultima = posicion
	elif paso > 0.43:
		_huellas.append(posicion)
		_ultima = posicion

	if _huellas.size() > 4:
		var objetivo := _huellas[0]
		var hacia := objetivo - _jefe.global_position
		if Vector2(hacia.x, hacia.z).length() > 0.06:
			_jefe.get_node("Modelo").rotation.y = atan2(-hacia.x, -hacia.z)
		_jefe.global_position = _jefe.global_position.move_toward(objetivo, 6.85 * delta)
		if _jefe.global_position.distance_squared_to(objetivo) < 0.009:
			_huellas.pop_front()

	if poblado.overlaps_body(jugador) and _jefe_llego():
		Encargos.contar(RESCATE.clave_de_conteo, &"regresar")
		Encargos.entregar(RESCATE)


func _jefe_llego() -> bool:
	var local := poblado.to_local(_jefe.global_position).abs()
	var mitad := _volumen.size * 0.5
	return local.x <= mitad.x and local.y <= mitad.y and local.z <= mitad.z


## Conserva al acompañante durante el regreso; las huellas se rehacen al cargar.
func a_diccionario() -> Dictionary:
	var posicion := _jefe.global_position
	return {"posicion": [posicion.x, posicion.y, posicion.z]}


func desde_diccionario(datos: Dictionary) -> void:
	var posicion: Variant = datos.get("posicion", [])
	if posicion is Array and posicion.size() == 3:
		if posicion.all(func(valor: Variant) -> bool: return valor is float or valor is int):
			var destino := Vector3(posicion[0], posicion[1], posicion[2])
			if destino.is_finite():
				_jefe.global_position = destino
	if Encargos.estado_de(RESCATE) == Encargos.Estado.ACTIVO and Encargos.contado(RESCATE, &"liberar"):
		# El protagonista reaparece en su apoyo seguro. El jefe retoma a su lado.
		_jefe.global_position = jugador.global_position + jugador.global_basis.z * 1.8
	_huellas.clear()
	_ultima = jugador.global_position
	_actualizar()
