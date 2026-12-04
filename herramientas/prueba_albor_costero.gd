extends "res://herramientas/prueba_interiores_junco.gd"
## Comprueba el alcance visual y el recorrido físico, además de la regresión narrativa existente.
const PERFIL := preload("res://mundo/perfil_visual_regional.gd")
func correr() -> void:
	Sonido.silencio = true
	var guardado := root.get_node("Guardado")
	guardado.automatico = false
	guardado.ruta = "res://.godot/qa_albor_costero_%d.json"%OS.get_process_id()
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	mundo = current_scene
	jugador = mundo.get_node("Jugador")
	interfaz = root.get_node("Interfaz")
	await fisica(40)
	verificar(mundo.get_node("Albor").preparada,"Albor preparado")
	var anterior: Environment = jugador.get_node("Camara/Brazo/Lente").environment
	var pixelado := root.get_node("Pixelado")
	var alto: int = pixelado.alto_interno
	var msaa := root.msaa_3d
	var escala := root.scaling_3d_mode
	var entregas: Array[Dictionary] = []
	for id: StringName in preload("res://encargos/cadenas/puerto_junco.tres").encargos:
		var encargo: Resource = load("res://encargos/%s.tres"%id)
		entregas.append({"id":str(id),"estado":3,"avance":encargo.cantidad})
	root.get_node("Encargos").desde_diccionario({"encargos":entregas})
	var posiciones := {"HabitanteDeAlbor":Vector2(-10,-138),"Barquero":Vector2(7,-138),"Pescadora":Vector2(3,-138.2),"InstructorAlbor":Vector2(-8,-145),"MercaderAlbor":Vector2(-2.2,-137.5),"DescansoAlbor":Vector2(-4,-131),"BoteAlCayo":Vector2(26,-135)}
	for nombre: String in posiciones:
		var p: Vector3 = mundo.get_node(nombre).global_position
		verificar(Vector2(p.x,p.z).is_equal_approx(posiciones[nombre]),nombre+": ubicación conservada")
	var casas := 0
	for nodo in mundo.get_node("Elementos").get_children():
		if nodo.get_meta("poblado_visual","")=="Albor":
			casas += 1
			verificar(nodo.get_node_or_null("GaleriaDeJunco")!=null,"casa con galería apoyada y rampa")
			var control := nodo.get_child(nodo.get_child_count()-1)
			verificar(control.get("_cubiertas").size()==2,"identifica ambas cubiertas aunque tengan sufijos de Blender")
	verificar(casas==5,"cinco viviendas conservan huella y cuerpo físico")
	verificar(mundo.get_node("Albor/SueloVisualSinColision").get_child_count()==0,"suelo decorativo sin colisión añadida")
	var terreno := mundo.get_node("Terreno") as Node3D
	var malla: MeshInstance3D = terreno.get("_malla")
	var datos := malla.mesh.surface_get_arrays(0)
	var forma: CollisionShape3D = terreno.get("_colision")
	verificar(forma.shape.get_faces()==datos[Mesh.ARRAY_VERTEX],"relieve visible nativo coincide con su colisión original")
	var corte := preload("res://mundo/albor/corte_por_camara.gd")
	var caja := AABB(Vector3.ZERO,Vector3.ONE)
	verificar(corte.cruza(caja,Vector3(.5,2,.5),Vector3(.5,-2,.5)),"cubiertas detectan una visual obstruida")
	verificar(not corte.cruza(caja,Vector3(2,2,.5),Vector3(2,-2,.5)),"cubiertas conservadas cuando la visual queda fuera")
	var intriga := mundo.get_node("IntrigaAlbor")
	for nombre in ["MuroNorte","MuroSur","MuroOeste","MuroEsteNorte","MuroEsteSur","PasoAlLider"]:
		verificar(intriga.get_node(nombre).get_node("Colision").shape is BoxShape3D,nombre+": colisión narrativa conservada")
	jugador.teletransportar(Vector3(-18,2.15,-142))
	jugador.camara.rotation.y = -PI/2
	await fisica(25)
	verificar(root.scaling_3d_scale==1.0 and root.msaa_3d==Viewport.MSAA_4X,"imagen definida local en Albor")
	verificar(absf(rad_to_deg(jugador.camara.get_node("Brazo").rotation.x)+18)<.2,"cámara exterior habitual de 18 grados")
	var rival := (preload("res://fauna/modelos/aprobados/krabchio.tscn") as PackedScene).instantiate() as Node3D
	mundo.add_child(rival)
	rival.global_position = jugador.global_position+Vector3(2,0,-1)
	# Solo presenta modelos; no concede victoria, botín ni avance de encargo.
	var arena := preload("res://interfaz/arena_de_combate.gd").new()
	root.add_child(arena)
	arena.presentar(jugador.get_node("Modelo"),rival)
	verificar(arena.stretch_shrink==1 and arena.vista.msaa_3d==Viewport.MSAA_4X,"combate comparte definición regional")
	var perfiles := arena.entorno.find_children("*","WorldEnvironment",true,false)
	var perfil_del_duelo := perfiles[0] as WorldEnvironment if not perfiles.is_empty() else null
	verificar(perfil_del_duelo!=null and not perfil_del_duelo.environment.ssao_enabled,"combate conserva el ambiente regional sin SSAO")
	arena.limpiar()
	arena.queue_free()
	rival.queue_free()
	await caminar("mover_adelante",125)
	verificar(jugador.global_position.x> -7 and jugador.is_on_floor(),"recorrido oeste–este libre y apoyado")
	var taberna := mundo.get_node("DescansoAlbor") as Node3D
	var entrada: Vector3 = taberna.punto_de_entrada()
	jugador.teletransportar(entrada)
	jugador.camara.rotation.y = taberna.global_rotation.y+PI
	await fisica(18)
	await caminar("mover_adelante",ceili((taberna.planta.y/2+4.2-.3)/jugador.velocidad*60)+3)
	verificar(taberna.contiene(jugador.global_position) and jugador.is_on_floor(),"taberna: entrada caminando sin salto")
	await fisica(45)
	verificar(absf(rad_to_deg(jugador.camara.get_node("Brazo").rotation.x)+35)<.2,"taberna: interior legible a 35 grados")
	await tecla_e()
	verificar(interfaz.dialogo.abierto,"tabernera responde con E")
	interfaz.dialogo.cerrar()
	await fisica(15)
	await caminar("mover_atras",115)
	verificar(not taberna.contiene(jugador.global_position) and jugador.camara._edificio==null,"taberna: salida y cámara restauradas")
	var junco := mundo.get_node("Junco")
	jugador.teletransportar(junco.etapas[0].to_global(Vector3(-24,1.5,8)))
	await fisica(20)
	verificar(root.scaling_3d_scale==1.0,"Albor a Junco conserva definición sin encadenar restauraciones")
	jugador.teletransportar(Vector3(-18,2.15,-142))
	await fisica(20)
	verificar(not PERFIL.perfil_en(jugador,jugador.global_position).is_empty(),"Junco a Albor selecciona el perfil correspondiente")
	jugador.teletransportar(Vector3(-30,2,20))
	await fisica(20)
	verificar(pixelado.alto_interno==alto and root.msaa_3d==msaa and root.scaling_3d_mode==escala,"fuera de los pueblos restaura resolución y suavizado originales")
	verificar(jugador.get_node("Camara/Brazo/Lente").environment==anterior,"restaura el ambiente anterior")
	verificar(not FileAccess.file_exists(guardado.ruta),"sin escritura de partida personal")
	print("ALBOR_COSTERO_FINAL: ",total," comprobaciones, fallos=",fallos)
	quit(0 if fallos==0 else 1)
