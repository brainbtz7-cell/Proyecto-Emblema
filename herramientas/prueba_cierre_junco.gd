extends "res://herramientas/prueba_interiores_junco.gd"
## Prueba el contorno real con rayos y con el personaje caminando/saltando desde fuera.
var cierre: Node3D
func golpe_en_cierre(a: Vector3,b: Vector3) -> bool:
	var consulta := PhysicsRayQueryParameters3D.create(a,b,17)
	var excluidos: Array[RID] = [jugador.get_rid()]
	consulta.exclude = excluidos
	for i in 20:
		var golpe := jugador.get_world_3d().direct_space_state.intersect_ray(consulta)
		if golpe.is_empty():return false
		if cierre.is_ancestor_of(golpe.collider):return true
		excluidos.append(golpe.rid)
		consulta.exclude = excluidos
	return false
func verificar_tramo(nombre: String,a: Vector2,b: Vector2) -> void:
	var normal := (b-a).normalized().orthogonal()*5
	for altura in [.35,1.1,1.6]:
		var cerrado := true
		for i in 65:
			var p := a.lerp(b,float(i)/64)
			var h: float = maxf(0,mundo.get_node("Terreno").altura_en(p.x,p.y))+altura
			cerrado = cerrado and golpe_en_cierre(Vector3(p.x+normal.x,h,p.y+normal.y),Vector3(p.x-normal.x,h,p.y-normal.y))
		verificar(cerrado,"cierre continuo en "+nombre+" a "+str(altura)+" m")
func intentar(desde: Vector2,hasta: Vector2,nombre: String) -> void:
	var h: float = maxf(.05,mundo.get_node("Terreno").altura_en(desde.x,desde.y))
	jugador.teletransportar(Vector3(desde.x,h+.15,desde.y))
	jugador.camara.rotation.y = 0
	await fisica(18)
	var contacto := false
	var entro := false
	for i in 300:
		var d := (hasta-Vector2(jugador.global_position.x,jugador.global_position.z)).normalized()
		Input.action_press("mover_derecha",maxf(0,d.x))
		Input.action_press("mover_izquierda",maxf(0,-d.x))
		Input.action_press("mover_atras",maxf(0,d.y))
		Input.action_press("mover_adelante",maxf(0,-d.y))
		if i%44==0:Input.action_press("saltar")
		if i%44==24:Input.action_release("saltar")
		await physics_frame
		for j in jugador.get_slide_collision_count():
			var cuerpo := jugador.get_slide_collision(j).get_collider() as Node
			if cuerpo and cierre.is_ancestor_of(cuerpo):contacto = true
		entro = entro or Rect2(53,11.5,57,41).has_point(Vector2(jugador.global_position.x,jugador.global_position.z)) or interfaz.en_travesia
	for accion in ["mover_derecha","mover_izquierda","mover_atras","mover_adelante","saltar"]:Input.action_release(accion)
	print("CIERRE_POSICION: ",nombre," ",jugador.global_position)
	verificar(contacto and not entro,"impide caminar o saltar por "+nombre)
func correr() -> void:
	Sonido.silencio = true
	var guardado := root.get_node("Guardado")
	guardado.automatico = false
	guardado.ruta = "res://.godot/qa_cierre_junco_%d.json"%OS.get_process_id()
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await fisica(45)
	mundo = current_scene
	jugador = mundo.get_node("Jugador")
	interfaz = root.get_node("Interfaz")
	cierre = mundo.get_node("Junco/CierreRocosoExterior")
	var libres := true
	for roca: StaticBody3D in cierre.find_children("Roca_*","StaticBody3D",true,false):
		var huella: Rect2 = roca.get_meta("huella_roca")
		for arbol: Node3D in mundo.get_node("Arboleda").get_children():
			var p := Vector2(arbol.global_position.x,arbol.global_position.z)
			var distancia := ((p-huella.get_center()).abs()-huella.size*.5).max(Vector2.ZERO).length()
			libres = libres and distancia>=cierre.margen_arboles-.001
	verificar(libres,"ninguna roca invade el espacio reservado alrededor de los árboles")
	var sin_apoyo := true
	for bloqueo: StaticBody3D in cierre.find_children("BloqueoDeSalto_*","StaticBody3D",true,false):
		sin_apoyo = sin_apoyo and bloqueo.collision_layer==16 and bloqueo.is_in_group("sin_superficie_de_apoyo")
	sin_apoyo = sin_apoyo and jugador.camara.get_node("Brazo").collision_mask&16==0
	verificar(sin_apoyo,"el bloqueo invisible de salto no se usa como piso ni obstruye la cámara exterior")
	verificar(cierre.necesita_recolocar(Vector3(50,2,20)) and cierre.necesita_recolocar(Vector3(74,2,29)),"detecta un guardado sobre las rocas o dentro de la antigua vista accesible")
	verificar(not cierre.necesita_recolocar(Vector3(44,2,34)) and not cierre.necesita_recolocar(Vector3(50,2,34)) and not cierre.necesita_recolocar(Vector3(-26,1.5,908)),"conserva el camino, el paso y las posiciones dentro del pueblo")
	verificar_tramo("frente norte",Vector2(50,10),Vector2(50,30))
	verificar_tramo("frente sur",Vector2(50,38),Vector2(50,54))
	verificar_tramo("lateral norte",Vector2(51,9),Vector2(112,9))
	verificar_tramo("lateral sur",Vector2(51,55),Vector2(112,55))
	verificar_tramo("ribera",Vector2(113,10),Vector2(113,54))
	verificar(not golpe_en_cierre(Vector3(44,2.2,34),Vector3(56,2.2,34)),"la entrada punteada queda despejada")
	for prueba in [[Vector2(43,22),Vector2(57,22),"frente norte"],[Vector2(43,47),Vector2(57,47),"frente sur"],[Vector2(75,2),Vector2(75,16),"norte"],[Vector2(83,62),Vector2(83,48),"sur"],[Vector2(120,34),Vector2(106,34),"río"],[Vector2(43,2),Vector2(57,16),"esquina noroeste"],[Vector2(120,62),Vector2(106,48),"esquina sureste"]]:
		await intentar(prueba[0],prueba[1],prueba[2])
	# Un guardado histórico que ya estuviera dentro conserva una salida por el paso marcado.
	jugador.teletransportar(Vector3(74,2,29))
	await fisica(35)
	verificar(not interfaz.en_travesia and jugador.global_position.z<100,"ya no existe la entrada automática desde cualquier parte de la vista")
	var paso: Node3D = mundo.get_node("Junco").acceso
	jugador.teletransportar(paso.global_position+Vector3(-5,.15,0))
	jugador.camara.rotation.y = 0
	await fisica(12)
	Input.action_press("mover_derecha")
	for i in 140:
		await physics_frame
		if interfaz.en_travesia:break
	Input.action_release("mover_derecha")
	await fisica(125)
	verificar(jugador.global_position.distance_to(paso.destino.global_position)<1,"cruzar el único paso abre Junco con fundido y aparición habitual")
	verificar(not FileAccess.file_exists(guardado.ruta),"comprobaciones sin escribir la partida personal")
	print("CIERRE_JUNCO_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
