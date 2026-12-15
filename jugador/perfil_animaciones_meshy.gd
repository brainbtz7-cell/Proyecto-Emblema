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
## Al caminar, el equipo acompaña los brazos del clip; al detenerse vuelve a su postura.
@export var portar_equipo_relajado := true
## Tiempo para bajar o recuperar las manos, sin cambiar velocidad ni reglas de combate.
@export_range(.1,1,.01) var mezcla_de_portado := .28
## Inclinación de las armas de dos manos al llevarlas bajas, cerca del cuerpo.
@export var eje_de_portado_largo := Vector3(.28,.94,-.16)
## Orientación estable al llevar maza, vara o mango de látigo con el brazo bajo.
@export var eje_de_portado_corto := Vector3(.10,.97,-.20)
## Hojas de una mano hacia abajo al caminar, separadas del cuerpo.
@export var eje_de_portado_hoja := Vector3(.10,-.97,-.20)
## Límite anatómico visual: aproxima el equipo antes de resolver las muñecas.
@export_range(1.0,1.3,.01) var extension_de_agarres := 1.08
## Levanta ligeramente el mango pesado respecto de la mano libre del clip de marcha.
@export var elevacion_portado_largo := .20
## Separación entre manos en marcha para asta y para mango de arma pesada.
@export var separacion_portado_asta := .34
@export var separacion_portado_pesada := .22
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
