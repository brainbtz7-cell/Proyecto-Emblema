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

## Centro inferior del laúd respecto al tórax, en ejes del personaje (frente -Z).
@export var origen_de_transporte := Vector3(0,-.35,.26)
## Inclinación diagonal suave sobre la espalda.
@export var giro_de_transporte := Vector3(-10,0,-18)
var _montaje_de_espalda := Transform3D.IDENTITY
var _transporte_preparado := false
func _process(delta: float) -> void:
	super._process(delta)
	if enlace_instrumento==null or enlace_instrumento.get_child_count()==0:return
	var modelo:=enlace_instrumento.get_child(0) as Node3D
	if interpretacion_musical or interpretacion_sentado:
		enlace_instrumento.bone_name="ApoyoLaud"
		modelo.transform=Transform3D(Basis(Vector3.RIGHT,PI/2),Vector3.ZERO)
		return
	var torax:=esqueleto.find_bone("Torax")
	if torax<0:return
	if not _transporte_preparado:
		var reposo:=global_transform.affine_inverse()*esqueleto.global_transform*esqueleto.get_bone_global_rest(torax)
		var destino:=Transform3D(Basis.from_euler(giro_de_transporte*PI/180.0),reposo.origin+origen_de_transporte)
		_montaje_de_espalda=reposo.affine_inverse()*destino
		_transporte_preparado=true
	# El accesorio se fija al tórax; ApoyoLaud conserva los contactos de las interpretaciones.
	enlace_instrumento.bone_name="Torax"
	modelo.transform=_montaje_de_espalda
