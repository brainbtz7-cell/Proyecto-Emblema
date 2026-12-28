extends Node
## Dos encuentros ambientales sobre la identidad persistente del Bardo existente.
enum Momento { JUNCO, SALUDANDO, SALIENDO, DESVANECIENDO, BOSQUE, DEFINITIVO, ESPERANDO }
## Radio para que salude al aproximarse; no consume la interacción del pescador.
@export var radio_saludo := 3.5
## Punto regional del rincón del bosque, separado del sendero y editable.
@export var punto_bosque := Vector2(-24,-2)
## Volumen bajo, medido respecto del personaje y no de la cámara al saltar.
@export var volumen_musica_db := -23.0
@export var radio_musica := 16.0
@export var rapidez_salida := 2.2
## Si una colisión interrumpe su salida, se despide visualmente sin quedar atrapado.
@export var tiempo_maximo_salida := 12.0
@export_multiline var saludo := "Bonjour, viajero. Te dejo con el pescador: conoce esta costa tan bien que hasta las gaviotas le preguntan por dónde volver. Yo voy a ver si encuentro un camino que todavía no me conozca. ¡Au revoir!"
@export_multiline var charla_bosque := "Voilà. Una canción para pies cansados. No se la dediqué al árbol, pero se quedó hasta el final. Sentate un rato, si querés. El camino sabe esperar."
@export_multiline var charla_bosque_al_volver := "Ah, volviste. El árbol sigue acá, por si venías a pedirle otra canción. Yo también, pero a mí se me puede interrumpir. À bientôt, viajero."
var saludo_junco := false
var saludo_bosque := false
var momento := Momento.JUNCO
var preparada := false
var _cargado := false
var _bardo: CharacterBody3D
var _mundo: Node3D
var _jugador: CharacterBody3D
var _pescador: Node3D
var _origen_pescador := 0.0
var _pescador_restaurado := false
var _destino_final := Vector3.ZERO
var _punto_junco := Vector3.ZERO
var _ruta_salida: Array[Vector3] = []
var _paso := 0
var _musical: Node3D
var _rincon: Node3D
var _voz: AudioStreamPlayer
var _charlando := false
var _tiempo_salida := 0.0

func _ready() -> void:
	_bardo = get_parent()
	_mundo = _bardo.get_parent()
	_jugador = _mundo.get_node("Jugador")
	_pescador = _mundo.get_node("Pescador")
	_destino_final = _bardo.position
	while not _mundo.get_node("Junco").preparada:await get_tree().physics_frame
	_punto_junco = _pescador.global_position+Vector3(1.6,0,-1.2)
	_punto_junco.y = _mundo.get_node("Junco/Terreno").altura_en(_punto_junco.x,_punto_junco.z)+.1
	_origen_pescador = _pescador.get_node("Modelo").rotation.y
	for p: Vector3 in [Vector3(-17,0,908),Vector3(-12,0,906),Vector3(-7,0,906)]:
		p.y = _mundo.get_node("Junco/Terreno").altura_en(p.x,p.z)+.1
		_ruta_salida.append(p)
	_musical = preload("res://personajes/modelos/profeta_y_bardo/bardo_musical.tscn").instantiate()
	_musical.name = "InterpretacionMusical"
	_bardo.add_child(_musical)
	_preparar_rincon()
	# Las partidas anteriores avanzadas no reciben una falsa primera visita.
	if not _cargado and Encargos.iniciada(preload("res://encargos/puerto_junco_pescador_lomos.tres")):saludo_junco = true
	preparada = true
	_actualizar_momento()

