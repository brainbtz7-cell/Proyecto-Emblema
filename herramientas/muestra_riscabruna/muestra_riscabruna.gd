extends Node3D
## Visor de fachadas aislado de aventura, misiones y guardados.
const EDIFICIOS: Array[PackedScene] = [
	preload("res://mundo/riscabruna_muestra/vivienda_cantera.tscn"),
	preload("res://mundo/riscabruna_muestra/taller_de_piedra.tscn"),
	preload("res://mundo/riscabruna_muestra/casa_civica.tscn"),
]
const NOMBRES: Array[String] = ["Conjunto", "Vivienda cantera", "Taller de piedra", "Casa cívica"]
## Separación de las tres muestras, independiente del plano de la ciudad.
@export var emplazamientos: Array[Vector3] = [Vector3(-16,0,0), Vector3(0,0,-1), Vector3(18,0,-2)]
## Luz cálida y materiales mates del acabado actual, sin cambio global de shaders.
@export_range(.2,2,.05) var energia_sol := 1.05
var camara: Camera3D
var vista := 0
var _foco := Vector3(1,2.3,0)
var _distancia := 58.0
var _giro := .22
var _inclinacion := .38
var _estado: Label
var _panel: Control
var _perfil_previo := 360
var _msaa_previo := Viewport.MSAA_DISABLED
var _guardado_previo := true
var _ruta_previa := ""
var _silencio_previo := false
var _interfaz_previa := false

func _ready() -> void:
	var guardado := get_node("/root/Guardado")
	_guardado_previo = guardado.automatico
	_ruta_previa = guardado.ruta
	guardado.automatico = false
	guardado.ruta = "user://muestra_riscabruna_sin_partida.json"
	_silencio_previo = Sonido.silencio
	Sonido.silencio = true
	_interfaz_previa = Interfaz.visible
	Interfaz.hide()
	_perfil_previo = Pixelado.alto_interno
	_msaa_previo = get_window().msaa_3d
	Pixelado.alto_interno = 8640
	get_window().msaa_3d = Viewport.MSAA_4X
	DisplayServer.window_set_title("Proyecto Emblema · Fachadas de Riscabruna")
	_escenario()
	camara = Camera3D.new()
	camara.name = "CamaraDeEstudio"
	camara.fov = 42
	camara.far = 200
	add_child(camara)
	camara.current = true
	_interfaz()
	cambiar_vista(0)
	var args := OS.get_cmdline_user_args()
	if "--capturar-fachadas" in args:
		var indice := args.find("--capturar-fachadas")
		if indice+1 < args.size():_capturar.call_deferred(args[indice+1])

func _exit_tree() -> void:
	var guardado := get_node_or_null("/root/Guardado")
	if guardado != null:
		guardado.automatico = _guardado_previo
		guardado.ruta = _ruta_previa
	Sonido.silencio = _silencio_previo
	if is_instance_valid(Interfaz):Interfaz.visible = _interfaz_previa
	if is_instance_valid(Pixelado):Pixelado.alto_interno = _perfil_previo
	get_window().msaa_3d = _msaa_previo

func _caja(padre: Node3D, nombre: String, p: Vector3, tamano: Vector3, color: Color) -> void:
	var m := BoxMesh.new()
	m.size = tamano
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = .95
	m.material = material
	var pieza := MeshInstance3D.new()
	pieza.name = nombre
	pieza.mesh = m
	padre.add_child(pieza)
	pieza.position = p

func _escenario() -> void:
	var mundo := WorldEnvironment.new()
	mundo.name = "AmbienteDeEstudio"
	mundo.environment = preload("res://mundo/junco/ambiente_junco.tres").duplicate(true)
	mundo.environment.fog_enabled = false
	add_child(mundo)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-48,-32,0)
	sol.light_color = Color("fff1d7")
	sol.light_energy = energia_sol
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 100
	add_child(sol)
	var suelo := Node3D.new()
	suelo.name = "SueloDeEstudio"
	add_child(suelo)
	_caja(suelo,"Plataforma",Vector3(1,-.25,0),Vector3(65,.45,42),Color("a8a28b"))
	# Adoquines agrupados en una única instancia; el visor no añade cientos de nodos.
	var lote := MultiMesh.new()
	lote.transform_format = MultiMesh.TRANSFORM_3D
	lote.use_colors = true
	var piedra := BoxMesh.new()
	piedra.size = Vector3(1.10,.08,.72)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("beb6a1")
	material.vertex_color_use_as_albedo = true
	material.roughness = .95
	piedra.material = material
	lote.mesh = piedra
	lote.instance_count = 840
	for i in lote.instance_count:
		var fila := i/56
		var col := i%56
		var p := Vector3(-31+col*1.12+(fila%2)*.56,.0,5+fila*.75)
		lote.set_instance_transform(i,Transform3D(Basis.IDENTITY,p))
		var tono := .94+.055*sin(i*7.31)
		lote.set_instance_color(i,Color(tono,tono,tono,1))
	var adoquines := MultiMeshInstance3D.new()
	adoquines.name = "CalleAdoquinada"
	adoquines.multimesh = lote
	suelo.add_child(adoquines)
	var muestras := Node3D.new()
	muestras.name = "Fachadas"
	add_child(muestras)
	for i in EDIFICIOS.size():
		var edificio := EDIFICIOS[i].instantiate() as Node3D
		muestras.add_child(edificio)
		edificio.position = emplazamientos[i]
		_caja(suelo,"Acera%02d"%i,emplazamientos[i]+Vector3(0,.03,1.1),Vector3([10.5,13.2,16.5][i],.12,[11.6,13.8,17.4][i]),Color("b0a58d"))

