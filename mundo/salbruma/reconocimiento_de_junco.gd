extends Node3D
## Equipo exclusivo de misión. El avance del encargo conserva sus bajas, sin reposición por descanso.
@export var encargo: Encargo
@export var escena_del_rival: PackedScene
@export var terreno: Terreno
var _pendiente := false

func _ready() -> void:
	add_to_group("reconocimiento_de_junco")
	Encargos.cambiado.connect(_programar)
	_programar()

func _programar() -> void:
	if _pendiente: return
	_pendiente = true
	_actualizar.call_deferred()

func _clave(indice: int) -> StringName:
	return StringName("Reconocimiento%02d" % (indice+1))

func _actualizar() -> void:
	_pendiente = false
	if not encargo or not terreno or not escena_del_rival: return
	if Encargos.estado_de(encargo) != Encargos.Estado.ACTIVO:
		for rival: Node in get_children():
			if rival is CriaturaDePrueba:
				rival.hide()
				rival.queue_free()
		return
	var puntos := $Puntos.get_children()
	var contados := 0
	for i in encargo.cantidad:
		if Encargos.contado(encargo, _clave(i)): contados += 1
	# Las partidas anteriores contaban algunas victorias sin identificador de aparición.
	var heredados := maxi(0, Encargos.avance_de(encargo)-contados)
	for i in mini(encargo.cantidad, puntos.size()):
		if i < heredados or Encargos.contado(encargo,_clave(i)): continue
		var existente := false
		for hijo: Node in get_children():
			if hijo is CriaturaDePrueba and not hijo.is_queued_for_deletion() and hijo.clave_de_derrota_unica == _clave(i): existente = true
		if existente: continue
		var rival := escena_del_rival.instantiate() as CriaturaDePrueba
		rival.name = str(_clave(i))
		rival.nombre_de_combate = "Klaimyr de reconocimiento"
		rival.radio_de_paseo = 0.0
		rival.encuentro_unico = true
		rival.derrota_que_cuenta = encargo.clave_de_conteo
		rival.clave_de_derrota_unica = _clave(i)
		rival.clave_de_experiencia = "reconocimiento_junco:"+str(i)
		var punto: Vector3 = puntos[i].global_position
		punto.y = terreno.altura_en(punto.x,punto.z)+.06
		rival.position = to_local(punto)
		add_child(rival)

func _vivos() -> int:
	var cantidad := 0
	for hijo: Node in get_children():
		if hijo is CriaturaDePrueba and not hijo.is_queued_for_deletion(): cantidad += 1
	return cantidad
