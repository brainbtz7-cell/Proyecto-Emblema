class_name GestosDeCombate
extends Node
## Desplaza solo los modelos durante las acciones. Las colisiones se quedan en su lugar.

## Tiempo de carga normal de la lanza, en segundos.
@export var carga_de_lanza := .16
## Tiempo de la embestida, en segundos.
@export var avance_de_lanza := .22
## Tiempo de regreso a la posición inicial, en segundos.
@export var regreso_de_lanza := .29


## Destino visual en el espacio del actor, sin mover su cuerpo de exploración.
static func posicion_de_contacto(actor: Node3D, rival: Node3D, alcance: float) -> Vector3:
	if actor.has_method("minimo_contacto_visual"):alcance=maxf(alcance,actor.minimo_contacto_visual())
	var destino := (actor.get_parent() as Node3D).to_local(rival.global_position)
	var hacia := destino-actor.position
	hacia.y = 0
	var recorrido := maxf(0.0,hacia.length()-alcance)
	var paso_maximo := float(actor.get_meta("paso_de_combate",-1.0))
	if paso_maximo>=0.0:recorrido=minf(recorrido,paso_maximo)
	if is_zero_approx(recorrido):return actor.position
	var contacto := actor.position+hacia.normalized()*recorrido
	contacto.y = lerpf(actor.position.y,destino.y,.65) if paso_maximo<0.0 else actor.position.y
	return contacto


func estocada(lanza: ArmaDelGuerrero, atacante: Node3D, blanco: Node3D,
		dano: int, insignia: bool, palanca: bool, al_impactar: Callable, rapida := false, ensayo := false) -> void:
	var p := ArmaDelGuerrero.Postura
	var tridente := lanza.id == "trident"
	var origen := atacante.position
	var inclinacion_inicial := atacante.rotation.x
	var destino := blanco.position
	var hacia := destino - origen
	hacia.y = 0
	var direccion := hacia.normalized()
	var carga := carga_de_lanza * (1.55 if insignia else 1.0)
	if rapida:
		carga *= .48
	var avance := avance_de_lanza * (.82 if palanca else 1.0)
	var recuperacion := regreso_de_lanza
	if tridente:
		carga += .14
		avance += .08
		recuperacion += .10
	if atacante.has_method("animar_accion_equipo"):atacante.animar_accion_equipo(lanza.id,carga+avance+recuperacion)
	var contacto := posicion_de_contacto(atacante,blanco,lanza.alcance())
	contacto.y = lerpf(origen.y, destino.y, .65)
	var retroceso := minf(.22 if insignia else .10, hacia.length() * .12)
	var pose_de_carga := p.CARGA_BAJA if palanca else p.CARGA
	if tridente:
		pose_de_carga = p.CARGA_TRIDENTE
	lanza.colocar(pose_de_carga, carga)
	var gesto := create_tween()
	gesto.tween_property(atacante, "position", origen - direccion * retroceso, carga).set_trans(Tween.TRANS_SINE)
	if tridente:
		gesto.parallel().tween_property(atacante, "rotation:x", inclinacion_inicial + .16, carga)
	await gesto.finished
	var pose_de_contacto := p.ESTOCADA_BAJA if palanca else p.ESTOCADA
	if tridente:
		pose_de_contacto = p.EMPUJE_BAJO_TRIDENTE if palanca else p.EMPUJE_TRIDENTE
	lanza.colocar(pose_de_contacto, avance)
	var paso := create_tween()
	paso.tween_property(atacante, "position", contacto, avance).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	if tridente:
		paso.parallel().tween_property(atacante, "rotation:x", inclinacion_inicial - .09, avance)
	await paso.finished
	lanza.colocar(pose_de_contacto)
	al_impactar.call()
	var fuerza := 1.45 if insignia else 1.0
	lanza.colocar(lanza.reposo(), recuperacion)
	var vuelta := create_tween()
	vuelta.tween_property(atacante, "position", origen, recuperacion).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if tridente:
		vuelta.parallel().tween_property(atacante, "rotation:x", inclinacion_inicial, recuperacion)
	await _reaccion(blanco, direccion, dano, false, fuerza, ensayo)
	if vuelta.is_running():
		await vuelta.finished


