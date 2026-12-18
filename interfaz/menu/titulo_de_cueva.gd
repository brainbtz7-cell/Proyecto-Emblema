extends Label
## Texto ambiental ocluido por el macizo; no es un botón ni un panel del menú.
var ajustes: Resource
var region_imagen := Rect2()

func configurar(configuracion: Resource) -> void:
	ajustes=configuracion
	text=" ".repeat(ajustes.espacios_entre_letras).join(ajustes.texto_titulo.split("",false))
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	focus_mode=Control.FOCUS_NONE
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var lectura:=FontVariation.new()
	lectura.base_font=ajustes.fuente_titulo
	lectura.variation_embolden=ajustes.refuerzo_titulo
	add_theme_font_override("font",lectura)
	add_theme_color_override("font_color",ajustes.color_titulo)
	add_theme_color_override("font_shadow_color",Color.TRANSPARENT)
	add_theme_constant_override("outline_size",0)
	var efecto:=ShaderMaterial.new()
	efecto.shader=preload("res://interfaz/menu/titulo_tras_rocas.gdshader")
	efecto.set_shader_parameter("mascara_cueva",ajustes.mascara_cueva)
	efecto.set_shader_parameter("opacidad",ajustes.opacidad_titulo)
	efecto.set_shader_parameter("velocidad_agua",ajustes.velocidad_agua)
	efecto.set_shader_parameter("distorsion",ajustes.distorsion)
	material=efecto

func encuadrar(tamano: Vector2,recorte: Vector2,imagen: Vector2) -> void:
	visible=ajustes.titulo_habilitado and tamano.x>0 and tamano.y>0
	if not visible:return
	var fuente:=get_theme_font("font")
	var ancho_base:=fuente.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,ajustes.tamano_titulo).x
	var alto_base:=fuente.get_height(ajustes.tamano_titulo)+get_theme_constant("line_spacing")
	# En pantallas estrechas reduce la letra antes de cortar los extremos del nombre.
	var ancho_visible: float=imagen.x*recorte.x*ajustes.ancho_maximo_titulo
	var alto_visible: float=imagen.y*recorte.y*ajustes.alto_maximo_titulo
	var ajuste:=minf(1,minf(ancho_visible/maxf(1,ancho_base),alto_visible/maxf(1,alto_base)))
	var tamano_fuente:=maxi(1,floori(ajustes.tamano_titulo*ajuste))
	add_theme_font_size_override("font_size",tamano_fuente)
	size=get_combined_minimum_size()
	var extension:=size/imagen
	var origen: Vector2=ajustes.centro_titulo-extension*.5
	origen.y=maxf(origen.y,.5-recorte.y*.5+recorte.y*ajustes.margen_superior_titulo)
	region_imagen=Rect2(origen,extension)
	position=((origen-Vector2(.5,.5))/recorte+Vector2(.5,.5))*tamano
	scale=tamano/recorte/imagen
	var efecto:=material as ShaderMaterial
	efecto.set_shader_parameter("region_imagen",Vector4(origen.x,origen.y,extension.x,extension.y))
	efecto.set_shader_parameter("tamano_etiqueta",size)

func actualizar(tiempo: float,pulso: float) -> void:
	var efecto:=material as ShaderMaterial
	efecto.set_shader_parameter("tiempo",tiempo)
	efecto.set_shader_parameter("pulso",pulso)
