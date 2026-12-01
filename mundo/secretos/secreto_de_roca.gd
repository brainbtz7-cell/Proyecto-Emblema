@tool
extends "res://mundo/secretos/hallazgo_oculto.gd"
## Placas de piedra y fisura natural. La entrega y sus recibos son los del hallazgo compartido.

func _laja(padre: Node3D, nombre: String, punto: Vector3, tamano: Vector3, material: Material, giro := 0.0) -> MeshInstance3D:
	var forma := CylinderMesh.new()
	forma.radial_segments = 7
	forma.top_radius = .43
	forma.bottom_radius = .5
	forma.height = 1
	var vista := _malla(padre,nombre,forma,material,punto)
	vista.scale = tamano
	vista.rotation.y = giro
	return vista

func _generar_visual() -> void:
	var visual: Node3D = $Visual
	for hijo in visual.get_children():hijo.free()
	var piedra := _material("73796b")
	var placa := _material("8a8d7b")
	var veta := _material("b4af92")
	var barro := _material("6b6250")
	var fondo := _material("30362e")
	_parche(visual,"BarroEntrePlacas",Vector2.ZERO,1.5,barro,.025,.55)
	_laja(visual,"CuerpoDePiedra",_apoyado(Vector3(0,.29,-.35)),Vector3(1.45,.58,1.8),piedra)
	_laja(visual,"EstratoSuperior",_apoyado(Vector3(-.1,.62,-.48)),Vector3(1.16,.12,1.3),placa,.08)
	_cubierta = Node3D.new()
	_cubierta.name = "LajaApartable"
	visual.add_child(_cubierta)
	_laja(_cubierta,"PlacaFrontal",_apoyado(Vector3(0,.27,.77)),Vector3(1.2,.17,1),piedra,-.16)
	var fisura := BoxMesh.new()
	fisura.size = Vector3(.07,.016,.74)
	var linea := _malla(_cubierta,"FisuraVisible",fisura,fondo,_apoyado(Vector3(-.07,.361,.74)))
	linea.rotation.y = -.28
	var desgaste := BoxMesh.new()
	desgaste.size = Vector3(.04,.009,.55)
	var borde := _malla(_cubierta,"VetaClara",desgaste,veta,_apoyado(Vector3(-.145,.363,.72)))
	borde.rotation.y = -.28
	_hueco = _parche(visual,"RinconDescubierto",Vector2(0,.8),.43,fondo,.045)
	_hueco.visible = false
	var entorno := Node3D.new()
	entorno.name = "PlacasDeLaOrilla"
	visual.add_child(entorno)
	var posiciones: Array[Vector2] = [Vector2(-2,-.4),Vector2(2.2,-1.1),Vector2(1.9,2.8),Vector2(-3.5,1)]
	for i in posiciones.size():
		var p := posiciones[i]
		_laja(entorno,"PiedraLavada",_apoyado(Vector3(p.x,.12,p.y)),Vector3(.8+float(i%2)*.2,.24,.6),placa if i%2==0 else piedra,float(i)*.57)
	_crear_desvio(visual,barro)
	_crear_premio(visual,barro)
	_premio.position = _apoyado(Vector3(0,.07,.8))
