extends "res://herramientas/dobles/kharzun_antico_acotado.gd"
func _ready() -> void:
	super._ready();scene_file_path="res://mundo/kharzun/kharzun.tscn"
	var actor:=get_node("Jugador");actor.set_script(preload("res://herramientas/dobles/actor_del_traslado.gd"));actor.add_to_group("persistentes");actor.position=Vector3(33,0,-9)
	actor.campos["equipo_guerrero"]=CatalogoDeClases.crear("Explorador","domador").a_diccionario()
	for accion: String in ["encargo_forja","duelo_0","duelo_1","forjar","coliseo","segunda_vision","marca_reconocida","encargo_antico"]:estado.aplicar(accion)
	estado.cambiado.emit()
	salida_de_prueba=load("res://mundo/kharzun/salida_de_prueba.gd").new();salida_de_prueba.ciudad=self;add_child(salida_de_prueba)
