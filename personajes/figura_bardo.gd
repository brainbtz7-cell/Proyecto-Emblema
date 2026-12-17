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

## Corrección pequeña del transporte: acerca la caja a la espalda sin modificar los clips musicales.
@export var ajuste_de_transporte := Vector3(.12,0,-.14)
func _process(delta: float) -> void:
	super._process(delta)
	if enlace_instrumento==null or enlace_instrumento.get_child_count()==0:return
	var modelo:=enlace_instrumento.get_child(0) as Node3D
	modelo.position=Vector3.ZERO
	if not interpretacion_musical and not interpretacion_sentado:
		modelo.position=enlace_instrumento.global_basis.inverse()*global_basis.orthonormalized()*ajuste_de_transporte
