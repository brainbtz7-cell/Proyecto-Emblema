class_name PerfilDeAmbiente
extends Resource
## Mezcla provisional editable de los bucles disponibles, sin cambiar los efectos de acción.
## Volumen máximo de olas junto a la orilla, en decibeles.
@export_range(-60,0,1) var olas_db := -32.0
## Fondo de viento más discreto, independiente de la cercanía al agua.
@export_range(-60,0,1) var viento_db := -24.0
## Distancia al agua visible dentro de la que las olas alcanzan su máximo.
@export_range(0,10,.25) var distancia_plena := 2.0
## Más allá de esta distancia las olas dejan de sonar.
@export_range(3,60,.5) var alcance_del_agua := 18.0
## Separación entre muestras del relieve, en metros.
@export_range(.5,4,.25) var paso_de_muestreo := 2.0
## Intervalo entre consultas del agua cercana; no se consulta por cada fotograma.
@export_range(.05,1,.05) var intervalo := .25
## Rapidez de los fundidos de volumen, sin cambios bruscos al cruzar la orilla.
@export_range(1,10,.5) var rapidez_del_fundido := 4.0
## Atenuación adicional dentro de una taberna, en decibeles.
@export_range(-60,0,1) var interior_db := -24.0
