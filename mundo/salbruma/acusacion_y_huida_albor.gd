extends Node3D
## Acusación y huida únicas. Persiste la fase y recorre el pueblo usando al jugador real.
signal terminada
enum Fase { SIN_INICIAR, ACUSANDO, HUYENDO, TERMINADA }
const TESTIGO := preload("res://encargos/puerto_albor_testigo_silenciado.tres")
## Texto provisional editable: la acusación falsa pedida por el creador.
@export_multiline var acusacion := "¡Ese forastero asesinó a nuestro vecino! ¡No permitamos que siga entre nosotros! ¡Fuera de Puerto Albor!"
## Coordenadas nativas de Albor, por la vía del muelle y la calle central.
@export var ruta: Array[Vector2] = [Vector2(13,-142),Vector2(4,-140),Vector2(-6,-141.5),Vector2(-17,-142.5),Vector2(-27,-139),Vector2(-34,-135)]
## Distancia para considerar alcanzado un punto, menor que el ancho de la salida.
@export var radio_llegada := .45
## Se baja caminando del muelle antes de la acusación; no atraviesa a los acusadores.
@export var desembarco := Vector2(13,-142)
## Los acusadores quedan detrás, sin alcanzar o atacar al protagonista.
@export var retraso_multitud := 5.0
@export var ritmo_multitud := .62
## Respaldo técnico: ante un atasco inesperado se devuelve el control, sin teletransportar.
@export var segundos_sin_avance := 4.0
var intriga: Node3D
var fase := Fase.SIN_INICIAR
var punto := 0
var _ejecutando := false
var _reintentar := true
var _grupo: Node3D
var _profeta: Node3D
var _vecinos: Array[Node3D] = []
var _habitantes_originales: Array[Dictionary] = []
var _jugador: CharacterBody3D
var _albor: Node3D

func _ready() -> void:
	add_to_group("persistentes")
	_jugador = intriga.get_parent().get_node("Jugador")
	_albor = intriga.get_parent().get_node("Albor")
	tree_exiting.connect(_liberar_control.bind(false))

func _physics_process(_delta: float) -> void:
	if _ejecutando or not _reintentar or fase not in [Fase.ACUSANDO,Fase.HUYENDO]:return
	if not _albor.preparada or Guardado._restaurando or Interfaz.ocupada():return
	ejecutar.call_deferred()

func ejecutar() -> void:
	if _ejecutando:
		await terminada
		return
	if fase==Fase.TERMINADA:return
	_ejecutando = true
	Interfaz.en_secuencia = true
	if fase==Fase.SIN_INICIAR:fase=Fase.ACUSANDO
	if fase==Fase.ACUSANDO:
		var local: Vector3 = _albor.distribucion.invertir(_jugador.global_position-_albor.desplazamiento)
		if local.x>desembarco.x+1:
			var entrada: Vector3 = _albor.convertir(Vector3(desembarco.x,0,desembarco.y))
			if not await _correr_hasta(entrada):
				_interrumpir()
				return
	_preparar_grupo()
	_jugador.detener_recorrido_guiado()
	_jugador.encarar(_profeta.global_position)
	Guardado.solicitar_guardado()
	if fase==Fase.ACUSANDO:
		await Interfaz.dialogo.decir("Profeta",acusacion)
		if not is_inside_tree():return
		Interfaz.dialogo.cerrar()
		fase = Fase.HUYENDO
		Encargos.contar(TESTIGO.clave_de_conteo,&"acusacion")
		Guardado.solicitar_guardado()
	while punto<ruta.size() and is_inside_tree():
		var destino: Vector3 = _albor.convertir(Vector3(ruta[punto].x,0,ruta[punto].y))
		if not await _correr_hasta(destino):
			_interrumpir()
			return
		punto += 1
		Guardado.solicitar_guardado()
	fase = Fase.TERMINADA
	_liberar_control()
	Guardado.solicitar_guardado()
	# El límite reutiliza el fundido y el retorno existentes. No crea otro teletransporte.
	while is_inside_tree() and Interfaz.ocupada():await get_tree().process_frame
	if is_inside_tree() and _albor.contiene(_jugador.global_position):_albor.get_node("SalidaAlSendero")._al_usar(_jugador)
	terminada.emit()

