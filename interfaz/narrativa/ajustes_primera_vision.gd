extends Resource
## Espera al abrir esta pantalla antes de iniciar la aparición de la primera viñeta.
@export_range(0,8,.1) var silencio_inicial := 1.0
## Evita saltar dos intervenciones con una pulsación repetida.
@export_range(0,5,.1) var pausa_de_lectura := 1.8
## Cierre pausado de la cueva tras la invitación.
@export_range(.1,15,.1) var fundido_final := 8.0
## Fundido breve entre las dos páginas del sueño; cada panel sigue requiriendo interacción.
@export_range(.1,2,.05) var cambio_de_pagina := .8
