extends "res://mundo/salbruma/intriga_de_albor.gd"
## Solo reemplaza el alojamiento de los nodos; usa la creación y el evento reales.
var fixture: Node3D
func _rival(nombre: String,sitio: Vector2,encargo: Encargo,clave: StringName,vida: int,dano: int,visual: PackedScene=null) -> CriaturaDePrueba:
	var rival:=super._rival(nombre,sitio,encargo,clave,vida,dano,visual)
	remove_child(rival);fixture.add_child(rival);rival.set_physics_process(false)
	return rival
func _actualizar() -> void:_actualizar_rivales()
