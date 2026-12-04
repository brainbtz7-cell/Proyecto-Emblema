extends Node3D
## Acabado visual sobre el Albor existente: conserva relieve, vecinos, patio y embarque.
const FACHADA := preload("res://mundo/edificios/fachada_de_junco.gd")
const PERFIL := preload("res://mundo/perfil_visual_regional.gd")
## Área de acabado gráfico; no delimita ni bloquea la exploración.
@export var recinto := Rect2(-42,-165,76,46)
## Semilla y densidad del borde costero, editables sin tocar las misiones.
@export var semilla := 4122026
@export_range(0,160) var matas := 72
## Luz compartida con el estilo aprobado de Junco.
@export var ambiente: Environment = preload("res://mundo/junco/ambiente_junco.tres")
## Separación entre el perfil definido y el exterior del pueblo.
@export var margen_visual := 12.0
var preparada := false
var _terreno: Node3D
var _materiales: Dictionary = {}
var _modelos: Dictionary = {}

func _ready() -> void:preparar.call_deferred()
func contiene(p: Vector3) -> bool:
	return recinto.grow(margen_visual).has_point(Vector2(p.x,p.z)) and p.y<30
func preparar() -> void:
	for i in 4:await get_tree().physics_frame
	_terreno = get_parent().get_node("Terreno")
	var taberna := get_parent().get_node("DescansoAlbor") as Node3D
	taberna.identidad = taberna.identidad.duplicate()
	taberna.identidad.inclinacion_camara = -35.0
	taberna.retiro_de_acceso = 4.2
	FACHADA.adaptar_servicio(taberna,"CasaTaberna",Vector2(12,8))
	# Solo se reemplazan materiales de las construcciones de Albor, nunca de sus actores.
	for construccion in get_parent().get_node("Elementos").get_children():
		if recinto.has_point(Vector2(construccion.position.x,construccion.position.z)):
			_acabados(construccion)
			if construccion.get_meta("poblado_visual","")=="Albor":
				var corte := preload("res://mundo/albor/corte_por_camara.gd").new()
				corte.modelo = construccion.get_node("FachadaAlbor")
				construccion.add_child(corte)
	var intriga := get_parent().get_node("IntrigaAlbor")
	for muro in intriga.get_children():
		if muro is StaticBody3D and (str(muro.name).begins_with("Muro") or muro.name=="PasoAlLider"):_acabados(muro)
	_acabados(taberna.get_node("Sala"))
	_acabados(taberna.get_node("MurosRecortados"))
	_suelo()
	_ambientar()
	PERFIL.registrar(self,contiene,ambiente,230)
	preparada = true

func _acabados(nodo: Node) -> void:
	if nodo is MeshInstance3D and nodo.material_override is ShaderMaterial:
		var original := nodo.material_override as ShaderMaterial
		if original.shader.resource_path in ["res://shaders/material_costero.gdshader","res://shaders/toon.gdshader"]:
			var color: Color = original.get_shader_parameter("color")
			var clave := color.to_html()
			if not _materiales.has(clave):
				var material := StandardMaterial3D.new()
				material.albedo_color = color
				material.roughness = .90
				material.albedo_texture = preload("res://mundo/junco_muestra/texturas/madera_color.png")
				material.uv1_triplanar = true
				material.uv1_scale = Vector3.ONE*.65
				_materiales[clave] = material
			nodo.material_override = _materiales[clave]
	for hijo in nodo.get_children():_acabados(hijo)

func _suelo() -> void:
	# Copia los triángulos nativos, sin remuestrear alturas ni añadir cuerpos físicos.
	var original: MeshInstance3D = _terreno.get("_malla")
	var datos := original.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = datos[Mesh.ARRAY_VERTEX]
	var normales: PackedVector3Array = datos[Mesh.ARRAY_NORMAL]
	var superficie := SurfaceTool.new()
	superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0,vertices.size(),3):
		var centro := (vertices[i]+vertices[i+1]+vertices[i+2])/3
		if not recinto.grow(3).has_point(Vector2(centro.x,centro.z)):continue
		for k in range(i,i+3):
			superficie.set_normal(normales[k])
			superficie.set_uv(Vector2(vertices[k].x,vertices[k].z))
			superficie.add_vertex(vertices[k]+Vector3.UP*.012)
	superficie.generate_tangents()
	var visual := MeshInstance3D.new()
	visual.name = "SueloVisualSinColision"
	visual.mesh = superficie.commit()
	var material := ShaderMaterial.new()
	material.shader = preload("res://mundo/albor/suelo_de_albor.gdshader")
	material.set_shader_parameter("textura",preload("res://mundo/junco_muestra/texturas/suelo_color.png"))
	material.set_shader_parameter("relieve",preload("res://mundo/junco_muestra/texturas/suelo_normal.png"))
	material.set_shader_parameter("recinto",Vector4(recinto.position.x,recinto.position.y,recinto.size.x,recinto.size.y))
	visual.material_override = material
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(visual)

func _prop(nombre: String,p: Vector2,escala: float,giro: float,grupo: Node3D) -> void:
	if not _modelos.has(nombre):_modelos[nombre] = load(FACHADA.BIBLIOTECA+nombre+".glb")
	var modelo := (_modelos[nombre] as PackedScene).instantiate() as Node3D
	modelo.position = Vector3(p.x,_terreno.altura_en(p.x,p.y)-.02,p.y)
	modelo.scale = Vector3.ONE*escala
	modelo.rotation.y = giro
	grupo.add_child(modelo)
func _grupo(nombre: String) -> Node3D:
	var grupo := Node3D.new()
	grupo.name = nombre
	add_child(grupo)
	return grupo
func _ambientar() -> void:
	var vegetacion := _grupo("VegetacionDeBorde")
	var rocas := _grupo("RocasDeOrilla")
	var oficios := _grupo("UtileriaDePesca")
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	# Solamente bordes: calle, vecinos, patio del líder, salida y embarque quedan despejados.
	for i in matas:
		var p := Vector2(azar.randf_range(-19,11),azar.randf_range(-159.5,-156.8) if i%2 else azar.randf_range(-124.3,-121.2))
		_prop("Juncal" if i%4==0 else "Matorral",p,azar.randf_range(.55,1.0),azar.randf()*TAU,vegetacion)
	for p in [Vector2(-19,-159),Vector2(-12,-160),Vector2(7,-160),Vector2(10,-122)]:
		_prop("ArbolCostero",p,azar.randf_range(1.15,1.45),azar.randf()*TAU,vegetacion)
	for i in 20:
		var p := Vector2(azar.randf_range(15,18),azar.randf_range(-157,-149) if i%2 else azar.randf_range(-133,-124))
		_prop("Roca",p,azar.randf_range(.65,1.3),azar.randf()*TAU,rocas)
	_prop("SecaderoDeRed",Vector2(9,-129),.65,.2,oficios)
	_prop("Cargas",Vector2(-17,-128),.8,.15,oficios)
	_prop("Cargas",Vector2(6,-155),.8,-.35,oficios)
