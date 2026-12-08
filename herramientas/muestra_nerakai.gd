extends Node3D
## Visor aislado: no crea un Jugador ni modifica el progreso de la aventura.
var modelo: Node3D
var animador: AnimationPlayer
var camara: Camera3D
var _giro := PI + .65
var _altura := .22
var _distancia := 4.2
var _centro := Vector3(0,1.16,.5)
var _texto: Label

func _ready() -> void:
	Interfaz.establecer_en_menu_principal(true)
	Pixelado.alto_interno = 1080
	Sonido.silencio = true
	var entorno := WorldEnvironment.new()
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_COLOR
	ambiente.background_color = Color("444e56")
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color("c9d9e4")
	ambiente.ambient_light_energy = .65
	entorno.environment = ambiente
	add_child(entorno)
	for datos: Vector3 in [Vector3(-45,-30,1.3),Vector3(-25,135,.9)]:
		var luz := DirectionalLight3D.new()
		luz.rotation_degrees = Vector3(datos.x,datos.y,0)
		luz.light_energy = datos.z
		luz.shadow_enabled = true
		add_child(luz)
	var piso := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(50,50)
	piso.mesh = plano
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("727c80")
	material.roughness = 1
	piso.material_override = material
	piso.position.y = -.03
	add_child(piso)
	modelo = preload("res://personajes/modelos/nerakai/colmillo_abisal.glb").instantiate()
	modelo.rotation.y = PI
	add_child(modelo)
	var encontrados := modelo.find_children("*","AnimationPlayer",true,false)
	if not encontrados.is_empty():animador = encontrados[0] as AnimationPlayer
	camara = Camera3D.new()
	camara.fov = 42
	add_child(camara)
	camara.current = true
	var capa := CanvasLayer.new()
	add_child(capa)
	_texto = Label.new()
	_texto.position = Vector2(22,18)
	_texto.add_theme_font_size_override("font_size",19)
	_texto.add_theme_color_override("font_color",Color("f4eadb"))
	capa.add_child(_texto)
	reproducir("Reposo")
	_encuadrar()

func reproducir(clip: String) -> void:
	if animador != null:
		for nombre in animador.get_animation_list():
			if nombre == clip or str(nombre).ends_with("/"+clip):
				animador.get_animation(nombre).loop_mode = Animation.LOOP_LINEAR
				animador.play(nombre,.20)
				break
	_texto.text = "Nerakai · Colmillo Abisal · Muestra 3D provisional\n" + \
		"%s · Cola acuática, sin piernas\n1 Reposo · 2 Deslizamiento · 3 Nado · Espacio Pausa\nArrastrar con clic derecho: girar · Rueda: acercar · F: rostro · R: cuerpo · Esc: salir" % clip

func _encuadrar() -> void:
	camara.position = _centro + Vector3(sin(_giro)*cos(_altura),sin(_altura),cos(_giro)*cos(_altura))*_distancia
	camara.look_at(_centro)

func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_giro -= evento.relative.x*.007
		_altura = clampf(_altura+evento.relative.y*.005,-.1,1.1)
		_encuadrar()
	if evento is InputEventMouseButton and evento.pressed:
		if evento.button_index == MOUSE_BUTTON_WHEEL_UP:_distancia = maxf(.6,_distancia*.90)
		if evento.button_index == MOUSE_BUTTON_WHEEL_DOWN:_distancia = minf(9,_distancia*1.1)
		_encuadrar()
	if evento is InputEventKey and evento.pressed and not evento.echo:
		match evento.physical_keycode:
			KEY_1:reproducir("Reposo")
			KEY_2:reproducir("Deslizamiento")
			KEY_3:reproducir("Nado")
			KEY_F:
				_centro = Vector3(0,2.03,-.16)
				_distancia = 1.1
				_encuadrar()
			KEY_R:
				_centro = Vector3(0,1.16,.5)
				_distancia = 4.2
				_encuadrar()
			KEY_SPACE:
				if animador != null:
					if animador.is_playing():animador.pause()
					else:animador.play()
			KEY_ESCAPE:get_tree().quit()
