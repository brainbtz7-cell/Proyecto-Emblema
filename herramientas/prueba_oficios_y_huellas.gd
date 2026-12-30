extends "res://herramientas/prueba_tablones_y_accesos.gd"
## Cubre los perfiles asignados en el mundo, la ribera de Junco y las huellas.

func figura_de(actor: Node3D) -> Node3D:
	for nodo: Node3D in actor.find_children("*","Node3D",true,false):
		if nodo.get_script()!=null and nodo.get_script().resource_path=="res://personajes/figura_habitante.gd":
			return nodo
	return null

func comprobar_oficio(actor: Node3D,oficio: StringName) -> void:
	var figura := figura_de(actor)
	verificar(figura!=null and figura.oficio==oficio,"oficio "+str(oficio)+" en "+str(actor.name))

func correr() -> void:
	guardado=root.get_node("Guardado")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	Sonido.silencio=true
	if change_scene_to_file("res://mundo/salbruma/salbruma.tscn")!=OK:
		quit(1)
		return
	await scene_changed
	await cuadros(35)
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	var junco := mundo.get_node("Junco") as Node3D
	var muelle := junco.get_node("Muelle") as Node3D
	verificar(junco.preparada and mundo.get_node("Albor").preparada,"los dos pueblos terminan de preparar")
	comprobar_oficio(mundo.get_node("Pescador"),&"pescador")
	comprobar_oficio(mundo.get_node("Pescadora"),&"redes")
	comprobar_oficio(mundo.get_node("Barquero"),&"barquero")
	comprobar_oficio(mundo.get_node("MercaderAlbor"),&"mercader")
	comprobar_oficio(mundo.get_node("InstructorAlbor"),&"instructor")
	comprobar_oficio(mundo.get_node("DescansoAlbor"),&"tabernera")
	comprobar_oficio(mundo.get_node("IntrigaAlbor/LiderAlbor"),&"lider")
	comprobar_oficio(mundo.get_node("Riscabruna/Reconstruccion/Constructor"),&"maestro_de_obras")
	var cierre := junco.get_node("CierreRocosoInterior") as Node3D
	verificar(cierre.get_child_count()>=6 and muelle.get_node("Rocas").get_child_count()==0,
		"queda el perímetro sin la hilera interior del muelle")
	var palmeras := 0
	var arbustos := 0
	for sector: Node3D in junco.etapas:
		for planta: Node3D in sector.get_node("Vegetacion").get_children():
			if planta.is_in_group("palmeras_de_playa"):
				palmeras+=1
			elif planta.global_position.x>=63.0 and planta.global_position.y>=.4:
				arbustos+=1
	verificar(arbustos==0 and palmeras>0,"franja de los secaderos libre de arbustos y con palmeras")
	var almacen := muelle.get_node("Arquitectura/AlmacenDeRedes") as Node3D
	verificar(almacen.global_position.is_equal_approx(Vector3(88,1.25,879)),
		"el almacén se acerca al límite norte")
	jugador.teletransportar(almacen.global_position)
	junco._despejar_viviendas_del_muelle(jugador)
	verificar(jugador.global_position.distance_to(almacen.global_position)>4.0,
		"una posición antigua dentro del almacén se recupera en el sendero")

	var marcas := mundo.get_node("HuellasDelPortavoz") as MultiMeshInstance3D
	jugador.teletransportar(Vector3(74,1.45,900))
	await cuadros(14)
	verificar(marcas.multimesh.visible_instance_count==0,"un traslado sin caminar no imprime huellas")
	await andar(Vector3(74,1.45,900),Vector3(82,1.45,900),"centro de la ribera")
	var lote := marcas.multimesh
	verificar(lote.visible_instance_count>=5 and lote.instance_count==96,"el recorrido imprime un lote acotado de huellas")
	var primera := lote.get_instance_custom_data(0)
	var segunda := lote.get_instance_custom_data(1)
	verificar(primera.g>.95 and segunda.g>.95 and not is_equal_approx(primera.b,segunda.b),"arena y lateral de pisadas alternado")
	var estampadas := lote.visible_instance_count
	await cuadros(24)
	verificar(lote.visible_instance_count==estampadas,"detenerse no deja nuevas huellas")
	var cantera := mundo.get_node("Riscabruna/BordesClausurados/Terreno") as Node3D
	verificar(marcas._tono_del_suelo(cantera,cantera.global_position)==0.0,"las Canteras reciben marcas de tierra")
	verificar(marcas._tono_del_suelo(null,Vector3.ZERO)<0.0,"un puente o un piso ajeno al terreno rechaza las marcas")
	print("OFICIOS_Y_HUELLAS_FINAL controles=",total," fallos=",fallos)
	quit(1 if fallos else 0)
