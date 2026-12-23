@tool
extends Node3D
## Escena recolocable; conserva una sola colisión convexa pequeña por roca sólida.
@export_range(0,1,1) var variante:=0
@export var tamano:=Vector3(2.8,2.0,2.8)
@export var solida:=true
@export_range(0,.3,.01) var hundimiento:=.07
func _ready() -> void:
	preload("res://mundo/costa/perfil_rocas_recibidas.gd").registrar_texturas()
	var perfil: Resource=load("res://mundo/costa/rocas_recibidas.tres")
	var caja: AABB=perfil.cajas[variante]
	var factor:=tamano/caja.size
	var visual:=perfil.modelos[variante].instantiate() as Node3D
	visual.name="VisualCostero"
	visual.scale=factor
	visual.position=Vector3(-caja.get_center().x*factor.x,-caja.position.y*factor.y-hundimiento,-caja.get_center().z*factor.z)
	add_child(visual)
	add_to_group("rocas_costeras_recibidas")
	if not solida:return
	var cuerpo:=StaticBody3D.new();cuerpo.name="CuerpoDeLaRoca"
	var colision:=CollisionShape3D.new();var forma:=ConvexPolygonShape3D.new()
	var puntos:=PackedVector3Array()
	for punto in perfil.formas[variante].points:puntos.append(punto*factor+visual.position)
	forma.points=puntos;colision.shape=forma;cuerpo.add_child(colision);add_child(cuerpo)
