extends SceneTree
## Inventario de instancias reales; distingue personajes, servicios y mallas históricas.
var mundo: Node3D
var informe: Dictionary = {}
var salida: String
var fallos := 0

func verificar(condicion: bool, texto: String) -> void:
	print("VISUALES_PUEBLOS: ",texto," = ",condicion)
	if not condicion:fallos += 1

func _initialize() -> void:
	salida = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(salida)
	call_deferred("correr")

func esperar(n := 10) -> void:
	for i in n:await physics_frame

func localidad(p: Vector3) -> String:
	if mundo.get_node("Junco").contiene(p):return "Puerto Junco"
	if mundo.get_node("Albor").contiene(p):return "Puerto Albor"
	for sector: Node3D in mundo.get_node("Riscabruna").etapas:
		if sector.contiene(p):return "Riscabruna"
	return "Ruta/Cayo"

func registrar(fase: String) -> void:
	var actores: Array[Dictionary] = []
	var candidatos := get_nodes_in_group("personajes_con_nombre")
	for id: String in ["Sicario","Profeta"]:
		var rival := mundo.get_node("IntrigaAlbor").get_node_or_null(id)
		if rival != null and not rival in candidatos:candidatos.append(rival)
	for actor: Node in candidatos:
		if not actor is Node3D or not mundo.is_ancestor_of(actor):continue
		var visuales := PackedStringArray()
		for nodo: Node in actor.find_children("*","Node3D",true,false):
			if nodo.scene_file_path.begins_with("res://personajes/modelos/") and not nodo.scene_file_path in visuales:visuales.append(nodo.scene_file_path)
		var modelo := actor.get_node_or_null("Modelo") as Node3D
		var primitivas := 0
		if modelo != null:
			for malla: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
				if malla.mesh is PrimitiveMesh and visible_en_modelo(malla,modelo):primitivas += 1
		var nombre: String = str(actor.get("nombre_de_combate")) if actor.name in ["Sicario","Profeta"] else str(actor.get("nombre"))
		var fila := {"ruta":str(mundo.get_path_to(actor)),"nombre":nombre,"pueblo":localidad(actor.global_position),"visible":actor.visible,"visuales":visuales,"esqueletos":actor.find_children("*","Skeleton3D",true,false).size(),"primitivas_en_modelo":primitivas}
		actores.append(fila)
		print("AUDITORIA_ACTOR: ",JSON.stringify(fila))
	var materiales_antiguos: Dictionary = {}
	for malla: MeshInstance3D in mundo.find_children("*","MeshInstance3D",true,false):
		if malla.mesh == null or not malla.visible:continue
		var pueblo := localidad(malla.global_position)
		if pueblo == "Ruta/Cayo":continue
		for i in malla.mesh.get_surface_count():
			var material := malla.get_active_material(i)
			if not material is ShaderMaterial or material.shader == null or material.shader.resource_path != "res://shaders/toon.gdshader":continue
			var ruta := str(mundo.get_path_to(malla))
			materiales_antiguos[pueblo+"/"+ruta] = true
	informe[fase] = {"actores":actores,"mallas_con_toon_historico":materiales_antiguos.keys()}
	if fase == "inicio":
		var habitantes := 0
		for fila: Dictionary in actores:
			if fila.pueblo == "Ruta/Cayo" or "Tablon" in fila.ruta or fila.ruta == "Bardo":continue
			habitantes += 1
			verificar(fila.esqueletos > 0 and fila.primitivas_en_modelo == 0 and not fila.visuales.is_empty(),"habitante articulado: "+fila.ruta)
		verificar(habitantes == 24,"inventario de los 24 habitantes de los tres pueblos")
		verificar(materiales_antiguos.is_empty(),"sin materiales toon históricos en los pueblos")
		for ruta: String in ["InstructorJunco","InstructorAlbor"]:
			var instructor := mundo.get_node(ruta)
			verificar(instructor.is_in_group("instructores_de_estilos") and instructor.get_node("Modelo").get_child_count() == 1,"instructor único e interactuable: "+ruta)
		for ruta: String in ["Tablon","IntrigaAlbor/TablonAlbor"]:
			var tablon := mundo.get_node(ruta)
			verificar(tablon.get_node("Modelo").get_child_count() == 1 and tablon.get_node("Modelo").get_child(0).scene_file_path.ends_with("tablon_costero.glb") and tablon.has_node("Interactuable/Forma"),"tablón actualizado con interacción: "+ruta)

func visible_en_modelo(nodo: Node3D,modelo: Node3D) -> bool:
	var actual: Node = nodo
	while actual != modelo.get_parent():
		if actual is Node3D and not actual.visible:return false
		actual = actual.get_parent()
	return true

func correr() -> void:
	Sonido.silencio = true
	root.get_node("Guardado").automatico = false
	root.get_node("Guardado").ruta = "res://.godot/auditoria_pueblos_%d.json"%OS.get_process_id()
	root.get_node("Encargos").desde_diccionario({})
	root.get_node("Interfaz").establecer_en_menu_principal(true)
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	mundo = current_scene
	await esperar(40)
	registrar("inicio")
	for fase: String in ["puerto_albor_testigo_silenciado","puerto_albor_rostro_del_engano"]:
		var elementos: Array = ["cuerpo"] if fase == "puerto_albor_testigo_silenciado" else []
		root.get_node("Encargos").desde_diccionario({"encargos":[{"id":fase,"estado":1,"avance":elementos.size(),"elementos":elementos}]})
		# Cada muestra reconstruye el mundo: no arrastra actores de un estado anterior.
		change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
		await scene_changed
		mundo = current_scene
		await esperar(40)
		var rival := "Sicario" if fase == "puerto_albor_testigo_silenciado" else "Profeta"
		verificar(mundo.get_node("IntrigaAlbor").has_node(rival),"rival de misión presente: "+rival)
		registrar(fase)
	FileAccess.open(salida.path_join("inventario_visuales.json"),FileAccess.WRITE).store_string(JSON.stringify(informe,"\t"))
	mundo.queue_free()
	await esperar(2)
	print("AUDITORIA_VISUALES_FINAL: ",informe.size()," estados registrados, ",fallos," fallos")
	quit(0 if fallos == 0 else 1)
