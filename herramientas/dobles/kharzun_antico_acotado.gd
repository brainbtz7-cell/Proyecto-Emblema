extends "res://mundo/kharzun/kharzun.gd"
func _ready() -> void:
	set_process(false)
	ajustes_antico=ajustes_antico.duplicate(true)
	var figura:=Node3D.new();var modelo:=PackedScene.new();modelo.pack(figura);figura.free();ajustes_antico.modelo=modelo
	var actor:=Node3D.new();actor.name="Jugador";add_child(actor)
	estado=load("res://mundo/kharzun/estado_bloque.gd").new();estado.name="ProgresoDelOrigen";estado.ajustes_antico=ajustes_antico;add_child(estado)
	_crear_encuentro_antico()
