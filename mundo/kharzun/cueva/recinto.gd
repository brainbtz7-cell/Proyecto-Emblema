extends Node3D
## Tres ambientes conectados del plano V1; piedra original agrupada y colisiones independientes.
var ajustes: Resource
var contorno:=PackedVector2Array()
var plano: Dictionary
var terreno: Node3D
var muestra_blender: Node3D
func _ready() -> void:
	name="CuevaProhibida";position=ajustes.desplazamiento
	plano=JSON.parse_string(FileAccess.get_file_as_string("res://arte_diseno/kharzun/cueva_v1/plano.json"))
	add_to_group("regiones_de_ambiente")
	set_meta("nombre_escenario","Kharzun · Cueva prohibida")
	set_meta("plano_rect",Rect2(-32,-18,74,46));set_meta("origen_plano",global_position)
	set_meta("color_plano",Color("725c40"))
	construir()
func contiene(p: Vector3) -> bool:
	var local:=to_local(p)
	return local.y>-.8 and local.y<ajustes.altura_techo+2 and Rect2(-34,-20,78,50).has_point(Vector2(local.x,local.z))
func _elipse(centro: Vector2,radio: Vector2) -> PackedVector2Array:
	var puntos:=PackedVector2Array()
	for i in 40:
		var a:=TAU*i/40.0;puntos.append(centro+Vector2(cos(a),sin(a))*radio)
	return puntos
func construir() -> void:
	var formas: Array[PackedVector2Array]=[]
	for a: Dictionary in plano.ambientes:formas.append(_elipse(Vector2(a.centro[0],a.centro[1]),Vector2(a.radio[0],a.radio[1])))
	# La unión ancha sigue la ruta aprobada y evita un hueco entre vestíbulo y pasaje.
	var desde:=Vector2(-23,14);var hasta:=Vector2(-7,6);var normal: Vector2=(hasta-desde).normalized().orthogonal()*3.5
	formas.insert(1,PackedVector2Array([desde+normal,desde-normal,hasta-normal,hasta+normal]))
	contorno=formas[0]
	for i in range(1,formas.size()):
		var unidas:=Geometry2D.merge_polygons(contorno,formas[i])
		if unidas.size()!=1:push_error("El plano de la cueva debe ser un recinto conectado.");return
		contorno=unidas[0]
	terreno=preload("res://mundo/kharzun/cueva/suelo_cueva.gd").new();terreno.name="Terreno";terreno.contorno=contorno;add_child(terreno)
	var arena:=_material(Color("8d7653"));var roca:=_material(Color("67513a"))
	var triangulos:=Geometry2D.triangulate_polygon(contorno)
	var piso:=SurfaceTool.new();piso.begin(Mesh.PRIMITIVE_TRIANGLES)
	var techo:=SurfaceTool.new();techo.begin(Mesh.PRIMITIVE_TRIANGLES)
	for indice: int in triangulos:
		var p:=contorno[indice]
		piso.set_normal(Vector3.UP);piso.add_vertex(Vector3(p.x,0,p.y))
	for i in range(0,triangulos.size(),3):
		for j in [2,1,0]:
			var p:=contorno[triangulos[i+j]];techo.set_normal(Vector3.DOWN);techo.add_vertex(Vector3(p.x,ajustes.altura_techo,p.y))
	_malla(terreno,"LechoDeArena",piso.commit(),arena,1)
	_malla(self,"BovedaDeRoca",techo.commit(),roca,129)
	var paredes:=SurfaceTool.new();paredes.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in contorno.size():
		var a:=contorno[i];var b:=contorno[(i+1)%contorno.size()]
		var bajo_a:=Vector3(a.x,-.5,a.y);var bajo_b:=Vector3(b.x,-.5,b.y)
		var alto_a:=Vector3(a.x,ajustes.altura_techo+.3,a.y);var alto_b:=Vector3(b.x,ajustes.altura_techo+.3,b.y)
		var medio:=Vector3((a.x+b.x)*.5,4.2,(a.y+b.y)*.5)
		medio+=Vector3(sin(i*2.7),0,cos(i*1.9))*.28
		for cara: Array in [[bajo_a,bajo_b,medio],[bajo_b,alto_b,medio],[alto_b,alto_a,medio],[alto_a,bajo_a,medio]]:
			for p: Vector3 in cara:paredes.add_vertex(p)
	paredes.generate_normals()
	_malla(self,"ParedesRocosas",paredes.commit(),roca,129)
	for p: Vector3 in [Vector3(-26,3,14),Vector3(-8,4,5),Vector3(19,5,0)]:
		var luz:=OmniLight3D.new();luz.name="LuzDifusa";luz.position=p;luz.light_color=Color("c5a578");luz.light_energy=.65;luz.omni_range=18;add_child(luz)
	# Grupos pequeños de algas fuera del eje transitable. Sin objetos de misión o cadáveres.
	var verde:=StandardMaterial3D.new();verde.albedo_color=Color("48523a");verde.cull_mode=BaseMaterial3D.CULL_DISABLED
	for p: Vector3 in [Vector3(-28,0,17),Vector3(-15,0,11),Vector3(12,0,-5),Vector3(33,0,12)]:
		for i in 3:
			var hoja:=MeshInstance3D.new();var m:=PrismMesh.new();m.size=Vector3(.25,.8+i*.25,.12);hoja.mesh=m;hoja.material_override=verde;hoja.position=p+Vector3(i*.25,.4+i*.12,0);hoja.rotation.z=(i-1)*.2;add_child(hoja)
	if ajustes.muestra_blender:
		muestra_blender=preload("res://mundo/kharzun/cueva/muestra_blender.gd").new();muestra_blender.recinto=self;add_child(muestra_blender)
	preload("res://mundo/kharzun/modulos/montaje.gd").cueva(self,ajustes.modulos_recibidos)
func _material(color: Color) -> ShaderMaterial:
	var m:=ShaderMaterial.new();m.shader=preload("res://mundo/kharzun/cueva/roca_sumergida.gdshader");m.set_shader_parameter("tono",color);return m
func _malla(padre: Node3D,nombre: String,malla: ArrayMesh,material: Material,capa: int) -> void:
	var vista:=MeshInstance3D.new();vista.name=nombre;vista.mesh=malla;vista.material_override=material;vista.set_meta("conservar_en_combate",capa==129);padre.add_child(vista)
	var cuerpo:=StaticBody3D.new();cuerpo.collision_layer=capa;var forma:=CollisionShape3D.new();forma.shape=malla.create_trimesh_shape();forma.shape.backface_collision=capa==129;cuerpo.add_child(forma);vista.add_child(cuerpo)
func datos_minimapa(p: Vector3,giro: float,paso: String) -> Dictionary:
	var local:=to_local(p);var objetivo:=Vector2(ajustes.puesto_rival.x,ajustes.puesto_rival.z)
	var nombre:="Presencia en la cámara"
	if paso!="cueva":objetivo=Vector2(-27,14);nombre="Salida"
	var vias: Array=[]
	for i in contorno.size():vias.append([contorno[i],contorno[(i+1)%contorno.size()]])
	return {"origen":Vector2(local.x,local.z),"radio":25.0,"objetivo":{"posicion":objetivo,"nombre":nombre},"calles":vias,"edificios":[],"circulos":[],"giro":giro}
