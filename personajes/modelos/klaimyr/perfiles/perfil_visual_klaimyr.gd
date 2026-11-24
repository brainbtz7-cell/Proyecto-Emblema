class_name PerfilVisualKlaimyr
extends Resource
## Proporciones de modelado revisables; no definen altura canónica ni estadísticas.
@export_group("Identidad visual")
## Alternativo usa membranas; principal conserva coral/placas de la referencia 1.
@export_enum("Principal", "Alternativo") var diseno := 0
## Proporciones de la referencia femenina.
@export var femenina := false
@export_group("Proporciones")
## Longitud del torso, desde la unión caudal hasta el cuello.
@export var largo_torso := 1.3
## Semianchos de hombros, pecho, cintura y unión caudal.
@export var hombros := .48
@export var pecho := .43
@export var cintura := .28
@export var union_caudal := .34
## Escala anatómica de la cabeza, independiente del torso.
@export var cabeza := Vector3(.34,.44,.33)
## Grosor de los brazos y longitud proporcional al torso.
@export var brazo := .14
@export var largo_brazo := 1.0
## Longitud del arco posterior y grosor de la cola única.
@export var largo_cola := 1.5
@export var grosor_cola := .33
## Envergadura y altura de los abanicos o ramificaciones de la referencia.
@export var ornamento := Vector2(.45,.5)
@export_group("Paleta mineral")
## Colores revisables, compartidos por piel y placas integradas.
@export var roca := Color("777b73")
@export var placa := Color("929082")
@export var hendidura := Color("505952")
@export var membrana := Color("997651")