## El mandoble cruza el frente en un arco. El hacha cae por encima del hombro.
func corte(arma: ArmaDelGuerrero, atacante: Node3D, blanco: Node3D, alternado: bool,
		intenso: bool, al_impactar: Callable) -> void:
	if atacante.has_method("puede_animar_corte") and atacante.call("puede_animar_corte",arma.id):
		await atacante.call("ejecutar_corte_animado",arma,blanco,intenso,al_impactar)
		return
	var hacha := arma.id in ["war_axe","mace_shield"]
	var lado := -1.0 if alternado else 1.0
	var origen := atacante.position
	var rotacion := atacante.rotation
	var marca := posicion_de_contacto(atacante,blanco,arma.alcance())
	if not atacante.has_meta("paso_de_combate"):marca.y=lerpf(origen.y,blanco.position.y,.75)

	var alzar := 138.0 if hacha else 116.0
	var impacto := 10.0 if hacha else 0.0
	var terminar := -46.0 if hacha else -106.0
	var carga := (.43 if hacha else .36) + (.10 if intenso else 0.0)
	var descenso := .18 if hacha else .24
	var continuar := .27 if hacha else .23
	var arco := _posar_corte.bind(arma, atacante, rotacion, hacha, lado)
	if atacante.has_method("animar_accion_equipo"):atacante.animar_accion_equipo(arma.id,carga+descenso+continuar+(.40 if hacha else .34))

	# Se acerca mientras alza el arma. El cuerpo ya está cerca al barrer con el filo.
	_aplicar_agarre_corte(alzar, arma, hacha, lado, carga)
	var preparar := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	preparar.tween_property(atacante, "position", marca, carga)
	preparar.tween_property(atacante, "rotation", _rotacion_de_corte(rotacion, alzar, hacha, lado), carga)
	await preparar.finished

	var golpe := create_tween()
	golpe.tween_method(arco, alzar, impacto, descenso).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	golpe.tween_callback(al_impactar)
	golpe.tween_method(arco, impacto, terminar, continuar).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await golpe.finished

	var regreso := .40 if hacha else .34
	arma.colocar(arma.reposo(), regreso)
	var vuelta := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	vuelta.tween_property(atacante, "position", origen, regreso)
	vuelta.tween_property(atacante, "rotation", rotacion, regreso)
	await vuelta.finished


func _posar_corte(angulo: float, arma: ArmaDelGuerrero, atacante: Node3D,
		rotacion: Vector3, hacha: bool, lado: float) -> void:
	atacante.rotation = _rotacion_de_corte(rotacion, angulo, hacha, lado)
	_aplicar_agarre_corte(angulo, arma, hacha, lado)


func _aplicar_agarre_corte(angulo: float, arma: ArmaDelGuerrero, hacha: bool, lado: float,
		segundos := 0.0) -> void:
	var a := deg_to_rad(angulo)
	if hacha:
		var eje := Vector3(.17 * lado, sin(a), -cos(a)).normalized()
		var centro := Vector3(.22 * lado, .42 + maxf(sin(a), 0.0) * .32, -.23 - cos(a) * .13)
		var filo := Vector3(0, -cos(a), -sin(a))
		arma.orientar_corte(centro, eje, filo, segundos)
	else:
		var eje := Vector3(sin(a) * lado, .08 + sin(a) * .29, -cos(a)).normalized()
		var centro := Vector3(sin(a) * lado * .18, .34 + sin(a) * .13, -.34)
		var filo := Vector3(-cos(a) * lado, 0, -sin(a))
		arma.orientar_corte(centro, eje, filo, segundos)


func _rotacion_de_corte(reposo: Vector3, angulo: float, hacha: bool, lado: float) -> Vector3:
	var a := deg_to_rad(angulo)
	if hacha:
		return reposo + Vector3(-.17 * cos(a), -.12 * lado, -.09 * sin(a) * lado)
	return reposo + Vector3(0, -.32 * a * lado, .10 * sin(a) * lado)


func impacto_del_arma(atacante: Node3D, blanco: Node3D, dano: int) -> void:
	var hacia := blanco.global_position - atacante.global_position
	hacia.y = 0
	await _reaccion(blanco, hacia.normalized(), dano, false, 1.0)


func impacto_de_ensayo(atacante: Node3D, blanco: Node3D) -> void:
	var hacia := blanco.global_position - atacante.global_position
	hacia.y = 0
	await _reaccion(blanco, hacia.normalized(), 0, false, 1.0, true)


