extends Node3D
## Estudio de acabado aislado. No crea Jugador, misiones, encuentros o recompensas.
const ACABADO := preload("res://herramientas/muestra_comic/acabado_comic.gd")
const MODELOS := "res://mundo/junco_muestra/modelos/"
## Grosor del contorno de personajes en píxeles, independiente de la distancia.
@export_range(0.0, 2.0, .1) var tinta_personajes := .85
## El entorno usa un borde menor para que la vegetación no se vuelva una mancha negra.
@export_range(0.0, 2.0, .1) var tinta_entorno := .55
## Intensidad de la luz principal de esta muestra.
@export var energia_sol := 1.05
var acabado: RefCounted
var camara: Camera3D
var ambiente: Environment
var portavoz: FiguraPortavoz
var pescador: FiguraHabitante
var comic := true
var vista := 0
var _centro := Vector3(0,1.4,-1)
var _distancia := 15.5
var _giro := .35
var _inclinacion := .33
var _estado: Label
var _boton_actual: Button
var _boton_comic: Button
var _panel: Control
var _sol: DirectionalLight3D
var _perfil_anterior := 1080
var _guardado_anterior := true
var _ruta_anterior := ""
var _escala_anterior := 1.0
var _msaa_anterior := Viewport.MSAA_DISABLED

func _ready() -> void:
	var guardado:=get_node("/root/Guardado")
	_guardado_anterior=guardado.automatico
	_ruta_anterior=guardado.ruta
	guardado.automatico=false
	guardado.ruta="user://muestra_comic_sin_partida.json"
	Interfaz.establecer_en_menu_principal(true)
	Sonido.silencio=true
	_perfil_anterior=Pixelado.alto_interno
	Pixelado.alto_interno=8640
	_escala_anterior=get_window().scaling_3d_scale
	_msaa_anterior=get_window().msaa_3d
	get_window().scaling_3d_scale=1.0
	get_window().msaa_3d=Viewport.MSAA_4X
	DisplayServer.window_set_title("Proyecto Emblema · Estudio 3D animé / cómic")
	acabado=ACABADO.new()
	_iluminar()
	_construir()
	camara=Camera3D.new()
	camara.fov=40
	camara.far=150
	add_child(camara)
	camara.current=true
	_interfaz()
	await get_tree().process_frame
	cambiar_vista(0)
	cambiar_acabado(true)
	if "--capturar-comic" in OS.get_cmdline_user_args():_capturar.call_deferred()

func _exit_tree() -> void:
	if is_instance_valid(acabado):acabado.aplicar(false)
	var guardado:=get_node_or_null("/root/Guardado")
	if guardado!=null:
		guardado.automatico=_guardado_anterior
		guardado.ruta=_ruta_anterior
	var pixelado:=get_node_or_null("/root/Pixelado")
	if pixelado!=null:pixelado.alto_interno=_perfil_anterior
	get_window().scaling_3d_scale=_escala_anterior
	get_window().msaa_3d=_msaa_anterior

func _iluminar() -> void:
	var mundo:=WorldEnvironment.new()
	ambiente=Environment.new()
	ambiente.background_mode=Environment.BG_COLOR
	ambiente.background_color=Color("bed7db")
	ambiente.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color=Color("b8cbdc")
	ambiente.ambient_light_energy=.55
	ambiente.tonemap_mode=Environment.TONE_MAPPER_LINEAR
	mundo.environment=ambiente
	add_child(mundo)
	_sol=DirectionalLight3D.new()
	_sol.rotation_degrees=Vector3(-48,-32,0)
	_sol.light_color=Color("fff2d8")
	_sol.light_energy=energia_sol
	_sol.shadow_enabled=true
	_sol.directional_shadow_max_distance=50
	add_child(_sol)

func _modelo(archivo: String, nombre: String, p: Vector3, escala:=Vector3.ONE, giro:=0.0, tinta:=.55) -> Node3D:
	var modelo: Node3D=load(MODELOS+archivo+".glb").instantiate()
	modelo.name=nombre
	add_child(modelo)
	modelo.position=p
	modelo.scale=escala
	modelo.rotation.y=giro
	acabado.registrar(modelo,tinta)
	return modelo

func _plano(nombre: String, p: Vector3, dimensiones: Vector2, color: Color) -> MeshInstance3D:
	var soporte:=Node3D.new()
	soporte.name=nombre
	add_child(soporte)
	var pieza:=MeshInstance3D.new()
	var plano:=PlaneMesh.new()
	plano.size=dimensiones
	pieza.mesh=plano
	var material:=StandardMaterial3D.new()
	material.albedo_color=color
	material.roughness=1.0
	pieza.material_override=material
	soporte.add_child(pieza)
	pieza.position=p
	acabado.registrar(soporte,0)
	return pieza

