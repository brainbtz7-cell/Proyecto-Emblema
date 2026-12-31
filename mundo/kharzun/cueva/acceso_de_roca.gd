extends RefCounted
## Sustituye un tramo de muralla por el macizo donde se abre la cueva.
const MONTAJE := preload("res://mundo/kharzun/modulos/montaje.gd")
const RECIBIDOS := preload("res://mundo/kharzun/recursos_recibidos.gd")
const ACABADO := preload("res://mundo/kharzun/cueva/acabado_de_roca.gd")
const SEMIANCHO := 13.5

static func instalar(boca: Node3D,ajustes: Resource) -> void:
	var acabado := ACABADO.new(ajustes.tono_de_la_entrada)
	var puerta := RECIBIDOS.colocar("puerta_cueva", boca, "EntradaRocosaRecibida", Vector3(0,-.48,-.8), Vector3(15.2,9.0,5.9))
	if puerta == null:
		var boveda := MONTAJE.instancia("boveda_cueva",boca,ajustes.desfase_boveda_acceso,0,Vector3.ONE)
		boveda.name = "BovedaDeLaCueva"
		acabado.aplicar(boveda)
	else:
		acabado.aplicar(puerta)
		for lado: float in [-1.0, 1.0]:
			var cuerpo := StaticBody3D.new()
			cuerpo.collision_layer = 129
			cuerpo.position = Vector3(lado*5.15,1.45,-.95)
			var forma := CollisionShape3D.new()
			var caja := BoxShape3D.new()
			caja.size = Vector3(4.4,2.9,1.95)
			forma.shape = caja
			cuerpo.add_child(forma)
			boca.add_child(cuerpo)
	for lado: float in [-1.0,1.0]:
		var flanco := MONTAJE.instancia("pared_cueva",boca,Vector3(lado*8.1,-.38,-2.65),lado*11,Vector3(1.04,.78,1.88))
		acabado.aplicar(flanco)
		var estribo := MONTAJE.instancia("pared_cueva",boca,Vector3(lado*12.2,-.54,-3.05),lado*19,Vector3(.86,.54,1.43))
		acabado.aplicar(estribo)
	var fondo := MONTAJE.instancia("pared_cueva",boca,Vector3(.05,-.43,-5.32),-12,Vector3(1.21,1.13,1.72))
	fondo.name = "FondoRocosoDeLaBoca"
	ACABADO.new(Color("574e42")).aplicar(fondo)
	for lado: float in [-1.0,1.0]:
		var junta := MONTAJE.instancia("pared_cueva",boca,Vector3(lado*6.3,-.52,-4.75),lado*7,Vector3(.70,1.04,1.35))
		junta.name = "JuntaDeRoca"
		ACABADO.new(Color("574e42")).aplicar(junta)
		_quitar_colision_de_fondo(junta)
	_quitar_colision_de_fondo(fondo)
	_asentar_umbral(boca,acabado.superficie(Color("bdb1a0"),.22))

static func _quitar_colision_de_fondo(fondo: Node3D) -> void:
	for cuerpo: StaticBody3D in fondo.find_children("*","StaticBody3D",true,false):
		cuerpo.collision_layer = 0
		cuerpo.collision_mask = 0

static func _asentar_umbral(boca: Node3D,material: Material) -> void:
	# El piso existente soporta el recorrido. La roca del vano se prolonga hasta la calle.
	var borde := PackedVector2Array([
		Vector2(-6.2,-2.4),Vector2(5.9,-2.45),Vector2(5.0,1.9),
		Vector2(3.4,3.35),Vector2(2.0,4.15),Vector2(-1.65,4.38),
		Vector2(-3.45,3.4),Vector2(-4.9,2.3)
	])
	var malla := SurfaceTool.new()
	malla.begin(Mesh.PRIMITIVE_TRIANGLES)
	for indice in Geometry2D.triangulate_polygon(borde):
		var punto := borde[indice]
		malla.set_normal(Vector3.UP)
		malla.add_vertex(Vector3(punto.x,.062,punto.y))
	var umbral := MeshInstance3D.new()
	umbral.name = "LechoMineralDelAcceso"
	umbral.mesh = malla.commit()
	umbral.material_override = material
	boca.add_child(umbral)
