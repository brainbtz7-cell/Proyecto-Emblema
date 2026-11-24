extends SceneTree
## Comprueba el catálogo completo y guarda vistas de cada pieza real.
var fallos: Array[String] = []
var total := 0
var salida := "../CapturasCatalogoKlaimyr"
func _initialize() -> void:
	call_deferred("_correr")
func comprobar(valor: bool, descripcion: String) -> void:
	total += 1
	print("CATALOGO: ",descripcion," = ",valor)
	if not valor: fallos.append(descripcion)
func foto(visor: Node3D, nombre: String) -> void:
	if DisplayServer.get_name() == "headless": return
	var capas: Array[CanvasLayer] = []
	for hijo in visor.get_children():
		if hijo is CanvasLayer:
			capas.append(hijo)
			hijo.hide()
	for i in 5: await process_frame
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
	for capa in capas: capa.show()
func _correr() -> void:
	var argumentos := OS.get_cmdline_user_args()
	if not argumentos.is_empty(): salida = argumentos[0]
	DirAccess.make_dir_recursive_absolute(salida)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1400,900)
	change_scene_to_file("res://herramientas/catalogo_klaimyr.tscn")
	await scene_changed
	for i in 10: await process_frame
	var visor: Node3D = current_scene
	comprobar(visor.catalogo.size() == 13,"doce bandidos y Portavoz")
	var medidas: Dictionary[String,Vector3] = {}
	for i in visor.catalogo.size():
		visor.seleccionar(i)
		visor.establecer_vista(0)
		visor.mostrar_equipo(true)
		visor.mostrar_arcilla(false)
		for j in 3: await process_frame
		var dato: Dictionary = visor.catalogo[i]
		var ident: String = dato.id
		var piel: MeshInstance3D = visor.figura.find_child("Cuerpo_organico",true,false)
		comprobar(piel != null,ident+" · piel importada")
		if piel == null: continue
		comprobar(visor.figura.find_children("*","CollisionObject3D",true,false).is_empty(),ident+" · sin cuerpos físicos de campaña")
		comprobar(FileAccess.file_exists(dato.nativo),ident+" · fuente Blender conservada")
		comprobar(visor._referencia.texture != null,ident+" · referencia visible disponible")
		var finitos := true
		var vertices_coloreados := 0
		for superficie in piel.mesh.get_surface_count():
			var datos := piel.mesh.surface_get_arrays(superficie)
			var vertices: PackedVector3Array = datos[Mesh.ARRAY_VERTEX]
			var colores: PackedColorArray = datos[Mesh.ARRAY_COLOR]
			vertices_coloreados += colores.size()
			for vertice in vertices: finitos = finitos and vertice.is_finite()
		comprobar(finitos,ident+" · geometría finita")
		comprobar(vertices_coloreados > 0 and (piel.get_active_material(0) as StandardMaterial3D).vertex_color_use_as_albedo,ident+" · pigmentación activa")
		var caja: AABB = piel.global_transform*piel.get_aabb()
		medidas[ident] = caja.size
		await foto(visor,"01_"+ident)
		visor.mostrar_equipo(false)
		visor.mostrar_arcilla(true)
		comprobar(visor._equipo.all(func(pieza: Node3D) -> bool: return not pieza.visible),ident+" · equipo ocultable")
		visor.establecer_vista(1)
		await foto(visor,"02_"+ident+"_arcilla")
		visor.establecer_vista(4)
		await foto(visor,"03_"+ident+"_rostro")
		visor.mostrar_arcilla(false)
		comprobar(piel.material_override == visor._originales[piel],ident+" · materiales restaurados")
	comprobar(medidas.bandido_verde_esbelto.y > medidas.bandido_robusto.y*1.15,"esbelto con proporción vertical distinta del robusto")
	var formas: Dictionary[String,bool] = {}
	for ident in medidas:
		formas[str(medidas[ident].snapped(Vector3.ONE*.05))] = true
	comprobar(formas.size() >= 7,"diversidad geométrica del catálogo")
	visor.seleccionar(12)
	comprobar(visor.nombre_modelo == "Portavoz Klaimyr","Portavoz accesible en el selector")
	visor.mostrar_equipo(true)
	visor.mostrar_arcilla(false)
	visor.establecer_vista(0)
	visor.rotar = true
	var giro: float = visor.figura.rotation.y
	for i in 5: await process_frame
	comprobar(visor.figura.rotation.y != giro,"giro después de cambiar de pieza")
	print("CATALOGO_KLAIMYR_FINAL: ",total," comprobaciones, ",fallos.size()," fallos")
	quit(0 if fallos.is_empty() else 1)
