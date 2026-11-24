extends "res://herramientas/prueba_portavoz_klaimyr.gd"
## Revisión de geometría, caras traseras, contrato de animación y galería de cuatro variantes.
var comprobaciones := 0
var salida := ""

func revisar(valor: bool, texto: String) -> void:
	comprobaciones += 1
	comprobar(valor,texto)

func foto(nombre: String) -> void:
	if salida.is_empty() or DisplayServer.get_name() == "headless":
		return
	for i in 8:
		await process_frame
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))

func _correr() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		salida = args[0]
		DirAccess.make_dir_recursive_absolute(salida)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1400,900)
	change_scene_to_file("res://herramientas/galeria_variantes_klaimyr.tscn")
	await scene_changed
	for i in 15:
		await process_frame
	var galeria: Node3D = current_scene
	revisar(galeria.figuras.size() == 4,"cuatro variantes en la galería")
	var materiales: Array[Material] = []
	for figura: Node3D in galeria.figuras:
		var id: String = figura.get_meta("variante")
		var cabeza: Node3D = figura.get_node("Inclinacion/Giro/Torso/Cabeza")
		revisar(figura.get_script().get_global_name() == "FiguraKlaimyr",id+" · mismo contrato visual")
		revisar(figura.find_children("*","CollisionObject3D",true,false).is_empty(),id+" · no contiene colisiones nuevas")
		revisar(figura.find_child("*Pierna*",true,false) == null and figura.find_child("*Pie",true,false) == null,id+" · cola sin piernas ni pies")
		var finitos := true
		var cantidad := 0
		for pieza in figura.find_children("*","MeshInstance3D",true,false):
			var caja: AABB = pieza.get_aabb()
			finitos = finitos and caja.position.is_finite() and caja.size.is_finite()
			cantidad += 1
		revisar(finitos and cantidad > 45,id+" · geometría completa y finita")
		for lado in [-1,1]:
			var oreja: MeshInstance3D = cabeza.get_node("AletaCefalica%d"%lado)
			revisar(_volumen_cerrado(oreja.mesh),id+" · aleta cerrada %d"%lado)
		var peto: MeshInstance3D = figura.get_node("Inclinacion/Giro/Torso/Peto0_0")
		revisar(_volumen_cerrado(peto.mesh),id+" · placas con dorso y canto")
		var cola: MeshInstance3D = figura.get_node("Inclinacion/Giro/Falda/Cola")
		revisar(cola.material_override not in materiales,id+" · fase caudal privada")
		materiales.append(cola.material_override)
		revisar(_volumen_cerrado(cola.mesh),id+" · piel caudal cerrada")
		revisar(_piel_conectada(cola.mesh),id+" · piel caudal de una pieza, sin apéndices separados")
		revisar(figura.get_node("Inclinacion/Giro/Falda").get_child_count() == 1,id+" · base inferior compuesta solo por la cola")
		var fase: float = cola.material_override.get_shader_parameter("fase")
		for i in 3:
			await process_frame
		revisar(cola.material_override.get_shader_parameter("fase") != fase,id+" · animación de reposo")
		figura.golpe_de_combate = .65
		figura.guardia_de_combate = .3
		for i in 3:
			await process_frame
		var brazo: Node3D = figura.get_node("Inclinacion/Giro/Torso/BrazoDerecho")
		revisar(brazo.rotation.x > .6,id+" · gesto heredado de combate")
		figura.golpe_de_combate = 0
		figura.guardia_de_combate = 0
	await foto("01_cuatro_variantes")
	galeria.establecer_vista(3)
	await foto("02_vista_trasera")
	galeria.establecer_vista(1)
	await foto("04_frontal")
	galeria.mostrar_pixelado(true)
	await foto("04b_frontal_pixelado")
	galeria.mostrar_pixelado(false)
	galeria.mostrar_silueta(true)
	await foto("05_siluetas_frontales")
	galeria.mostrar_silueta(false)
	for i in galeria.figuras.size():
		var figura: Node3D = galeria.figuras[i]
		galeria.seleccionar(i)
		figura._proximo_parpadeo = 100.0
		var id: String = figura.get_meta("variante")
		galeria.establecer_vista(0)
		await foto("03_"+id)
		galeria.establecer_vista(2)
		await foto("06_perfil_"+id)
		galeria.mostrar_silueta(true)
		await foto("07_silueta_"+id)
		galeria.mostrar_silueta(false)
	galeria.vista_inicial()
	galeria.rotar = true
	var giro: float = galeria.figuras[0].rotation.y
	for i in 5:
		await process_frame
	revisar(galeria.figuras[0].rotation.y != giro,"turntable gira las cuatro vistas")
	print("VARIANTES_KLAIMYR_FINAL: ",comprobaciones," comprobaciones, ",fallos.size()," fallos")
	quit(0 if fallos.is_empty() else 1)

# Se recorre la piel real por vértices compartidos, independientemente del nombre de los nodos.
func _piel_conectada(mesh: Mesh) -> bool:
	var vertices: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var vecinos: Dictionary[Vector3,Array] = {}
	for i in range(0,vertices.size(),3):
		for j in 3:
			var a := vertices[i+j].snapped(Vector3.ONE*.00001)
			var b := vertices[i+(j+1)%3].snapped(Vector3.ONE*.00001)
			if not vecinos.has(a):
				vecinos[a] = []
			if not vecinos.has(b):
				vecinos[b] = []
			vecinos[a].append(b)
			vecinos[b].append(a)
	if vecinos.is_empty():
		return false
	var pendientes: Array[Vector3] = [vecinos.keys()[0]]
	var vistos: Dictionary[Vector3,bool] = {}
	while not pendientes.is_empty():
		var actual: Vector3 = pendientes.pop_back()
		if vistos.has(actual):
			continue
		vistos[actual] = true
		for vecino: Vector3 in vecinos[actual]:
			if not vistos.has(vecino):
				pendientes.append(vecino)
	return vistos.size() == vecinos.size()
