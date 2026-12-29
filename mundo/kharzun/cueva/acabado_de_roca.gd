extends RefCounted
## Unifica el acabado de las piezas recibidas y de la roca que cierra sus juntas.
var _materiales: Dictionary[Material, StandardMaterial3D] = {}
var _primero: StandardMaterial3D
var _tono: Color

func _init(tono: Color) -> void:
	_tono = tono

func aplicar(modulo: Node3D) -> void:
	for pieza: MeshInstance3D in modulo.find_children("*", "MeshInstance3D", true, false):
		for indice in pieza.mesh.get_surface_count():
			var original := pieza.get_active_material(indice) as StandardMaterial3D
			if original == null:
				continue
			if not _materiales.has(original):
				var acabado := original.duplicate() as StandardMaterial3D
				acabado.albedo_color *= _tono
				acabado.roughness = maxf(.83, original.roughness)
				_materiales[original] = acabado
			var material := _materiales[original]
			pieza.set_surface_override_material(indice, material)
			if _primero == null:
				_primero = material

func superficie(tono: Color, repeticiones: float) -> StandardMaterial3D:
	var material := _primero.duplicate() as StandardMaterial3D if _primero != null else StandardMaterial3D.new()
	material.albedo_color *= tono
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_scale = Vector3.ONE * repeticiones
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material
