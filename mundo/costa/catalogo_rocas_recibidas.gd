extends RefCounted
const FIGURA=preload("res://mundo/costa/roca_costera_recibida.gd")
static func crear(tamano: Vector3,variante: int,solida:=true) -> Node3D:
	var roca:=Node3D.new();roca.set_script(FIGURA)
	roca.name="RocaCosteraRecibida";roca.set("tamano",tamano);roca.set("variante",variante);roca.set("solida",solida)
	return roca
