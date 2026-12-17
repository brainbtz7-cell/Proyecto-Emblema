extends "res://personajes/figura_humanoide_meshy.gd"
## Los momentos del encuentro siguen eligiendo su gesto; el laúd se ajusta en los clips.
@export_enum("Reposo","Conversación","Saludo") var gesto_social := 0
@export var interpretacion_musical:=false
@export var interpretacion_sentado:=false

func _elegir_clip() -> StringName:
	if interpretacion_sentado:return &"TocarSentado"
	if interpretacion_musical:return &"TocarCaminando" if _rapidez>.08 else &"TocarDePie"
	if gesto_social==2 and _rapidez<.08:return &"Saludo"
	return super._elegir_clip()
