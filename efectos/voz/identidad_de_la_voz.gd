extends Resource
## Matiz marfil del núcleo de la presencia; no representa una figura o un símbolo.
@export var color_nucleo := Color("fff0d4")
## Reflejo frío sobre el entorno submarino.
@export var color_reflejo := Color("a9d9ff")
## Resonancia original sin palabras, reutilizable en futuros encuentros aprobados.
@export var resonancia: AudioStream=preload("res://sonido/voz/resonancia_presencia.wav")
## Volumen discreto, independiente del volumen del sistema.
@export_range(-60,-18,1) var volumen_db := -34.0
