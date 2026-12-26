extends Resource
## Continuación canónica de esta revisión; desactivar sirve solo para comprobar el bloque anterior.
@export var habilitada := true
@export var posicion_veterano := Vector3(2.8,-50,2.0)
@export var posicion_coliseo := Vector3(64,0,18)
## Despedida breve de la habitación, sin cambiar colisiones o movimiento del jugador.
@export_range(.1,3,.1) var salida_veterano := 1.6
@export_range(0,4,.1) var espera_inicial := 1.0
@export_range(.1,3,.1) var pausa_lectura := .9
@export_range(.1,3,.1) var aparicion := .7
@export_range(.1,3,.1) var cambio_pagina := .8
@export_range(.1,4,.1) var fundido_final := 1.5
@export_file("*.json") var archivo_dialogos := "res://mundo/kharzun/cierre/dialogos.json"
@export_file("*.json") var archivo_paginas := "res://mundo/kharzun/cierre/paginas.json"
