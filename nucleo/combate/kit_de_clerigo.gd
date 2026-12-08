class_name KitDeClerigo
extends Resource
## Progresión y equipo compartidos por las variantes; cada kit aporta sus efectos.
## Salud de nivel 1, fijada por la documentación.
@export var vida_inicial := 20
## Salud adicional por nivel.
@export var vida_por_nivel := 10
## Defensa del escudo equipado.
@export var defensa_escudo := 1
## Atributos de ensayo editables.
@export var atributos := {"fuerza":13,"agilidad":9,"arcana":7,"resonancia":8,"elocuencia":8}

func activas() -> Dictionary:return {}
func pasivas() -> Array:return []
func nombres() -> Dictionary:return {}
func insignia() -> String:return ""
func nombre_variante() -> String:return ""
func atributo_ofensivo() -> String:return "fuerza"
func arma() -> Dictionary:return {}
func habilidad(_id: String, _slot: int) -> Dictionary:return {}
func descripcion(_id: String) -> String:return ""
