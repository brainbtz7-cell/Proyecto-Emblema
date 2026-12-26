extends "res://herramientas/dobles/kharzun_cierre_acotado.gd"
func _ready() -> void:
	super._ready();jugador.progreso.restaurar({"nivel":1,"porcentaje":0},1)
	ajustes_vida=ajustes_vida.duplicate();ajustes_vida.mostrar_equipo_en_banco=false
	_crear_vida();vida_del_distrito.automatico=false
	cueva.viaje_narrado.automatico=false
func _puesto(titulo: String,p: Vector3,accion: String) -> Node3D:
	var vacio:=Node3D.new();var modelo:=PackedScene.new();modelo.pack(vacio);vacio.free()
	var npc: Node3D=load("res://mundo/kharzun/puesto_kharzun.gd").new();npc.name=titulo.validate_node_name();npc.modelo=modelo;npc.titulo=titulo;npc.accion=accion;npc.position=p;add_child(npc);return npc
