extends RefCounted
## Comparte el fundido existente. La vista exterior solo contiene mallas, nunca NPC ni premios.
static func paso(padre: Node3D,nombre: String,p: Vector3,giro: float,destino: Node3D,texto: String) -> BoteDeViaje:
	var acceso := preload("res://mundo/paso_con_fundido.gd").new() as BoteDeViaje
	acceso.name = nombre
	acceso.position = p
	acceso.rotation.y = giro
	acceso.destino = destino
	acceso.set("nombre_destino",texto)
	acceso.set("mostrar_rotulo",true)
	acceso.efecto_de_travesia = &"paso_arena"
	var zona := Interactuable.new()
	zona.name = "Interactuable"
	acceso.add_child(zona)
	padre.add_child(acceso)
	return acceso
static func entrada(padre: Node3D,nombre: String,p: Vector3) -> Marker3D:
	var sitio := Marker3D.new()
	sitio.name = nombre
	sitio.position = p
	padre.add_child(sitio)
	return sitio
static func vista(padre: Node3D,fuentes: Array[Node3D],desplazamiento: Vector3) -> Node3D:
	var grupo := Node3D.new()
	grupo.name = "VistaExteriorSinInteracciones"
	padre.add_child(grupo)
	for fuente in fuentes:
		for original: MeshInstance3D in fuente.find_children("*","MeshInstance3D",true,false):
			var ancestro: Node = original
			var retirado := false
			while ancestro!=fuente.get_parent():
				retirado = retirado or ancestro.is_queued_for_deletion()
				ancestro = ancestro.get_parent()
			if retirado or original.mesh==null:continue
			var copia := MeshInstance3D.new()
			copia.mesh = original.mesh
			copia.material_override = original.material_override
			for i in original.mesh.get_surface_count():copia.set_surface_override_material(i,original.get_surface_override_material(i))
			grupo.add_child(copia)
			copia.global_transform = original.global_transform
			copia.global_position += desplazamiento
			# La vista conserva toda la fachada; no desaparece por piezas al acercarse.
			copia.visibility_range_end = 0
	return grupo