func _construir() -> void:
	_plano("Arena",Vector3(-22.5,-.03,-1),Vector2(60,70),Color("e4cea3"))
	var suelo:=get_node("Arena").get_child(0) as MeshInstance3D
	var material:=suelo.material_override as StandardMaterial3D
	# La textura existente aporta manchas suaves; el estilo no genera arte nuevo externo.
	material.albedo_texture=preload("res://mundo/junco_muestra/texturas/suelo_color.png")
	material.uv1_scale=Vector3(8,8,1)
	# Se registra de nuevo después de configurar la textura, sin modificar recursos compartidos.
	acabado.originales.pop_back()
	acabado.registrar(get_node("Arena"),0)
	acabado.originales.back().comic[0].set_shader_parameter("suavizar_textura",.72)
	_plano("Rio",Vector3(67.5,-.10,-1),Vector2(120,160),Color("518f9c"))
	for i in 9:
		var raya:=_plano("Reflejo%02d"%i,Vector3(9.2+(i%3)*2.3,-.085,-8+i*1.7),Vector2(1.5+(i%2),.035),Color("8ebfc1"))
		raya.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_modelo("CasaPrincipal","Casa",Vector3(-1,0,-5.8),Vector3.ONE*.62,.08,tinta_entorno)
	_modelo("ArbolCostero","Arbol",Vector3(-7,0,-4.4),Vector3.ONE*.72,0,0)
	_modelo("Muelle","Muelle",Vector3(7.1,0,-2.4),Vector3.ONE*.65,PI*.5,tinta_entorno)
	_modelo("BarcaCostera","Barca",Vector3(9.1,-.05,-2.2),Vector3.ONE*.85,.2,tinta_entorno)
	_modelo("SecaderoDeRed","Red",Vector3(4.7,0,-4.8),Vector3.ONE*.7,.1,tinta_entorno)
	_modelo("Cargas","Cargas",Vector3(3.7,0,-2.7),Vector3.ONE*.55,0,tinta_entorno)
	var azar:=RandomNumberGenerator.new()
	azar.seed=9122026
	for i in 13:
		var p:=Vector3(7.1+sin(i*1.5)*.2,0,-10+i*1.6)
		if absf(p.z+2.4)<3.5:continue
		_modelo("Roca","Roca%02d"%i,p,Vector3.ONE*azar.randf_range(.35,.75),azar.randf_range(-PI,PI),tinta_entorno)
	for i in 10:
		var p:=Vector3(-6.2+(i%4)*3.7,0,-7.3+(i/4)*5.5)
		if p.distance_to(Vector3(-1.5,0,1.5))<2.8:continue
		_modelo("Juncal","Juncos%02d"%i,p,Vector3.ONE*azar.randf_range(.45,.7),azar.randf_range(-PI,PI),0)
	_modelo("Matorral","Arbusto",Vector3(-5.5,0,2.5),Vector3.ONE*.65,0,0)
	portavoz=preload("res://jugador/modelos/portavoz_klaimyr.tscn").instantiate()
	portavoz.name="Portavoz"
	add_child(portavoz)
	portavoz.position=Vector3(-1.6,0,1.6)
	portavoz.rotation.y=PI+.12
	var arma:=ArmaDelGuerrero.new()
	arma.instalar(portavoz,"war_spear")
	acabado.registrar(portavoz,tinta_personajes)
	pescador=preload("res://personajes/modelos/habitantes/animados/pescador.tscn").instantiate()
	pescador.name="Pescador"
	pescador.ajustar_relieve=false
	add_child(pescador)
	pescador.position=Vector3(.9,0,1.1)
	pescador.rotation.y=PI-.3
	acabado.registrar(pescador,tinta_personajes)

