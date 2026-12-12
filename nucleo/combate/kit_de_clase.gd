class_name KitDeClase
extends Resource
## Contrato de progresión y equipo para clases con elecciones por hitos.
## Salud de nivel 1, fijada por la documentación.
@export var vida_inicial := 20
## Salud adicional exacta por nivel; Explorador y Mago conservan medias unidades.
@export var vida_por_nivel := 10.0
## Defensa del escudo equipado.
@export var defensa_escudo := 1
## Atributos de ensayo editables.
@export var atributos := {"fuerza":13,"agilidad":9,"arcana":7,"resonancia":8,"elocuencia":8}

func activas() -> Dictionary:return {}
func pasivas() -> Array:return []
func nombres() -> Dictionary:return {}
func insignia() -> String:return ""
func insignia_automatica() -> bool:return false
func nombre_variante() -> String:return ""
func atributo_ofensivo() -> String:return "fuerza"
func arma() -> Dictionary:return {}
func habilidad(_id: String, _slot: int) -> Dictionary:return {}
func descripcion(_id: String) -> String:return ""
