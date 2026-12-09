extends Node3D
## Construcción recorrible independiente. No migra la aventura ni sus misiones.
const DISTRITO := preload("res://mundo/riscabruna_ciudad/distrito_urbano.gd")
const PASO := preload("res://mundo/paso_con_fundido.gd")
const PIEZAS := preload("res://mundo/edificios/interior_de_taberna.gd")
const TALLER := preload("res://mundo/mallas_de_entorno.gd")
## Futuro requisito de la misión 7. Vacío abre ambas mitades para revisar arquitectura.
@export var cadena_para_distrito_alto: CadenaDeEncargos
## Separación técnica para aislamiento visual; no es distancia del mapa regional.
@export var origen_distrito_alto := Vector3(-500,6,0)
var distritos: Array[Node3D] = []
var pasos: Array[BoteDeViaje] = []
var preparada := false
var datos: Dictionary
var _revision := false
var _ultimo_distrito := -1
var _perfil_anterior := 360
var _guardado_anterior := true
var _ruta_anterior := ""
var _silencio_anterior := false
@onready var jugador: Jugador = $Jugador
@onready var vista: Camera3D = $CamaraRevision

func _ready() -> void:
	_guardado_anterior = Guardado.automatico
	_ruta_anterior = Guardado.ruta
	Guardado.automatico = false
	Guardado.ruta = "user://revision_urbana_sin_partida.json"
	_silencio_anterior = Sonido.silencio
	Sonido.silencio = true
	_perfil_anterior = Pixelado.alto_interno
	Pixelado.alto_interno = 8640
	get_window().msaa_3d = Viewport.MSAA_4X
	Interfaz.establecer_en_menu_principal(false)
	Interfaz.establecer_mapa_disponible(false)
	datos = JSON.parse_string(FileAccess.get_file_as_string("res://mundo/riscabruna_ciudad/distribucion.json"))
	_iluminar()
	for letra in ["A","B"]:
		var distrito := DISTRITO.new()
		distrito.name = "CargaYOficios" if letra=="A" else "CanterosYAnclajes"
		distrito.identificador = letra
		distrito.datos = datos
		if letra=="B":distrito.position = origen_distrito_alto
		add_child(distrito)
		distritos.append(distrito)
	_conectar()
	_ayuda()
	DisplayServer.window_set_title("Proyecto Emblema · Riscabruna · Construcción urbana")
	reiniciar.call_deferred()
	preparada = true

func _exit_tree() -> void:
	Guardado.automatico = _guardado_anterior
	Guardado.ruta = _ruta_anterior
	Sonido.silencio = _silencio_anterior
	Pixelado.alto_interno = _perfil_anterior
	Interfaz.establecer_mapa_disponible(true)

func _iluminar() -> void:
	var ambiente := WorldEnvironment.new()
	ambiente.name = "AmbienteDeMontana"
	ambiente.environment = preload("res://mundo/junco/ambiente_junco.tres").duplicate(true)
	ambiente.environment.fog_density = .0005
	ambiente.environment.fog_light_color = Color("b7c3b8")
	add_child(ambiente)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-48,-32,0)
	sol.light_color = Color("fff0d8")
	sol.light_energy = 1.15
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 100
	add_child(sol)

func _entrada(padre: Node3D, nombre: String,p: Vector3,giro: float) -> Marker3D:
	var entrada := Marker3D.new()
	entrada.name = nombre
	entrada.position = p
	entrada.rotation.y = giro
	padre.add_child(entrada)
	return entrada

func _conectar() -> void:
	var a: Node3D = distritos[0]
	var b: Node3D = distritos[1]
	var volver_a := _entrada(a,"RetornoDesdeDistritoAlto",Vector3(15,1.45,0),-PI/2)
	var entrar_b := _entrada(b,"EntradaDesdeCarga",Vector3(-16,1.45,-10),-PI/2)
	_tunel(a,Vector3(3,1.25,0),false)
	_tunel(b,Vector3(-3,1.25,-10),true)
	_paso(a,"HaciaDistritoAlto",Vector3(3,1.25,7),entrar_b,cadena_para_distrito_alto)
	_paso(b,"RegresoACarga",Vector3(-3,1.25,-3),volver_a,null)
	_cartel_exterior(a,Vector3(137,1.25,0),"PASO DE LOS VIENTOS","Acceso reservado para la futura integración con la aventura.")
	_cartel_exterior(a,Vector3(63,1.25,58),"CANTERAS ESCALONADAS","El ramal de servicio queda accesible antes de abrir el distrito superior.")
	_cartel_exterior(a,Vector3(129,1.25,30),"GRUTA OLVIDADA","La conexión conserva el requisito de completar Albor cuando se integre la ciudad.")
	_cartel_exterior(b,Vector3(-141,1.25,-10),"CANTERAS ESCALONADAS","Atajo reservado: compartirá el requisito de apertura de la segunda mitad.")

