extends Area3D
## Límite del poblado usado por rescate y encuentros. Las manadas se reponen al descansar.
const CAPA_DEL_JUGADOR := 2

func _ready() -> void:
	collision_layer = 0
	collision_mask = CAPA_DEL_JUGADOR
