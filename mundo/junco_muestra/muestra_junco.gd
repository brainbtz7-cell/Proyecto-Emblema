@tool
extends Node3D
## Muestra gráfica aislada: no sustituye Junco ni modifica los parámetros de la aventura.
## Densidad y semilla quedan abiertas para revisar la composición en el Inspector.
## Semilla local de la vegetación y las rocas; no altera la geografía de Salbruma.
@export var semilla := 3122026
## Cantidad relativa de macizos en los bordes, manteniendo libres calle y solares.
@export_range(.3,1.7,.1) var densidad_de_bordes := 1.0
## Intensidad del sol de la muestra.
@export var energia_del_sol := 1.25
## Tinte cálido de la iluminación directa.
@export var color_del_sol := Color("fff0d5")
var _azar := RandomNumberGenerator.new()
var _perfil_anterior := 360
var _msaa_anterior := Viewport.MSAA_DISABLED
var _escalado_anterior := Viewport.SCALING_3D_MODE_NEAREST
var _atajos_pixelado := true
var _guardado_anterior := true
var _ruta_anterior := ""
var _mapa_anterior := true
var _conjunto := false
var _instancias: Dictionary = {}
@onready var jugador: CharacterBody3D = $Jugador
@onready var terreno: StaticBody3D = $Terreno

func _ready() -> void:
	_azar.seed = semilla
	_iluminar()
	_ambientar()
	$VistaConjunto.look_at(Vector3(0,1,-3))
	if Engine.is_editor_hint():return
	_perfil_anterior = Pixelado.alto_interno
	_msaa_anterior = get_window().msaa_3d
	_escalado_anterior = get_window().scaling_3d_mode
	_atajos_pixelado = Pixelado.is_processing_unhandled_key_input()
	Pixelado.set_process_unhandled_key_input(false)
	Pixelado.alto_interno = 8640
	get_window().scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	get_window().msaa_3d = Viewport.MSAA_4X
	_guardado_anterior = Guardado.automatico
	_ruta_anterior = Guardado.ruta
	_mapa_anterior = Interfaz._mapa.visible
	Guardado.automatico = false
	Guardado.ruta = "res://.godot/muestra_junco_%d.json"%OS.get_process_id()
	Interfaz.establecer_en_menu_principal(false)
	Interfaz.establecer_mapa_disponible(false)
	Interfaz.establecer_ubicacion("Junco · Etapa 1","Muestra gráfica · Recorré el sendero y la galería.")
	Interfaz.brujula.modulate.a = 0.0
	_cartel()
	reiniciar.call_deferred()

func _exit_tree() -> void:
	if Engine.is_editor_hint():return
	Pixelado.alto_interno = _perfil_anterior
	Pixelado.set_process_unhandled_key_input(_atajos_pixelado)
	get_window().msaa_3d = _msaa_anterior
	get_window().scaling_3d_mode = _escalado_anterior
	Guardado.automatico = _guardado_anterior
	Guardado.ruta = _ruta_anterior
	Interfaz.establecer_mapa_disponible(_mapa_anterior)
	Interfaz.brujula.modulate.a = 1.0

func reiniciar() -> void:
	jugador.teletransportar(Vector3(-10,terreno.altura_en(-10,9)+.1,9))
	jugador.camara.distancia = 13.0
	jugador.camara.rotation.y = 0
	jugador.camara.get_node("Brazo").rotation.x = deg_to_rad(-55)
	jugador.camara.centrar()
	if _conjunto:alternar_conjunto()

func alternar_conjunto() -> void:
	_conjunto = not _conjunto
	$VistaConjunto.current = _conjunto
	jugador.set_physics_process(not _conjunto)
	jugador.camara.set_process(not _conjunto)
	jugador.camara.set_process_unhandled_input(not _conjunto)
	if not _conjunto:jugador.camara.get_node("Brazo/Lente").make_current()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _unhandled_key_input(evento: InputEvent) -> void:
	if Engine.is_editor_hint() or not evento.is_pressed() or evento.is_echo():return
	if evento is InputEventKey and evento.keycode == KEY_F8:alternar_conjunto()
	if evento is InputEventKey and evento.keycode == KEY_F7:reiniciar()

