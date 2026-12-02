extends Node3D
var _menu_anterior := false

func _ready() -> void:
	_menu_anterior = Interfaz._en_menu_principal
	Interfaz.establecer_en_menu_principal(true)
	$Ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	$Camara.look_at(Vector3(0,1.15,0))

func _exit_tree() -> void:
	var interfaz := get_node_or_null("/root/Interfaz")
	if interfaz!=null:interfaz.establecer_en_menu_principal(_menu_anterior)
