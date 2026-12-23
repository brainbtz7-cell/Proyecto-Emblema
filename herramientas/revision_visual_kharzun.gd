extends SceneTree
var ciudad: Node3D
var jugador: CharacterBody3D
var ui: Node
var salida := "res://arte_fuente/kharzun_revision_3d"
func _initialize() -> void: correr.call_deferred()
func cuadros(n: int) -> void:
	for i in n: await physics_frame
func foto(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
	print("KHARZUN_FOTO ",nombre)
func colocar(p: Vector3,giro := 0.0,inclinacion := -28.0) -> void:
	jugador.teletransportar(p)
	jugador.camara.rotation.y=deg_to_rad(giro)
	jugador.camara.brazo.rotation.x=deg_to_rad(inclinacion)
	jugador.camara.centrar()
	await cuadros(45)
func correr() -> void:
	DirAccess.make_dir_recursive_absolute(salida)
	root.mode=Window.MODE_WINDOWED;root.position=Vector2i(40,40);root.size=Vector2i(1280,720)
	root.content_scale_size=Vector2i.ZERO;root.msaa_3d=Viewport.MSAA_2X
	root.get_node("Pixelado").alto_interno=10000
	var guardado:=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://kharzun_visual.json";guardado.reiniciar_progreso();guardado.nombre_protagonista="Portavoz";guardado.primera_vision_completada=true
	Sonido.silencio=true;ui=root.get_node("Interfaz")
	change_scene_to_file("res://mundo/kharzun/kharzun.tscn");await scene_changed
	ciudad=current_scene;jugador=ciudad.jugador
	await cuadros(60)
	await foto("00_llegada_camara_inicial")
	await colocar(Vector3(-45,.05,43),0,-28);await foto("01_forja_exterior")
	await colocar(Vector3(0,-99.95,-.5),0,-28);await foto("02_forja_camara_seca")
	await colocar(Vector3(5,.05,32),0,-28);await foto("03_patio_dos_duelos")
	await colocar(Vector3(35,.05,18),-90,-28);await foto("04_acceso_coliseo")
	await colocar(Vector3(58,.05,20),-65,-28);await foto("05_interior_coliseo")
	var camara:=Camera3D.new();ciudad.add_child(camara);camara.position=Vector3(-45,83,105);camara.look_at(Vector3(0,0,5));camara.fov=65;camara.far=500;camara.environment=ciudad.ambiente_exterior;camara.make_current()
	await cuadros(15);await foto("06_panorama_arquitectonico")
	print("KHARZUN_VISUAL_FINAL fallos=0");quit()
