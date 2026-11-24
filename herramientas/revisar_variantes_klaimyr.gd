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
	await RenderingServer.frame_post_draw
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
		var peto: MeshInstance3D = figura.get_node("Inclinacion/Giro/Torso/Peto-1_0")
		revisar(_volumen_cerrado(peto.mesh),id+" · placas con dorso y canto")
		var cola: MeshInstance3D = figura.get_node("Inclinacion/Giro/Falda/Cola")
		revisar(cola.material_override not in materiales,id+" · fase caudal privada")
		materiales.append(cola.material_override)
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
	for figura: Node3D in galeria.figuras:
		figura.rotation.y = PI-.20
	await foto("02_vista_trasera")
	galeria.vista_inicial()
	for numero in galeria.find_children("Numero*","Label3D",false,false):
		numero.hide()
	for figura: Node3D in galeria.figuras:
		for otra: Node3D in galeria.figuras:
			otra.visible = otra == figura
		figura._proximo_parpadeo = 100.0
		var id: String = figura.get_meta("variante")
		galeria.camara.position = figura.global_position+Vector3(-2.4,2.1,-3.7)
		galeria.camara.look_at(figura.global_position+Vector3(-.10,.96,.20))
		await foto("03_"+id)
	for figura: Node3D in galeria.figuras:
		figura.show()
	galeria.vista_inicial()
	galeria.rotar = true
	var giro: float = galeria.figuras[0].rotation.y
	for i in 5:
		await process_frame
	revisar(galeria.figuras[0].rotation.y != giro,"turntable gira las cuatro vistas")
	print("VARIANTES_KLAIMYR_FINAL: ",comprobaciones," comprobaciones, ",fallos.size()," fallos")
	quit(0 if fallos.is_empty() else 1)
