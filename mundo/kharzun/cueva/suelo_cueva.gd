extends Node3D
var contorno:=PackedVector2Array()
func altura_en(x: float,z: float) -> float:
	var p:=to_local(Vector3(x,global_position.y,z))
	return global_position.y if Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),contorno) else NAN
