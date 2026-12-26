extends Resource
## Activación reversible de los cinco módulos recibidos, compartida por ciudad y cueva.
@export var habilitados := true
## Posiciones y tamaños de montaje, sin modificar las misiones o los puntos de viaje.
@export_file("*.json") var distribucion := "res://mundo/kharzun/modulos/distribucion.json"
## Identidad de cada modelo, fuente y presupuesto medido; los originales permanecen fuera del juego.
@export_file("*.json") var catalogo := "res://mundo/kharzun/modulos/catalogo.json"
