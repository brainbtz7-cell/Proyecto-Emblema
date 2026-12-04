@tool
extends Terreno
## Relieve de cada recinto de Junco. No publica el mapa de altura del continente.
@export_range(0,2) var etapa := 0
func _calcular_altura(_ruido: FastNoiseLite,x: float,z: float) -> float:
	var borde := maxf(absf(x)/39,absf(z)/27)
	var h := 1.25+.035*sin(x*.4)*sin(z*.4)
	h -= smoothstep(.77,1.0,borde)*2.0
	if etapa==2:h -= smoothstep(20,26,x)*2.5
	return h
func _publicar_mapa_de_altura() -> void:pass
func _construir_malla() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in celdas:
		for i in celdas:
			var puntos := [_punto(i,j),_punto(i+1,j),_punto(i,j+1),_punto(i+1,j+1)]
			for k in [0,1,2,1,3,2]:
				st.set_uv(Vector2(puntos[k].x,puntos[k].z))
				st.add_vertex(puntos[k])
	st.generate_normals()
	st.generate_tangents()
	_malla.mesh = st.commit()
	_malla.material_override = material
	_colision.shape = _malla.mesh.create_trimesh_shape()
