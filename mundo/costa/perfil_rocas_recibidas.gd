extends Resource
## Dos modelos optimizados, con su caja y casco físico preparados una sola vez.
@export var modelos: Array[PackedScene]=[]
@export var cajas: Array[AABB]=[]
@export var formas: Array[ConvexPolygonShape3D]=[]

## Las importaciones puntuales pueden llegar antes de que el editor registre sus identificadores.
static func registrar_texturas() -> void:
	for i in [1,2]:
		for sufijo in ["Image_0.jpg","Image_2.png","texture_0_metallic-texture_0_roughness.png"]:
			var ruta: String="res://mundo/costa/modelos/roca_costera_%d_%s"%[i,sufijo]
			var configuracion:=ConfigFile.new()
			if configuracion.load(ruta+".import")!=OK:continue
			var identificador:=ResourceUID.text_to_id(configuracion.get_value("remap","uid",""))
			if identificador!=ResourceUID.INVALID_ID and not ResourceUID.has_id(identificador):ResourceUID.add_id(identificador,ruta)
