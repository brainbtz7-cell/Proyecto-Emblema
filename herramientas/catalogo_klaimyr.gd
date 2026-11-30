extends "res://herramientas/estudio_bandido_robusto.gd"
## Catálogo de piezas por referencia; comparte cámara y herramientas del estudio individual.
## Ejecutable local de Blender para abrir la pieza seleccionada.
@export_file("*.exe") var ejecutable_blender := "C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"
## Galería de movimiento de los bandidos, independiente del catálogo estático y de la partida.
@export var ver_animados := false
var catalogo: Array = []
var indice := 0
var _selector: OptionButton
var _referencia: TextureRect
var _estado: Label
var _marcha_de_muestra := false
var _guardia_de_muestra := false

func _ready() -> void:
	catalogo = JSON.parse_string(FileAccess.get_file_as_string("res://personajes/modelos/klaimyr/catalogo/catalogo.json"))
	if ver_animados:
		catalogo = catalogo.filter(func(dato: Dictionary) -> bool:return dato.id!="portavoz_klaimyr")
		for dato: Dictionary in catalogo:
			dato["ficha_forma"] = String(dato.nativo).get_basename()+".json"
			if dato.id in ["bandido_robusto","jefe_ocre"]:
				dato.modelo = "res://personajes/modelos/klaimyr/%s_jugable.tscn"%dato.id
				dato.nativo = "res://arte_fuente/estudios_klaimyr/%s_jugable.blend"%dato.id
			else:
				dato.modelo = "res://personajes/modelos/klaimyr/variantes_jugables/%s.tscn"%dato.id
				dato.nativo = "res://arte_fuente/estudios_klaimyr/variantes_jugables/%s.blend"%dato.id
	modelo = load(catalogo[0].modelo) as PackedScene
	nombre_modelo = catalogo[0].nombre
	super._ready()
	var capa := CanvasLayer.new()
	add_child(capa)
	_selector = OptionButton.new()
	_selector.position = Vector2(22,58)
	_selector.custom_minimum_size = Vector2(390,36)
	_selector.focus_mode = Control.FOCUS_NONE
	for dato: Dictionary in catalogo:
		_selector.add_item(dato.nombre)
	_selector.item_selected.connect(seleccionar)
	capa.add_child(_selector)
	_estado = Label.new()
	_estado.position = Vector2(22,102)
	_estado.add_theme_font_size_override("font_size",16)
	_estado.text = "← / →: cambiar modelo · F: referencia original · B: abrir en Blender"
	capa.add_child(_estado)
	_referencia = TextureRect.new()
	capa.add_child(_referencia)
	_referencia.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_referencia.offset_left = -310
	_referencia.offset_right = -22
	_referencia.offset_top = 58
	_referencia.offset_bottom = 390
	_referencia.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_referencia.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_referencia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_referencia.hide()
	_actualizar_referencia()

func _instanciar_modelo() -> void:
	super._instanciar_modelo()
	if ver_animados:figura.rotation.y = PI

func establecer_vista(nueva: int) -> void:
	super.establecer_vista(nueva)
	if ver_animados:
		figura.rotation.y = PI
		encuadrar()

func seleccionar(nuevo: int) -> void:
	_marcha_de_muestra = false
	_guardia_de_muestra = false
	indice = posmod(nuevo,catalogo.size())
	var dato: Dictionary = catalogo[indice]
	cambiar_modelo(load(dato.modelo) as PackedScene,dato.nombre)
	_selector.select(indice)
	_actualizar_referencia()

func caja_visual() -> AABB:
	if not ver_animados or figura==null or catalogo.is_empty():return super.caja_visual()
	var medidas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(catalogo[indice].ficha_forma))
	var bajo: Array = medidas.minimo
	var alto: Array = medidas.maximo
	var caja := AABB(Vector3(bajo[0],bajo[1],bajo[2]),Vector3(alto[0]-bajo[0],alto[1]-bajo[1],alto[2]-bajo[2]))
	var escala: Vector3 = figura.get_node("Visual").scale
	var resultado := AABB()
	for i in 8:
		var p := caja.get_endpoint(i)
		var visible := figura.to_global(Vector3(-p.x,p.z,p.y)*escala)
		resultado = AABB(visible,Vector3.ZERO) if i==0 else resultado.expand(visible)
	return resultado

func _process(delta: float) -> void:
	super._process(delta)
	if not ver_animados:return
	figura.animar_movimiento(delta,Vector3(0,0,-1) if _marcha_de_muestra else Vector3.ZERO,1,true)
	_texto.text = "←/→: diseño · W: caminar · G: guardia · J: ataque · K: impacto · L: derrota · R: restaurar\nV: cámara · C: equipo · F: referencia · B: Blender · P: píxel · Espacio: girar · Esc: salir\nGalería de animación · no cambia la partida"

func _actualizar_referencia() -> void:
	if _referencia == null:
		return
	var ruta: String = catalogo[indice].referencia
	var imagen := Image.load_from_file(ProjectSettings.globalize_path(ruta))
	_referencia.texture = ImageTexture.create_from_image(imagen)

func _unhandled_key_input(evento: InputEvent) -> void:
	if evento is InputEventKey and evento.pressed and not evento.echo:
		if ver_animados:
			match evento.keycode:
				KEY_W:
					_marcha_de_muestra = not _marcha_de_muestra
					return
				KEY_G:
					_guardia_de_muestra = not _guardia_de_muestra
					figura.poner_guardia(_guardia_de_muestra)
					return
				KEY_J:
					figura.preparar_golpe(.4,.18,.5,1)
					return
				KEY_K:
					figura.recibir_impacto(3,false)
					return
				KEY_L:
					figura.animar_caida(.45)
					return
				KEY_R:
					_marcha_de_muestra = false
					_guardia_de_muestra = false
					figura.restaurar_pose()
					return
		match evento.keycode:
			KEY_RIGHT:
				seleccionar(indice+1)
				return
			KEY_LEFT:
				seleccionar(indice-1)
				return
			KEY_F:
				_referencia.visible = not _referencia.visible
				return
			KEY_B:
				var nativo: String = catalogo[indice].nativo
				OS.create_process(ejecutable_blender,[ProjectSettings.globalize_path(nativo)])
				return
	super._unhandled_key_input(evento)