func defender(modelo: Node3D) -> void:
	if modelo.has_method("poner_guardia"):
		modelo.poner_guardia(true)
		await get_tree().create_timer(.16).timeout
		return
	var gesto := create_tween()
	gesto.tween_property(modelo, "rotation:x", -0.26, 0.16).set_trans(Tween.TRANS_QUAD)
	if modelo is Figura:
		gesto.parallel().tween_property(modelo, "guardia_de_combate", 1.30, 0.16)
	await gesto.finished


func alistar(modelo: Node3D, angulo: float, texto: String, color: Color) -> void:
	if not texto.is_empty():_mostrar_impacto(modelo.global_position + Vector3.UP * 0.9, texto, color, false)
	if modelo.has_method("preparar_postura"):
		modelo.preparar_postura(angulo)
		await get_tree().create_timer(.29).timeout
		return
	var gesto := create_tween()
	gesto.tween_property(modelo, "rotation:x", angulo, 0.29).set_trans(Tween.TRANS_SINE)
	await gesto.finished


func bajar_guardia(modelo: Node3D) -> void:
	modelo.rotation.x = 0.0
	if modelo.has_method("preparar_postura"):
		modelo.preparar_postura(0.0)
	elif modelo.has_method("poner_guardia"):
		modelo.poner_guardia(false)
	if modelo is Figura:
		modelo.guardia_de_combate = 0.0


