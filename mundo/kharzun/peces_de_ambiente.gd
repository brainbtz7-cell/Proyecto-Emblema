extends MultiMeshInstance3D
## Peces originales de ambiente: sin colisiones, combate, botín ni guardado.
var tiempo:=0.0
var centros: Array[Vector3]=[Vector3(-100,4,-18),Vector3(-45,6,-18),Vector3(10,4,-18),Vector3(36,5,38),Vector3(91,5,21)]
func _ready() -> void:
	physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
	name="PecesPequenos";cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var superficie:=SurfaceTool.new();superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
	var v: Array[Vector3]=[Vector3(0,0,-.26),Vector3(.10,0,0),Vector3(0,.10,0),Vector3(-.10,0,0),Vector3(0,-.08,0),Vector3(0,0,.23),Vector3(.13,0,.34),Vector3(-.13,0,.34)]
	for cara: Array in [[0,1,2],[0,2,3],[0,3,4],[0,4,1],[5,2,1],[5,3,2],[5,4,3],[5,1,4],[5,6,7],[7,6,5]]:
		for indice: int in cara:superficie.add_vertex(v[indice])
	superficie.generate_normals()
	var material:=StandardMaterial3D.new();material.albedo_color=Color("aaa58b");material.roughness=.45;material.cull_mode=BaseMaterial3D.CULL_DISABLED
	var lote:=MultiMesh.new();lote.transform_format=MultiMesh.TRANSFORM_3D;lote.mesh=superficie.commit();lote.mesh.surface_set_material(0,material);lote.instance_count=20;multimesh=lote
	actualizar(0.0)
func _process(delta: float) -> void:
	if is_visible_in_tree():actualizar(delta)
func transformacion_de(i: int) -> Transform3D:
	var fase:=tiempo*.22+i*.45;var centro:=centros[floori(i/4.0)]
	var p:=centro+Vector3(sin(fase)*3.2+(i%4)*.25,sin(fase*.8)*.35,cos(fase)*1.3)
	var direccion:=Vector3(cos(fase)*3.2,0,-sin(fase)*1.3).normalized()
	var base:=Basis.looking_at(direccion,Vector3.UP).scaled(Vector3.ONE*(.65+.08*(i%4)))
	return Transform3D(base,p)
func actualizar(delta: float) -> void:
	tiempo+=maxf(0,delta)
	for i in multimesh.instance_count:multimesh.set_instance_transform(i,transformacion_de(i))
