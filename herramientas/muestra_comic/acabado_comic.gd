extends RefCounted
## Cambia solo materiales de instancias de la muestra. Conserva pintura, UV y recortes.
const SUPERFICIE := preload("res://herramientas/muestra_comic/superficie_comic.gdshader")
const CONTORNO := preload("res://shaders/contorno.gdshader")
var originales: Array[Dictionary] = []
var materiales: Array[ShaderMaterial] = []
var omitidos: Array[String] = []
var dos_caras: Shader

func _init() -> void:
	dos_caras=Shader.new()
	dos_caras.code=SUPERFICIE.code.replace("render_mode specular_disabled", "render_mode cull_disabled, specular_disabled")

func registrar(raiz: Node3D, grosor: float) -> void:
	for pieza: MeshInstance3D in raiz.find_children("*", "MeshInstance3D", true, false):
		if pieza.mesh==null:continue
		var registro:={"pieza":pieza,"override":pieza.material_override,"superficies":[],"comic":[]}
		for i in pieza.mesh.get_surface_count():
			registro.superficies.append(pieza.get_surface_override_material(i))
			var base:=pieza.get_active_material(i)
			var nuevo:=convertir(base,grosor)
			registro.comic.append(nuevo if nuevo!=null else base)
			if nuevo==null:omitidos.append(str(pieza.get_path()))
		originales.append(registro)

func convertir(base: Material, grosor: float) -> ShaderMaterial:
	var color:=Color.WHITE
	var textura: Texture2D
	var vertices:=false
	var corte:=0.0
	var uv:=Vector3.ONE
	var offset:=Vector3.ZERO
	if base is BaseMaterial3D:
		color=base.albedo_color
		textura=base.albedo_texture
		vertices=base.vertex_color_use_as_albedo
		uv=base.uv1_scale
		offset=base.uv1_offset
		if base.transparency==BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:corte=base.alpha_scissor_threshold
		elif base.transparency!=BaseMaterial3D.TRANSPARENCY_DISABLED:return null
	elif base is ShaderMaterial:
		# Solo se adapta el material plano conocido; agua y shaders especiales quedan intactos.
		if base.shader!=preload("res://shaders/toon.gdshader"):return null
		var valor: Variant=base.get_shader_parameter("color")
		if valor is Color:color=valor
		elif valor is Vector3:color=Color(valor.x,valor.y,valor.z)
		vertices=true
	elif base!=null:return null
	var material:=ShaderMaterial.new()
	material.shader=SUPERFICIE
	if base is BaseMaterial3D and base.cull_mode==BaseMaterial3D.CULL_DISABLED:material.shader=dos_caras
	material.set_shader_parameter("color_base",color)
	material.set_shader_parameter("usa_textura",textura!=null)
	if textura!=null:material.set_shader_parameter("textura",textura)
	material.set_shader_parameter("usa_vertices",vertices)
	material.set_shader_parameter("escala_uv",uv)
	material.set_shader_parameter("desplazamiento_uv",offset)
	material.set_shader_parameter("corte_alpha",corte)
	# No se trazan láminas recortadas: su silueta rectangular produciría bordes falsos.
	if grosor>0 and corte==0:
		var tinta:=ShaderMaterial.new()
		tinta.shader=CONTORNO
		tinta.set_shader_parameter("color",Color("273447"))
		tinta.set_shader_parameter("grosor",grosor)
		material.next_pass=tinta
	materiales.append(material)
	return material

func aplicar(comic: bool) -> void:
	for registro: Dictionary in originales:
		var pieza: MeshInstance3D=registro.pieza
		pieza.material_override=null if comic else registro.override
		for i in pieza.mesh.get_surface_count():pieza.set_surface_override_material(i,registro.comic[i] if comic else registro.superficies[i])