func golpear(
	atacante: Node3D, blanco: Node3D, dano: int, defendido: bool, al_impactar: Callable,
	fuerza := 1.0
) -> void:
	# Los encuentros anteriores también presentan el arma equipada en el mundo.
	var equipada := atacante.find_child("ArmaEquipada", true, false) as ArmaDelGuerrero
	if equipada != null:
		if equipada.pesada():
			var contacto := func() -> void:
				al_impactar.call()
				var hacia := blanco.global_position - atacante.global_position
				hacia.y = 0
				_reaccion(blanco, hacia.normalized(), dano, defendido, fuerza)
			await corte(equipada, atacante, blanco, false, fuerza > 1.0, contacto)
		else:
			await estocada(equipada, atacante, blanco, dano, fuerza > 1.0, false, al_impactar)
		return
	var pinza := atacante.get_node_or_null("PinzaDerecha") as Node3D
	var giro_pinza := pinza.rotation.y if pinza != null else 0.0
	var origen := atacante.position
	var hacia := blanco.global_position - atacante.global_position
	hacia.y = 0.0
	var direccion := hacia.normalized()
	var impulso := minf(hacia.length() * 0.53, float(atacante.get_meta("paso_de_combate",0.78 * fuerza)))
	var paso := (atacante.get_parent() as Node3D).global_basis.inverse() * direccion
	var golpe := create_tween()
	var espera := 0.16 * fuerza
	var articulado := atacante.has_method("preparar_golpe")
	if articulado:atacante.preparar_golpe(espera,.11,.25,fuerza)
	golpe.tween_property(atacante, "position", origen - paso * 0.16 * fuerza, espera).set_trans(Tween.TRANS_SINE)
	if not articulado:golpe.parallel().tween_property(atacante, "rotation:x", -0.20 * fuerza, espera)
	if pinza != null:
		golpe.parallel().tween_property(pinza, "rotation:y", giro_pinza - .55, espera)
	if atacante is Figura:
		golpe.parallel().tween_property(atacante, "golpe_de_combate", -0.55 * fuerza, espera)
	golpe.tween_property(atacante, "position", origen + paso * impulso, 0.11).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	if not articulado:golpe.parallel().tween_property(atacante, "rotation:x", 0.24 * fuerza, 0.11)
	if pinza != null:
		golpe.parallel().tween_property(pinza, "rotation:y", giro_pinza + .35, .11)
	if atacante is Figura:
		golpe.parallel().tween_property(atacante, "golpe_de_combate", 1.60, 0.11)
	await golpe.finished
	al_impactar.call()

	var vuelta := create_tween().set_parallel()
	vuelta.tween_property(atacante, "position", origen, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if not articulado:vuelta.tween_property(atacante, "rotation:x", 0.0, 0.25)
	if pinza != null:
		vuelta.tween_property(pinza, "rotation:y", giro_pinza, .25)
	if atacante is Figura:
		vuelta.tween_property(atacante, "golpe_de_combate", 0.0, 0.25)
	await _reaccion(blanco, direccion, dano, defendido, fuerza)


func _reaccion(blanco: Node3D, direccion: Vector3, dano: int, defendido: bool, fuerza: float, ensayo := false) -> void:
	var articulado := blanco.has_method("recibir_impacto")
	if articulado:blanco.recibir_impacto(dano,defendido)
	var reposo_blanco := blanco.position
	var inclinacion := blanco.rotation.x
	var paso_blanco := (blanco.get_parent() as Node3D).global_basis.inverse() * direccion
	var texto := "Esquiva"
	var color := Color(0.76, 0.89, 1.0)
	var retroceso := 0.38
	if dano > 0 and defendido:
		texto = "Bloqueo  −%d" % dano
		color = Color(0.57, 0.96, 1.0)
		retroceso = 0.18
	elif dano > 0:
		texto = "−%d" % dano
		color = Color(1.0, 0.78, 0.4)
		retroceso = 0.27 * fuerza
	if ensayo:
		texto = "Impacto"
	_mostrar_impacto(blanco.global_position + Vector3.UP * 0.9, texto, color, ensayo or dano > 0, fuerza)

	var reaccion := create_tween().set_parallel(true)
	reaccion.tween_property(blanco, "position", reposo_blanco + paso_blanco * retroceso, 0.09)
	if not articulado:reaccion.tween_property(blanco, "rotation:x", inclinacion - 0.35, 0.09)
	reaccion.chain().tween_property(blanco, "position", reposo_blanco, 0.18).set_trans(Tween.TRANS_SINE)
	if not articulado:reaccion.parallel().tween_property(blanco, "rotation:x", 0.0, 0.18)
	if blanco is Figura and defendido:
		reaccion.parallel().tween_property(blanco, "guardia_de_combate", 0.0, 0.18)
	await reaccion.finished


func dano_pasivo(blanco: Node3D,dano: int,nombre: String,tipo: String) -> void:
	var color:=Color("89c795") if tipo=="veneno" else Color("d99591") if tipo=="sangrado" else Color("8fc7df")
	# Sin desplazamiento, arma ni partículas de impacto: es un estado, no otro ataque.
	_mostrar_impacto(blanco.global_position+Vector3.UP*.65,"%s −%d"%[nombre,dano],color,false)
	await get_tree().create_timer(.32).timeout

func caer(modelo: Node3D) -> void:
	if modelo.has_method("animar_caida"):
		await modelo.animar_caida(.30)
		return
	var gesto := create_tween().set_parallel(true)
	gesto.tween_property(modelo, "rotation:z", 0.7, 0.30).set_trans(Tween.TRANS_CUBIC)
	gesto.tween_property(modelo, "position:y", modelo.position.y - 0.27, 0.30)
	await gesto.finished


func _mostrar_impacto(punto: Vector3, texto: String, color: Color, acierto: bool, fuerza := 1.0) -> void:
	var numero := Label3D.new()
	numero.text = texto
	numero.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	numero.pixel_size = 0.007
	numero.font_size = 36
	numero.outline_size = 8
	numero.modulate = color
	numero.no_depth_test = true
	add_child(numero)
	numero.global_position = punto + Vector3.UP * 0.48
	var salida := numero.create_tween().set_parallel(true)
	salida.tween_property(numero, "global_position:y", numero.global_position.y + 0.54, 0.72).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	salida.tween_property(numero, "modulate:a", 0.0, 0.25).set_delay(0.47)
	salida.tween_property(numero, "outline_modulate:a", 0.0, 0.25).set_delay(0.47)
	salida.chain().tween_callback(numero.queue_free)

	if not acierto:
		return
	var chispas := CPUParticles3D.new()
	chispas.amount = roundi(14.0 * fuerza)
	chispas.one_shot = true
	chispas.emitting = false
	chispas.explosiveness = 1.0
	chispas.lifetime = 0.35
	chispas.spread = 180.0
	chispas.initial_velocity_min = 1.3
	chispas.initial_velocity_max = 3.2
	chispas.gravity = Vector3(0.0, -4.0, 0.0)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	var cubo := BoxMesh.new()
	cubo.size = Vector3(0.075, 0.075, 0.075)
	cubo.material = material
	chispas.mesh = cubo
	add_child(chispas)
	chispas.global_position = punto
	chispas.finished.connect(chispas.queue_free)
	chispas.emitting = true