func _preparar_rincon() -> void:
	_rincon = Node3D.new()
	_rincon.name = "RinconDelBardo"
	_mundo.add_child(_rincon)
	_rincon.position = Vector3(punto_bosque.x,_mundo.terreno.altura_en(punto_bosque.x,punto_bosque.y),punto_bosque.y)
	var tronco := MeshInstance3D.new()
	var malla := CylinderMesh.new()
	malla.top_radius = .23
	malla.bottom_radius = .25
	malla.height = 1.25
	malla.radial_segments = 14
	tronco.mesh = malla
	tronco.position.y = .24
	tronco.rotation.z = PI/2
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("796245")
	material.albedo_texture = preload("res://mundo/junco_muestra/texturas/madera_color.png")
	material.roughness = 1.0
	tronco.material_override = material
	_rincon.add_child(tronco)
	var cuerpo := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(1.25,.46,.46)
	forma.shape = caja
	forma.position.y = .23
	cuerpo.add_child(forma)
	_rincon.add_child(cuerpo)
	_voz = AudioStreamPlayer.new()
	var musica: AudioStreamWAV = preload("res://sonido/bardo_laudy_tarareo.wav").duplicate()
	musica.loop_mode = AudioStreamWAV.LOOP_FORWARD
	musica.loop_end = roundi(musica.get_length()*musica.mix_rate)
	_voz.stream = musica
	_voz.volume_db = -80
	_rincon.add_child(_voz)
	# La arboleda acompaña el claro; sus troncos quedan lejos del asiento y del sendero.
	for p: Vector2 in [Vector2(-5,-2),Vector2(5,1),Vector2(-3,5),Vector2(3,-5)]:
		var sitio := punto_bosque+p
		if TrazadoSalbruma.distancia_a_camino(sitio)<4.5:continue
		var altura: float = _mundo.terreno.altura_en(sitio.x,sitio.y)
		var consulta := PhysicsShapeQueryParameters3D.new()
		var prueba := SphereShape3D.new()
		prueba.radius = 1.0
		consulta.shape = prueba
		consulta.transform.origin = Vector3(sitio.x,altura+1.2,sitio.y)
		consulta.collision_mask = 1
		if not _mundo.get_world_3d().direct_space_state.intersect_shape(consulta).is_empty():continue
		var arbol := preload("res://mundo/junco_muestra/modelos/ArbolCostero.glb").instantiate() as Node3D
		_rincon.add_child(arbol)
		arbol.global_position = Vector3(sitio.x,altura,sitio.y)
		var tronco_fisico := StaticBody3D.new()
		var colision := CollisionShape3D.new()
		var cilindro := CylinderShape3D.new()
		cilindro.height = 2.5
		cilindro.radius = .2
		colision.shape = cilindro
		colision.position.y = 1.25
		tronco_fisico.add_child(colision)
		arbol.add_child(tronco_fisico)

func _final_disponible() -> bool:
	return _bardo.unido or (_bardo.encargo_requerido != null and Encargos.iniciada(_bardo.encargo_requerido))

func _actualizar_momento() -> void:
	if not preparada:return
	if not saludo_junco and momento==Momento.JUNCO and Encargos.estado_de(preload("res://encargos/puerto_junco_pescador_lomos.tres"))==Encargos.Estado.COMPLETADO:saludo_junco=true
	if _bardo.unido:
		momento = Momento.DEFINITIVO
		_musical.hide()
		_bardo.get_node("Modelo").show()
		_bardo.get_node("Modelo").gesto_social=0
		_bardo.get_node("Interactuable").disponible = false
		_voz.stop()
		return
	if _final_disponible():
		if momento != Momento.DEFINITIVO:
			_bardo.position = _destino_final if not _bardo.unido else _bardo.position
			_bardo.velocity = Vector3.ZERO
		momento = Momento.DEFINITIVO
	elif momento not in [Momento.SALUDANDO,Momento.SALIENDO,Momento.DESVANECIENDO]:
		momento = (Momento.BOSQUE if Encargos.estado_de(preload("res://encargos/puerto_junco_pescador_lomos.tres"))==Encargos.Estado.COMPLETADO else Momento.ESPERANDO) if saludo_junco else Momento.JUNCO
		_bardo.global_position = _rincon.global_position if saludo_junco else _punto_junco
	_musical.visible = momento == Momento.BOSQUE
	_bardo.get_node("Modelo").visible = momento != Momento.BOSQUE
	_bardo.get_node("Modelo").gesto_social = 1 if momento == Momento.JUNCO else 0
	if momento == Momento.BOSQUE:
		_bardo.get_node("Colision").position.y = .5
		_bardo.get_node("Interactuable/Forma").position.y = .65
	else:
		_bardo.get_node("Colision").position.y = .85
		_bardo.get_node("Interactuable/Forma").position.y = .8
	_bardo.visible = momento!=Momento.ESPERANDO
	_bardo.get_node("Interactuable").disponible = momento in [Momento.BOSQUE,Momento.DEFINITIVO]
	if momento == Momento.BOSQUE:_bardo.get_node("Interactuable").accion = "Escuchar al Bardo"
	if momento != Momento.JUNCO and not _pescador_restaurado:
		_pescador.get_node("Modelo").rotation.y = _origen_pescador
		_pescador_restaurado = true
	if momento!=Momento.BOSQUE:_voz.stop()

