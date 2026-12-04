extends Node3D
## Trazo sobre el relieve, sin texto ni colisión: el paso conserva su disparador anterior.
@export var terreno: Terreno
## Ancho del límite y separación de las marcas, en metros.
@export var ancho := 5.0
@export var paso := .62
@export var largo := .34
@export var grosor := .18
## Elevación mínima para evitar que el suelo tape las marcas.
@export var elevacion := .045
func _ready() -> void:
	var superficie := SurfaceTool.new()
	superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in floori(ancho/paso)+1:
		var centro := -floori(ancho/paso)*paso*.5+i*paso
		var puntos: Array[Vector3] = []
		for p in [Vector3(centro-largo*.5,0,-grosor*.5),Vector3(centro+largo*.5,0,-grosor*.5),Vector3(centro-largo*.5,0,grosor*.5),Vector3(centro+largo*.5,0,grosor*.5)]:
			var mundo := to_global(p)
			mundo.y = terreno.altura_en(mundo.x,mundo.z)+elevacion
			puntos.append(to_local(mundo))
		for k in [0,1,2,1,3,2]:superficie.add_vertex(puntos[k])
	superficie.generate_normals()
	var malla := MeshInstance3D.new()
	malla.name = "MarcasSobreElRelieve"
	malla.mesh = superficie.commit()
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("765d3c")
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	malla.material_override = material
	malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(malla)
