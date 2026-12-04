extends RefCounted
## Colores en el mismo espacio de color que los materiales básicos de los pueblos.
static func aplicar(material: ShaderMaterial) -> void:
	material.set_shader_parameter("color_orilla",Color(.55,.77,.72))
	material.set_shader_parameter("color_bajo",Color(.29,.59,.61))
	material.set_shader_parameter("color_medio",Color(.17,.43,.53))
	material.set_shader_parameter("color_hondo",Color(.12,.30,.41))
	material.set_shader_parameter("color_espuma",Color(.82,.88,.83))
