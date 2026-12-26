extends "res://herramientas/dobles/kharzun_cueva_acotado.gd"
func _ready() -> void:
	super._ready();jugador.teletransportar(ajustes.aparicion_habitacion)
	# El mismo Puesto real, con malla vacía para probar diálogo sin cargar modelos.
	var vacio:=Node3D.new();var modelo:=PackedScene.new();modelo.pack(vacio);vacio.free()
	for i in 3:
		var npc: Node3D=load("res://mundo/kharzun/puesto_kharzun.gd").new();npc.name="Aspirante"+str(i);npc.modelo=modelo;add_child(npc);duelos.append(npc)
	_crear_encuentro_antico()
	salida_de_prueba=load("res://mundo/kharzun/salida_de_prueba.gd").new();salida_de_prueba.ciudad=self;add_child(salida_de_prueba)
	_crear_viaje(Vector3(0,-50,4.5),ajustes.salida_habitacion,"Salir de la habitación")
	ajustes_cierre=ajustes_cierre.duplicate(true);ajustes_cierre.salida_veterano=.01;_crear_continuacion();continuacion.automatico=false
	preparados=true