func _interfaz() -> void:
	var capa:=CanvasLayer.new()
	add_child(capa)
	_panel=Control.new()
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	capa.add_child(_panel)
	var tema:=Theme.new()
	var fuente:=SystemFont.new()
	fuente.font_names=PackedStringArray(["Segoe UI"])
	tema.default_font=fuente
	tema.default_font_size=17
	_panel.theme=tema
	var normal:=StyleBoxFlat.new()
	normal.bg_color=Color("e5ddcf")
	normal.set_corner_radius_all(5)
	normal.content_margin_left=12
	normal.content_margin_right=12
	var activo:=normal.duplicate() as StyleBoxFlat
	activo.bg_color=Color("30465b")
	var sobre:=normal.duplicate() as StyleBoxFlat
	sobre.bg_color=Color("cbd9dc")
	tema.set_stylebox("normal","Button",normal)
	tema.set_stylebox("hover","Button",sobre)
	tema.set_stylebox("disabled","Button",activo)
	tema.set_color("font_color","Button",Color("30465b"))
	tema.set_color("font_disabled_color","Button",Color("fff6e6"))
	var cabecera:=Panel.new()
	cabecera.position=Vector2(22,14)
	cabecera.size=Vector2(620,104)
	cabecera.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var papel:=StyleBoxFlat.new()
	papel.bg_color=Color(.97,.94,.87,.96)
	papel.border_color=Color("506174")
	papel.set_border_width_all(1)
	papel.set_corner_radius_all(6)
	cabecera.add_theme_stylebox_override("panel",papel)
	_panel.add_child(cabecera)
	var titulo:=Label.new()
	titulo.text="SALBRUMA  /  ESTUDIO DE ACABADO"
	titulo.add_theme_font_size_override("font_size",25)
	titulo.add_theme_color_override("font_color",Color("273447"))
	titulo.position=Vector2(30,22)
	_panel.add_child(titulo)
	_estado=Label.new()
	_estado.position=Vector2(30,60)
	_estado.add_theme_color_override("font_color",Color("30465b"))
	_panel.add_child(_estado)
	var barra:=PanelContainer.new()
	barra.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	barra.offset_left=24
	barra.offset_right=-24
	barra.offset_top=-94
	barra.offset_bottom=-20
	var fondo:=StyleBoxFlat.new()
	fondo.bg_color=Color("f6eddb")
	fondo.border_color=Color("34475a")
	fondo.set_border_width_all(1)
	fondo.set_corner_radius_all(8)
	fondo.content_margin_left=16
	fondo.content_margin_right=16
	fondo.content_margin_top=12
	fondo.content_margin_bottom=10
	barra.add_theme_stylebox_override("panel",fondo)
	_panel.add_child(barra)
	var fila:=HBoxContainer.new()
	fila.add_theme_constant_override("separation",10)
	barra.add_child(fila)
	_boton_actual=_boton(fila,"1 · Actual",cambiar_acabado.bind(false))
	_boton_comic=_boton(fila,"2 · Cómic",cambiar_acabado.bind(true))
	for i in 3:_boton(fila,["Entorno","Personajes","Rostro"][i],cambiar_vista.bind(i))
	var ayuda:=Label.new()
	ayuda.text="Arrastrá con botón derecho · Rueda: zoom\nF: cambiar vista · Esc: salir"
	ayuda.add_theme_font_size_override("font_size",13)
	ayuda.add_theme_color_override("font_color",Color("405366"))
	fila.add_child(ayuda)

func _boton(padre: Node, texto: String, accion: Callable) -> Button:
	var boton:=Button.new()
	boton.text=texto
	boton.custom_minimum_size=Vector2(112,42)
	boton.pressed.connect(accion)
	padre.add_child(boton)
	return boton

func cambiar_acabado(activo: bool) -> void:
	comic=activo
	acabado.aplicar(comic)
	_boton_actual.disabled=not comic
	_boton_comic.disabled=comic
	_estado.text=("CÓMIC · Sombras por bandas, tinta fina y color pintado" if comic else "ACTUAL · Materiales originales de las mismas instancias")+"\nMisma geometría y cámara · Muestra independiente de la aventura"

func cambiar_vista(indice: int) -> void:
	vista=indice
	match indice:
		0:
			_centro=Vector3(0,1.5,-1.6);_distancia=18;_giro=.35;_inclinacion=.34
		1:
			_centro=Vector3(-.3,1.0,1.2);_distancia=6.5;_giro=.10;_inclinacion=.13
		2:
			_centro=Vector3(-1.6,1.48,1.6);_distancia=2.0;_giro=.24;_inclinacion=.08
	_encuadrar()

func _encuadrar() -> void:
	camara.position=_centro+Vector3(sin(_giro)*cos(_inclinacion),sin(_inclinacion),cos(_giro)*cos(_inclinacion))*_distancia
	camara.look_at(_centro)

func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_giro-=evento.relative.x*.005
		_inclinacion=clampf(_inclinacion+evento.relative.y*.004,-.1,1.1)
		_encuadrar()
	if evento is InputEventMouseButton and evento.pressed:
		if evento.button_index==MOUSE_BUTTON_WHEEL_UP:_distancia=maxf(.7,_distancia*.9)
		if evento.button_index==MOUSE_BUTTON_WHEEL_DOWN:_distancia=minf(35,_distancia*1.1)
		_encuadrar()
	if evento is InputEventKey and evento.pressed and not evento.echo:
		match evento.physical_keycode:
			KEY_1:cambiar_acabado(false)
			KEY_2:cambiar_acabado(true)
			KEY_F:cambiar_vista((vista+1)%3)
			KEY_ESCAPE:get_tree().quit()

func _capturar() -> void:
	for figura in [portavoz,pescador]:
		figura.set_process(false)
		figura.set_physics_process(false)
	var argumentos:=OS.get_cmdline_user_args()
	var salida:=argumentos[argumentos.find("--capturar-comic")+1]
	DirAccess.make_dir_recursive_absolute(salida)
	for n in [0,1,2]:
		cambiar_vista(n)
		for modo in [false,true]:
			cambiar_acabado(modo)
			for i in 8:await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(salida.path_join("%s_%s.png"%[["entorno","personajes","rostro"][n],"comic" if modo else "actual"]))
	get_tree().quit()
