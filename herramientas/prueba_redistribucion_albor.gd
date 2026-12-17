extends "res://herramientas/prueba_tablones_y_accesos.gd"
## Recorrido real sin saltos, distribución y compatibilidad del recinto redistribuido.
var albor: Node3D
func sitio(p: Vector2) -> Vector3:
	var suelo: Node3D=albor.get("_terreno")
	return albor.convertir(Vector3(p.x,suelo.altura_en(p.x,p.y)+.15,p.y))
func tramo(a: Vector2,b: Vector2,nombre: String) -> void:
	await andar(sitio(a),sitio(b),nombre)
func correr() -> void:
	Sonido.silencio=true
	guardado=root.get_node("Guardado")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	guardado.ruta="user://redistribucion_albor_prueba.json"
	gestor=root.get_node("Encargos")
	interfaz=root.get_node("Interfaz")
	gestor.desde_diccionario({"encargos":registros_previos()})
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	albor=mundo.get_node("Albor")
	while not albor.preparada:await process_frame
	await cuadros(20)
	jugador.get_node("AvistamientoDeFauna").set_physics_process(false)
	var casas: Array[Node3D]=[]
	for casa: Node3D in mundo.get_node("Elementos").get_children():
		if casa.get_meta("poblado_visual","")=="Albor":casas.append(casa)
	verificar(casas.size()==5,"conserva las cinco viviendas y sus tamaños")
	verificar(albor.get_meta("pueblo_unificado") and albor.get_meta("calles_del_plano").size()==5,"ciudad única con cinco calles coherentes en mapa y suelo")
	var posada: Node3D=mundo.get_node("DescansoAlbor")
	verificar(posada.global_position.distance_to(sitio(Vector2(-18,-128)))<.3,"taberna al suroeste con su interior")
	var ayuntamiento: Node3D=albor.get_node("Ayuntamiento")
	var intriga: Node3D=mundo.get_node("IntrigaAlbor")
	verificar(intriga.patio==Vector2(-23,-154) and ayuntamiento.global_position.distance_to(sitio(intriga.patio))<1,"ayuntamiento y sus actores comparten el solar noroeste")
	verificar(ayuntamiento.has_node("PavimentoCivico") and ayuntamiento.has_node("RampaDelPorton") and ayuntamiento.techo.visible,"cubierta completa y pavimento con acceso sin salto")
	verificar(intriga._lider.global_position.y>=ayuntamiento.get_node("PavimentoCivico").global_position.y+.08,"líder apoyado sobre el pavimento")
	for vecino: Node3D in intriga._bloqueadores:
		var apoyo: float=Suelo.altura_en(vecino,vecino.global_position.x,vecino.global_position.z,[vecino.get_rid()])
		verificar(not is_nan(apoyo) and absf(apoyo-vecino.global_position.y)<.1,"aldeano del portón apoyado sobre la rampa: "+str(vecino.name))
	for nombre: String in ["HabitanteDeAlbor","InstructorAlbor","MercaderAlbor","IntrigaAlbor/HabitanteDesconfiado","IntrigaAlbor/TablonAlbor","Barquero","Pescadora"]:
		var actor: Node3D=mundo.get_node(nombre)
		var consulta:=PhysicsShapeQueryParameters3D.new()
		var esfera:=SphereShape3D.new()
		esfera.radius=.26
		consulta.shape=esfera
		consulta.transform=Transform3D(Basis.IDENTITY,actor.global_position+Vector3.UP*.8)
		consulta.collision_mask=1
		consulta.exclude=[actor.get_rid(),jugador.get_rid()]
		verificar(actor.get_world_3d().direct_space_state.intersect_shape(consulta).is_empty(),"NPC accesible fuera de casas y utilería: "+nombre)
	var vista: Node3D=mundo.get_node("VistaExteriorSinInteracciones")
	var suelo: MeshInstance3D=vista.get_node("SueloDeLaVistaExterior")
	verificar(suelo.material_override.get_shader_parameter("desfase")==Vector2.ZERO,"preview conserva calles y arena del recinto")
	verificar(vista.find_children("*","CollisionObject3D",true,false).is_empty(),"preview sin interacciones o colisiones duplicadas")
	await tramo(Vector2(-29,-140),Vector2(-15,-140),"entrada y tablón")
	await tramo(Vector2(-7,-142.5),Vector2(7,-142),"plaza hacia río")
	await tramo(Vector2(8,-142),Vector2(26,-142),"sube al muelle sin saltar")
	await tramo(Vector2(-18,-137),Vector2(-18,-129),"entra a taberna sin saltar")
	verificar(posada.contiene(jugador.global_position),"servicio de descanso conserva el interior visitable")
	await tramo(Vector2(-11,-154),Vector2(-26,-154),"portón y rampa cívica")
	verificar(ayuntamiento.contiene(jugador.global_position),"patio del líder visitable tras la investigación")
	await tramo(Vector2(-11,-145),Vector2(-11,-160),"plaza al ramal de Praderas")
	var camino: Node3D=albor.get_node("SenderoDeSalidaAPraderas")
	var desde: Vector3=camino.punto_en(-161)+Vector3.UP*.15
	var hasta: Vector3=camino.punto_en(-181)+Vector3.UP*.15
	await andar(desde,hasta,"ramal independiente hacia Riscabruna")
	verificar(camino.guardia.global_position.distance_to(albor.convertir(Vector3(-11,0,-158)))>18,"guardia separado de la última casa y del centro")
	# Revisar la ruta automática por segmentos evita esperar y contestar toda la viñeta.
	var ruta: Array=intriga.acusacion.ruta
	var salida: Node3D=albor.get_node("SalidaAlSendero")
	salida.set_physics_process(false)
	for i in range(1,ruta.size()):await tramo(ruta[i-1],ruta[i],"huida tramo %d"%i)
	salida._esperando=null
	salida.set_physics_process(true)
	var antiguos: Dictionary={"Geografia":{"revision":8},"Jugador":{"posicion":[posada.global_position.x,1.5,posada.global_position.z]},"IntrigaAlbor/AcusacionYHuida":{"fase":2,"punto":2}}
	var migrados: Dictionary=mundo.adaptar_guardado(antiguos)
	var llegada: Vector3=albor.get_node("EntradaDesdeSendero").global_position
	var valores: Array=migrados.Jugador.posicion
	verificar(Vector2(valores[0],valores[2]).distance_to(Vector2(llegada.x,llegada.z))<.1,"guardado anterior sale de solares movidos hacia la entrada segura")
	verificar(migrados.Geografia.revision==9 and migrados["IntrigaAlbor/AcusacionYHuida"].punto==5,"huida antigua retoma el último tramo de salida")
	verificar(antiguos.Geografia.revision==8 and antiguos["IntrigaAlbor/AcusacionYHuida"].punto==2,"migración no modifica el diccionario original")
	verificar(guardado.guardar(),"guardado del nuevo trazado conserva la campaña")
	if "preparar" in OS.get_cmdline_user_args():
		load("res://herramientas/preparar_geometria_de_carga.gd").new().generar(mundo)
	for archivo: String in [guardado.ruta,guardado.ruta+".bak",guardado.ruta+".tmp"]:
		if FileAccess.file_exists(archivo):DirAccess.remove_absolute(archivo)
	print("REDISTRIBUCION_ALBOR_FINAL controles=",total," fallos=",fallos)
	quit(fallos)
