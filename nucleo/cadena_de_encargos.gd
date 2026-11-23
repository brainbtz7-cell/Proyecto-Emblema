class_name CadenaDeEncargos
extends Resource
## Condición regional compartida. Todos los encargos de esta lista deben estar entregados.
@export var nombre := ""
## IDs de encargos locales; excluye las misiones doradas.
@export var encargos: Array[StringName] = []
