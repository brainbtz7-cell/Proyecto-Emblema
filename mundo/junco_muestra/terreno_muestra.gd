@tool
extends StaticBody3D
## Relieve local y reproducible; no publica parámetros del terreno de la aventura.
## Extensión de esta muestra aislada, en metros; no redimensiona Junco en la aventura.
@export var extension := Vector2(76,58)
## Cantidad de celdas por lado para el suelo visible y su colisión.
@export var resolucion := 128
## Contrato del ambiente sonoro existente: radio de consulta de este terreno local.
var tamano: float:
	get:return minf(extension.x,extension.y)

func altura_en(x: float,z: float) -> float:
	var borde := pow(pow(absf(x)/34.0,4.0)+pow(absf(z)/25.0,4.0),.25)
	borde += .025*sin(x*.31+z*.22)+.015*sin(z*.65-x*.24)
	var suelo := .25 + .055*sin(x*.42)*sin(z*.35)
	# Bajíos inundados en los extremos; la calle y los solares quedan firmes.
	suelo -= smoothstep(.72,1.0,borde)*1.15
	for p: Vector3 in [Vector3(-20,14,3),Vector3(15,17,3.5),Vector3(-27,-5,2.4)]:
		suelo -= (1.0-smoothstep(p.z*.55,p.z,Vector2(x-p.x,z-p.y).length()))*.42
	return suelo

func _ready() -> void:
	var malla := MeshInstance3D.new()
	malla.name = "Superficie"
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in resolucion:
		for i in resolucion:
			var puntos: Array[Vector3] = []
			for v: Vector2 in [Vector2(i,j),Vector2(i,j+1),Vector2(i+1,j),Vector2(i+1,j+1)]:
				var x := (v.x/resolucion-.5)*extension.x
				var z := (v.y/resolucion-.5)*extension.y
				puntos.append(Vector3(x,altura_en(x,z),z))
			for k in [0,2,1,2,3,1]:
				st.set_uv(Vector2(puntos[k].x,puntos[k].z))
				st.add_vertex(puntos[k])
	st.generate_normals()
	st.generate_tangents()
	malla.mesh = st.commit()
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://mundo/junco_muestra/suelo.gdshader")
	mat.set_shader_parameter("color_suelo",preload("res://mundo/junco_muestra/texturas/suelo_color.png"))
	mat.set_shader_parameter("normal_suelo",preload("res://mundo/junco_muestra/texturas/suelo_normal.png"))
	malla.material_override = mat
	add_child(malla)
	var colision := CollisionShape3D.new()
	colision.shape = malla.mesh.create_trimesh_shape()
	add_child(colision)
