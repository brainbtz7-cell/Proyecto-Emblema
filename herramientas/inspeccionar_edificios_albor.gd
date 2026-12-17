extends SceneTree
func _initialize() -> void:correr.call_deferred()
func correr() -> void:
	root.get_node("Guardado").automatico=false;Sonido.silencio=true
	for ruta: String in ["albor","interior_habitable","apertura_de_puerta","limite_del_sendero","salida_a_praderas","perfil_del_suelo"]:
		var guion: GDScript=load("res://mundo/albor/"+ruta+".gd")
		if not guion.can_instantiate():quit(1);return
	for id: String in ["vivienda_pescadores","fachada_civica"]:
		var modelo: Node3D=load("res://mundo/albor/modelos/catalogo_meshy.gd").crear(id)
		root.add_child(modelo)
		for m: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
			print(id," ",m.name," ",m.get_aabb()," superficies=",m.mesh.get_surface_count())
		modelo.free()
	print("INSPECCION_EDIFICIOS_FINAL");quit()
