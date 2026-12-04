class_name AccesoDeCiudad
extends Node3D
## Barricada provisional de admisión. No modifica ni borra misiones históricas.
@export var cadena: CadenaDeEncargos
## Huella completa de la ciudad: evita entrar por agua o por los laterales.
@export var recinto := Rect2(60, -180, 42, 38)
## Punto exterior seguro para una partida guardada dentro de la ciudad bloqueada.
@export var entrada := Vector2(56, -151)
@export var destino := "Puerto Albor"
@export var altura_colision := 8.0
var abierto := false
var _barrera: StaticBody3D
var _rotulo: Label3D

func _ready() -> void:
	_barrera = StaticBody3D.new()
	_barrera.name = "BarricadaProvisional"
	_barrera.add_to_group(&"sin_superficie_de_apoyo")
	add_child(_barrera)
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(recinto.size.x, altura_colision, recinto.size.y)
	forma.shape = caja
	forma.position = Vector3(recinto.get_center().x, altura_colision*.5-1, recinto.get_center().y)
	_barrera.add_child(forma)
	var madera := StandardMaterial3D.new()
	madera.albedo_color = Color("7b6246")
	madera.roughness = 1
	var esquinas := [recinto.position, Vector2(recinto.end.x,recinto.position.y),recinto.end,Vector2(recinto.position.x,recinto.end.y)]
	for i in 4:
		var a: Vector2 = esquinas[i]
		var b: Vector2 = esquinas[(i+1)%4]
		var pasos := ceili(a.distance_to(b)/2)
		for j in pasos+1:
			var p := a.lerp(b,float(j)/pasos)
			_pieza(Vector3(p.x,_altura(p)+.8,p.y),Vector3(.12,1.6,.12),0,madera)
		for j in pasos:
			var p := a.lerp(b,(j+.5)/pasos)
			for alto in [.5,1.15]:
				_pieza(Vector3(p.x,_altura(p)+alto,p.y),Vector3(.09,.12,a.distance_to(b)/pasos+.08),atan2(b.x-a.x,b.y-a.y),madera)
	_rotulo = Label3D.new()
	_rotulo.name = "AvisoDeAcceso"
	_rotulo.position = Vector3(entrada.x,_altura(entrada)+2.2,entrada.y)
	_rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_rotulo.font_size = 32
	_rotulo.no_depth_test = true
	_rotulo.visibility_range_end = 20.0
	_rotulo.pixel_size = .005
	add_child(_rotulo)
	Encargos.cambiado.connect(_actualizar)
	_actualizar()

func _altura(p: Vector2) -> float:
	var terreno := get_parent().get_node_or_null("Terreno")
	return float(terreno.altura_en(p.x,p.y)) if terreno != null else 0.0

func _pieza(p: Vector3,tamano: Vector3,giro: float,material: Material) -> void:
	var malla := MeshInstance3D.new()
	var caja := BoxMesh.new()
	caja.size = tamano
	malla.mesh = caja
	malla.material_override = material
	malla.position = p
	malla.rotation.y = giro
	_barrera.add_child(malla)

func _actualizar() -> void:
	abierto = Encargos.cadena_completa(cadena)
	_barrera.visible = not abierto
	for hijo in _barrera.get_children():
		if hijo is CollisionShape3D:hijo.set_deferred("disabled",abierto)
	_rotulo.visible = not abierto
	_rotulo.text = "%s · acceso cerrado\nEntregas de %s · %d/%d\nTab · Diario" % [destino,cadena.nombre if cadena else "origen",Encargos.entregados_de(cadena),cadena.encargos.size() if cadena else 0]

func _physics_process(_delta: float) -> void:
	if abierto:return
	var jugador := get_tree().get_first_node_in_group("protagonista") as Jugador
	var albor := get_parent().get_node_or_null("Albor")
	var p := Vector2(jugador.global_position.x,jugador.global_position.z) if jugador else Vector2.INF
	if jugador and albor and albor.contiene(jugador.global_position):p -= Vector2(albor.desplazamiento.x,albor.desplazamiento.z)
	if jugador != null and recinto.has_point(p):
		# Resuelve también una carga antigua dentro del recinto o un salto/nado por fuera del camino.
		jugador.teletransportar(Vector3(entrada.x,_altura(entrada)+.15,entrada.y))
