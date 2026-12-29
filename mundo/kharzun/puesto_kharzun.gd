extends Node3D
signal usado(jugador: Jugador)
@export var titulo := "Instructor"
@export var accion := "Hablar"
## Opcional: conserva el figurante actual si no hay un diseño específico aprobado.
@export var modelo: PackedScene
var velocidad_narrativa := Vector3.ZERO
var zona: Interactuable
var rotulo: Label3D
var figura: Node3D
var punto_de_trabajo: Marker3D
var _girando := false
var _giro_objetivo := 0.0
var _oculto_por_interfaz:=false
var _marca_dialogo: Sprite3D
var _dialogo_pendiente: StringName
var _dialogos_vistos := PackedStringArray()
var _tiempo_marca := 0.0

func _ready() -> void:
	add_to_group("personajes_con_nombre")
	add_to_group("persistentes")
	var recurso: PackedScene=modelo if modelo!=null else load("res://personajes/modelos/klaimyr/bandido_robusto_jugable.tscn")
	figura=recurso.instantiate()
	figura.name="Modelo";figura.rotation.y=PI;add_child(figura)
	zona=Interactuable.new();zona.name="Interactuable";zona.accion=accion
	var forma:=CollisionShape3D.new();var esfera:=SphereShape3D.new();esfera.radius=1.4;forma.shape=esfera;forma.position.y=.8;zona.add_child(forma);add_child(zona)
	zona.usado.connect(func(jugador: Jugador) -> void:usado.emit(jugador))
	rotulo=Label3D.new();rotulo.text=titulo;rotulo.position.y=2.5;rotulo.font=preload("res://interfaz/fuentes/cormorant_garamond.ttf");rotulo.font_size=36;rotulo.pixel_size=.005;rotulo.billboard=BaseMaterial3D.BILLBOARD_ENABLED;add_child(rotulo)
	_marca_dialogo=crear_marca_dialogo(3.1)
	add_child(_marca_dialogo)

static func crear_marca_dialogo(altura: float) -> Sprite3D:
	var marca:=Sprite3D.new()
	marca.name="GloboDeDialogo"
	marca.texture=preload("res://personajes/globo_de_encargo.svg")
	marca.position.y=altura
	marca.pixel_size=.04
	marca.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	marca.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	marca.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	marca.hide()
	return marca

func _process(delta: float) -> void:
	_tiempo_marca+=delta
	_marca_dialogo.position.y=3.1+sin(_tiempo_marca*3.0)*.06
	if Interfaz.dialogo.abierto or Interfaz.en_secuencia:
		if rotulo.visible:rotulo.hide();_oculto_por_interfaz=true
	elif _oculto_por_interfaz:rotulo.show();_oculto_por_interfaz=false
	_actualizar_marca()
	if figura.has_method("animar_conversacion"):
		var habla := Interfaz.dialogo._nombre.text if Interfaz.dialogo.abierto else ""
		figura.animar_conversacion((titulo.begins_with("Veterano") and habla=="Veterano de Guerra")
			or (punto_de_trabajo!=null and habla==titulo))
		if punto_de_trabajo!=null and figura.has_method("animar_trabajo"):
			var jugador := get_tree().get_first_node_in_group("protagonista") as Node3D
			var atiende := habla==titulo and jugador!=null
			mirar_hacia(jugador.global_position if atiende else punto_de_trabajo.global_position,true)
			figura.animar_trabajo(punto_de_trabajo,not Interfaz.dialogo.abierto and not Interfaz.en_travesia)
	if _girando:
		figura.global_rotation.y=rotate_toward(figura.global_rotation.y,_giro_objetivo,minf(delta,.05)*3.4)
		_girando=absf(angle_difference(figura.global_rotation.y,_giro_objetivo))>.002
	var camara:=get_viewport().get_camera_3d()
	if camara!=null:rotulo.scale=Vector3.ONE*clampf(camara.global_position.distance_to(rotulo.global_position)/6.0,.35,1.0)
	if figura.has_method("animar"):figura.animar(delta,velocidad_narrativa,5.5,true,velocidad_narrativa.normalized() if velocidad_narrativa.length_squared()>.001 else Vector3.BACK)
func habilitar(valor: bool) -> void:
	zona.disponible=valor
	rotulo.text=titulo
	_actualizar_marca()

func indicar_dialogo(clave: StringName) -> void:
	_dialogo_pendiente=clave
	_actualizar_marca()

## Se llama después de confirmar que la conversación puede empezar.
func atender_dialogo() -> bool:
	if _dialogo_pendiente==&"" or _dialogos_vistos.has(String(_dialogo_pendiente)):return false
	_dialogos_vistos.append(String(_dialogo_pendiente))
	_actualizar_marca()
	return true

func _actualizar_marca() -> void:
	_marca_dialogo.visible=zona.disponible and _dialogo_pendiente!=&"" and not _dialogos_vistos.has(String(_dialogo_pendiente)) and not Interfaz.dialogo.abierto and not Interfaz.en_secuencia

func a_diccionario() -> Dictionary:
	return {"dialogos_vistos":Array(_dialogos_vistos)}

func desde_diccionario(datos: Dictionary) -> void:
	var vistos: Variant=datos.get("dialogos_vistos",[])
	if vistos is Array and vistos.all(func(clave: Variant) -> bool:return clave is String):
		_dialogos_vistos=PackedStringArray(vistos)
		_actualizar_marca()

func mirar_hacia(destino: Vector3,gradual := false) -> void:
	var diferencia := destino-figura.global_position
	if Vector2(diferencia.x,diferencia.z).length_squared()<=.001:return
	_giro_objetivo=atan2(-diferencia.x,-diferencia.z)
	_girando=gradual
	if not gradual:figura.global_rotation.y=_giro_objetivo

func indicar_camino(destino: Vector3) -> void:
	if figura.has_method("indicar_camino"):figura.indicar_camino(destino)
