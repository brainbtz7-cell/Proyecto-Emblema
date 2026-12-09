extends Resource
## Separa solares sin agrandar edificios ni sumar viviendas.
@export var centro := Vector2(-6,-142)
## Una huella de casa adicional repartida entre calles y plazas.
@export var separacion := Vector2(1.16,1.12)

## Solares en coordenadas nativas: se mantiene el número y tamaño de las casas.
@export var solares := {Vector2(-14,-132):Vector2(-22,-130),Vector2(6,-132.5):Vector2(8,-130),Vector2(-16,-151):Vector2(-16.5,-154),Vector2(-5.5,-152):Vector2(-4.5,-153.5),Vector2(5,-151):Vector2(8,-153)}
## Vecinos repartidos entre llegada, plaza de oficios y embarcadero.
@export var actores := {"HabitanteDeAlbor":Vector2(-23,-137),"Barquero":Vector2(10,-144),"Pescadora":Vector2(11,-136),"InstructorAlbor":Vector2(-15,-143),"MercaderAlbor":Vector2(0,-137.5),"DescansoAlbor":Vector2(-7,-130),"IntrigaAlbor/HabitanteDesconfiado":Vector2(-10,-147),"IntrigaAlbor/TablonAlbor":Vector2(-3,-142)}

func distribuir(p: Vector3) -> Vector3:
	var q := centro+(Vector2(p.x,p.z)-centro)*separacion
	return Vector3(q.x,p.y,q.y)

func invertir(p: Vector3) -> Vector3:
	var q := centro+(Vector2(p.x,p.z)-centro)/separacion
	return Vector3(q.x,p.y,q.y)