func _preparar_grupo() -> void:
	if is_instance_valid(_grupo):return
	_vecinos.clear()
	_grupo = Node3D.new()
	_grupo.name = "GrupoAcusador"
	add_child(_grupo)
	var origen := _jugador.global_position+Vector3(3,0,0)
	# El Profeta y la multitud parten en la calle delante del recién llegado.
	origen.y = _altura_de_apoyo(origen)
	_grupo.global_position = origen
	_profeta = (preload("res://personajes/modelos/profeta_y_bardo/profeta.tscn") as PackedScene).instantiate()
	_profeta.name = "ProfetaAcusador"
	_grupo.add_child(_profeta)
	_profeta.look_at(Vector3(_jugador.global_position.x,origen.y,_jugador.global_position.z))
	_profeta.set("_gesto",.5)
	for i in intriga._habitantes.size():
		var vecino := intriga._habitantes[i] as StaticBody3D
		# Son los vecinos reales representados en la escena: su puesto habitual no se duplica.
		_habitantes_originales.append({"nodo":vecino,"visible":vecino.visible,"capa":vecino.collision_layer})
		vecino.hide()
		vecino.collision_layer = 0
		var recurso: PackedScene = vecino.get("modelo_visual")
		var figura := recurso.instantiate() as Node3D
		figura.name = "HabitanteAcusador%d"%i
		figura.position = Vector3(1.5+i*.4,0,(i-1)*1.25)
		_grupo.add_child(figura)
		figura.look_at(Vector3(_jugador.global_position.x,figura.global_position.y,_jugador.global_position.z))
		_vecinos.append(figura)

func _mover_grupo(delta: float) -> void:
	if not is_instance_valid(_grupo):return
	var hacia := _jugador.global_position-_grupo.global_position
	hacia.y = 0
	if hacia.length()>retraso_multitud:
		_grupo.global_position += hacia.normalized()*_jugador.velocidad*_jugador.ritmo_de_carrera*ritmo_multitud*delta
		_grupo.global_position.y = _altura_de_apoyo(_grupo.global_position)
	if hacia.length_squared()>.01:
		_profeta.rotation.y = atan2(-hacia.x,-hacia.z)
		for figura: Node3D in _vecinos:figura.rotation.y=_profeta.rotation.y

func _liberar_control(restaurar := true) -> void:
	if not _ejecutando:return
	if is_instance_valid(_jugador):_jugador.detener_recorrido_guiado()
	Interfaz.en_secuencia = false
	_ejecutando = false
	if is_instance_valid(_grupo):_grupo.queue_free()
	_grupo = null
	if restaurar:
		for dato: Dictionary in _habitantes_originales:
			var vecino := dato.nodo as StaticBody3D
			if not is_instance_valid(vecino):continue
			vecino.visible = dato.visible
			vecino.collision_layer = dato.capa
			vecino.call("_actualizar")
	_habitantes_originales.clear()

func a_diccionario() -> Dictionary:
	return {"fase":fase,"punto":punto}

func desde_diccionario(datos: Dictionary) -> void:
	fase = clampi(int(datos.get("fase",0)),Fase.SIN_INICIAR,Fase.TERMINADA) as Fase
	punto = clampi(int(datos.get("punto",0)),0,ruta.size())

func _correr_hasta(destino: Vector3) -> bool:
	var restante := segundos_sin_avance
	var anterior := _jugador.global_position
	while Vector2(_jugador.global_position.x-destino.x,_jugador.global_position.z-destino.z).length()>=radio_llegada:
		_jugador.guiar_hacia(destino)
		await get_tree().physics_frame
		if not is_inside_tree():return false
		var delta := get_physics_process_delta_time()
		_mover_grupo(delta)
		if _jugador.global_position.distance_to(anterior)>.08:
			anterior = _jugador.global_position
			restante = segundos_sin_avance
		else:restante -= delta
		if restante<=0:return false
	return true

func _altura_de_apoyo(p: Vector3) -> float:
	var consulta := PhysicsRayQueryParameters3D.create(p+Vector3.UP*3,p-Vector3.UP*5,1)
	var golpe := get_world_3d().direct_space_state.intersect_ray(consulta)
	return float(golpe.position.y) if not golpe.is_empty() else _albor.terreno.altura_en(p.x,p.z)

func _interrumpir() -> void:
	_reintentar = false
	_liberar_control()
	Interfaz.mostrar_aviso_contextual("Salida de Albor","Seguí hacia la salida del sendero. El control volvió a tus manos.")
	terminada.emit()
