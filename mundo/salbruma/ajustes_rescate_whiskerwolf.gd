extends Resource
## Evento único de llegada; estos puntos y la ficha son provisionales y editables.
@export var posicion_enemigo:=Vector2(-25,27)
@export var posicion_companero:=Vector2(-21,25)
@export var distancia_presentacion:=30.0
## Radio de inicio automático al caminar sobre la zona del encuentro.
@export var distancia_rescate := 6.5
@export var ficha: Resource=preload("res://nucleo/combate/desgarracarnes_prueba.tres")
