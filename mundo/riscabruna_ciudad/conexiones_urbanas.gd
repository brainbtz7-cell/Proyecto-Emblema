extends RefCounted
## Pasaje con recodo compartido por la muestra y la aventura.
const PIEZAS := preload("res://mundo/edificios/interior_de_taberna.gd")
const TALLER := preload("res://mundo/mallas_de_entorno.gd")

static func tunel(padre: Node3D,p: Vector3,invertido: bool) -> void:
	var root := Node3D.new()
	root.name = "PasajeCubiertoConRecodo"
	root.position = p
	padre.add_child(root)
	var m := PIEZAS.materiales(Color("aea58e"),Color("9e6c50"))
	var t := TALLER.new()
	var s := -1.0 if invertido else 1.0
	for dato in [
		[Vector3(-s*3,2.25,3),Vector3(.6,4.5,14)],
		[Vector3(s*3,2.25,6),Vector3(.6,4.5,7)],
		[Vector3(0,2.25,10),Vector3(6.6,4.5,.6)],
		[Vector3(0,4.65,3),Vector3(6.8,.35,14)],
	]:
		t.bloque(dato[0],dato[1],m.piedra)
		PIEZAS.colision(root,"MuroDelPaso",dato[0],dato[1])
	t.bloque(Vector3(0,-.04,3),Vector3(6.3,.08,14),m.crema)
	t.terminar(root,"PiedraDelPasaje")
