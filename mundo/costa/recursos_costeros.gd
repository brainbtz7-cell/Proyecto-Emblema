extends Node3D
## Detalles recibidos de playa; mallas compartidas, alcance acotado y sin duplicar terreno.
const T := preload("res://mundo/salbruma/trazado_salbruma.gd")
const SUPERFICIES := preload("res://mundo/costa/superficies_costa.gd")
const PIEDRAS := preload("res://mundo/costa/recibidos/piedras_1.scn")
const PASTOS := [preload("res://mundo/costa/recibidos/pasto_1.scn"),preload("res://mundo/costa/recibidos/pasto_2.scn")]
const DUNAS := preload("res://mundo/costa/recibidos/dunas.scn")
## Alcance del césped recibido; el relleno liviano existente conserva la cobertura lejana.
@export var alcance_pasto := 18.0
## Separación de las piedras respecto al centro del sendero, en metros.
@export var borde_sendero := 2.65
## Distancia entre mosaicos consecutivos; solape leve para no dejar cortes rectos.
@export var paso_piedras := .72
## Fuerza del detalle de arena, conservando las paletas regionales aprobadas.
@export_range(0,1) var detalle_arena := .75
var preparada := false
var terreno: Terreno
var mundo: Node3D
var lotes: Dictionary={}
var cantidad_pasto := 0
var cantidad_piedras := 0
var cantidad_dunas := 0
var dunas_ubicadas: Array[Node3D]=[]
func _ready() -> void:
 mundo=get_parent().get_parent();terreno=mundo.get_node("Terreno")
 while not mundo.get_node("Albor").preparada:await get_tree().process_frame
 _arena(mundo)
 _bordear(T.CAMINO)
 var desvio: Array[Vector2]=[Vector2(44,34),Vector2(40,20),Vector2(20,12),Vector2(0,1)]
 _bordear(desvio)
 _pasto()
 _duna(Vector2(-3,53),5.5,.18)
 _duna(Vector2(41,48),6.0,-.25)
 _duna(Vector2(87,63),6.5,.31)
 _despejar_dunas()
 _terminar_lotes()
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
func _recurso(escena: PackedScene) -> Dictionary:
 var instancia: Node3D=escena.instantiate()
 var m: MeshInstance3D=instancia.find_children("*","MeshInstance3D",true,false)[0]
 var matriz:=m.transform;var padre:=m.get_parent()
 while padre!=instancia and padre is Node3D:matriz=padre.transform*matriz;padre=padre.get_parent()
 var datos: Dictionary={"malla":m.mesh,"matriz":matriz,"caja":instancia.get_meta("limites_recibidos")}
 instancia.free();return datos
func _agrupar(id: String,datos: Dictionary,transformacion: Transform3D) -> void:
 var celda:=Vector2i(floori(transformacion.origin.x/8),floori(transformacion.origin.z/8))
 var clave:=id+str(celda)
 if not lotes.has(clave):lotes[clave]={"id":id,"datos":datos,"centro":Vector3(celda.x*8+4,0,celda.y*8+4),"matrices":[]}
 var local:=transformacion;local.origin-=lotes[clave].centro
 lotes[clave].matrices.append(local*datos.matriz)
