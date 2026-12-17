extends Terreno
## Malla y colisión comparten la terraza adaptada a los solares de Albor.
var distribucion: Resource = preload("res://mundo/albor/distribucion_espacial.tres")
var nativo: Terreno
var desplazamiento := Vector3.ZERO
var recinto := Rect2(-196,-196,392,392)
func altura_en(x: float,z: float) -> float:
	var p: Vector3 = distribucion.invertir(Vector3(x,0,z)-desplazamiento)
	return nativo.altura_en(p.x,p.z)
func _ready() -> void:
	var listo:=_obtener_preparado()
	preparado_en_uso=listo!=null
	_colision=CollisionShape3D.new()
	_malla=MeshInstance3D.new()
	if preparado_en_uso:
		_colision.shape=listo.forma
		_malla.mesh=listo.malla
	else:_generar_geometria()
	add_child(_colision)
	var acabado := nativo.material.duplicate() as ShaderMaterial
	acabado.set_shader_parameter("desfase",Vector2(desplazamiento.x,desplazamiento.z))
	acabado.set_shader_parameter("textura_suelo",preload("res://mundo/junco_muestra/texturas/suelo_color.png"))
	acabado.set_shader_parameter("normal_suelo",preload("res://mundo/junco_muestra/texturas/suelo_normal.png"))
	acabado.set_shader_parameter("textura_roca",preload("res://mundo/junco_muestra/texturas/piedra_color.png"))
	_malla.material_override=acabado
	add_child(_malla)

func _generar_geometria() -> void:
	var datos := nativo.get("_malla").mesh.surface_get_arrays(0) as Array
	var vertices: PackedVector3Array = datos[Mesh.ARRAY_VERTEX]
	var caras := PackedVector3Array()
	for i in range(0,vertices.size(),3):
		var centro := (vertices[i]+vertices[i+1]+vertices[i+2])/3
		if not recinto.has_point(Vector2(centro.x,centro.z)):continue
		for k in range(i,i+3):
			var p:=vertices[k]
			p.y=nativo.altura_en(p.x,p.z)
			caras.append(distribucion.distribuir(p)-position)
	var forma := ConcavePolygonShape3D.new()
	forma.set_faces(caras)
	_colision.shape = forma
	var superficie := SurfaceTool.new()
	superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
	for punto in caras:superficie.add_vertex(punto)
	superficie.generate_normals()
	_malla.mesh = superficie.commit()

func _obtener_preparado() -> Resource:
	var datos:=super._obtener_preparado()
	var ruta:="res://mundo/albor/perfil_del_suelo.gd"
	if datos==null or datos.fuentes.get(ruta,"")!=preload("res://mundo/geometria_terreno_preparada.gd").huella_fuente(ruta):return null
	return datos
