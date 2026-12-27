extends "res://mundo/kharzun/kharzun.gd"
func _ready() -> void:
	set_process(false)
	ajustes_antico=ajustes_antico.duplicate(true)
	var figura:=Node3D.new();var modelo:=PackedScene.new();modelo.pack(figura);figura.free();ajustes_antico.modelo=modelo
	var actor:=Node3D.new();actor.name="Jugador";add_child(actor)
	# La confirmación actual consulta progreso. Se conserva el jugador sin entrar al árbol:
	# no ejecuta _ready, no crea figura, cámara, animaciones ni compañero.
	jugador=Jugador.new()
	estado=load("res://mundo/kharzun/estado_bloque.gd").new();estado.name="ProgresoDelOrigen";estado.ajustes_antico=ajustes_antico;add_child(estado)
	_crear_encuentro_antico()
	if is_instance_valid(continuacion):continuacion.colocar_veterano()

func _exit_tree() -> void:
	super._exit_tree()
	if is_instance_valid(jugador):jugador.free()
