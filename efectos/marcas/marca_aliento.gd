extends RefCounted
## Superficie de piel vinculada al rig; nunca modifica UV, material ni pesos del modelo fuente.
const PERFIL = preload("res://efectos/marcas/aliento.tres")
const SOMBRA = preload("res://efectos/marcas/piel_aliento.gdshader")
const NOMBRE = "MarcaAliento"

static func material(invertida: bool) -> ShaderMaterial:
	var resultado := ShaderMaterial.new()
	resultado.shader = SOMBRA
	resultado.set_shader_parameter("lamina", PERFIL.lamina)
	resultado.set_shader_parameter("invertida", invertida)
	resultado.set_shader_parameter("resplandor", 0.0)
	resultado.set_shader_parameter("pigmento", PERFIL.pigmento_invertido if invertida else PERFIL.pigmento_portavoz)
	resultado.set_shader_parameter("luz", PERFIL.luz)
	return resultado

static func instalar_portavoz(origen: MeshInstance3D) -> MeshInstance3D:
	if origen == null or origen.mesh == null or origen.skin == null:return null
	var anterior := origen.get_parent().get_node_or_null(NOMBRE)
	# La copia de inventario/arena ya trae su superficie: sustituirla, nunca acumular.
	if anterior != null:anterior.free()
	var entrada: Array = origen.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = entrada[Mesh.ARRAY_VERTEX]
	var normales: PackedVector3Array = entrada[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = entrada[Mesh.ARRAY_INDEX]
	var huesos: PackedInt32Array = entrada[Mesh.ARRAY_BONES]
	var pesos: PackedFloat32Array = entrada[Mesh.ARRAY_WEIGHTS]
	var por_vertice: int = huesos.size() / vertices.size()
	var zona := Rect2(PERFIL.centro - PERFIL.tamano * 0.5, PERFIL.tamano).grow(0.04)
	var elegidos := PackedInt32Array()
	for i in range(0, indices.size(), 3):
		var a: int = indices[i];var b: int = indices[i+1];var c: int = indices[i+2]
		var centro: Vector3 = (vertices[a]+vertices[b]+vertices[c])/3.0
		var frente: Vector3 = (normales[a]+normales[b]+normales[c])/3.0
		if centro.z > 0.08 and frente.z > 0.2 and zona.has_point(Vector2(centro.x, centro.y)):
			elegidos.append_array(PackedInt32Array([a,b,c]))
	if elegidos.is_empty():
		push_error("Aliento no encontrÃ³ piel compatible en el Portavoz.")
		return null
	var copia: Array = [];copia.resize(Mesh.ARRAY_MAX)
	var puntos := PackedVector3Array();var direcciones := PackedVector3Array();var uv := PackedVector2Array()
	var enlaces := PackedInt32Array();var influencias := PackedFloat32Array();var triangulos := PackedInt32Array()
	var mapa: Dictionary[int,int] = {};var fuentes := PackedInt32Array()
	for indice: int in elegidos:
		if not mapa.has(indice):
			mapa[indice] = puntos.size();fuentes.append(indice)
			puntos.append(vertices[indice]+normales[indice]*PERFIL.separacion)
			direcciones.append(normales[indice])
			# El modelo fuente mira +Z. X debe reflejarse para leer el sÃ­mbolo de frente.
			uv.append(Vector2(0.5-(vertices[indice].x-PERFIL.centro.x)/PERFIL.tamano.x, 0.5-(vertices[indice].y-PERFIL.centro.y)/PERFIL.tamano.y))
			for j in por_vertice:
				enlaces.append(huesos[indice*por_vertice+j]);influencias.append(pesos[indice*por_vertice+j])
		triangulos.append(mapa[indice])
	copia[Mesh.ARRAY_VERTEX]=puntos;copia[Mesh.ARRAY_NORMAL]=direcciones;copia[Mesh.ARRAY_TEX_UV]=uv
	copia[Mesh.ARRAY_BONES]=enlaces;copia[Mesh.ARRAY_WEIGHTS]=influencias;copia[Mesh.ARRAY_INDEX]=triangulos
	var superficie := ArrayMesh.new()
	var formato: int = Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if por_vertice == 8 else 0
	superficie.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,copia,[],{},formato)
	var marca := MeshInstance3D.new();marca.name=NOMBRE;marca.mesh=superficie
	marca.skin=origen.skin;marca.transform=origen.transform
	marca.material_override=material(false);marca.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	marca.set_meta("vertices_fuente", fuentes)
	origen.get_parent().add_child(marca);marca.skeleton=origen.skeleton
	return marca

static func instalar_superficie(origen: MeshInstance3D, invertida: bool) -> MeshInstance3D:
	# Superficie visible del cuello del maniquÃ­: mismo contorno, sin placa o joya rÃ­gida.
	var marca := MeshInstance3D.new();marca.name=NOMBRE
	var superficie := QuadMesh.new();superficie.size=PERFIL.tamano_invertido
	marca.mesh=superficie;marca.material_override=material(invertida)
	marca.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	origen.add_child(marca);marca.position=PERFIL.posicion_invertida;marca.rotation.y=PI
	return marca

static func establecer_resplandor(figura: Node, intensidad: float) -> void:
	if not is_instance_valid(figura):return
	for marca: MeshInstance3D in figura.find_children(NOMBRE,"MeshInstance3D",true,false):
		var superficie := marca.material_override as ShaderMaterial
		if superficie != null:superficie.set_shader_parameter("resplandor", intensidad)
