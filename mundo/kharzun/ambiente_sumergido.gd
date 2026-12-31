extends Node3D
## Decoración submarina local: sin colisiones, sonido, misiones o datos de guardado.
const RECIBIDOS := preload("res://mundo/kharzun/recursos_recibidos.gd")
const TALLER = preload("res://mundo/mallas_de_entorno.gd")
const ACCESO_CUEVA := preload("res://mundo/kharzun/cueva/acceso_de_roca.gd")
const RAICES_JUNTO_A_EDIFICIOS := [
	Vector2(-78,38.8),Vector2(-66,38.8),Vector2(-54.5,39.4),Vector2(-35.5,39.4),
	Vector2(-85,13),Vector2(-60.5,13),Vector2(-17.5,28),Vector2(24,28.5),
	Vector2(40.5,11),Vector2(51,34),Vector2(77,34),Vector2(92,38.8),
]
var ajustes: Resource
## Las algas enmarcan el acceso sin cubrir el vano de la cueva.
var acceso_cueva := Vector3(30,0,-53)
var algas: MeshInstance3D
var burbujas_cercanas: CPUParticles3D
var focos: Array[CPUParticles3D] = []
var raices: Array[Vector3] = []
var _sumergido := true
var _posicion_anterior := Vector3.ZERO

func _ready() -> void:
	name="AmbienteSumergido"
	_crear_algas()
	_crear_burbujas()
	_crear_superficie()
	add_child(preload("res://mundo/kharzun/peces_de_ambiente.gd").new())

func _crear_algas() -> void:
	var azar:=RandomNumberGenerator.new();azar.seed=62212
	# Los claros entre matas dejan respirar las fachadas y el acceso.
	var grupos: Array[Vector3] = [
		Vector3(-119,-51,4), Vector3(-80,-51,3), Vector3(-48,-49,5),
		Vector3(5,-51,3), Vector3(59,-50,4), Vector3(107,-51,3),
		Vector3(-110,51,2), Vector3(-47,51,3), Vector3(81,49,4),
	]
	for grupo in grupos:
		for i in int(grupo.z):
			var raiz := Vector3(grupo.x+(i-(grupo.z-1.0)*.5)*1.65+azar.randf_range(-.38,.38),
				.10,grupo.y+azar.randf_range(-1.35,1.35))
			if absf(raiz.z-acceso_cueva.z)<6.0 and absf(raiz.x-acceso_cueva.x)<ACCESO_CUEVA.SEMIANCHO+1.5:
				continue
			raices.append(raiz)
	var cantidad_periferica := raices.size()
	# Bolsillos junto a bordes y fachadas; el eje de calles y las pruebas quedan libres.
	for p: Vector2 in RAICES_JUNTO_A_EDIFICIOS:
		raices.append(Vector3(p.x,.10,p.y))
	if RECIBIDOS.algas(self, raices, ajustes.escala_algas, ajustes.amplitud_corriente, ajustes.velocidad_corriente):
		return
	var superficie:=SurfaceTool.new();superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in raices.size():
		var raiz:=raices[i]
		var periferia:=i<cantidad_periferica
		for hoja in (6 if periferia else 5):
			var altura: float=azar.randf_range(1.35,2.6)*ajustes.escala_algas*(1.1 if periferia else .80)
			var angulo:=azar.randf_range(0,TAU)
			var lado:=Vector3(cos(angulo),0,sin(angulo))
			var curva:=Vector3(-sin(angulo),0,cos(angulo))
			var origen:=raiz+lado*azar.randf_range(-.4,.4)
			var fase:=azar.randf_range(0,TAU)
			var ancho:=azar.randf_range(.13,.23)
			var color:=Color(azar.randf_range(.88,1.12),azar.randf_range(.92,1.08),azar.randf_range(.85,1.03))
			for tramo in 10:
				var t0:=float(tramo)/10;var t1:=float(tramo+1)/10
				var c0: Vector3=origen+Vector3.UP*altura*t0+curva*sin(t0*2.8+fase)*.16*t0
				var c1: Vector3=origen+Vector3.UP*altura*t1+curva*sin(t1*2.8+fase)*.16*t1
				var w0:=ancho*(.12+.88*sin(PI*t0));var w1:=ancho*(.12+.88*sin(PI*t1))
				var puntos: Array[Vector3]=[c0-lado*w0,c0+lado*w0,c1+lado*w1,c1-lado*w1]
				var uv: Array[Vector2]=[Vector2(0,t0),Vector2(1,t0),Vector2(1,t1),Vector2(0,t1)]
				for indice in [0,1,2,0,2,3]:
					superficie.set_uv(uv[indice]);superficie.set_uv2(Vector2(fase,0));superficie.set_color(color);superficie.add_vertex(puntos[indice])
	superficie.generate_normals()
	var material:=ShaderMaterial.new();material.shader=preload("res://mundo/kharzun/algas_en_corriente.gdshader")
	material.set_shader_parameter("amplitud",ajustes.amplitud_corriente);material.set_shader_parameter("velocidad",ajustes.velocidad_corriente)
	algas=MeshInstance3D.new();algas.name="AlgasEnCorriente";algas.mesh=superficie.commit();algas.material_override=material;algas.custom_aabb=algas.mesh.get_aabb().grow(.7);algas.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(algas)
	var taller:=TALLER.new();var base:=StandardMaterial3D.new();base.albedo_color=Color("5a6040");base.roughness=.95
	for raiz: Vector3 in raices:
		var piedra:=SphereMesh.new();piedra.radius=.28;piedra.height=.22;piedra.radial_segments=7;piedra.rings=3
		taller.agregar(piedra,Transform3D(Basis.IDENTITY,raiz-Vector3.UP*.07),base)
	taller.terminar(self,"RaizMineral")

