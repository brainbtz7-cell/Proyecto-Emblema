@tool
extends EditorScenePostImport
## El GLB trae COLOR_0; activa su uso como albedo para conservar la piel de Blender.
func _post_import(escena: Node) -> Object:
	for pieza: MeshInstance3D in escena.find_children("*","MeshInstance3D",true,false):
		for superficie in pieza.mesh.get_surface_count():
			var datos := pieza.mesh.surface_get_arrays(superficie)
			if datos[Mesh.ARRAY_COLOR] == null or datos[Mesh.ARRAY_COLOR].is_empty():
				continue
			var original := pieza.mesh.surface_get_material(superficie) as StandardMaterial3D
			if original == null:
				continue
			var material := original.duplicate() as StandardMaterial3D
			material.vertex_color_use_as_albedo = true
			material.vertex_color_is_srgb = false
			pieza.mesh.surface_set_material(superficie,material)
	return escena
