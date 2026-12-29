@tool
extends Node3D
## Escena recolocable; conserva una sola colisión convexa pequeña por roca sólida.
@export_range(0,1,1) var variante:=0
@export var tamano:=Vector3(2.8,2.0,2.8)
@export var solida:=true
## Permite que una misma roca sirva de talud visible a distancia.
@export_range(0, 140, 1) var alcance_visual := 0.0
@export_range(0,.3,.01) var hundimiento:=.07
static var _perfil: Resource
func _ready() -> void:
	if _perfil == null:
		preload("res://mundo/costa/perfil_rocas_recibidas.gd").registrar_texturas()
		_perfil = load("res://mundo/costa/rocas_recibidas.tres")
	var perfil := _perfil
	var caja: AABB=perfil.cajas[variante]
	var factor:=tamano/caja.size
	var visual:=perfil.modelos[variante].instantiate() as Node3D
	visual.name="VisualCostero"
	visual.scale=factor
	visual.position=Vector3(-caja.get_center().x*factor.x,-caja.position.y*factor.y-hundimiento,-caja.get_center().z*factor.z)
	for pieza: MeshInstance3D in visual.find_children("*", "MeshInstance3D", true, false):
		pieza.visibility_range_end = alcance_visual if alcance_visual > 0 else (44.0 if solida else 32.0)
		pieza.visibility_range_end_margin = 5.0
		pieza.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	add_child(visual)
	add_to_group("rocas_costeras_recibidas")
	if not solida:return
	var cuerpo:=StaticBody3D.new();cuerpo.name="CuerpoDeLaRoca"
	var colision:=CollisionShape3D.new();var forma:=ConvexPolygonShape3D.new()
	var puntos:=PackedVector3Array()
	for punto in perfil.formas[variante].points:puntos.append(punto*factor+visual.position)
	forma.points=puntos;colision.shape=forma;cuerpo.add_child(colision);add_child(cuerpo)
