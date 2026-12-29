class_name EntornoDeCombate
extends Node3D
## Copia geometría y luces decorativas del entorno al escenario del combate.

## Radio del decorado que acompaña a la pelea.
@export var radio := 70.0
## Máximo de piezas, aparte del terreno, para limitar el coste visual.
@export var maximo_piezas := 500

var origen := Vector3.ZERO
var terreno: Node3D
var escena_origen: Node3D
var nombre := "Entorno actual"
var piezas := 0
var _camara_visual := Vector3.ZERO

func limpiar() -> void:
	for hijo in get_children():
		remove_child(hijo)
		hijo.queue_free()
	terreno = null
	escena_origen = null
	piezas = 0

func preparar(propio: Node3D, rival: Node3D, _vista: SubViewport,
		camara: Vector3, puntos: Array[Vector3],centro: Variant=null) -> void:
	limpiar()
	origen = centro if centro is Vector3 else (propio.global_position+rival.global_position)*.5
	_camara_visual = camara
	var ancestro: Node = propio
	while ancestro != null:
		if ancestro is Node3D and ancestro.has_node("Terreno"):
			escena_origen = ancestro
			break
		ancestro = ancestro.get_parent()
	if escena_origen == null:
		return
	var region := Suelo.region_en(propio, origen)
	if region == null: region = escena_origen
	terreno = region.get_node("Terreno") as Node3D
	nombre = str(region.get_meta("nombre_escenario", "Isla de pruebas"))
	if terreno.get_script() != null and terreno.get_script().get_global_name() == "TerrenoSalbruma":
		nombre = TrazadoSalbruma.nombre_en(Vector2(origen.x, origen.z))
	var mundo := propio.get_world_3d()
	if mundo.environment != null:
		var ambiente := WorldEnvironment.new()
		var perfil: Environment = region.get_meta("ambiente",mundo.environment)
		var local := preload("res://mundo/perfil_visual_regional.gd").perfil_en(propio,propio.global_position)
		if not local.is_empty():perfil = local.ambiente
		ambiente.environment = perfil.duplicate() as Environment
		add_child(ambiente)
	# Mantener coordenadas mundiales permite reutilizar las máscaras de suelo y agua.
	var solo_luces_locales: bool = region.get_meta("solo_luces_locales",false)
	var pendientes: Array[Node] = [region if solo_luces_locales else escena_origen]
	var luces := 0
	while not pendientes.is_empty():
		var nodo: Node = pendientes.pop_back()
		if nodo.get_meta("excluir_del_entorno_de_combate",false):
			continue
		if nodo==propio or nodo==rival or nodo is CharacterBody3D or nodo.has_method("_al_hablar") or nodo.is_in_group("personajes_con_nombre"):
			continue
		pendientes.append_array(nodo.get_children(true))
		if nodo is DirectionalLight3D and luces == 0 and not solo_luces_locales:
			var sol := DirectionalLight3D.new()
			sol.transform = nodo.global_transform
			sol.light_color = nodo.light_color
			sol.light_energy = nodo.light_energy
			sol.shadow_enabled = nodo.shadow_enabled
			add_child(sol)
			luces += 1
		elif nodo is OmniLight3D and nodo.is_in_group("luz_local_de_cantera") and nodo.is_visible_in_tree():
			var alcance_de_luz: float = nodo.omni_range + 6.0
			if nodo.global_position.distance_squared_to(origen) <= alcance_de_luz * alcance_de_luz:
				var luz := nodo.duplicate(Node.DUPLICATE_SCRIPTS) as OmniLight3D
				luz.transform = nodo.global_transform
				add_child(luz)
		elif nodo is MeshInstance3D or nodo is MultiMeshInstance3D:
			if not nodo.is_visible_in_tree():
				continue
			var caja: AABB = nodo.global_transform * nodo.get_aabb()
			if not caja.grow(radio).has_point(origen):
				continue
			var es_suelo := terreno.is_ancestor_of(nodo)
			if not es_suelo and piezas >= maximo_piezas:
				continue
			if not es_suelo and nodo is MeshInstance3D and not nodo.get_meta("conservar_en_combate",false) and _tapa_combatiente(caja, camara, puntos):
				continue
			var copia: GeometryInstance3D
			if nodo is MeshInstance3D:
				var malla := MeshInstance3D.new()
				malla.mesh = nodo.mesh
				if malla.mesh == null:
					continue
				if nodo.is_in_group("llama_de_antorcha"):
					malla.set_instance_shader_parameter(&"fase_de_llama", nodo.get_instance_shader_parameter(&"fase_de_llama"))
				for superficie in malla.mesh.get_surface_count():
					malla.set_surface_override_material(superficie, nodo.get_surface_override_material(superficie))
				copia = malla
			else:
				var lote := MultiMeshInstance3D.new()
				lote.multimesh = _copiar_matas(nodo, puntos)
				copia = lote
			copia.name = nodo.name
			copia.transform = nodo.global_transform
			copia.material_override = nodo.material_override
			copia.cast_shadow = nodo.cast_shadow
			add_child(copia)
			piezas += 1
	if luces == 0 and not solo_luces_locales:
		var sol := DirectionalLight3D.new()
		sol.rotation_degrees = Vector3(-50, -38, 0)
		add_child(sol)

func altura(x: float, z: float, respaldo: float) -> float:
	if terreno != null and terreno.has_method("altura_en"):
		return float(terreno.altura_en(x, z))
	return respaldo

func _tapa_combatiente(caja: AABB, camara: Vector3, puntos: Array[Vector3]) -> bool:
	for punto in puntos:
		if caja.grow(.35).has_point(punto + Vector3.UP * .8):
			return true
		if caja.intersects_segment(camara, punto + Vector3.UP * .9) != null:
			return true
	return false

func _copiar_matas(nodo: MultiMeshInstance3D, puntos: Array[Vector3]) -> MultiMesh:
	var fuente := nodo.multimesh
	if fuente == null:
		return null
	var transformaciones: Array[Transform3D] = []
	var indices: Array[int] = []
	var cantidad := fuente.instance_count if fuente.visible_instance_count < 0 else fuente.visible_instance_count
	for i in cantidad:
		var transformacion := fuente.get_instance_transform(i)
		var posicion: Vector3 = nodo.global_transform * transformacion.origin
		var libre := true
		for punto in puntos:
			var horizontal := Vector2(posicion.x, posicion.z)
			var centro := Vector2(punto.x, punto.z)
			var delante := Geometry2D.get_closest_point_to_segment(horizontal, Vector2(_camara_visual.x, _camara_visual.z), centro)
			if horizontal.distance_squared_to(centro) < 2.3 * 2.3 or horizontal.distance_squared_to(delante) < 1.4 * 1.4:
				libre = false
		if libre:
			transformaciones.append(transformacion)
			indices.append(i)
	var copia := MultiMesh.new()
	copia.transform_format = fuente.transform_format
	copia.use_colors = fuente.use_colors
	copia.use_custom_data = fuente.use_custom_data
	copia.mesh = fuente.mesh
	copia.instance_count = transformaciones.size()
	for i in transformaciones.size():
		copia.set_instance_transform(i, transformaciones[i])
		if copia.use_colors:
			copia.set_instance_color(i, fuente.get_instance_color(indices[i]))
		if copia.use_custom_data:
			copia.set_instance_custom_data(i, fuente.get_instance_custom_data(indices[i]))
	return copia
