class_name CriaturaDePrueba
extends CharacterBody3D
## Criatura que pasea cerca de su punto de aparición y puede iniciar un combate.

@export_group("Combate de prueba")
## Perfil del sistema actual. Vacío conserva el encuentro anterior.
@export var ficha_de_combate: FichaRival
@export var nombre_de_combate := "Uscita"
@export_range(1, 100) var vida_de_combate := 13
@export_range(1, 10) var dano_de_combate := 4
@export var estilo_de_combate: ManiobrasDeCombate.Estilo = ManiobrasDeCombate.Estilo.USCITA
## Si vale cero, el combate no tiene tope de turnos.
@export_range(0, 15) var limite_de_turnos := 0
## Con nivel 0 es neutral. Si tiene nivel, ataca al detectar a un protagonista de nivel igual o menor.
@export var nivel_hostil := 0
## Clave opcional para los encargos que cuentan derrotas.
@export var derrota_que_cuenta: StringName
## Para oponentes de un encargo que se cuentan una sola vez.
@export var clave_de_derrota_unica: StringName
## Un encuentro de misión no se considera fauna repetible para la experiencia.
@export var encuentro_unico := false

@export_group("Fauna Anómala")
## Lo decide la manada al hacerlo aparecer (ver nucleo/fauna_anomala.gd).
@export var anomala := false
## Cuánto se desplaza el tono de sus colores si es Anómalo (0 a 1).
@export_range(0.0, 1.0) var tono_anomalo := 0.5
## Rasgo físico extra si es Anómalo. Vacío: cristales provisionales en el lomo.
@export var rasgo_anomalo: PackedScene

@export_group("Paseo")
## Velocidad al caminar, en metros por segundo.
@export var velocidad := 1.5
## Hasta qué distancia de su punto de aparición se aleja.
@export var radio_de_paseo := 7.0
var filtro_de_paseo := Callable()
## Segundos que se queda quieto entre un paseo y otro.
@export var pausa_minima := 1.5
@export var pausa_maxima := 5.0
## No se mete donde el suelo esté por debajo de esta altura (agua honda).
@export var altura_minima := -0.3
## Pendiente máxima que el animal elige para pasear por su cuenta.
@export_range(10.0,45.0,1.0) var pendiente_de_paseo := 32.0
## Clave de lo que entrega al ser cazado. Solo lo entrega si un encargo
## activo lo pide: es un objeto de misión.
@export var objeto_de_encargo: StringName
## Efecto que aparece en su lugar al ser cazado.
@export var efecto_al_ser_cazado: PackedScene
## Visual opcional con esqueleto; conserva cuerpo, detección, recompensas y clave persistente.
@export var modelo_visual: PackedScene
## Apariencia Anómala aprobada; cuando existe conserva sus materiales y rasgos propios.
@export var modelo_anomalo: PackedScene

## Los jefes pueden dar su experiencia mediante un encargo, sin premio doble.
@export var experiencia_incluida_en_hito := false
## Identidad de cacería de clase. Vacía en fauna común; no la convierte en Anómalo.
@export var caceria_de_clase: StringName
## Tamaño lineal de los especiales respecto de su modelo; también amplía colisión e interacción.
@export_range(1.0,2.0,.05) var factor_tamano_caceria := 1.3
var clave_de_experiencia := ""

var _hogar := Vector3.ZERO
var _destino := Vector3.ZERO
var _pausa := 0.0
var _tiempo_atascado := 0.0
var _fase_de_paso := 0.0
var _en_combate := false
var _puede_atacar := true
var _patas: Array[Node] = []

@onready var _modelo: Node3D = $Modelo
@onready var _zona: Interactuable = get_node_or_null("Interactuable")
@onready var _deteccion: Area3D = get_node_or_null("Deteccion")


