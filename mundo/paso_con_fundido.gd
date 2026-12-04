extends BoteDeViaje
## Límite automático de etapa: reutiliza el viaje y el fundido existentes.
@export var nombre_destino := ""
@export var mostrar_rotulo := false
## Advertencia solo para la incursión peligrosa, no para el primer rescate.
@export var advertir_en: Encargo
@export var secuencia_peligrosa: Node3D
@export var retirada: Node3D
@export_multiline var advertencia := "Preparáte bien. El Bastión es peligroso: %s. No podrás curarte ni cambiar equipo entre estos combates."
var _intentando := false
var _cerco: MeshInstance3D
var _forma_cerco: CollisionShape3D
var _limite: Area3D
var _esperando: Node3D

func _ready() -> void:
	super._ready()
	_zona.collision_layer = 0
	var limite := Area3D.new()
	_limite = limite
	limite.name = "Limite"
	limite.collision_layer = 0
	limite.collision_mask = 2
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(5,4,1.8)
	forma.shape = caja
	forma.position.y = 1
	limite.add_child(forma)
	add_child(limite)
	limite.body_entered.connect(func(cuerpo: Node3D) -> void:
		if cuerpo is Jugador:_esperando = cuerpo)
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "PasoCerrado"
	add_child(cuerpo)
	_forma_cerco = CollisionShape3D.new()
	var solido := BoxShape3D.new()
	solido.size = Vector3(5,1.6,.25)
	_forma_cerco.shape = solido
	_forma_cerco.position.y = .8
	cuerpo.add_child(_forma_cerco)
	_cerco = MeshInstance3D.new()
	var madera := BoxMesh.new()
	madera.size = solido.size
	_cerco.mesh = madera
	_cerco.position.y = .8
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("745d43")
	_cerco.material_override = material
	add_child(_cerco)
	if mostrar_rotulo:
		var rotulo := Label3D.new()
		rotulo.name = "DestinoEnSuelo"
		rotulo.text = nombre_destino.to_upper()
		rotulo.font_size = 48
		rotulo.pixel_size = .013
		rotulo.rotation_degrees.x = -90
		rotulo.position = Vector3(0,.055,3)
		add_child(rotulo)
	_actualizar()

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(_esperando):return
	if not _limite.overlaps_body(_esperando):
		_esperando = null
		return
	# No pierde una entrada que coincida con el margen breve de cierre de un diálogo.
	if _intentando or not _zona.disponible or Interfaz.ocupada():return
	var jugador := _esperando
	_esperando = null
	_al_usar.call_deferred(jugador)

func _actualizar() -> void:
	super._actualizar()
	if _cerco: _cerco.visible = not _zona.disponible
	if _forma_cerco: _forma_cerco.set_deferred("disabled",_zona.disponible)

func _al_usar(jugador: Jugador) -> void:
	if _intentando or not _zona.disponible or Interfaz.ocupada(): return
	_intentando = true
	if advertir_en and Encargos.estado_de(advertir_en)==Encargos.Estado.ACTIVO:
		var cantidad := int(secuencia_peligrosa.pendientes()) if secuencia_peligrosa else 3
		var peligro := "te esperan dos soldados Klaimyr y luego el Capitán" if cantidad==3 else "queda un soldado Klaimyr y luego el Capitán" if cantidad==2 else "te espera el Capitán"
		var elegida: int = await Interfaz.dialogo.preguntar("Bastión Sumergido",advertencia%peligro,["Entrar al Bastión","Volver a prepararme"],1)
		Interfaz.dialogo.cerrar()
		if elegida!=0:
			if retirada: jugador.teletransportar(retirada.global_position)
			_intentando = false
			return
		while Interfaz.ocupada(): await get_tree().process_frame
	await super._al_usar(jugador)
	Guardado.solicitar_guardado()
	_intentando = false
