extends Node3D
func _ready() -> void:
	scene_file_path="res://mundo/salbruma/salbruma.tscn"
	var actor:=Node3D.new();actor.set_script(preload("res://herramientas/dobles/actor_del_traslado.gd"));actor.name="Jugador";actor.position=Vector3(-35,.05,33);add_child(actor)
