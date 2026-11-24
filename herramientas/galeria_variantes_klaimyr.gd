extends Node3D
## Estudio de arte independiente: no carga partidas ni asigna estas figuras a personajes de la historia.
@export var rotar := false
var figuras: Array[Node3D] = []
var camara: Camera3D
const IDS := ["masculino_principal","femenino_principal","masculino_alternativo","femenino_alternativo"]

func _ready() -> void:
	get_node("/root/Interfaz").establecer_en_menu_principal(true)
	tree_exiting.connect(get_node("/root/Interfaz").establecer_en_menu_principal.bind(false))
	var entorno := WorldEnvironment.new()
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_COLOR
	ambiente.background_color = Color("253c3a")
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color("adc7c5")
	ambiente.ambient_light_energy = .65
	ambiente.ssao_enabled = true
	ambiente.ssao_intensity = .35
	entorno.environment = ambiente
	add_child(entorno)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-45,-35,0)
	luz.light_color = Color("fff0d9")
	luz.light_energy = 1.1
	luz.shadow_enabled = true
	add_child(luz)
	var piso := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(30,30)
	piso.mesh = plano
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("59665a")
	material.roughness = 1.0
	piso.material_override = material
	add_child(piso)
	for i in IDS.size():
		var figura: Node3D = load("res://personajes/modelos/klaimyr/%s.tscn" % IDS[i]).instantiate()
		add_child(figura)
		figura.position = Vector3((1.5-i)*2.05,.035,0)
		figuras.append(figura)
		var numero := Label3D.new()
		numero.name = "Numero%d"%(i+1)
		numero.text = str(i+1)
		numero.font = preload("res://interfaz/fuentes/inter_regular.ttf")
		numero.font_size = 40
		numero.pixel_size = .006
		numero.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		numero.position = figura.position + Vector3(0,2.08,0)
		add_child(numero)
	camara = Camera3D.new()
	add_child(camara)
	camara.current = true
	camara.fov = 36
	vista_inicial()
	var capa := CanvasLayer.new()
	add_child(capa)
	var titulo := Label.new()
	titulo.text = "Klaimyr · referencias 1 y 4"
	titulo.position = Vector2(22,18)
	titulo.add_theme_font_size_override("font_size",24)
	capa.add_child(titulo)
	var leyenda := Label.new()
	leyenda.text = "1 Principal masculino    2 Principal femenino    3 Alternativo masculino    4 Alternativo femenino\nEspacio: rotar · R: reiniciar vista · Esc: salir"
	leyenda.add_theme_font_size_override("font_size",18)
	leyenda.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	leyenda.offset_left = 22
	leyenda.offset_top = -65
	leyenda.offset_right = 1250
	leyenda.offset_bottom = -15
	capa.add_child(leyenda)

func vista_inicial() -> void:
	camara.position = Vector3(-.4,2.8,-8)
	camara.look_at(Vector3(-.1,.95,.25))
	for figura in figuras:
		figura.rotation.y = -.20

func _process(delta: float) -> void:
	if rotar:
		for figura in figuras:
			figura.rotation.y += delta*.45

func _unhandled_key_input(evento: InputEvent) -> void:
	if not evento is InputEventKey or not evento.pressed or evento.echo:
		return
	if evento.keycode == KEY_SPACE:
		rotar = not rotar
	elif evento.keycode == KEY_R:
		rotar = false
		vista_inicial()
	elif evento.keycode == KEY_ESCAPE:
		get_tree().quit()
