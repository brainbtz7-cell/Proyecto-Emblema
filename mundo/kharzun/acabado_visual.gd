extends RefCounted
## Acabado reversible de la capital; no cambia cuerpos físicos o dimensiones.
static func aplicar(ciudad: Node3D,m: Dictionary) -> void:
	var escena:=load("res://mundo/kharzun/cueva/muestra_blender/camara_final.scn") as PackedScene
	var muestra:=escena.instantiate()
	var piedra: StandardMaterial3D=muestra.get_node("Roca_EstratosYBloques").material_override
	var arena: StandardMaterial3D=muestra.get_node("Arena_Lecho").material_override
	for id: String in m:
		var mat:=m[id] as ShaderMaterial
		mat.set_shader_parameter("detalle_color",arena.albedo_texture if id in ["clara","arcilla"] else piedra.albedo_texture)
		mat.set_shader_parameter("detalle_normal",arena.normal_texture if id in ["clara","arcilla"] else piedra.normal_texture)
		mat.set_shader_parameter("detalle_activo",true)
		mat.set_shader_parameter("intensidad_juntas",.22 if id=="arcilla" else .13)
	muestra.free()
	var bisel:=load("res://mundo/kharzun/acabado/bloque_biselado.res") as Mesh
	var cantidad:=0
	var cache: Dictionary={}
	for pieza: MeshInstance3D in ciudad.find_children("*","MeshInstance3D",true,false):
		if not pieza.mesh is BoxMesh or not pieza.visible:continue
		var tamano: Vector3=pieza.mesh.size
		if tamano.x<.5 or tamano.y<.5 or tamano.z<.5:continue
		if maxf(tamano.x,maxf(tamano.y,tamano.z))/minf(tamano.x,minf(tamano.y,tamano.z))>6:continue
		if not cache.has(tamano):
			var datos: Array=bisel.surface_get_arrays(0).duplicate(true)
			var vertices: PackedVector3Array=datos[Mesh.ARRAY_VERTEX]
			var normales: PackedVector3Array=datos[Mesh.ARRAY_NORMAL]
			for i in vertices.size():vertices[i]*=tamano
			for i in normales.size():normales[i]=Vector3(normales[i].x/tamano.x,normales[i].y/tamano.y,normales[i].z/tamano.z).normalized()
			datos[Mesh.ARRAY_VERTEX]=vertices;datos[Mesh.ARRAY_NORMAL]=normales
			var malla:=ArrayMesh.new();malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,datos);cache[tamano]=malla
		pieza.mesh=cache[tamano];pieza.set_meta("volumen_anterior",tamano);cantidad+=1
	ciudad.set_meta("acabado_biselado",cantidad)
