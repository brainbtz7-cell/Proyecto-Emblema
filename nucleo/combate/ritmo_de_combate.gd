class_name RitmoDeCombate
extends Resource
## Calibración provisional común a todas las clases contra enemigos ordinarios.
## Mismo nivel: objetivo práctico de hasta cinco turnos.
@export_range(0.0,.95,.01) var acierto_mismo_nivel := .80
## Nivel inferior: objetivo práctico de uno a tres turnos.
@export_range(0.0,.95,.01) var acierto_nivel_inferior := .90
## Multiplicador de daño saliente contra un rival ordinario del mismo nivel.
@export var dano_mismo_nivel := 1.25
## Multiplicador de daño saliente contra un rival ordinario de menor nivel; no se acumula por cada nivel.
@export var dano_nivel_inferior := 2.0

func acierto(nivel: int, nivel_rival: int, jefe: bool) -> float:
	if jefe or nivel<nivel_rival:return 0
	return acierto_nivel_inferior if nivel>nivel_rival else acierto_mismo_nivel

func factor_dano(nivel: int, nivel_rival: int, jefe: bool) -> float:
	if jefe or nivel<nivel_rival:return 1
	return dano_nivel_inferior if nivel>nivel_rival else dano_mismo_nivel
