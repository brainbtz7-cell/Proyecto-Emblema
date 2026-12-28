extends Node3D
## Detalles recibidos de playa; mallas compartidas, alcance acotado y sin duplicar terreno.
const SUPERFICIES := preload("res://mundo/costa/superficies_costa.gd")
const BAJIOS := preload("res://mundo/salbruma/paisaje_de_bajios.gd")
const DUNAS := preload("res://mundo/costa/recibidos/dunas.scn")
## Fuerza del detalle de arena, conservando las paletas regionales aprobadas.
@export_range(0,1) var detalle_arena := .75
var preparada := false
var terreno: Terreno
var mundo: Node3D
var cantidad_pasto := 0
var cantidad_dunas := 0
var dunas_ubicadas: Array[Node3D]=[]
func _ready() -> void:
 mundo=get_parent().get_parent();terreno=mundo.get_node("Terreno")
 while not mundo.get_node("Albor").preparada:await get_tree().process_frame
 preload("res://mundo/costa/palmeras_de_playa.gd").despejar_puestos(mundo)
 _arena(mundo)
 _duna(Vector2(-3,53),5.5,.18)
 _duna(Vector2(41,48),6.0,-.25)
 _duna(Vector2(87,63),6.5,.31)
 _ajustar_pastizales()
 preparada=true
func _arena(nodo: Node) -> void:
 var material: ShaderMaterial
 if nodo is Terreno:material=nodo.material as ShaderMaterial
 elif nodo is MeshInstance3D:material=nodo.material_override as ShaderMaterial
 if material and material.shader and material.shader.resource_path in ["res://mundo/costa/suelo_definido.gdshader","res://mundo/junco/suelo_del_pueblo.gdshader","res://mundo/albor/suelo_de_albor.gdshader"]:
  material.set_shader_parameter("arena_recibida",preload("res://mundo/costa/recibidos/arena_color.res"))
  material.set_shader_parameter("relieve_arena_recibida",preload("res://mundo/costa/recibidos/arena_normal.res"))
  material.set_shader_parameter("detalle_arena_recibida",detalle_arena)
 for hijo in nodo.get_children():_arena(hijo)
func _duna(p: Vector2,escala: float,giro: float) -> void:
 var grupo:=Node3D.new();grupo.name="DunaCostera";grupo.position=Vector3(p.x,0,p.y);grupo.rotation.y=giro;add_child(grupo)
 var visual: Node3D=DUNAS.instantiate();var caja: AABB=visual.get_meta("limites_recibidos")
 visual.scale=Vector3.ONE*escala;visual.position=-caja.get_center()*Vector3(escala,0,escala);grupo.add_child(visual)
 for pieza: MeshInstance3D in visual.find_children("*","MeshInstance3D",true,false):
  var original:=pieza.mesh.surface_get_material(0) as StandardMaterial3D
  var material:=ShaderMaterial.new();material.shader=preload("res://mundo/costa/duna_costera.gdshader")
  material.set_shader_parameter("color_modelo",original.albedo_texture)
  material.set_shader_parameter("textura_suelo",preload("res://mundo/junco_muestra/texturas/suelo_color.png"))
  material.set_shader_parameter("arena_recibida",preload("res://mundo/costa/recibidos/arena_color.res"))
  material.set_shader_parameter("relieve_arena_recibida",preload("res://mundo/costa/recibidos/arena_normal.res"))
  material.set_shader_parameter("detalle_arena_recibida",detalle_arena)
  pieza.material_override=material
  pieza.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 grupo.set_meta("caja_modelo",caja);grupo.set_meta("escala_modelo",escala);dunas_ubicadas.append(grupo)
 var ancho:=caja.size.x*escala;var fondo:=caja.size.z*escala
 var bajo:=INF
 for z in 7:
  for x in 7:
   var punto:=grupo.to_global(Vector3(lerpf(-ancho*.5,ancho*.5,x/6.0),0,lerpf(-fondo*.5,fondo*.5,z/6.0)))
   bajo=minf(bajo,terreno.altura_en(punto.x,punto.z))
 # Borde superior original medido en el contorno: -0,1473. Siempre queda enterrado.
 grupo.position.y=bajo+.1473*escala-.09
 var alturas:=PackedFloat32Array();alturas.resize(65*65)
 for z in 65:
  for x in 65:
   var local:=Vector3(lerpf(-ancho*.5,ancho*.5,x/64.0),0,lerpf(-fondo*.5,fondo*.5,z/64.0))
   var punto:=grupo.to_global(local)
   var original:=Vector2(local.x/escala+caja.get_center().x,local.z/escala+caja.get_center().z)
   var relieve:=SUPERFICIES.altura("dunas",original)*escala
   alturas[z*65+x]=maxf(relieve,terreno.altura_en(punto.x,punto.z)-grupo.position.y)
 var forma:=HeightMapShape3D.new();forma.map_width=65;forma.map_depth=65;forma.map_data=alturas
 var cuerpo:=StaticBody3D.new();var colision:=CollisionShape3D.new();colision.shape=forma
 colision.scale=Vector3(ancho/64,1,fondo/64);cuerpo.add_child(colision);grupo.add_child(cuerpo)
 grupo.add_to_group("dunas_costeras_recibidas");cantidad_dunas+=1
func _sobre_duna(p: Vector3) -> bool:
 for duna in dunas_ubicadas:
  var local:=duna.to_local(p);var caja: AABB=duna.get_meta("caja_modelo");var escala: float=duna.get_meta("escala_modelo")
  if absf(local.x)>caja.size.x*escala*.5 or absf(local.z)>caja.size.z*escala*.5:continue
  var q:=Vector2(local.x/escala+caja.get_center().x,local.z/escala+caja.get_center().z)
  if SUPERFICIES.altura("dunas",q)*escala+duna.global_position.y>terreno.altura_en(p.x,p.z)+.015:return true
 return false
func _ajustar_pastizales() -> void:
 for lote: MultiMeshInstance3D in mundo.get_node("Pasto").get_children():
  if not lote.has_meta("puntos_de_siembra"):continue
  var centro:=Vector2(lote.global_position.x,lote.global_position.z)
  var cerca_de_dunas:=false
  for duna in dunas_ubicadas:
   if centro.distance_squared_to(Vector2(duna.position.x,duna.position.z))<625:
    cerca_de_dunas=true
    break
  var cerca_de_bajios:=BAJIOS.SECCION.grow(5.7).has_point(centro)
  if not cerca_de_dunas and not cerca_de_bajios:
   cantidad_pasto+=lote.multimesh.instance_count
   continue
  var matrices: Array=lote.get_meta("puntos_de_siembra")
  var tonos: Array=lote.get_meta("tonos_originales")
  for i in matrices.size():
   var matriz: Transform3D=matrices[i]
   var punto:=lote.to_global(matriz.origin)
   if (cerca_de_dunas and _sobre_duna(punto)) or (cerca_de_bajios and not BAJIOS.conservar_mata(Vector2(punto.x,punto.z),tonos[i])):
    lote.multimesh.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ZERO),matriz.origin))
   else:
    cantidad_pasto+=1
