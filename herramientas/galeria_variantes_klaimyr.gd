extends Node3D
## Galería de revisión: anatomía legible de frente, perfil, espalda y en silueta.
## Activa el giro continuo de las figuras visibles.
@export var rotar := false
const IDS := ["masculino_principal","femenino_principal","masculino_alternativo","femenino_alternativo"]
var figuras: Array[Node3D] = []
var camara: Camera3D
var entorno: WorldEnvironment
var piso: MeshInstance3D
var _etiqueta: Label
var _materiales: Dictionary[MeshInstance3D,Material] = {}
var _negro: StandardMaterial3D
var _silueta := false
var _pixelado := false
var _seleccionado := -1
var _vista := 0

func _ready() -> void:
	get_node("/root/Interfaz").establecer_en_menu_principal(true)
	tree_exiting.connect(get_node("/root/Interfaz").establecer_en_menu_principal.bind(false))
	get_node("/root/Pixelado").alto_interno = 1080
	entorno = WorldEnvironment.new()
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_COLOR
	ambiente.background_color = Color("c6cfcc")
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color("d1ddd7")
	ambiente.ambient_light_energy = .7
	ambiente.ssao_enabled = true
	ambiente.ssao_intensity = .25
	entorno.environment = ambiente
	add_child(entorno)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-42,-35,0)
	luz.light_color = Color("fff4df")
	luz.light_energy = 1.0
	luz.shadow_enabled = true
	add_child(luz)
	piso = MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(200,200)
	piso.mesh = plano
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("b5c1b9")
	material.roughness = 1.0
	piso.material_override = material
	add_child(piso)
	_negro = StandardMaterial3D.new()
	_negro.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_negro.albedo_color = Color("26332f")
	for i in IDS.size():
		var figura: Node3D = load("res://personajes/modelos/klaimyr/%s.tscn"%IDS[i]).instantiate()
		add_child(figura)
		figura.position = Vector3((1.5-i)*2.05,0,0)
		figuras.append(figura)
		for pieza: MeshInstance3D in figura.find_children("*","MeshInstance3D",true,false):
			_materiales[pieza] = pieza.material_override
		var numero := Label3D.new()
		numero.name = "Numero%d"%(i+1)
		numero.text = str(i+1)
		numero.font_size = 46
		numero.pixel_size = .006
		numero.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		numero.modulate = Color("293c35")
		numero.outline_modulate = Color("e4e9e5")
		numero.position = figura.position+Vector3(0,2.95,0)
		add_child(numero)
	camara = Camera3D.new()
	camara.projection = Camera3D.PROJECTION_ORTHOGONAL
	add_child(camara)
	camara.current = true
	var capa := CanvasLayer.new()
	add_child(capa)
	var titulo := Label.new()
	titulo.text = "Bastiones · revisión de anatomía"
	titulo.position = Vector2(24,18)
	titulo.add_theme_font_size_override("font_size",24)
	titulo.add_theme_color_override("font_color",Color("233b32"))
	capa.add_child(titulo)
	_etiqueta = Label.new()
	_etiqueta.add_theme_font_size_override("font_size",17)
	_etiqueta.add_theme_color_override("font_color",Color("233b32"))
	capa.add_child(_etiqueta)
	_etiqueta.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_etiqueta.offset_left = 24
	_etiqueta.offset_top = -80
	_etiqueta.offset_right = -20
	_etiqueta.offset_bottom = -14
	get_window().size_changed.connect(_encuadrar)
	vista_inicial()

func _caja(figura: Node3D) -> AABB:
	var caja := AABB()
	var primero := true
	for pieza: MeshInstance3D in figura.find_children("*","MeshInstance3D",true,false):
		var actual: AABB = pieza.global_transform*pieza.get_aabb()
		caja = actual if primero else caja.merge(actual)
		primero = false
	return caja

func _encuadrar() -> void:
	if camara == null:
		return
	var caja := AABB()
	var primero := true
	for figura in figuras:
		if not figura.visible:
			continue
		caja = _caja(figura) if primero else caja.merge(_caja(figura))
		primero = false
	var centro := caja.get_center()
	var aspecto := get_window().size.x/float(get_window().size.y)
	camara.size = maxf(caja.size.y*1.5,caja.size.x/aspecto*1.18)
	camara.position = centro+Vector3(0,.6,-10)
	camara.look_at(centro)

func seleccionar(indice: int) -> void:
	_seleccionado = indice
	for i in figuras.size():
		figuras[i].visible = indice == -1 or indice == i
		get_node("Numero%d"%(i+1)).visible = indice == -1
	_encuadrar()

func establecer_vista(indice: int) -> void:
	_vista = indice%4
	rotar = false
	for figura in figuras:
		figura.rotation.y = [-.28,0.0,PI*.5,PI][_vista]
	_encuadrar()

func mostrar_silueta(valor: bool) -> void:
	_silueta = valor
	for pieza in _materiales:
		pieza.material_override = _negro if valor else _materiales[pieza]
	piso.visible = not valor
	entorno.environment.background_color = Color("e4e8e3") if valor else Color("c6cfcc")

func mostrar_pixelado(valor: bool) -> void:
	_pixelado = valor
	get_node("/root/Pixelado").alto_interno = 360 if valor else 1080

func vista_inicial() -> void:
	seleccionar(-1)
	establecer_vista(0)

func _process(delta: float) -> void:
	if rotar:
		for figura in figuras:
			figura.rotation.y += delta*.4
	_etiqueta.text = "1 Principal masculino · 2 Principal femenino · 3 Alternativo masculino · 4 Alternativo femenino\n1–4: aislar · 0: todos · V: frente/perfil/espalda · S: siluetas · P: píxel del juego\nEspacio: girar · R: vista inicial · Esc: salir    |    %s"%("Pixelado de juego" if _pixelado else "Vista de modelado sin pixelado")

func _unhandled_key_input(evento: InputEvent) -> void:
	if not evento is InputEventKey or not evento.pressed or evento.echo:
		return
	if evento.keycode >= KEY_1 and evento.keycode <= KEY_4:
		seleccionar(evento.keycode-KEY_1)
	elif evento.keycode == KEY_0:
		seleccionar(-1)
	elif evento.keycode == KEY_V:
		establecer_vista(_vista+1)
	elif evento.keycode == KEY_S:
		mostrar_silueta(not _silueta)
	elif evento.keycode == KEY_P:
		mostrar_pixelado(not _pixelado)
	elif evento.keycode == KEY_SPACE:
		rotar = not rotar
	elif evento.keycode == KEY_R:
		vista_inicial()
	elif evento.keycode == KEY_ESCAPE:
		get_tree().quit()