func _cartel() -> void:
	var lienzo := CanvasLayer.new()
	lienzo.name = "GuiaDeMuestra"
	add_child(lienzo)
	var panel := PanelContainer.new()
	panel.position = Vector2(22,605)
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(.07,.10,.10,.86)
	estilo.border_color = Color("b6aa7d")
	estilo.set_border_width_all(1)
	estilo.content_margin_left = 16
	estilo.content_margin_right = 16
	estilo.content_margin_top = 10
	estilo.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel",estilo)
	lienzo.add_child(panel)
	var texto := Label.new()
	texto.text = "JUNCO · ESTUDIO DE ETAPA 1\nWASD · Recorrer   /   Ratón y rueda · Cámara\nF8 · Vista de conjunto   /   F7 · Volver a la entrada\nMuestra independiente · sin progreso de aventura"
	texto.add_theme_font_size_override("font_size",15)
	texto.add_theme_color_override("font_color",Color("e2dcc4"))
	panel.add_child(texto)

func _iluminar() -> void:
	var entorno := WorldEnvironment.new()
	entorno.name = "LuzCostera"
	var ambiente := Environment.new()
	var cielo := Sky.new()
	var cielo_mat := ProceduralSkyMaterial.new()
	cielo_mat.sky_top_color = Color("849da5")
	cielo_mat.sky_horizon_color = Color("cad2c6")
	cielo_mat.ground_bottom_color = Color("7c816c")
	cielo_mat.ground_horizon_color = Color("cad2c6")
	cielo.sky_material = cielo_mat
	ambiente.sky = cielo
	ambiente.background_mode = Environment.BG_SKY
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color("c1cfda")
	ambiente.ambient_light_energy = .30
	ambiente.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	ambiente.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	ambiente.tonemap_exposure = .9
	# SSAO produce bloques negros con MSAA en la RX 580 de prueba; sombras físicas activas.
	ambiente.ssao_enabled = false
	ambiente.ssao_radius = 1.1
	ambiente.ssao_intensity = 1.1
	ambiente.ssao_light_affect = .12
	ambiente.ssao_detail = .7
	ambiente.fog_enabled = true
	ambiente.fog_light_color = Color("aebbae")
	ambiente.fog_density = .0007
	entorno.environment = ambiente
	add_child(entorno)
	var sol := DirectionalLight3D.new()
	sol.name = "SolDeTarde"
	sol.rotation_degrees = Vector3(-48,-32,0)
	sol.light_color = color_del_sol
	sol.light_energy = energia_del_sol
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 100
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sol.shadow_blur = 1.8
	add_child(sol)

func _modelo(nombre: String) -> Node3D:
	if not _instancias.has(nombre):_instancias[nombre] = load("res://mundo/junco_muestra/modelos/%s.glb"%nombre)
	return (_instancias[nombre] as PackedScene).instantiate() as Node3D

func _prop(nombre: String,grupo: String,p: Vector2,escala := 1.0,giro := 0.0) -> Node3D:
	if nombre=="Valla":
		var eje := Vector3.RIGHT.rotated(Vector3.UP,giro)*1.13*escala
		var centro := Vector3(p.x,0,p.y)
		for casa: Node3D in $Arquitectura.get_children():
			if not preload("res://mundo/junco_muestra/separacion_de_vallas.gd").libre(casa,centro-eje,centro+eje):return null
	var nodo := _modelo(nombre)
	nodo.name = "%s_%d"%[nombre,get_node(grupo).get_child_count()]
	nodo.position = Vector3(p.x,terreno.altura_en(p.x,p.y),p.y)
	nodo.rotation.y = giro
	nodo.scale = Vector3.ONE*escala
	get_node(grupo).add_child(nodo)
	return nodo

func _colision_redonda(nodo: Node3D,radio: float,alto: float) -> void:
	var cuerpo := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var cilindro := CylinderShape3D.new()
	cilindro.radius = radio
	cilindro.height = alto
	forma.shape = cilindro
	forma.position.y = alto*.5
	nodo.add_child(cuerpo)
	cuerpo.add_child(forma)

