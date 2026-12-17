extends Resource
## Separa solares sin agrandar edificios ni sumar viviendas.
@export var centro := Vector2(-6,-142)
## Una huella de casa adicional repartida entre calles y plazas.
@export var separacion := Vector2(1.16,1.12)

## Solares en coordenadas nativas: se mantiene el número y tamaño de las casas.
@export var solares := {Vector2(-14,-132):Vector2(-30,-124),Vector2(6,-132.5):Vector2(11,-127),Vector2(-16,-151):Vector2(-3,-155),Vector2(-5.5,-152):Vector2(8,-154),Vector2(5,-151):Vector2(-1,-124)}
## Cada puerta mira a su calle; las casas conservan su tamaño original.
@export var giros := {Vector2(5,-151):deg_to_rad(171)}
## Vecinos repartidos entre llegada, plaza de oficios y embarcadero.
@export var actores := {"HabitanteDeAlbor":Vector2(-23,-139),"Barquero":Vector2(10,-145),"Pescadora":Vector2(11,-136),"InstructorAlbor":Vector2(1,-134),"MercaderAlbor":Vector2(-1,-144),"DescansoAlbor":Vector2(-18,-128),"IntrigaAlbor/HabitanteDesconfiado":Vector2(-6,-137),"IntrigaAlbor/TablonAlbor":Vector2(-11,-140)}
## Puesto y postes existentes acompañan a los servicios, sin añadir obstáculos a la plaza.
@export var utileria := {Vector2(0,-137):Vector2(-1,-147),Vector2(-21.5,-137):Vector2(-30,-138),Vector2(-18,-144.5):Vector2(-28,-141),Vector2(8,-145.5):Vector2(11,-145.5),Vector2(7,-137.5):Vector2(13,-133)}
## Centro cívico al noroeste; comparte posición con sus NPC, muros y cubierta.
@export var patio := Vector2(-23,-154)
## Elevación del pavimento cívico, con rampa al portón, sin cambiar el relieve general.
@export var elevacion_civica := .30
## Plaza y senderos nativos que también se dibujan en el minimapa y en el suelo.
@export var plaza := Vector2(-8,-140)
@export var calles: Array[PackedVector2Array] = [PackedVector2Array([Vector2(-34,-135),Vector2(-29,-140),Vector2(-8,-140),Vector2(9,-142)]),PackedVector2Array([Vector2(-11,-140),Vector2(-11,-158)]),PackedVector2Array([Vector2(-11,-154),Vector2(-16,-154)]),PackedVector2Array([Vector2(-18,-140),Vector2(-18,-134)]),PackedVector2Array([Vector2(-8,-140),Vector2(1,-136)])]

func distribuir(p: Vector3) -> Vector3:
	var q := centro+(Vector2(p.x,p.z)-centro)*separacion
	return Vector3(q.x,p.y,q.y)

func invertir(p: Vector3) -> Vector3:
	var q := centro+(Vector2(p.x,p.z)-centro)/separacion
	return Vector3(q.x,p.y,q.y)

func altura_civica(terreno: Node3D,medio: Vector2) -> float:
	var alto:=-INF
	for x: float in [-medio.x,medio.x]:
		for z: float in [-medio.y,medio.y]:alto=maxf(alto,terreno.altura_en(patio.x+x,patio.y+z))
	return alto+elevacion_civica
