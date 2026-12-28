extends RefCounted
## Copia la decoración real del camino, sin fauna, colisiones, secretos o recompensas.
const BAJIOS := preload("res://mundo/salbruma/paisaje_de_bajios.gd")
const RECORTE := Rect2(-120,0,165,74)
const DESFASE := Vector3(-82,0,874)
static func crear(grupo: Node3D,terreno: Terreno,mundo: Node3D) -> void:
	var nativo: Terreno = mundo.get_node("Terreno")
	for fuente in [mundo.get_node("Elementos"),mundo.get_node("Arboleda")]:
		for original: MeshInstance3D in fuente.find_children("*","MeshInstance3D",true,false):
			if original.mesh==null or not original.is_visible_in_tree():continue
			var caja: AABB = original.global_transform*original.get_aabb()
			var centro := caja.get_center()
			if not RECORTE.has_point(Vector2(centro.x,centro.z)) or maxf(caja.size.x,caja.size.z)>20:continue
			var copia := MeshInstance3D.new()
			copia.mesh = original.mesh
			copia.material_override = original.material_override
			copia.visibility_range_end = original.visibility_range_end
			copia.visibility_range_end_margin = original.visibility_range_end_margin
			copia.visibility_range_fade_mode = original.visibility_range_fade_mode
			for i in original.mesh.get_surface_count():copia.set_surface_override_material(i,original.get_surface_override_material(i))
			grupo.add_child(copia)
			copia.global_transform = original.global_transform
			copia.global_position += DESFASE
			copia.global_position.y += terreno.altura_en(centro.x+DESFASE.x,centro.z+DESFASE.z)-nativo.altura_en(centro.x,centro.z)
	for original: MultiMeshInstance3D in mundo.get_node("Pasto").get_children():
		var posiciones: Array[Transform3D] = []
		var siembra: Array = original.get_meta("posiciones_originales",[])
		var tonos: Array = original.get_meta("tonos_originales",[])
		for i in siembra.size():
			var transformacion: Transform3D = siembra[i]
			var p := original.to_global(transformacion.origin)
			var plano:=Vector2(p.x,p.z)
			if not RECORTE.has_point(plano) or not BAJIOS.conservar_mata(plano,float(tonos[i]) if i<tonos.size() else .5):continue
			transformacion.origin.y += terreno.altura_en(p.x+DESFASE.x,p.z+DESFASE.z)-nativo.altura_en(p.x,p.z)
			posiciones.append(transformacion)
		if posiciones.is_empty():continue
		var malla := MultiMesh.new()
		malla.transform_format = MultiMesh.TRANSFORM_3D
		malla.mesh = original.multimesh.mesh
		malla.instance_count = posiciones.size()
		for i in posiciones.size():
			malla.set_instance_transform(i,posiciones[i])
		var copia := MultiMeshInstance3D.new()
		copia.multimesh = malla
		copia.cast_shadow = original.cast_shadow
		grupo.add_child(copia)
		copia.global_transform = original.global_transform
		copia.global_position += DESFASE
		copia.visibility_range_end = original.visibility_range_end
		copia.visibility_range_end_margin = original.visibility_range_end_margin
		copia.visibility_range_fade_mode = original.visibility_range_fade_mode