func _bordear(camino: Array[Vector2]) -> void:
 var datos:=_recurso(PIEDRAS);var caja: AABB=datos.caja
 var escalado:=Vector3(1.13,.40,.48)
 for i in range(1,camino.size()):
  var a:=camino[i-1];var b:=camino[i];var direccion:=(b-a).normalized();var perpendicular:=Vector2(-direccion.y,direccion.x)
  var cantidad:=maxi(1,ceili(a.distance_to(b)/paso_piedras))
  for j in cantidad:
   var centro:=a.lerp(b,j/float(cantidad))
   if centro.x>47:continue
   for lado: float in [-1,1]:
    var p:=centro+perpendicular*(borde_sendero+.06*sin(j*.75)) *lado
    var alto:=terreno.altura_en(p.x,p.y)
    if alto<.6 or T.distancia_a_camino(p)<1.9:continue
    if absf(terreno.altura_en(p.x+.4,p.y)-alto)+absf(terreno.altura_en(p.x,p.y+.4)-alto)>.23:continue
    var eje:=Vector3(direccion.x,0,direccion.y)
    var arriba:=Vector3(-(terreno.altura_en(p.x+.35,p.y)-terreno.altura_en(p.x-.35,p.y))/.7,1,-(terreno.altura_en(p.x,p.y+.35)-terreno.altura_en(p.x,p.y-.35))/.7).normalized()
    var lateral:=eje.cross(arriba).normalized();var base:=Basis(arriba.cross(lateral),arriba,lateral)
    var punto:=Vector3(p.x,alto-caja.position.y*escalado.y-.025,p.y)-base*(caja.get_center()*Vector3(escalado.x,0,escalado.z))
    _agrupar("piedras",datos,Transform3D(base*Basis.from_scale(escalado),punto));cantidad_piedras+=1
func _pasto() -> void:
 var azar:=RandomNumberGenerator.new();azar.seed=271227
 var recursos: Array[Dictionary]=[_recurso(PASTOS[0]),_recurso(PASTOS[1])]
 for z in range(-5,70,7):
  for x in range(-45,100,7):
   var p:=Vector2(x+azar.randf_range(-1,1),z+azar.randf_range(-1,1))
   if p.x>47 and p.y<53:continue
   var alto:=terreno.altura_en(p.x,p.y)
   if alto<.5 or alto>3.8 or T.distancia_a_camino(p)<4.2 or p.distance_to(T.COFRE_BAJIOS)<4:continue
   if absf(terreno.altura_en(p.x+.8,p.y)-alto)+absf(terreno.altura_en(p.x,p.y+.8)-alto)>.35:continue
   var indice:=azar.randi_range(0,1);var datos:=recursos[indice];var caja: AABB=datos.caja
   var escala:=azar.randf_range(.5,.68)
   var base:=Basis(Vector3.UP,azar.randf_range(0,TAU)).scaled(Vector3.ONE*escala)
   var posicion:=Vector3(p.x,alto-caja.position.y*escala-.035,p.y)-base*(caja.get_center()*Vector3(1,0,1))
   _agrupar("pasto"+str(indice),datos,Transform3D(base,posicion));cantidad_pasto+=1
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
func _despejar_dunas() -> void:
 for lote: MultiMeshInstance3D in mundo.get_node("Pasto").get_children():
  if not lote.has_meta("posiciones_originales"):continue
  var cerca:=false
  for duna in dunas_ubicadas:
   if Vector2(lote.position.x-duna.position.x,lote.position.z-duna.position.z).length()<25:cerca=true;break
  if not cerca:continue
  var matrices: Array=lote.get_meta("posiciones_originales")
  for i in matrices.size():
   var matriz: Transform3D=matrices[i]
   if _sobre_duna(lote.to_global(matriz.origin)):lote.multimesh.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ZERO),matriz.origin))
func _terminar_lotes() -> void:
 for clave: String in lotes:
  var datos: Dictionary=lotes[clave];var matrices: Array=datos.matrices
  if str(datos.id).begins_with("pasto"):
   var conservadas: Array=[]
   for matriz: Transform3D in matrices:
    if not _sobre_duna(matriz.origin+datos.centro):conservadas.append(matriz)
   matrices=conservadas
  if matrices.is_empty():continue
  var multi:=MultiMesh.new();multi.transform_format=MultiMesh.TRANSFORM_3D;multi.mesh=datos.datos.malla;multi.instance_count=matrices.size()
  for i in matrices.size():multi.set_instance_transform(i,matrices[i])
  var visual:=MultiMeshInstance3D.new();visual.name=datos.id;visual.multimesh=multi;visual.position=datos.centro
  visual.visibility_range_end=alcance_pasto if str(datos.id).begins_with("pasto") else 65.0
  visual.visibility_range_end_margin=4;visual.visibility_range_fade_mode=GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
  visual.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(visual)
