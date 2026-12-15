extends SceneTree
## Diagnóstico breve: geometría real frente al apoyo y al centro del cuerpo animado.
func _initialize() -> void:correr.call_deferred()
func correr() -> void:
	Sonido.silencio = true
	root.get_node("Guardado").automatico = false
	root.get_node("Interfaz").establecer_en_menu_principal(true)
	var mundo := Node3D.new()
	root.add_child(mundo)
	current_scene = mundo
	var figura: FiguraPortavozMeshy = load("res://jugador/modelos/portavoz_klaimyr.tscn").instantiate()
	mundo.add_child(figura)
	figura.set_process(false)
	var arma: ArmaDelGuerrero
	for id: String in ["war_spear","trident","greatsword","war_axe","mace_shield","scepter_shield","shortsword_dagger","dual_daggers","whip","bow"]:
		if is_instance_valid(arma):arma.free()
		arma = ArmaDelGuerrero.new()
		arma.instalar(figura,id)
		arma.set_process(false)
		var minima := INF
		var cercana := INF
		var peor := ""
		for pose in ArmaDelGuerrero.Postura.size():
			arma.colocar(pose)
			figura._process(0)
			var medidas := medir(arma,figura)
			if medidas.x < minima:minima = medidas.x;peor = str(pose)
			cercana = minf(cercana,medidas.y)
		print("AUDIT ",id," poses suelo=",minima," pose=",peor," distancia_torso=",cercana)
		if id not in ["greatsword","war_axe"]:continue
		var nombre := figura.perfil.corte_hacha if id == "war_axe" else figura.perfil.corte_mandoble
		figura._clip_forzado = nombre
		figura._brazos_del_clip = true
		figura._corte_hacha_en_curso = id == "war_axe"
		figura.animador.play(nombre,0)
		minima = INF;cercana = INF
		for paso in 91:
			figura.animador.seek(figura.animador.get_animation(nombre).length*paso/90.0,true)
			figura._process(1.0/60)
			var medidas := medir(arma,figura)
			minima = minf(minima,medidas.x)
			cercana = minf(cercana,medidas.y)
		print("AUDIT ",id," clip suelo=",minima," distancia_torso=",cercana)
		figura._brazos_del_clip = false;figura._clip_forzado = &"";figura._corte_hacha_en_curso = false
	mundo.free()
	quit()
static func medir(arma: ArmaDelGuerrero,figura: FiguraPortavozMeshy) -> Vector2:
	var suelo := INF
	var cerca := INF
	var centro := figura.esqueleto.to_global(figura.esqueleto.get_bone_global_pose(figura.esqueleto.find_bone("Torax")).origin)
	for malla: MeshInstance3D in arma.find_children("*","MeshInstance3D",true,false):
		if malla.mesh == null or not malla.is_visible_in_tree():continue
		for i in 8:suelo = minf(suelo,malla.to_global(malla.get_aabb().get_endpoint(i)).y-figura.global_position.y)
		for superficie in malla.mesh.get_surface_count():
			var vertices: PackedVector3Array = malla.mesh.surface_get_arrays(superficie)[Mesh.ARRAY_VERTEX]
			for i in range(0,vertices.size(),maxi(1,vertices.size()/100)):
				cerca = minf(cerca,malla.to_global(vertices[i]).distance_to(centro))
	return Vector2(suelo,cerca)
