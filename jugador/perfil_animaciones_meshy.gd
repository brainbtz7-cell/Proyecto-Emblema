class_name PerfilAnimacionesMeshy
extends Resource
## Selección y ritmo visual del paquete del creador; no modifica estadísticas ni turnos.
@export var reposo: StringName = &"Reposo_neutro"
## El paquete no trae un reposo neutral: se usa su reposo de rig con ambos pies apoyados y respiración leve.
@export var periodo_respiracion := 3.6
@export var amplitud_respiracion := .008
@export var caminar: StringName = &"Walking"
@export var correr: StringName = &"Running"
@export var muerte: StringName = &"Dead"
## Velocidades de referencia para acompasar los pasos al controlador existente.
@export var velocidad_de_marcha := 5.5
@export var velocidad_de_carrera := 7.81
## Velocidad mínima para abandonar el reposo y duración de la mezcla entre clips.
@export var umbral_de_marcha := .12
@export var mezcla := .16
## Clips de corte; la lanza y el tridente conservan su estocada procedural.
@export var corte_hacha: StringName = &"Attack"
@export var corte_mandoble: StringName = &"Charged_Slash"
## Duración total de presentación y fracción del clip donde se presenta el impacto.
@export var duracion_corte := 1.25
@export_range(.1,.9,.01) var contacto_hacha := .43
@export_range(.1,.9,.01) var contacto_mandoble := .38
## Distancia entre las palmas sobre el mango al acompañar un corte del paquete.
@export var separacion_manos_corte := .22
## Recuperación del cuerpo al volver de un ataque, independiente del daño.
@export var regreso := .28
## Movimiento discreto de la cadena añadida a la cola del modelo.
@export var amplitud_cola := .035
