extends "res://mundo/kharzun/kharzun.gd"
var usar_modelo_real := false
func _ready() -> void:
	set_process(false);scene_file_path="res://mundo/kharzun/kharzun.tscn"
	var suelo:=Node3D.new();suelo.name="Terreno";add_child(suelo)
	estado=load("res://mundo/kharzun/estado_bloque.gd").new();estado.name="ProgresoDelOrigen";add_child(estado)
	jugador=load("res://herramientas/dobles/jugador_cueva_acotado.gd").new();jugador.name="Jugador";jugador.altura_minima=-150;jugador.position=Vector3(16,-129.95,9)
	var modelo: Node3D=load("res://jugador/modelos/portavoz_klaimyr.tscn").instantiate() if usar_modelo_real else Figura.new()
	modelo.name="Modelo";jugador.add_child(modelo)
	if not usar_modelo_real:
		for ruta: String in ["Inclinacion","Inclinacion/Giro","Inclinacion/Giro/Torso","Inclinacion/Giro/Torso/Cabeza","Inclinacion/Giro/Torso/BrazoIzquierdo","Inclinacion/Giro/Torso/BrazoDerecho","Inclinacion/Giro/Falda","Inclinacion/Giro/Torso/Capa","Inclinacion/Giro/Torso/Capa/CapaMedia","Inclinacion/Giro/Torso/Capa/CapaMedia/CapaBaja","Inclinacion/Giro/Torso/Cabeza/Ojos"]:
			var n:=Node3D.new();n.name=ruta.get_file();var padre: Node=modelo.get_node(ruta.get_base_dir()) if ruta.contains("/") else modelo;padre.add_child(n)
	var camara: Node3D=load("res://herramientas/dobles/camara_cueva_acotada.gd").new();camara.name="Camara";jugador.add_child(camara)
	var brazo:=SpringArm3D.new();brazo.name="Brazo";camara.add_child(brazo);var lente:=Camera3D.new();lente.name="Lente";brazo.add_child(lente)
	var polvo:=CPUParticles3D.new();polvo.name="Polvo";polvo.emitting=false;jugador.add_child(polvo)
	add_child(jugador)
	_crear_cueva()
