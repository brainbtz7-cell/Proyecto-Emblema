@tool
extends "res://mundo/secretos/hallazgo_oculto.gd"
## Presentación de raíces y follaje; la interacción permanece en HallazgoOculto.

func _generar_visual() -> void:
	var visual: Node3D = $Visual
	for hijo in visual.get_children():hijo.free()
	var hojas := _material("69794b")
	var sombra := _material("50633f")
	var barro := _material("78634b")
	var raiz := _material("78634d")
	var borde := _material("5d4b38")
	_cubierta = Node3D.new()
	_cubierta.name = "Arbusto"
	visual.add_child(_cubierta)
	for i in 7:
		var angulo := i*TAU/7.0
		_mata(_cubierta,Vector3(cos(angulo)*.37,.58+float(i%3)*.09,sin(angulo)*.3),Vector3(.82,.67,.76),hojas if i%2==0 else sombra)
	var contexto := Node3D.new()
	contexto.name = "MatasVecinas"
	visual.add_child(contexto)
	for p: Vector2 in [Vector2(-2.7,.8),Vector2(2.6,.7),Vector2(2,-2.8),Vector2(-3,-4.2)]:
		_mata(contexto,_apoyado(Vector3(p.x,.33,p.y)),Vector3(.95,.56,.78),sombra)
	_parche(visual,"TierraHundida",Vector2.ZERO,1.2,barro,.04,.52)
	_parche(visual,"BordeDeTierra",Vector2.ZERO,.74,borde,.095,.55)
	_hueco = _parche(visual,"Hueco",Vector2.ZERO,.58,_material("282c26"),.045)
	_hueco.visible = false
	var raices := Node3D.new()
	raices.name = "RaicesExpuestas"
	visual.add_child(raices)
	for i in 7:
		var angulo := i*TAU/7.0+.18
		for j in 2:
			var inicio := _apoyado(Vector3(cos(angulo)*(.45+j*.35),.14-j*.04,sin(angulo)*(.45+j*.35)))
			var fin := _apoyado(Vector3(cos(angulo+.18)*(.8+j*.4),.10-j*.035,sin(angulo+.18)*(.8+j*.4)))
			var forma := CylinderMesh.new()
			forma.top_radius = .035
			forma.bottom_radius = .06
			forma.height = inicio.distance_to(fin)
			forma.radial_segments = 5
			var pieza := _malla(raices,"Raiz",forma,raiz,inicio.lerp(fin,.5))
			pieza.quaternion = Quaternion(Vector3.UP,inicio.direction_to(fin))
	_crear_desvio(visual,barro)
	_crear_premio(visual,borde)
