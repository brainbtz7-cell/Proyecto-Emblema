class_name CentinelaDeSigilo
extends "res://personajes/asaltante_klaimyr.gd"
## Patrulla y percepción; el combate y la derrota siguen perteneciendo a CriaturaDePrueba.
signal descubierto(centinela: Node3D)
@export_group("Sigilo de prueba")
## Puntos relativos al padre; se recorren de ida y vuelta.
@export var ruta_de_patrulla: Array[Vector3] = []
## Alcance horizontal de la vista, en metros.
@export_range(1,20,.5) var alcance_visual := 10.0
## Apertura total del cono, en grados.
@export_range(20,160,5) var apertura_visual := 70.0
## Contacto cercano detectable también por detrás, siempre con visión libre.
@export_range(0,2,.1) var radio_cercano := .9
## Exposición continua necesaria para descubrir al jugador.
@export_range(.2,3,.05) var demora_descubrimiento := .85
## Segundos para disipar una sospecha completa al romper la visión.
@export_range(.2,4,.1) var demora_olvido := 1.0
## Descanso al llegar a cada punto de patrulla.
@export_range(0,4,.1) var espera_de_patrulla := 1.1
## Frecuencia de actualización del cono visual recortado por las coberturas.
@export_range(.05,.5,.05) var intervalo_del_cono := .15
var activo := true
var sospecha := 0.0
var _avisado := false
var _punto := 0
var _sentido := 1
var _espera := 0.0
var _hasta_cono := 0.0
var _jugador: Node3D
var _cono: MeshInstance3D
var _marca: Label3D
var _material_cono: StandardMaterial3D

func _ready() -> void:
	super._ready()
	add_to_group("centinelas_de_sigilo")
	if _zona: _zona.disponible = false
	_jugador = get_tree().get_first_node_in_group("protagonista") as Node3D
	_material_cono = StandardMaterial3D.new()
	_material_cono.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material_cono.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material_cono.cull_mode = BaseMaterial3D.CULL_DISABLED
	_material_cono.albedo_color = Color(1,.78,.28,.13)
	_cono = MeshInstance3D.new()
	_cono.name = "CampoVisual"
	_cono.material_override = _material_cono
	_cono.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_cono)
	_marca = Label3D.new()
	_marca.name = "Sospecha"
	_marca.position.y = 2.45
	_marca.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_marca.font_size = 52
	_marca.pixel_size = .008
	add_child(_marca)
	if ruta_de_patrulla.size()>1: _punto = 1

func _physics_process(delta: float) -> void:
	var libre := activo and not _en_combate and not Interfaz.ocupada()
	_cono.visible = libre
	_marca.visible = libre and sospecha>0
	if not libre:
		velocity = Vector3.ZERO
		_animar(delta)
		return
	if not is_instance_valid(_jugador): _jugador = get_tree().get_first_node_in_group("protagonista") as Node3D
	if not is_on_floor(): velocity.y -= 25*delta
	else: velocity.y = 0
	var marcha := Vector3.ZERO
	_espera = maxf(0,_espera-delta)
	if _espera<=0 and not ruta_de_patrulla.is_empty():
		var objetivo := get_parent_node_3d().to_global(ruta_de_patrulla[_punto])
		var hacia := objetivo-global_position
		hacia.y = 0
		if hacia.length()<.3:
			_espera = espera_de_patrulla
			if ruta_de_patrulla.size()>1:
				if _punto==ruta_de_patrulla.size()-1: _sentido = -1
				elif _punto==0: _sentido = 1
				_punto += _sentido
		else: marcha = hacia.normalized()*velocidad
	velocity.x = move_toward(velocity.x,marcha.x,6*delta)
	velocity.z = move_toward(velocity.z,marcha.z,6*delta)
	move_and_slide()
	_animar(delta)
	var visto := is_instance_valid(_jugador) and ve_a(_jugador.global_position)
	sospecha = clampf(sospecha+delta/maxf(demora_descubrimiento,.01) if visto else sospecha-delta/maxf(demora_olvido,.01),0,1)
	_marca.text = "!" if sospecha>=1 else "?"
	_marca.modulate = Color("ed705b") if sospecha>=.7 else Color("f0cf75")
	_material_cono.albedo_color = Color(1,.78-.45*sospecha,.28,.13+.08*sospecha)
	_hasta_cono -= delta
	if _hasta_cono<=0:
		_hasta_cono = intervalo_del_cono
		_dibujar_cono()
	if sospecha>=1 and not _avisado:
		_avisado = true
		descubierto.emit.call_deferred(self)

func ve_a(punto: Vector3) -> bool:
	var diferencia := punto-global_position
	if absf(diferencia.y)>2.4: return false
	var horizontal := Vector3(diferencia.x,0,diferencia.z)
	var distancia := horizontal.length()
	if distancia>alcance_visual: return false
	var frente := -_modelo.global_basis.z
	frente.y = 0
	if distancia>radio_cercano and frente.normalized().dot(horizontal.normalized())<cos(deg_to_rad(apertura_visual*.5)): return false
	var consulta := PhysicsRayQueryParameters3D.create(global_position+Vector3.UP*1.55,punto+Vector3.UP*1.1,1)
	consulta.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(consulta).is_empty()

func restablecer_sospecha() -> void:
	sospecha = 0
	_avisado = false

func _dibujar_cono() -> void:
	var frente := -_modelo.global_basis.z
	frente.y = 0
	frente = frente.normalized()
	var vertices: Array[Vector3] = []
	for i in 25:
		var direccion := frente.rotated(Vector3.UP,deg_to_rad(lerpf(-apertura_visual*.5,apertura_visual*.5,float(i)/24)))
		var origen := global_position+Vector3.UP*1.55
		var consulta := PhysicsRayQueryParameters3D.create(origen,origen+direccion*alcance_visual,1)
		consulta.exclude = [get_rid()]
		var golpe := get_world_3d().direct_space_state.intersect_ray(consulta)
		var p: Vector3 = golpe.position if not golpe.is_empty() else origen+direccion*alcance_visual
		p.y = global_position.y+.045
		vertices.append(to_local(p))
	var superficie := SurfaceTool.new()
	superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 24:
		superficie.add_vertex(Vector3(0,.045,0))
		superficie.add_vertex(vertices[i])
		superficie.add_vertex(vertices[i+1])
	superficie.generate_normals()
	_cono.mesh = superficie.commit()