func _ready() -> void:
	add_to_group("criaturas_de_caza")
	var figura_elegida:=modelo_anomalo if anomala and modelo_anomalo!=null else modelo_visual
	if figura_elegida:
		var anterior := _modelo
		remove_child(anterior)
		anterior.queue_free()
		_modelo = figura_elegida.instantiate() as Node3D
		_modelo.name = "Modelo"
		if caceria_de_clase!=&"":_modelo.scale*=factor_tamano_caceria
		add_child(_modelo)
	if caceria_de_clase!=&"":
		if not figura_elegida:_modelo.scale*=factor_tamano_caceria
		for hijo in get_children():
			if hijo is Node3D and hijo!=_modelo:
				hijo.position*=factor_tamano_caceria
				hijo.scale*=factor_tamano_caceria
	var indicador := preload("res://fauna/indicador_de_encargo.gd").new()
	indicador.name = "IndicadorDeEncargo"
	add_child(indicador)
	floor_snap_length=maxf(floor_snap_length,.20)
	floor_constant_speed=true
	_hogar = global_position
	_destino = _hogar
	_pausa = randf_range(0.0, pausa_maxima)
	_patas = _modelo.find_children("Pata*", "Node3D", false, false)
	if _zona:
		_zona.usado.connect(entrar_en_combate)
	if anomala:
		nombre_de_combate = "%s Anómalo" % nombre_de_combate
		if modelo_anomalo==null:RasgoAnomalo.aplicar(_modelo, tono_anomalo, rasgo_anomalo)


func _physics_process(delta: float) -> void:
	if _en_combate:
		return
	if _deteccion and nivel_hostil > 0:
		_buscar_rival()
		if _en_combate:
			return
	if not is_on_floor():
		velocity.y -= 25.0 * delta

	var marcha := Vector3.ZERO
	if _pausa > 0.0:
		_pausa -= delta
	else:
		var hacia := _destino - global_position
		hacia.y = 0.0
		if global_position.y < altura_minima and _destino != _hogar:
			# Se metió en agua honda: da la vuelta.
			_destino = _hogar
		elif hacia.length() < 0.4 or _tiempo_atascado > .55:
			_descansar()
		else:
			marcha = hacia.normalized() * velocidad

	velocity.x = move_toward(velocity.x, marcha.x, 6.0 * delta)
	velocity.z = move_toward(velocity.z, marcha.z, 6.0 * delta)
	move_and_slide()

	# Si quiere caminar y casi no avanza, es que algo le cierra el paso.
	if marcha!=Vector3.ZERO and get_real_velocity().dot(marcha.normalized())<velocidad*.38:
		_tiempo_atascado += delta
	else:
		_tiempo_atascado = 0.0

	_animar(delta)


# Se detiene un rato y elige el próximo lugar al que caminar.
func _descansar() -> void:
	_pausa = randf_range(pausa_minima, pausa_maxima)
	_tiempo_atascado = 0.0
	_destino=global_position
	if radio_de_paseo<=0.0:return
	for intento in 6:
		var angulo := randf()*TAU
		var distancia := sqrt(randf())*radio_de_paseo
		var candidato := _hogar+Vector3(cos(angulo),0,sin(angulo))*distancia
		if _trayecto_de_paseo(candidato):
			_destino=candidato
			return

func _trayecto_de_paseo(destino: Vector3) -> bool:
	var distancia := Vector2(destino.x-global_position.x,destino.z-global_position.z).length()
	if distancia<.45:return false
	var tramos := clampi(ceili(distancia/.65),1,12)
	var normal_minima := cos(deg_to_rad(pendiente_de_paseo))
	var apoyo_anterior:=global_position
	var espacio:=get_world_3d().direct_space_state
	for tramo in range(1,tramos+1):
		var posicion:=global_position.lerp(destino,float(tramo)/tramos)
		if filtro_de_paseo.is_valid() and not filtro_de_paseo.call(posicion):return false
		posicion.y=apoyo_anterior.y
		var apoyo:=Suelo.apoyo_cercano(self,posicion,.46,.52)
		if apoyo.is_empty() or apoyo.position.y<altura_minima or apoyo.normal.y<normal_minima:return false
		var piso: Vector3=apoyo.position
		var distancia_horizontal:=Vector2(piso.x-apoyo_anterior.x,piso.z-apoyo_anterior.z).length()
		if absf(piso.y-apoyo_anterior.y)>maxf(.13,distancia_horizontal*tan(deg_to_rad(pendiente_de_paseo))+.065):return false
		var altura_del_cuerpo:=Vector3.UP*.29
		var barrera:=PhysicsRayQueryParameters3D.create(apoyo_anterior+altura_del_cuerpo,piso+altura_del_cuerpo,Suelo.CAPA_DEL_MUNDO|16)
		if not espacio.intersect_ray(barrera).is_empty():return false
		apoyo_anterior=piso
	return true


