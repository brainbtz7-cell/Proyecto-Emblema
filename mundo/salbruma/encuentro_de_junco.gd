extends Area3D
## Revela rivales marcados por un encargo. Cada victoria queda ligada a su punto.

@export var encargo: Encargo
@export var escena_del_rival: PackedScene
@export var terreno: Terreno
@export_multiline var revelacion := ""
## Impide volver a explorar entre los rivales de esta emboscada.
@export var combates_consecutivos := true

var _revelado := false
var _rivales: Array[CriaturaDePrueba] = []
var _desplegado := false
var _esperar_salida := false
var _controla_secuencia := false


func _ready() -> void:
	if encargo and Encargos.estado_de(encargo) == Encargos.Estado.ACTIVO and Encargos.avance_de(encargo) > 0:
		_desplegar.call_deferred()


func _physics_process(_delta: float) -> void:
	if _esperar_salida:
		for cuerpo in get_overlapping_bodies():
			if cuerpo is Jugador: return
		_esperar_salida = false
	if _revelado or not encargo or Encargos.estado_de(encargo) != Encargos.Estado.ACTIVO or Interfaz.ocupada():
		return
	for cuerpo in get_overlapping_bodies():
		if cuerpo is Jugador:
			_revelado = true
			_presentar.call_deferred(cuerpo)
			return


func _presentar(jugador: Jugador) -> void:
	_desplegar()
	if not revelacion.is_empty() and Encargos.avance_de(encargo) == 0:
		await Interfaz.dialogo.decir("Asaltante Klaimyr", revelacion)
		Interfaz.dialogo.cerrar()
	while Interfaz.ocupada():
		await get_tree().process_frame

	if not is_instance_valid(jugador) or not overlaps_body(jugador):
		_revelado = false
		return
	Interfaz.en_secuencia = true
	_controla_secuencia = true
	jugador.velocity = Vector3.ZERO
	for rival in _rivales:
		if not is_instance_valid(rival) or rival.is_queued_for_deletion(): continue
		while Interfaz.ocupada(true): await get_tree().process_frame
		var clave := rival.clave_de_derrota_unica
		await rival.entrar_en_combate(jugador, true)
		if not Encargos.contado(encargo, clave): break
		if not combates_consecutivos: break
	Interfaz.en_secuencia = false
	_controla_secuencia = false
	_revelado = Encargos.estado_de(encargo) != Encargos.Estado.ACTIVO
	_esperar_salida = not _revelado


func _desplegar() -> void:
	if _desplegado: return
	_desplegado = true
	for punto: Marker3D in $Rivales.get_children():
		if Encargos.contado(encargo, punto.name):
			continue
		var rival := escena_del_rival.instantiate() as CriaturaDePrueba
		rival.nivel_hostil = 0
		rival.radio_de_paseo = 0.0
		rival.derrota_que_cuenta = encargo.clave_de_conteo
		rival.clave_de_derrota_unica = punto.name
		_agregar_interaccion(rival)
		var sitio := punto.global_position
		sitio.y = terreno.altura_en(sitio.x, sitio.z) + 0.06
		rival.transform = global_transform.affine_inverse() * Transform3D(punto.global_basis, sitio)
		add_child(rival)
		_rivales.append(rival)

func _agregar_interaccion(rival: CriaturaDePrueba) -> void:
	# Se conserva una sola zona heredada, desactivada: gobierna el área de la emboscada.
	var zona := rival.get_node_or_null("Interactuable") as Interactuable
	if zona: zona.disponible = false

func _exit_tree() -> void:
	if _controla_secuencia and is_instance_valid(Interfaz): Interfaz.en_secuencia = false
