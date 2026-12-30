extends RefCounted
## Mallas compartidas y colocación independiente de las misiones y el suelo físico.
const CARPETA := "res://mundo/kharzun/recibidos/"
const CORRIENTE := preload("res://mundo/kharzun/corriente_alga_recibida.gdshader")
const LECHO_DE_CIUDAD := preload("res://mundo/kharzun/lecho_de_ciudad.gdshader")

static func disponible(id: String) -> bool:
	return ResourceLoader.exists(CARPETA + id + ".scn")

static func suelo(id: String, original: Material) -> Material:
	var ruta := CARPETA + id + ".res"
	return load(ruta) as Material if ResourceLoader.exists(ruta) else original

static func lecho_de_ciudad(tierra: StandardMaterial3D, caminos: PackedVector4Array, arena: Color) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = LECHO_DE_CIUDAD
	material.set_shader_parameter("color_de_la_tierra", tierra.albedo_texture)
	material.set_shader_parameter("normal_de_la_tierra", tierra.normal_texture)
	material.set_shader_parameter("tramos", caminos)
	material.set_shader_parameter("tinte_del_camino", arena)
	return material

## El origen de cada escena preparada está centrado en la base.
static func colocar(id: String, padre: Node3D, nombre: String, posicion: Vector3, limite: Vector3, giro := 0.0, solido := false) -> Node3D:
	if not disponible(id):
		return null
	var plantilla := load(CARPETA + id + ".scn") as PackedScene
	var modelo := plantilla.instantiate() as Node3D
	var medidas: Vector3 = modelo.get_meta("medidas")
	var coseno := absf(cos(giro))
	var seno := absf(sin(giro))
	var huella := Vector3(coseno*medidas.x+seno*medidas.z, medidas.y, seno*medidas.x+coseno*medidas.z)
	var factores := limite / huella
	var factor := minf(factores.x, minf(factores.y, factores.z))
	var montaje := Node3D.new()
	montaje.name = nombre
	montaje.position = posicion
	montaje.rotation.y = giro
	montaje.set_meta("plantilla_recibida", plantilla)
	montaje.set_meta("medidas", medidas * factor)
	modelo.scale = Vector3.ONE * factor
	montaje.add_child(modelo)
	padre.add_child(montaje,true)
	if solido:
		var caja := BoxShape3D.new()
		caja.size = medidas * factor
		var cuerpo := StaticBody3D.new()
		cuerpo.collision_layer = 129
		cuerpo.collision_mask = 0
		cuerpo.position.y = caja.size.y * .5
		var forma := CollisionShape3D.new()
		forma.shape = caja
		cuerpo.add_child(forma)
		montaje.add_child(cuerpo)
	return montaje

static func reemplazar(id: String, original: MeshInstance3D, limite: Vector3, giro := 0.0) -> Node3D:
	var medida: Vector3 = original.mesh.get_aabb().size
	var posicion := original.position - Vector3.UP * medida.y * .5
	var padre := original.get_parent() as Node3D
	var nombre := String(original.name)
	var nuevo := colocar(id, padre, nombre + "Recibido", posicion, limite, giro, original.get_child_count() > 0)
	if nuevo == null:
		return original
	original.free()
	nuevo.name = nombre
	return nuevo

static func algas(padre: Node3D, raices: Array[Vector3], escala: float, amplitud: float, velocidad: float) -> bool:
	if not disponible("alga"):
		return false
	var grupo := Node3D.new()
	grupo.name = "AlgasRecibidas"
	padre.add_child(grupo)
	var plantilla := load(CARPETA + "alga.scn") as PackedScene
	var modelo := plantilla.instantiate() as Node3D
	var medidas: Vector3 = modelo.get_meta("medidas")
	var pieza := modelo.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var malla := pieza.mesh.duplicate() as ArrayMesh
	var original := pieza.get_active_material(0) as StandardMaterial3D
	var material := ShaderMaterial.new()
	material.shader = CORRIENTE
	material.set_shader_parameter("color_de_alga", original.albedo_texture)
	material.set_shader_parameter("altura", medidas.y)
	material.set_shader_parameter("amplitud", amplitud)
	material.set_shader_parameter("velocidad", velocidad)
	malla.surface_set_material(0, material)
	modelo.free()
	var lote := MultiMesh.new()
	lote.transform_format = MultiMesh.TRANSFORM_3D
	lote.use_custom_data = true
	lote.mesh = malla
	lote.instance_count = raices.size()
	var azar := RandomNumberGenerator.new()
	azar.seed = 62212
	for i in raices.size():
		var factor := azar.randf_range(1.45, 2.45) * escala / medidas.y
		var base := Basis(Vector3.UP, azar.randf_range(0, TAU)).scaled(Vector3.ONE * factor)
		lote.set_instance_transform(i, Transform3D(base, raices[i]))
		lote.set_instance_custom_data(i, Color(azar.randf(), 0, 0, 0))
	var vista := MultiMeshInstance3D.new()
	vista.multimesh = lote
	vista.custom_aabb = lote.get_aabb().grow(.22)
	vista.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	grupo.add_child(vista)
	return true
