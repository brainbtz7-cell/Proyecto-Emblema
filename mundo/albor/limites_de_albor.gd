extends Resource
## Medidas compartidas: cerco, pasaje norte y disparadores de viaje.
@export var ancho_ramal:=7.0
@export var separacion_lateral:=.7
@export var grosor_lateral:=1.0
## El vano del cerco queda dentro de las paredes laterales, con solape físico.
@export var margen_union:=.1
## Incluye salto y nado; el viaje nunca se puede saltar por encima o debajo.
@export var alto_transicion:=14.0
@export var centro_vertical:=4.0
func abertura_norte(distribucion: Resource) -> Vector2:
	var mitad: float=(ancho_ramal*.5+margen_union)/distribucion.separacion.x
	return Vector2(-11-mitad,-11+mitad)
func ajustar_transicion(paso: Node3D,ancho: float) -> void:
	var zona: Area3D=paso.get("_limite")
	var disparador:=zona.get_child(0) as CollisionShape3D
	(disparador.shape as BoxShape3D).size=Vector3(ancho,alto_transicion,2.4)
	disparador.position.y=centro_vertical
	var cierre: CollisionShape3D=paso.get("_forma_cerco")
	(cierre.shape as BoxShape3D).size=Vector3(ancho,alto_transicion,.3)
	cierre.position.y=centro_vertical
func dentro_de_vista_cerrada(p: Vector2,distribucion: Resource) -> bool:
	var n: Vector3=distribucion.invertir(Vector3(p.x,0,p.y))
	return Geometry2D.is_point_in_polygon(Vector2(n.x,n.z),PackedVector2Array([Vector2(-40,-169),Vector2(21,-169),Vector2(21,-125),Vector2(0,-117),Vector2(-40,-117)]))
