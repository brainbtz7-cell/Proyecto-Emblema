extends Resource
## Separa solares sin agrandar edificios ni sumar viviendas.
@export var centro := Vector2(-6,-142)
## Una huella de casa adicional repartida entre calles y plazas.
@export var separacion := Vector2(1.16,1.12)

func distribuir(p: Vector3) -> Vector3:
	var q := centro+(Vector2(p.x,p.z)-centro)*separacion
	return Vector3(q.x,p.y,q.y)

func invertir(p: Vector3) -> Vector3:
	var q := centro+(Vector2(p.x,p.z)-centro)/separacion
	return Vector3(q.x,p.y,q.y)