func _emisor(nombre: String,cantidad: int,extension: Vector3,pequenas: bool) -> CPUParticles3D:
	var emisor:=CPUParticles3D.new();emisor.name=nombre;emisor.amount=cantidad;emisor.lifetime=16;emisor.preprocess=10;emisor.local_coords=false
	emisor.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX;emisor.emission_box_extents=extension
	emisor.direction=Vector3.UP;emisor.spread=9;emisor.gravity=Vector3(0,.008,0);emisor.initial_velocity_min=.28;emisor.initial_velocity_max=.58;emisor.randomness=.65
	emisor.scale_amount_min=.035 if pequenas else .05;emisor.scale_amount_max=.075 if pequenas else .12
	var curva:=Curve.new();curva.add_point(Vector2(0,.2));curva.add_point(Vector2(.12,1));curva.add_point(Vector2(.85,1));curva.add_point(Vector2(1,0));emisor.scale_amount_curve=curva
	var esfera:=SphereMesh.new();esfera.radius=1;esfera.height=2;esfera.radial_segments=10;esfera.rings=5
	var material:=ShaderMaterial.new();material.shader=preload("res://mundo/kharzun/burbuja_sumergida.gdshader");esfera.material=material;emisor.mesh=esfera
	emisor.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(emisor);return emisor

func _crear_burbujas() -> void:
	burbujas_cercanas=_emisor("BurbujasSuspendidas",ajustes.burbujas_cercanas,Vector3(7,1.5,7),true)
	for i in [0,1,2,3,6,7,8,9,10,11]:
		var emisor:=_emisor("BurbujasDeBorde",ajustes.burbujas_por_foco,Vector3(.16,.1,.16),false)
		var raiz: Vector2=RAICES_JUNTO_A_EDIFICIOS[i]
		emisor.position=Vector3(raiz.x,.25,raiz.y)
		focos.append(emisor)

func actualizar(posicion_jugador: Vector3,sumergido: bool) -> void:
	visible=sumergido
	burbujas_cercanas.global_position=global_transform*posicion_jugador+Vector3.UP*1.8
	if sumergido!=_sumergido:
		_sumergido=sumergido
		burbujas_cercanas.emitting=sumergido
		for foco in focos:foco.emitting=sumergido
		if sumergido:burbujas_cercanas.restart()
	elif sumergido and posicion_jugador.distance_squared_to(_posicion_anterior)>625:
		burbujas_cercanas.restart()
	_posicion_anterior=posicion_jugador

func _crear_superficie() -> void:
	var plano:=PlaneMesh.new();plano.size=Vector2(380,210);plano.subdivide_width=32;plano.subdivide_depth=20
	var material:=ShaderMaterial.new();material.shader=preload("res://mundo/kharzun/superficie_vista_desde_abajo.gdshader")
	var vista:=MeshInstance3D.new();vista.name="SuperficieDelAgua";vista.mesh=plano;vista.material_override=material;vista.position.y=ajustes.altura_superficie
	vista.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(vista)