func _ambientar() -> void:
	var agua := MeshInstance3D.new()
	agua.name = "Agua"
	agua.position.y = -.12
	var plano := PlaneMesh.new()
	plano.size = Vector2(200,200)
	agua.mesh = plano
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("688c8a")
	material.roughness = .38
	material.metallic = .0
	material.normal_enabled = true
	material.normal_texture = preload("res://mundo/junco_muestra/texturas/suelo_normal.png")
	material.normal_scale = .12
	material.uv1_scale = Vector3(8,8,8)
	agua.material_override = material
	add_child(agua)
	# Bordes rocosos visibles y discontinuos: la calle permanece abierta en ambos extremos.
	for i in 54:
		var x := _azar.randf_range(-31,31)
		var z := _azar.randf_range(-22,-19) if i<27 else _azar.randf_range(18,22)
		var roca := _prop("Roca","Rocas",Vector2(x,z),_azar.randf_range(.85,2.2),_azar.randf()*TAU)
		_colision_redonda(roca,.7,.7)
	for p: Vector2 in [Vector2(-23,-10),Vector2(22,-8),Vector2(-19,1),Vector2(18,2),Vector2(-9,16),Vector2(7,17)]:
		var roca := _prop("Roca","Rocas",p,1.15,_azar.randf()*TAU)
		_colision_redonda(roca,.7,.7)
	for p: Vector2 in [Vector2(-24,-16),Vector2(-20,-20),Vector2(-9,-20),Vector2(9,-20),Vector2(23,-17),Vector2(27,-8),Vector2(-29,-2),Vector2(-26,19),Vector2(24,19)]:
		var arbol := _prop("ArbolCostero","Vegetacion",p,_azar.randf_range(1.2,1.65),_azar.randf()*TAU)
		_colision_redonda(arbol,.27,2.7)
	for p: Vector2 in [Vector2(-6,-18),Vector2(5,-19),Vector2(17,-21),Vector2(-26,-13)]:
		_prop("ArbolCostero","Vegetacion",p,_azar.randf_range(1.5,1.9),_azar.randf()*TAU)
	# Macizos coherentes en los bordes: manchas de vegetación, no copias sobre la calle.
	for i in int(190*densidad_de_bordes):
		var p := Vector2(_azar.randf_range(-30,30),_azar.randf_range(-21,-16) if i<95 else _azar.randf_range(16,21))
		if admite_vegetacion(p):_prop("Matorral","Vegetacion",p,_azar.randf_range(.65,1.4),_azar.randf()*TAU)
	for i in int(180*densidad_de_bordes):
		var p := Vector2(_azar.randf_range(-32,32),_azar.randf_range(-23,23))
		if not admite_vegetacion(p):continue
		_prop("Matorral","Vegetacion",p,_azar.randf_range(.4,1.05),_azar.randf()*TAU)
	for i in int(220*densidad_de_bordes):
		var p := Vector2(_azar.randf_range(-34,34),_azar.randf_range(-25,24))
		if not admite_vegetacion(p) or terreno.altura_en(p.x,p.y)>.15:continue
		_prop("Juncal","Vegetacion",p,_azar.randf_range(.55,1.1),_azar.randf()*TAU)
	# Cercos marcan solares y entrada sin cortar el camino ni los accesos de las escaleras.
	for x in [-21,-19,-17,-15,-13,11,13,15,17,19,21]:_prop("Valla","CercosYOficios",Vector2(x,-5),1.0)
	for x in [-24,-22,-20,20,22,24]:_prop("Valla","CercosYOficios",Vector2(x,14),1.0)
	for p: Vector2 in [Vector2(-7,0),Vector2(7,0),Vector2(-17,-8),Vector2(17,-7)]:
		_prop("Cargas","CercosYOficios",p,.9,_azar.randf()*TAU)
	# Guijarros agrupados junto al camino, nunca una alfombra uniforme en el paso.
	for i in 100:
		var p := Vector2(_azar.randf_range(-29,29),_azar.randf_range(3,16))
		if absf(p.y-(8+sin(p.x*.12)*1.2))<3.1:continue
		_prop("Roca","Rocas",p,_azar.randf_range(.055,.17),_azar.randf()*TAU)

func admite_vegetacion(p: Vector2) -> bool:
	if absf(p.y-(8+sin(p.x*.12)*1.2))<4.5:return false
	if absf(p.x)<9.2 and p.y>-9 and p.y<6:return false
	for solar: Vector3 in [Vector3(-14,-13,6),Vector3(14,-11,6)]:
		if absf(p.x-solar.x)<solar.z and absf(p.y-solar.y)<solar.z:return false
	return true
