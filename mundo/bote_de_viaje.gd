class_name BoteDeViaje
extends Node3D
## Bote que lleva al protagonista a otro muelle (por ejemplo, de Albor al
## Cayo de Salcristal). La travesía es un fundido: no se maneja el bote.

## Lugar donde aparece el protagonista al llegar.
@export var destino: Node3D
@export var accion := "Viajar en bote"
## Si tiene un encargo, el bote solo se puede usar con ese encargo aceptado
## (o ya entregado).
@export var habilitado_por: Encargo
## Grupo de entregas requerido; permite pasos regionales sin crear otro sistema de viajes.
@export var cadena_requerida: CadenaDeEncargos
## Sonido al llegar; vacío permite travesías silenciosas.
@export var efecto_de_travesia: StringName = &"paso_agua"
## Advertencia opcional antes de embarcar; no cambia los viajes que no la utilizan.
@export_multiline var aviso_antes_de_viajar := ""
## Opcional: exige estar apoyado dentro de esta barca física; el resto de viajes conserva su uso.
@export var embarcacion: Node3D

var _viajando := false
var _capa: CanvasLayer
## Condición narrativa opcional. El viaje y su fundido siguen teniendo una única implementación.
var permiso_de_acceso: Callable

@onready var _zona: Interactuable = $Interactuable


func _ready() -> void:
	_zona.accion = accion
	_zona.usado.connect(_al_usar)
	Encargos.cambiado.connect(_actualizar)
	tree_exiting.connect(_limpiar_travesia)
	_actualizar()


func _actualizar() -> void:
	var a_bordo := true
	if embarcacion:
		var jugador := get_tree().get_first_node_in_group("protagonista") as CharacterBody3D
		a_bordo = jugador!=null and embarcacion.permite_embarcar(jugador)
	_zona.disponible = a_bordo and not _viajando and (habilitado_por == null or Encargos.iniciada(habilitado_por)) and (cadena_requerida==null or Encargos.cadena_completa(cadena_requerida)) and (not permiso_de_acceso.is_valid() or permiso_de_acceso.call())

func _physics_process(_delta: float) -> void:
	if embarcacion:_actualizar()


func _al_usar(jugador: Jugador) -> void:
	_actualizar()
	if embarcacion and not embarcacion.permite_embarcar(jugador):return
	if destino == null or not _zona.disponible or Interfaz.ocupada():
		return
	if not aviso_antes_de_viajar.is_empty():
		var eleccion: int = await Interfaz.dialogo.preguntar("Antes de embarcar",aviso_antes_de_viajar,["Embarcar","Volver a prepararme"],1)
		Interfaz.dialogo.cerrar()
		if eleccion!=0 or not is_inside_tree() or not is_instance_valid(jugador): return
	_viajando = true
	Interfaz.en_travesia = true
	jugador.velocity = Vector3.ZERO
	_actualizar()
	var velo := ColorRect.new()
	velo.color = Color(0.03, 0.05, 0.1, 0.0)
	velo.set_anchors_preset(Control.PRESET_FULL_RECT)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_capa = CanvasLayer.new()
	_capa.layer = 20
	_capa.add_child(velo)
	get_tree().root.add_child(_capa)
	var tiempo := create_tween()
	tiempo.tween_property(velo, "color:a", 1.0, 0.45)
	await tiempo.finished
	if not efecto_de_travesia.is_empty(): Sonido.efecto(efecto_de_travesia, 0.0)
	jugador.teletransportar(destino.global_position)
	jugador.modelo.global_rotation.y = destino.global_rotation.y
	get_tree().call_group("acompanantes","reunir_tras_viaje",jugador)
	await get_tree().create_timer(0.35).timeout
	tiempo = create_tween()
	tiempo.tween_property(velo, "color:a", 0.0, 0.45)
	await tiempo.finished
	_limpiar_travesia()
	_actualizar()
	Interfaz.registrar_cierre()
	Guardado.solicitar_guardado()


func _limpiar_travesia() -> void:
	if not _viajando:
		return
	_viajando = false
	if is_instance_valid(_capa):
		_capa.queue_free()
	if is_instance_valid(Interfaz):
		Interfaz.en_travesia = false
