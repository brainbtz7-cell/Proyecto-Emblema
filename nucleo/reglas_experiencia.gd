class_name ReglasExperiencia
extends Resource
## Porcentajes de la sección 9.9 del Maestro v66; editables para validar el ritmo.
@export var encargo_vigente := 6.0
## Encargos de una zona cuyo nivel objetivo ya se alcanzó.
@export var encargo_atrasado := 1.0
## Máximo por rival del mismo nivel o superior.
@export var combate := 1.0
## Se aplica una vez por cada nivel de ventaja del protagonista.
@export var reduccion_por_nivel := 0.1
## Reapariciones y fauna repetible fuera de un encargo activo.
@export var repeticion := 0.1
## Multiplicador final de la Fauna Anómala.
@export var anomalo := 2.0
## Nivel máximo de la campaña base.
@export var nivel_maximo := 10
