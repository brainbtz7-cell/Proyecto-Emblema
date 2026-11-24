extends Node3D
## Visor de una pieza: no carga partidas ni asigna el estudio a NPC.
@export var modelo: PackedScene
## Fondo y escala visual del estudio, independientes de la campaña.
@export var fondo := Color("303b3d")
var figura: Node3D
var camara: Camera3D
var rotar := false
var vista := 0
var arcilla := false
var equipo_visible := true
var pixelado := false
var silueta := false
var _piezas: Array[MeshInstance3D] = []
var _equipo: Array[Node3D] = []
var _originales: Dictionary[MeshInstance3D,Material] = {}
var _arcilla: StandardMaterial3D
var _silueta: StandardMaterial3D
var _entorno: WorldEnvironment
var _piso: MeshInstance3D
var _texto: Label

func _ready() -> void:
	get_node("/root/Interfaz").establecer_en_menu_principal(true)
	tree_exiting.connect(get_node("/root/Interfaz").establecer_en_menu_principal.bind(false))
	get_node("/root/Pixelado").alto_interno = 1080
	_entorno = WorldEnvironment.new()
	_entorno.environment = Environment.new()
	_entorno.environment.background_mode = Environment.BG_COLOR
	_entorno.environment.background_color = fondo
	_entorno.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_entorno.environment.ambient_light_color = Color("d0d9d4")
	_entorno.environment.ambient_light_energy = .55
	_entorno.environment.ssao_enabled = true
	_entorno.environment.ssao_intensity = .5
	add_child(_entorno)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-40,-40,0)
	luz.light_color = Color("fff1d7")
	luz.light_energy = 1.0
	luz.shadow_enabled = true
	add_child(luz)
	var relleno := DirectionalLight3D.new()
	relleno.rotation_degrees = Vector3(-25,145,0)
	relleno.light_color = Color("bbcdda")
	relleno.light_energy = .35
	add_child(relleno)
	_piso = MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(200,200)
	_piso.mesh = plano
	var mat := StandardMaterial3D.new()
	mat.albedo_color = fondo.lightened(.08)
	mat.roughness = 1.0
	_piso.material_override = mat
	add_child(_piso)
	_arcilla = StandardMaterial3D.new()
	_arcilla.albedo_color = Color("a7a99e")
	_arcilla.roughness = .8
	_silueta = StandardMaterial3D.new()
	_silueta.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_silueta.albedo_color = Color("1f2927")
	figura = modelo.instantiate()
	add_child(figura)
	for pieza: MeshInstance3D in figura.find_children("*","MeshInstance3D",true,false):
		_piezas.append(pieza)
		_originales[pieza] = pieza.material_override
	for nodo in figura.find_children("Equipo_*","Node3D",true,false):
		_equipo.append(nodo)
	camara = Camera3D.new()
	camara.projection = Camera3D.PROJECTION_ORTHOGONAL
	camara.current = true
	add_child(camara)
	var capa := CanvasLayer.new()
	add_child(capa)
	var titulo := Label.new()
	titulo.text = "Bandido robusto · refinado de rostro · ref. 12"
	titulo.position = Vector2(22,18)
	titulo.add_theme_font_size_override("font_size",23)
	capa.add_child(titulo)
	_texto = Label.new()
	capa.add_child(_texto)
	_texto.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_texto.offset_left = 22
	_texto.offset_top = -77
	_texto.offset_right = -20
	_texto.offset_bottom = -12
	_texto.add_theme_font_size_override("font_size",17)
	get_window().size_changed.connect(encuadrar)
	encuadrar()

func caja_visual() -> AABB:
	var caja := AABB()
	var primero := true
	for pieza in _piezas:
		if not pieza.is_visible_in_tree():
			continue
		var actual: AABB = pieza.global_transform*pieza.get_aabb()
		caja = actual if primero else caja.merge(actual)
		primero = false
	return caja

func encuadrar() -> void:
	if camara == null:
		return
	var caja := caja_visual()
	var centro := caja.get_center()
	var aspecto := get_window().size.x/float(get_window().size.y)
	camara.size = maxf(caja.size.y*1.30,maxf(caja.size.x,caja.size.z)/aspecto*1.35)
	var direcciones: Array[Vector3] = [Vector3(3.4,1.3,6),Vector3(0,.25,7),Vector3(7,.25,0),Vector3(0,.4,-7),Vector3(1.2,.35,4)]
	if vista == 4:
		centro = Vector3(0,caja.end.y-.23,.08)
		camara.size = .80
	camara.position = centro+direcciones[vista]
	camara.look_at(centro)

func establecer_vista(indice: int) -> void:
	vista = posmod(indice,5)
	rotar = false
	figura.rotation.y = 0
	encuadrar()

func mostrar_equipo(valor: bool) -> void:
	equipo_visible = valor
	for pieza in _equipo:
		pieza.visible = valor
	encuadrar()

func mostrar_arcilla(valor: bool) -> void:
	arcilla = valor
	_actualizar_materiales()

func mostrar_silueta(valor: bool) -> void:
	silueta = valor
	_actualizar_materiales()
	_entorno.environment.background_color = Color("dfe4dd") if valor else fondo
	_piso.visible = not valor

func _actualizar_materiales() -> void:
	for pieza in _piezas:
		pieza.material_override = _silueta if silueta else (_arcilla if arcilla else _originales[pieza])

func mostrar_pixelado(valor: bool) -> void:
	pixelado = valor
	get_node("/root/Pixelado").alto_interno = 360 if valor else 1080

func _process(delta: float) -> void:
	if rotar:
		figura.rotation.y += delta*.4
	_texto.text = "V: tres cuartos/frente/perfil/espalda/rostro · C: ocultar equipo · M: arcilla · S: silueta\nP: definición del juego · Espacio: girar · R: reiniciar · Esc: salir\nEstudio de forma · sin rig ni animaciones · %s"%("píxel de juego" if pixelado else "vista de modelado")

func _unhandled_key_input(evento: InputEvent) -> void:
	if not evento is InputEventKey or not evento.pressed or evento.echo:
		return
	match evento.keycode:
		KEY_V: establecer_vista(vista+1)
		KEY_C: mostrar_equipo(not equipo_visible)
		KEY_M: mostrar_arcilla(not arcilla)
		KEY_S: mostrar_silueta(not silueta)
		KEY_P: mostrar_pixelado(not pixelado)
		KEY_SPACE: rotar = not rotar
		KEY_R: establecer_vista(0)
		KEY_ESCAPE: get_tree().quit()
