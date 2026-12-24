extends Node3D
## Doble sin mallas: comprueba recepción de datos y posición predeterminada del destino.
var campos: Dictionary={"nivel":1,"pv":18,"progreso":{"nivel":1,"porcentaje":0.0},"armaduras":{"equipadas":{"torso":"inicial"}},"consumibles":{"pocion_curacion":2},"llaves":["llave_prueba"],"monedero":{"cantidad":17}}
var recibidos: Dictionary={}
func _ready() -> void:add_to_group("persistentes")
func a_diccionario() -> Dictionary:
	var datos:=campos.duplicate(true);datos["posicion"]=[position.x,position.y,position.z];return datos
func desde_diccionario(datos: Dictionary) -> void:
	recibidos=datos.duplicate(true);campos=datos.duplicate(true)
	if datos.has("posicion"):position=Vector3(datos.posicion[0],datos.posicion[1],datos.posicion[2])
