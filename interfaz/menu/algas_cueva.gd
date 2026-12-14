extends Node2D
## Grupos pequeños anclados a la ilustración; no crean suelo o geometría de aventura.
var ajustes: Resource
var grupos: Array[Sprite2D]=[]
var aspecto_imagen := 1.0

func configurar(configuracion: Resource,aspecto: float) -> void:
	ajustes=configuracion
	aspecto_imagen=aspecto
	for i in ajustes.grupos_algas.size():
		var sprite:=Sprite2D.new()
		sprite.name="AlgaDeRoca%d"%i
		sprite.texture=ajustes.textura_algas
		sprite.centered=false
		sprite.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		var material:=ShaderMaterial.new()
		material.shader=preload("res://interfaz/menu/alga_sumergida.gdshader")
		material.set_shader_parameter("mascara_cueva",ajustes.mascara_cueva)
		material.set_shader_parameter("ocultar_primer_plano",ajustes.ocultar_primer_plano)
		material.set_shader_parameter("fase",i*1.73)
		material.set_shader_parameter("amplitud",ajustes.vaiven_algas)
		material.set_shader_parameter("luz_base",ajustes.luz_algas)
		sprite.material=material
		add_child(sprite)
		grupos.append(sprite)

func actualizar(tiempo: float,tamano: Vector2,recorte: Vector2,pulso: float) -> void:
	visible=ajustes.algas_habilitadas
	if not visible:return
	var medida: Vector2=ajustes.textura_algas.get_size()
	for i in grupos.size():
		var grupo: Vector4=ajustes.grupos_algas[i]
		var alto:=grupo.z
		var ancho:=alto*medida.x/medida.y/aspecto_imagen
		var origen:=Vector2(grupo.x-ancho*.5,grupo.y-alto)
		var sprite:=grupos[i]
		sprite.position=((origen-Vector2(.5,.5))/recorte+Vector2(.5,.5))*tamano
		sprite.scale=tamano/recorte*Vector2(ancho,alto)/medida
		var material:=sprite.material as ShaderMaterial
		material.set_shader_parameter("region_imagen",Vector4(origen.x,origen.y,ancho,alto))
		material.set_shader_parameter("reflejar",grupo.w>.5)
		material.set_shader_parameter("tiempo",tiempo)
		material.set_shader_parameter("pulso",pulso)
