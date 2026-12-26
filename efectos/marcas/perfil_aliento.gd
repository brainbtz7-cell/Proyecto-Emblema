extends Resource
## Aplicación de Aliento aprobada; el logo se revisará por separado.
## Centro y tamaño en el espacio de enlace, sobre la garganta libre del peto.
@export var centro := Vector2(0.0, 1.60)
@export var tamano := Vector2(0.12, 0.075)
## Separación microscópica para evitar parpadeo, conservando sus pesos de piel.
@export_range(0.0001, 0.002, 0.0001) var separacion := 0.0006
## Garganta visible del maniquí provisional, bajo la barba y encima del peto.
@export var tamano_invertido := Vector2(0.14, 0.075)
@export var posicion_invertida := Vector3(0.0, -0.065, -0.1506)
@export var pigmento_portavoz := Color("8f421a")
@export var pigmento_invertido := Color("481b16")
@export var luz := Color("ffd69a")
@export_range(0.0, 3.0, 0.1) var intensidad_salvacion := 1.6
@export var lamina: Texture2D = preload("res://efectos/marcas/lamina_aprobada.res")