## Devuelve true mientras estas apariciones conducen al actor; la compañía original sigue intacta.
func conducir(delta: float) -> bool:
	if not preparada:return true
	if _final_disponible() and momento != Momento.DEFINITIVO:_actualizar_momento()
	if momento == Momento.DEFINITIVO:return false
	var ocupada := Interfaz.ocupada()
	if momento == Momento.JUNCO and not ocupada:
		var hacia: Vector3 = _pescador.global_position-_bardo.global_position
		_bardo.get_node("Modelo").rotation.y = atan2(-hacia.x,-hacia.z)
		_pescador.get_node("Modelo").rotation.y = atan2(hacia.x,hacia.z)
		if _jugador.global_position.distance_to(_bardo.global_position)<radio_saludo:_saludar()
	elif momento == Momento.SALIENDO and not ocupada:
		_tiempo_salida += delta
		if _tiempo_salida>tiempo_maximo_salida:
			_retirarse()
			return true
		var hacia := _ruta_salida[_paso]-_bardo.global_position
		hacia.y = 0
		if hacia.length()<.45:
			_paso += 1
			if _paso == _ruta_salida.size():
				_retirarse()
				return true
		_bardo.velocity.x = hacia.normalized().x*rapidez_salida
		_bardo.velocity.z = hacia.normalized().z*rapidez_salida
		_bardo.velocity.y = -1.0 if _bardo.is_on_floor() else maxf(-20,_bardo.velocity.y-22*delta)
		_bardo.move_and_slide()
		_bardo.get_node("Modelo").rotation.y = lerp_angle(_bardo.get_node("Modelo").rotation.y,atan2(-hacia.x,-hacia.z),1-exp(-8*delta))
	if momento == Momento.BOSQUE:
		var distancia := Vector2(_jugador.global_position.x-_bardo.global_position.x,_jugador.global_position.z-_bardo.global_position.z).length()
		var escuchar := distancia < radio_musica and not ocupada and not Sonido.silencio
		if escuchar:
			_voz.volume_db = nivel_musica_en(distancia)
			if not _voz.playing:_voz.play()
		elif _voz.playing:_voz.stop()
	return true

func nivel_musica_en(distancia: float) -> float:
	return volumen_musica_db+20*log(maxf(.001,1-smoothstep(2,radio_musica,distancia)))/log(10)

func _saludar() -> void:
	momento = Momento.SALUDANDO
	_bardo.get_node("Modelo").gesto_social = 2
	saludo_junco = true
	var hacia := _jugador.global_position-_bardo.global_position
	_bardo.get_node("Modelo").rotation.y = atan2(-hacia.x,-hacia.z)
	Guardado.solicitar_guardado()
	await Interfaz.dialogo.decir(_bardo.nombre,saludo)
	Interfaz.dialogo.cerrar()
	if momento == Momento.DEFINITIVO:return
	momento = Momento.SALIENDO
	_actualizar_momento()

func _retirarse() -> void:
	momento = Momento.DESVANECIENDO
	var fundido := create_tween().set_parallel()
	var mallas := _bardo.get_node("Modelo").find_children("*","GeometryInstance3D",true,false)
	for malla: GeometryInstance3D in mallas:fundido.tween_property(malla,"transparency",1.0,.5)
	await fundido.finished
	for malla: GeometryInstance3D in mallas:malla.transparency = 0.0
	if momento == Momento.DEFINITIVO:return
	momento = Momento.BOSQUE
	_actualizar_momento()

func conversar() -> void:
	if momento != Momento.BOSQUE or _charlando or Interfaz.ocupada():return
	_charlando = true
	var texto := charla_bosque_al_volver if saludo_bosque else charla_bosque
	saludo_bosque = true
	Guardado.solicitar_guardado()
	await Interfaz.dialogo.decir(_bardo.nombre, texto)
	Interfaz.dialogo.cerrar()
	_charlando = false

func a_diccionario() -> Dictionary:
	return {"saludo_junco":saludo_junco,"saludo_bosque":saludo_bosque}

func desde_diccionario(datos: Dictionary) -> void:
	_cargado = true
	saludo_junco = datos.get("saludo_junco",false) is bool and datos.get("saludo_junco",false)
	saludo_bosque = datos.get("saludo_bosque",false) is bool and datos.get("saludo_bosque",false)
	momento = Momento.JUNCO
	_actualizar_momento()
