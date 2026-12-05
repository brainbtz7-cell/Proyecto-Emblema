class_name EquipoVisiblePortavoz
extends Node3D
## Monta las mallas sobre el esqueleto existente; no mantiene un inventario propio.
var esqueleto: Skeleton3D
var montadas: Dictionary[String, Node3D] = {}
var _escenas: Dictionary[String, PackedScene] = {}

func aplicar(piezas: Array[PiezaArmadura]) -> void:
	var deseadas: Dictionary[String, PiezaArmadura] = {}
	for pieza in piezas:
		if pieza != null and pieza.visual_portavoz != null:deseadas[pieza.id] = pieza
	for id: String in montadas.keys():
		if deseadas.has(id) and _escenas[id] == deseadas[id].visual_portavoz:continue
		montadas[id].free()
		montadas.erase(id)
		_escenas.erase(id)
	for id: String in deseadas:
		if montadas.has(id):continue
		var grupo := _montar(deseadas[id])
		if grupo == null:continue
		montadas[id] = grupo
		_escenas[id] = deseadas[id].visual_portavoz
	var ocultadas := PackedStringArray()
	for id: String in montadas:
		ocultadas.append_array(deseadas[id].partes_reemplazadas_portavoz)
	for malla: MeshInstance3D in esqueleto.find_children("*","MeshInstance3D",true,false):
		if is_ancestor_of(malla):continue
		if not malla.name in ocultadas and not malla.has_meta("ropa_base_visible"):continue
		# El metadato viaja con la copia del retrato/arena y conserva su visibilidad original.
		if not malla.has_meta("ropa_base_visible"):malla.set_meta("ropa_base_visible",malla.visible)
		malla.visible = bool(malla.get_meta("ropa_base_visible")) and not malla.name in ocultadas

func _montar(pieza: PiezaArmadura) -> Node3D:
	var instancia := pieza.visual_portavoz.instantiate()
	if not instancia is Node3D:
		instancia.free()
		return null
	var fuente := instancia as Node3D
	add_child(fuente)
	fuente.hide()
	var grupo := Node3D.new()
	grupo.name = pieza.id
	add_child(grupo)
	var validas := 0
	for origen: MeshInstance3D in fuente.find_children("*","MeshInstance3D",true,false):
		var rig := origen.get_node_or_null(origen.skeleton) as Skeleton3D
		if rig == null or origen.skin == null or origen.mesh == null:continue
		var piel := origen.skin.duplicate() as Skin
		var compatible := true
		for i in piel.get_bind_count():
			var nombre := piel.get_bind_name(i)
			if nombre.is_empty():
				var original := piel.get_bind_bone(i)
				if original < 0 or original >= rig.get_bone_count():
					compatible = false
					break
				nombre = rig.get_bone_name(original)
			var indice := esqueleto.find_bone(nombre)
			if indice < 0:
				compatible = false
				break
			piel.set_bind_bone(i,indice)
			piel.set_bind_name(i,nombre)
		if not compatible:continue
		var malla := MeshInstance3D.new()
		malla.name = origen.name
		malla.mesh = origen.mesh
		malla.skin = piel
		malla.transform = rig.global_transform.affine_inverse()*origen.global_transform
		grupo.add_child(malla)
		malla.skeleton = malla.get_path_to(esqueleto)
		validas += 1
	fuente.free()
	if validas == 0:
		grupo.free()
		push_warning("La apariencia de %s no contiene mallas compatibles con el Portavoz."%pieza.nombre)
		return null
	return grupo
