class_name Consumible
extends Resource
## Identificador estable para inventario y guardado.
@export var id := ""
## Nombre mostrado; no determina el efecto.
@export var nombre := "Consumible de curación"
## Explicación visible al seleccionarlo en el inventario.
@export_multiline var descripcion := ""
## PV que recupera durante la exploración; cifra provisional editable.
@export_range(1, 999) var curacion := 6