func _interfaz() -> void:
	var capa := CanvasLayer.new()
	add_child(capa)
	_panel = Control.new()
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(_panel)
	var tema := Theme.new()
	var fuente := SystemFont.new()
	fuente.font_names = PackedStringArray(["Segoe UI"])
	tema.default_font = fuente
	tema.default_font_size = 18
	_panel.theme = tema
	var cabecera := PanelContainer.new()
	cabecera.position = Vector2(24,20)
	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color(.96,.93,.86,.96)
	fondo.set_content_margin_all(14)
	fondo.set_corner_radius_all(5)
	cabecera.add_theme_stylebox_override("panel",fondo)
	_panel.add_child(cabecera)
	var texto := VBoxContainer.new()
	cabecera.add_child(texto)
	var titulo := Label.new()
	titulo.text = "RISCABRUNA / FACHADAS DE ESTUDIO"
	titulo.add_theme_color_override("font_color",Color("334740"))
	titulo.add_theme_font_size_override("font_size",23)
	texto.add_child(titulo)
	_estado = Label.new()
	_estado.add_theme_color_override("font_color",Color("5e6255"))
	texto.add_child(_estado)
	var barra := PanelContainer.new()
	barra.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	barra.offset_left = 24
	barra.offset_right = -24
	barra.offset_top = -84
	barra.offset_bottom = -20
	barra.add_theme_stylebox_override("panel",fondo)
	_panel.add_child(barra)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation",12)
	barra.add_child(fila)
	for i in NOMBRES.size():
		var boton := Button.new()
		boton.text = "%d · %s"%[i,NOMBRES[i]]
		boton.custom_minimum_size = Vector2(146,36)
		boton.pressed.connect(cambiar_vista.bind(i))
		fila.add_child(boton)
	var ayuda := Label.new()
	ayuda.text = "Botón derecho: girar · Rueda: zoom\nF: siguiente vista · Esc: salir"
	ayuda.add_theme_font_size_override("font_size",15)
	ayuda.add_theme_color_override("font_color",Color("445747"))
	fila.add_child(ayuda)

func cambiar_vista(indice: int) -> void:
	vista = clampi(indice,0,3)
	if vista == 0:
		_foco = Vector3(1,2.3,0)
		_distancia = 58
		_giro = .18
		_inclinacion = .37
	else:
		_foco = emplazamientos[vista-1]+Vector3(0,2.5,.4)
		_distancia = [19.0,24.0,30.0][vista-1]
		_giro = .42
		_inclinacion = .28
	_estado.text = NOMBRES[vista]+" · Piedra cálida, revoque marfil y teja · Muestra independiente"
	_encuadrar()

func _encuadrar() -> void:
	camara.position = _foco+Vector3(sin(_giro)*cos(_inclinacion),sin(_inclinacion),cos(_giro)*cos(_inclinacion))*_distancia
	camara.look_at(_foco)

func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_giro -= evento.relative.x*.005
		_inclinacion = clampf(_inclinacion+evento.relative.y*.004,.08,1.1)
		_encuadrar()
	if evento is InputEventMouseButton and evento.pressed:
		if evento.button_index == MOUSE_BUTTON_WHEEL_UP:_distancia = maxf(8,_distancia*.9)
		if evento.button_index == MOUSE_BUTTON_WHEEL_DOWN:_distancia = minf(90,_distancia*1.1)
		_encuadrar()
	if evento is InputEventKey and evento.pressed and not evento.echo:
		match evento.physical_keycode:
			KEY_0:cambiar_vista(0)
			KEY_1:cambiar_vista(1)
			KEY_2:cambiar_vista(2)
			KEY_3:cambiar_vista(3)
			KEY_F:cambiar_vista((vista+1)%4)
			KEY_ESCAPE:get_tree().quit()

func _capturar(salida: String) -> void:
	DirAccess.make_dir_recursive_absolute(salida)
	for i in 4:
		cambiar_vista(i)
		for cuadro in 12:await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var archivo := salida.path_join(["01_conjunto","02_vivienda","03_taller","04_civico"][i]+".png")
		var error := get_viewport().get_texture().get_image().save_png(archivo)
		print("FACHADAS_CAPTURA: ",archivo," guardada=",error==OK)
	get_tree().quit()
