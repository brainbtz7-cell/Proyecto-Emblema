@tool
class_name MallasDeEntorno
extends RefCounted
## Agrupa detalles estáticos por material para evitar un nodo por tablón o teja.
var _superficies: Dictionary[Material,SurfaceTool] = {}
func agregar(malla: Mesh,transformacion: Transform3D,material: Material) -> void:
	if not _superficies.has(material):
		var superficie := SurfaceTool.new()
		superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
		_superficies[material] = superficie
	_superficies[material].append_from(malla,0,transformacion)
func bloque(p: Vector3,tamano: Vector3,material: Material,giro := Vector3.ZERO) -> void:
	var malla := BoxMesh.new()
	malla.size = tamano
	agregar(malla,Transform3D(Basis.from_euler(giro),p),material)
func viga(a: Vector3,b: Vector3,ancho: float,material: Material) -> void:
	var forma := BoxMesh.new()
	forma.size = Vector3(ancho,ancho,a.distance_to(b))
	var direccion := a.direction_to(b)
	var arriba := Vector3.RIGHT if absf(direccion.dot(Vector3.UP))>.95 else Vector3.UP
	agregar(forma,Transform3D(Basis.looking_at(direccion,arriba),a.lerp(b,.5)),material)
func superficie(vertices: PackedVector3Array,indices: PackedInt32Array,material: Material) -> void:
	var forma := SurfaceTool.new()
	forma.begin(Mesh.PRIMITIVE_TRIANGLES)
	for vertice in vertices:
		forma.set_uv(Vector2(vertice.x,vertice.z))
		forma.add_vertex(vertice)
	for indice in indices:forma.add_index(indice)
	forma.generate_normals()
	agregar(forma.commit(),Transform3D.IDENTITY,material)
func terminar(padre: Node3D,prefijo := "Detalle") -> Array[MeshInstance3D]:
	var piezas: Array[MeshInstance3D] = []
	for material in _superficies:
		var vista := MeshInstance3D.new()
		vista.name = prefijo+str(piezas.size()+1)
		vista.mesh = _superficies[material].commit()
		vista.material_override = material
		padre.add_child(vista)
		piezas.append(vista)
	return piezas
