extends SceneTree
## Revisa la importación del estudio y captura sus vistas sin abrir la campaña.
var fallos: Array[String] = []
var total := 0
var salida := ""
func _initialize() -> void:
	call_deferred("_correr")
func comprobar(valor: bool, descripcion: String) -> void:
	total += 1
	print("BANDIDO: ",descripcion," = ",valor)
	if not valor:
		fallos.append(descripcion)
func foto(nombre: String) -> void:
	if salida.is_empty() or DisplayServer.get_name() == "headless":
		return
	for i in 5:
		await process_frame
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
func _correr() -> void:
	var argumentos := OS.get_cmdline_user_args()
	if not argumentos.is_empty():
		salida = argumentos[0]
		DirAccess.make_dir_recursive_absolute(salida)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1400,900)
	change_scene_to_file("res://herramientas/estudio_bandido_robusto.tscn")
	await scene_changed
	for i in 10:
		await process_frame
	var visor: Node3D = current_scene
	comprobar(visor.figura != null,"GLB importado")
	comprobar(visor.figura.find_children("*","CollisionObject3D",true,false).is_empty(),"pieza visual sin cuerpos físicos nuevos")
	comprobar(visor.figura.find_children("*","Skeleton3D",true,false).is_empty(),"estudio estático, sin rig presentado como terminado")
	var piel: MeshInstance3D = visor.figura.find_child("Cuerpo_organico",true,false)
	comprobar(piel != null,"piel fusionada reconocible en importación")
	if piel == null:
		quit(1)
		return
	var finitos := true
	var izquierda := 0
	var derecha := 0
	var colores := 0
	for superficie in piel.mesh.get_surface_count():
		var datos := piel.mesh.surface_get_arrays(superficie)
		var vertices: PackedVector3Array = datos[Mesh.ARRAY_VERTEX]
		var tintes: PackedColorArray = datos[Mesh.ARRAY_COLOR]
		colores += tintes.size()
		for vertice in vertices:
			var punto: Vector3 = piel.global_transform*vertice
			finitos = finitos and punto.is_finite()
			if punto.y < .13:
				izquierda += 1 if punto.x < -.10 else 0
				derecha += 1 if punto.x > .10 else 0
	comprobar(finitos,"vértices finitos")
	comprobar(izquierda > 100 and derecha > 100,"anatomía bípeda: apoyo inferior a ambos lados")
	comprobar(colores > 0,"pigmentación de la piel conservada al exportar")
	comprobar((piel.get_active_material(0) as StandardMaterial3D).vertex_color_use_as_albedo,"material importado utiliza los colores de piel")
	comprobar(visor._equipo.size() > 0,"indumentaria separable")
	await foto("01_tres_cuartos")
	visor.establecer_vista(1)
	await foto("02_frente")
	visor.establecer_vista(2)
	await foto("03_perfil")
	visor.establecer_vista(3)
	await foto("04_espalda")
	visor.mostrar_equipo(false)
	comprobar(visor._equipo.all(func(pieza: Node3D) -> bool: return not pieza.visible),"ocultar el equipo no deja piezas visibles")
	visor.mostrar_arcilla(true)
	comprobar(piel.material_override == visor._arcilla,"arcilla sobre la piel")
	visor.establecer_vista(0)
	await foto("05_anatomia_arcilla")
	visor.establecer_vista(4)
	await foto("06_rostro_arcilla")
	visor.mostrar_arcilla(false)
	comprobar(piel.material_override == visor._originales[piel],"restauración de materiales originales")
	visor.mostrar_equipo(true)
	comprobar(visor._equipo.all(func(pieza: Node3D) -> bool: return pieza.visible),"equipo restaurado")
	visor.establecer_vista(1)
	visor.mostrar_silueta(true)
	await foto("07_silueta_frontal")
	visor.establecer_vista(2)
	await foto("08_silueta_perfil")
	visor.mostrar_silueta(false)
	visor.mostrar_pixelado(true)
	comprobar(get_root().get_node("Pixelado").alto_interno == 360,"comparación a definición del juego")
	visor.establecer_vista(0)
	await foto("09_pixelado_juego")
	visor.rotar = true
	var giro: float = visor.figura.rotation.y
	for i in 5:
		await process_frame
	comprobar(visor.figura.rotation.y != giro,"giro del estudio")
	print("BANDIDO_ROBUSTO_FINAL: ",total," comprobaciones, ",fallos.size()," fallos")
	quit(0 if fallos.is_empty() else 1)
