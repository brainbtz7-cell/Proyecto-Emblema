extends TextureRect
## Logo aprobado ocluido por el macizo; no es un botón ni un panel del menú.
var ajustes: Resource
var region_imagen := Rect2()

func configurar(configuracion: Resource) -> void:
	ajustes=configuracion
	var atlas:=AtlasTexture.new()
	atlas.atlas=ajustes.imagen_titulo
	atlas.region=ajustes.region_logo
	atlas.filter_clip=true
	texture=atlas
	expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode=TextureRect.STRETCH_SCALE
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	focus_mode=Control.FOCUS_NONE
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var efecto:=ShaderMaterial.new()
	efecto.shader=preload("res://interfaz/menu/titulo_tras_rocas.gdshader")
	efecto.set_shader_parameter("mascara_cueva",ajustes.mascara_cueva)
	efecto.set_shader_parameter("opacidad",ajustes.opacidad_logo)
	efecto.set_shader_parameter("velocidad_agua",ajustes.velocidad_agua)
	efecto.set_shader_parameter("distorsion",ajustes.distorsion)
	material=efecto

func encuadrar(tamano: Vector2,recorte: Vector2,imagen: Vector2) -> void:
	visible=ajustes.titulo_habilitado and tamano.x>0 and tamano.y>0
	if not visible:return
	var proporcion: float=ajustes.region_logo.size.y/ajustes.region_logo.size.x
	var ancho_visible: float=imagen.x*recorte.x*ajustes.ancho_maximo_titulo
	var alto_visible: float=imagen.y*recorte.y*ajustes.alto_maximo_titulo
	var ancho:=minf(ajustes.ancho_logo,minf(ancho_visible,alto_visible/proporcion))
	size=Vector2(ancho,ancho*proporcion)
	var extension:=size/imagen
	var origen: Vector2=ajustes.centro_titulo-extension*.5
	origen.y=maxf(origen.y,.5-recorte.y*.5+recorte.y*ajustes.margen_superior_titulo)
	region_imagen=Rect2(origen,extension)
	position=((origen-Vector2(.5,.5))/recorte+Vector2(.5,.5))*tamano
	scale=tamano/recorte/imagen
	var efecto:=material as ShaderMaterial
	efecto.set_shader_parameter("region_imagen",Vector4(origen.x,origen.y,extension.x,extension.y))
	efecto.set_shader_parameter("tamano_etiqueta",size)

func actualizar(tiempo: float,pulso: float,corriente := 0.0) -> void:
	var efecto:=material as ShaderMaterial
	efecto.set_shader_parameter("tiempo",tiempo)
	efecto.set_shader_parameter("pulso",pulso)
	efecto.set_shader_parameter("distorsion",ajustes.distorsion*corriente)
