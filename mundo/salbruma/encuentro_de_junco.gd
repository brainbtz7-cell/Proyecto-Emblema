extends Area3D
## Revela rivales marcados por un encargo. Cada victoria queda ligada a su punto.

@export var encargo: Encargo
@export var escena_del_rival: PackedScene
@export var terreno: Terreno
@export_multiline var revelacion := ""
## Impide volver a explorar entre los rivales de esta emboscada.
@export var combates_consecutivos := true
## Variantes por marcador; vacío reutiliza la escena común.
@export var rivales_por_punto: Array[PackedScene] = []
@export var nombres_por_punto: PackedStringArray = []
## Para una escolta de soldados: solo el último rival cumple el objetivo del encargo.
@export var solo_ultimo_cuenta := false
## Conserva sus claves históricas, pero permite retirar puntos que dejaron de ser combates obligatorios.
@export var puntos_desactivados: Array[StringName] = []

var _revelado := false
var _rivales: Array[CriaturaDePrueba] = []
var _desplegado := false
var _esperar_salida := false
var _controla_secuencia := false
var _vencidos: Array[StringName] = []


func _ready() -> void:
	add_to_group("persistentes")
	if encargo and Encargos.estado_de(encargo) == Encargos.Estado.ACTIVO and Encargos.avance_de(encargo) > 0:
		_desplegar.call_deferred()


func _physics_process(_delta: float) -> void:
	if _esperar_salida:
		for cuerpo in get_overlapping_bodies():
			if cuerpo is Jugador: return
		_esperar_salida = false
	if _revelado or not encargo or Encargos.estado_de(encargo) != Encargos.Estado.ACTIVO or Interfaz.ocupada(_controla_secuencia):
		return
	for cuerpo in get_overlapping_bodies():
		if cuerpo is Jugador:
			_revelado = true
			_presentar.call_deferred(cuerpo)
			return


func _presentar(jugador: Jugador) -> void:
	if not is_inside_tree(): return
	_desplegar()
	if not revelacion.is_empty() and Encargos.avance_de(encargo) == 0:
		await Interfaz.dialogo.decir("Asaltante Klaimyr", revelacion)
		Interfaz.dialogo.cerrar()
	while is_inside_tree() and Interfaz.ocupada(_controla_secuencia):
		await get_tree().process_frame
	if not is_inside_tree(): return

	if not is_instance_valid(jugador) or not overlaps_body(jugador):
		_revelado = false
		if _controla_secuencia: Interfaz.en_secuencia = false
		_controla_secuencia = false
		return
	Interfaz.en_secuencia = true
	_controla_secuencia = true
	jugador.velocity = Vector3.ZERO
	for rival in _rivales:
		if not is_instance_valid(rival) or rival.is_queued_for_deletion(): continue
		while is_inside_tree() and Interfaz.ocupada(true): await get_tree().process_frame
		if not is_inside_tree(): return
		if not is_instance_valid(rival) or not rival.is_inside_tree() or rival.is_queued_for_deletion(): continue
		var clave := rival.clave_de_derrota_unica
		var victoria: bool = await rival.entrar_en_combate(jugador, true)
		if not is_inside_tree(): return
		if not victoria: break
		if not _vencidos.has(clave): _vencidos.append(clave)
		Guardado.solicitar_guardado()
		if not combates_consecutivos: break
	Interfaz.en_secuencia = false
	_controla_secuencia = false
	_revelado = Encargos.estado_de(encargo) != Encargos.Estado.ACTIVO
	_esperar_salida = not _revelado


func _desplegar() -> void:
	if not encargo or Encargos.estado_de(encargo)!=Encargos.Estado.ACTIVO: return
	if _desplegado: return
	_desplegado = true
	var puntos := $Rivales.get_children()
	for i in puntos.size():
		var punto := puntos[i] as Marker3D
		if punto.name in puntos_desactivados: continue
		if punto.name in _vencidos or Encargos.contado(encargo, punto.name):
			continue
		var escena := rivales_por_punto[i] if i < rivales_por_punto.size() and rivales_por_punto[i] else escena_del_rival
		var rival := escena.instantiate() as CriaturaDePrueba
		if i < nombres_por_punto.size(): rival.nombre_de_combate = nombres_por_punto[i]
		rival.nivel_hostil = 0
		rival.radio_de_paseo = 0.0
		rival.encuentro_unico = true
		rival.clave_de_experiencia = "mision:%s:%s"%[encargo.id,punto.name]
		rival.derrota_que_cuenta = encargo.clave_de_conteo if not solo_ultimo_cuenta or i == puntos.size()-1 else &""
		rival.clave_de_derrota_unica = punto.name
		_agregar_interaccion(rival)
		var sitio := punto.global_position
		var region := Suelo.region_en(punto,sitio)
		var suelo := region.get_node_or_null("Terreno") as Terreno if region else terreno
		sitio.y = suelo.altura_en(sitio.x, sitio.z) + 0.06
		rival.transform = global_transform.affine_inverse() * Transform3D(punto.global_basis, sitio)
		add_child(rival)
		_rivales.append(rival)

func pendientes() -> int:
	if encargo and Encargos.estado_de(encargo) in [Encargos.Estado.CUMPLIDO,Encargos.Estado.COMPLETADO]: return 0
	var cantidad := 0
	for punto: Marker3D in $Rivales.get_children():
		if punto.name in puntos_desactivados: continue
		if not punto.name in _vencidos and not Encargos.contado(encargo,punto.name): cantidad += 1
	return cantidad

func a_diccionario() -> Dictionary:
	return {"vencidos": _vencidos.duplicate(),"en_secuencia":_controla_secuencia}

func desde_diccionario(datos: Dictionary) -> void:
	_vencidos.clear()
	for rival in _rivales:
		if is_instance_valid(rival): rival.queue_free()
	_rivales.clear()
	_desplegado = false
	var puntos := $Rivales.get_children().map(func(p: Node) -> StringName: return p.name)
	var ids: Variant = datos.get("vencidos", [])
	if ids is Array:
		for id: Variant in ids:
			if (id is String or id is StringName) and StringName(id) in puntos and not _vencidos.has(StringName(id)): _vencidos.append(StringName(id))
	var jugador := get_tree().get_first_node_in_group("protagonista") as Node3D
	var forma := $Forma as CollisionShape3D
	if bool(datos.get("en_secuencia",false)) and jugador and forma.shape is BoxShape3D and Encargos.estado_de(encargo)==Encargos.Estado.ACTIVO:
		var p := forma.to_local(jugador.global_position).abs()
		var medio: Vector3 = forma.shape.size*.5+Vector3.ONE*.5
		if p.x<=medio.x and p.y<=medio.y and p.z<=medio.z:
			_controla_secuencia = true
			Interfaz.en_secuencia = true
	if not _vencidos.is_empty() and Encargos.estado_de(encargo)==Encargos.Estado.ACTIVO: _desplegar.call_deferred()

func _agregar_interaccion(rival: CriaturaDePrueba) -> void:
	# Se conserva una sola zona heredada, desactivada: gobierna el área de la emboscada.
	var zona := rival.get_node_or_null("Interactuable") as Interactuable
	if zona: zona.disponible = false

func _exit_tree() -> void:
	if _controla_secuencia and is_instance_valid(Interfaz): Interfaz.en_secuencia = false