func _animar(delta: float) -> void:
	var avance := get_real_velocity() if not _en_combate else Vector3.ZERO
	var rapidez := Vector2(avance.x,avance.z).length()/maxf(velocidad,.01)
	if rapidez>.15:
		var angulo := atan2(-avance.x,-avance.z)
		_modelo.global_rotation.y = lerp_angle(_modelo.global_rotation.y, angulo, 1.0 - exp(-6.0 * delta))
		_fase_de_paso += delta * 8.0 * rapidez
	if _modelo.has_method("animar_movimiento"):
		var tamano:=factor_tamano_caceria if caceria_de_clase!=&"" else 1.0
		_modelo.animar_movimiento(delta,avance/tamano,velocidad/tamano,is_on_floor())
		return
	# Las patas se mueven en diagonal: delantera izquierda con trasera derecha.
	var balanceo := sin(_fase_de_paso) * 0.5 * clampf(rapidez, 0.0, 1.0)
	for i in _patas.size():
		(_patas[i] as Node3D).rotation.x = balanceo if i % 3 == 0 else -balanceo


# Después de una huida o derrota, el asaltante espera a que el jugador salga de su alcance.
func _buscar_rival() -> void:
	var cuerpos := _deteccion.get_overlapping_bodies()
	if cuerpos.is_empty():
		_puede_atacar = true
		return
	if not _puede_atacar:
		return
	for cuerpo in cuerpos:
		var jugador := cuerpo as Jugador
		if jugador and nivel_hostil >= jugador.nivel_de_prueba:
			_puede_atacar = false
			if not Interfaz.ocupada():
				entrar_en_combate(jugador)
			return


func entrar_en_combate(jugador: Jugador, encadenado := false) -> bool:
	if not is_inside_tree() or not is_instance_valid(jugador) or not jugador.is_inside_tree(): return false
	if _en_combate or Interfaz.ocupada(encadenado):
		return false
	_en_combate = true
	jugador.avistar_fauna(nombre_de_combate)
	velocity = Vector3.ZERO
	var rival := jugador.global_position - global_position
	_modelo.global_rotation.y = atan2(-rival.x, -rival.z)
	_animar(0.0)
	jugador.encarar(global_position)
	jugador.camara.encuadrar_combate(self)
	Interfaz.combate.iniciar(
		jugador.modelo, _modelo, nombre_de_combate, vida_de_combate, dano_de_combate,
		estilo_de_combate, limite_de_turnos, ficha_de_combate, {
			"encadenado": encadenado,
			"nivel": ficha_de_combate.nivel if ficha_de_combate != null else maxi(1, nivel_hostil),
			"repetible": not encuentro_unico and (get_parent() is Manada or nivel_hostil == 0) and not (Encargos.hace_falta(objeto_de_encargo) or Encargos.hace_falta(derrota_que_cuenta)),
			"anomalo": anomala, "clave": clave_de_experiencia if not clave_de_experiencia.is_empty() else str(get_path()),
			"incluido_en_hito": experiencia_incluida_en_hito,
			"caceria_de_clase":str(caceria_de_clase),
		}
	)
	var victoria: bool = await Interfaz.combate.terminado
	if not is_inside_tree(): return false
	if is_instance_valid(jugador):
		jugador.camara.restaurar_exploracion()
	_en_combate = false
	if not victoria:
		return false
	hide()
	if get_parent() is Manada:
		(get_parent() as Manada).registrar_derrota(clave_de_experiencia)
	if anomala:
		var especie := nombre_de_combate.trim_suffix(" Anómalo")
		FaunaAnomala.registrar_caza(especie)
		AvisoAnomalo.mostrar(get_tree(), especie)
		Sonido.efecto(&"ficha_anomala", 0.0)
	if derrota_que_cuenta != &"":
		Encargos.contar(derrota_que_cuenta, clave_de_derrota_unica)
	if objeto_de_encargo != &"" and Encargos.hace_falta(objeto_de_encargo):
		Encargos.contar(objeto_de_encargo)
	if efecto_al_ser_cazado:
		var efecto := efecto_al_ser_cazado.instantiate() as Node3D
		get_parent().add_child(efecto)
		efecto.global_position = global_position + Vector3.UP * 0.6
	Guardado.solicitar_guardado()
	queue_free()
	return true
