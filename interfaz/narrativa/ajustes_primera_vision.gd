extends Resource
## Silencio después del negro del menú, antes de revelar la visión.
@export_range(0,8,.1) var silencio_inicial := 2.5
## Aparición pausada del entorno aprobado, sin elevar su exposición.
@export_range(.1,20,.1) var revelacion := 10.0
## Evita saltar dos intervenciones con una pulsación repetida.
@export_range(0,5,.1) var pausa_de_lectura := 1.8
## Cierre pausado de la cueva tras la invitación.
@export_range(.1,15,.1) var fundido_final := 8.0
## Guion de esta primera visión; el mensaje «no temer» pertenece a la segunda.
@export var primer_llamado: Array[String]=["Escucha.","¿Quién está ahí?","Te he llamado."]
@export var interlocutores: Array[String]=["La Voz","Vos","La Voz"]
@export var invitacion := "Hay algo que debes ver."
@export var respuesta_nombre := "Me llamo %s."