func _paso(padre: Node3D,nombre: String,p: Vector3,destino: Marker3D,cadena: CadenaDeEncargos) -> void:
	var paso := PASO.new() as BoteDeViaje
	paso.name = nombre
	paso.position = p
	paso.destino = destino
	paso.cadena_requerida = cadena
	paso.set("mostrar_rotulo",false)
	paso.efecto_de_travesia = &"paso_roca"
	var zona := Interactuable.new()
	zona.name = "Interactuable"
	paso.add_child(zona)
	padre.add_child(paso)
	# Conserva el cierre visible del sistema; su colisión técnica impide saltar el requisito.
	var forma := paso.get_node("PasoCerrado").get_child(0) as CollisionShape3D
	var caja := forma.shape.duplicate() as BoxShape3D
	caja.size.y = 8
	forma.shape = caja
	forma.position.y = 4
	(paso.get_node("PasoCerrado") as StaticBody3D).add_to_group("sin_superficie_de_apoyo")
	pasos.append(paso)

func _tunel(padre: Node3D,p: Vector3,invertido: bool) -> void:
	var root := Node3D.new()
	root.name = "PasajeCubiertoConRecodo"
	root.position = p
	padre.add_child(root)
	var m := PIEZAS.materiales(Color("aea58e"),Color("9e6c50"))
	var t := TALLER.new()
	var s := -1.0 if invertido else 1.0
	for dato in [
		[Vector3(-s*3,2.25,3),Vector3(.6,4.5,14)],
		[Vector3(s*3,2.25,6),Vector3(.6,4.5,7)],
		[Vector3(0,2.25,10),Vector3(6.6,4.5,.6)],
		[Vector3(0,4.65,3),Vector3(6.8,.35,14)],
	]:
		t.bloque(dato[0],dato[1],m.piedra)
		PIEZAS.colision(root,"MuroDelPaso",dato[0],dato[1])
	t.bloque(Vector3(0,-.04,3),Vector3(6.3,.08,14),m.crema)
	t.terminar(root,"PiedraDelPasaje")

func _cartel_exterior(padre: Node3D,p: Vector3,texto: String,descripcion: String) -> void:
	var cartel := Node3D.new()
	cartel.name = texto.to_pascal_case()
	cartel.position = p
	padre.add_child(cartel)
	var rotulo := Label3D.new()
	rotulo.text = texto
	rotulo.position.y = 2.1
	rotulo.pixel_size = .008
	rotulo.font_size = 40
	cartel.add_child(rotulo)
	var zona := Interactuable.new()
	zona.name = "Interactuable"
	zona.accion = "Examinar el acceso"
	zona.position.y = 1.0
	var forma := CollisionShape3D.new()
	var esfera := SphereShape3D.new()
	esfera.radius = 2.2
	forma.shape = esfera
	zona.add_child(forma)
	zona.usado.connect(func(_actor: Jugador) -> void:Interfaz.mostrar_aviso_contextual(texto,descripcion))
	cartel.add_child(zona)

func reiniciar() -> void:
	if _revision:alternar_revision()
	jugador.teletransportar(Vector3(128,1.5,0))
	jugador.camara.distancia = 13
	jugador.camara.rotation.y = PI/2
	jugador.camara.get_node("Brazo").rotation.x = deg_to_rad(-35)
	jugador.camara.centrar()

func alternar_revision() -> void:
	_revision = not _revision
	if _revision:
		var i := 0 if distritos[0].contiene(jugador.global_position) else 1
		var centro: Vector3 = distritos[i].to_global(Vector3(71,1.25,3) if i==0 else Vector3(-71,1.25,-10))
		vista.position = centro+Vector3(76,105,102)
		vista.look_at(centro)
		vista.current = true
	else:jugador.camara.get_node("Brazo/Lente").make_current()
	jugador.set_physics_process(not _revision)
	jugador.camara.set_process(not _revision)
	jugador.camara.set_process_unhandled_input(not _revision)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(_delta: float) -> void:
	if not preparada:return
	var i := 0 if distritos[0].contiene(jugador.global_position) else 1
	if i==_ultimo_distrito:return
	_ultimo_distrito = i
	Interfaz.establecer_ubicacion("Riscabruna · "+("Carga y Oficios" if i==0 else "Canteros y Anclajes"),"Construcción urbana · Recorré las calles y los interiores.")

func _unhandled_key_input(evento: InputEvent) -> void:
	if not evento is InputEventKey or not evento.pressed or evento.echo:return
	if evento.physical_keycode==KEY_F6:alternar_revision()
	if evento.physical_keycode==KEY_F7:reiniciar()

func _ayuda() -> void:
	var capa := CanvasLayer.new()
	add_child(capa)
	var aviso := Label.new()
	aviso.text = "REVISIÓN URBANA · WASD: caminar · Shift: correr · E: hablar\nF6: plano de conjunto · F7: volver a la entrada · Dos distritos con fundido"
	aviso.position = Vector2(28,128)
	aviso.add_theme_font_size_override("font_size",15)
	aviso.add_theme_color_override("font_color",Color("fff4d7"))
	aviso.add_theme_color_override("font_shadow_color",Color("292f2c"))
	aviso.add_theme_constant_override("shadow_offset_x",2)
	aviso.add_theme_constant_override("shadow_offset_y",2)
	capa.add_child(aviso)
