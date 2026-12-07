extends SceneTree
## Comprueba la pintura que consume el material importado, después de cargar el GLB.
func _initialize() -> void:
	var fallos := 0
	for ruta in [
		"res://personajes/modelos/klaimyr/portavoz_jugable.glb",
		"res://personajes/modelos/klaimyr/catalogo/portavoz_klaimyr.glb",
		"res://fauna/modelos/aprobados/uscita.glb",
		"res://fauna/modelos/aprobados/escarion.glb"
	]:
		var modelo: Node = load(ruta).instantiate()
		var revisadas := 0
		for pieza: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
			for superficie in pieza.mesh.get_surface_count():
				var material := pieza.get_active_material(superficie) as StandardMaterial3D
				if material == null or not (material.resource_name == "Piel arena" or material.resource_name.begins_with("Pigmento ")):
					continue
				revisadas += 1
				var colores = pieza.mesh.surface_get_arrays(superficie)[Mesh.ARRAY_COLOR]
				var tonos := {}
				if colores != null:
					for color: Color in colores:
						tonos[color.to_rgba32()] = true
				if not material.vertex_color_use_as_albedo or tonos.size() < 2:
					push_error("Pintura perdida en %s · %s" % [ruta,pieza.name])
					fallos += 1
		if revisadas == 0:
			push_error("Falta el material pintado en " + ruta)
			fallos += 1
		print(ruta," · superficies pintadas examinadas: ",revisadas)
		modelo.free()
	print("PIGMENTOS: ",fallos," fallos")
	quit(1 if fallos else 0)
