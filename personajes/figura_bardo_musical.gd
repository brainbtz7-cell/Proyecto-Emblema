extends "res://personajes/figura_bardo.gd"
## El encuentro del bosque usa el mismo modelo, con el clip sentado y su montaje propio.
func _ready() -> void:
	interpretacion_sentado=true
	caminar_al_moverse=false
	ajustar_relieve=false
	super()
