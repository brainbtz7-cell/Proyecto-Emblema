extends SceneTree
## Lee el archivo personal, pero solo restaura sus encargos en memoria y escribe un informe aparte.
func _initialize() -> void:call_deferred("correr")

func correr() -> void:
	var guardado: Node = root.get_node("Guardado")
	guardado.automatico = false
	var gestor: Node = root.get_node("Encargos")
	var archivo := FileAccess.open("user://partida.json",FileAccess.READ)
	var partida: Dictionary = {}
	if archivo:
		var lectura: Variant = JSON.parse_string(archivo.get_as_text())
		if lectura is Dictionary:partida = lectura
		archivo.close()
	var sistemas: Dictionary = partida.get("sistemas",{})
	gestor.desde_diccionario(sistemas.get("encargos",{}))
	var estados := ["Disponible","Activa","Cumplida, falta entregar","Entregada"]
	var filas: Array[Dictionary] = []
	var catalogo: Dictionary[String,Resource] = {}
	for nombre: String in DirAccess.get_files_at("res://encargos"):
		if not nombre.ends_with(".tres"):continue
		var encargo: Resource = load("res://encargos/"+nombre)
		catalogo[String(encargo.id)] = encargo
	var ids := catalogo.keys()
	ids.sort()
	for id: String in ids:
		var encargo: Resource = catalogo[id]
		var estado: int = gestor.estado_de(encargo)
		var requeridos: Array[String] = []
		for requisito: StringName in encargo.requisitos:requeridos.append(String(requisito))
		if encargo.cadena_previa:
			for requisito: StringName in encargo.cadena_previa.encargos:
				if not String(requisito) in requeridos:requeridos.append(String(requisito))
		var pendientes: Array[String] = []
		for requisito: String in requeridos:
			if not catalogo.has(requisito):
				push_error("Requisito desconocido: "+requisito)
				quit(1)
				return
			if gestor.estado_de(catalogo[requisito])!=3:pendientes.append(catalogo[requisito].titulo)
		var fila := {"id":id,"titulo":encargo.titulo,"estado":"Bloqueada" if estado<0 else estados[estado],"avance":gestor.avance_de(encargo),"cantidad":encargo.cantidad,"entregar_a":encargo.entregar_a,"requisitos":requeridos,"faltan_entregas":pendientes,"historica_sin_requisitos":estado>=1 and not pendientes.is_empty()}
		filas.append(fila)
		print("MISION_AUDITADA: ",JSON.stringify(fila))
	var argumentos := OS.get_cmdline_user_args()
	var salida := argumentos[0] if not argumentos.is_empty() else "../BandidoJugable"
	DirAccess.make_dir_recursive_absolute(salida)
	var informe := FileAccess.open(salida.path_join("auditoria_misiones.json"),FileAccess.WRITE)
	informe.store_string(JSON.stringify({"partida_personal_encontrada":not partida.is_empty(),"misiones":filas},"\t"))
	informe.close()
	print("AUDITORIA_MISIONES_FINAL: ",filas.size()," misiones; partida personal solo leída")
	quit()
