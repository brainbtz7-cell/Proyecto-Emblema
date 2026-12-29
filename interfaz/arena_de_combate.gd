class_name ArenaDeCombate
extends SubViewportContainer
## Presentación 3D con decorado del lugar de origen y cuerpos de exploración intactos.

## Posiciones relativas X/Z: oeste es -X; norte es -Z.
@export var posicion_propia := Vector3(-2.6, 0, 2.2)
@export var posicion_rival := Vector3(2.6, 0, -2.2)
@export var posicion_camara := Vector3(0, 6.4, 10.8)
@export var mira := Vector3(0, .7, 0)
## Eleva el encuadre del Domador para que su guardia no quede bajo el panel inferior.
@export_range(0,1.5,.05) var reserva_hud_latigo:=.8
## Las guardias recibidas también deben quedar completas por encima del panel de acciones.
@export_range(0,1.5,.05) var reserva_hud_equipo:=.8
@export_range(1, 8) var tamano_pixel := 2
## Campo de visión de la cámara del duelo.
@export var apertura := 38.0
## Alcance del decorado copiado, en metros.
@export var radio_de_entorno := 70.0
## Sitio del compañero junto al Domador, sin ocupar la casilla del protagonista.
@export var desplazamiento_companero := Vector3(-1.2,0,-.3)

var vista: SubViewport
var camara: Camera3D
var escenario: Node3D
var modelo_propio: Node3D
var modelo_rival: Node3D
var companero_domador: Node3D
## Paso máximo en los ataques del protagonista, en metros de la arena.
@export_range(0.0,1.0,.05) var paso_protagonista := .45
var arma_propia: ArmaDelGuerrero
var marca: MeshInstance3D
var entorno: EntornoDeCombate
var _camara_origen: Camera3D
var _capas_origen := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	stretch = true
	stretch_shrink = tamano_pixel
	vista = SubViewport.new()
	vista.own_world_3d = true
	vista.render_target_update_mode = SubViewport.UPDATE_WHEN_PARENT_VISIBLE
	add_child(vista)
	escenario = Node3D.new()
	vista.add_child(escenario)
	entorno = EntornoDeCombate.new()
	escenario.add_child(entorno)
	camara = Camera3D.new()
	camara.fov = apertura
	vista.add_child(camara)
	camara.current = true
	marca = MeshInstance3D.new()
	var aro := TorusMesh.new()
	aro.inner_radius = .43
	aro.outer_radius = .49
	aro.rings = 24
	aro.ring_segments = 8
	marca.mesh = aro
	var dorado := StandardMaterial3D.new()
	dorado.albedo_color = Color("efc776")
	dorado.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	marca.material_override = dorado
	marca.visible = false
	escenario.add_child(marca)

var contexto: Node3D

func crear_contexto() -> Node3D:
	contexto=Node3D.new()
	contexto.name="ContextoDelEncuentro"
	escenario.add_child(contexto)
	return contexto

func presentar(propio: Node3D, rival: Node3D, arma := "") -> void:
	limpiar()
	var definido := not preload("res://mundo/perfil_visual_regional.gd").perfil_en(propio,propio.global_position).is_empty()
	stretch_shrink = 1 if definido else tamano_pixel
	vista.msaa_3d = Viewport.MSAA_4X if definido else Viewport.MSAA_DISABLED
	# El perfil visual del rival puede ampliar el encuadre sin tocar la cámara de exploración.
	var encuadre: Dictionary=rival.get_meta("encuadre_combate",{})
	var camara_del_encuentro: Vector3=encuadre.get("camara",posicion_camara)
	var mira_del_encuentro: Vector3=encuadre.get("mira",mira)
	if arma=="whip":mira_del_encuentro.y-=reserva_hud_latigo
	elif ArmaDelGuerrero.ARMAS.has(arma) or arma in ["mace_shield","scepter_shield"]:mira_del_encuentro.y-=reserva_hud_equipo
	var centro: Vector3=encuadre.get("centro",(propio.global_position+rival.global_position)*.5)
	var puntos: Array[Vector3] = [centro + encuadre.get("propio",posicion_propia), centro + encuadre.get("rival",posicion_rival)]
	entorno.radio = radio_de_entorno
	entorno.preparar(propio, rival, vista, centro + camara_del_encuentro, puntos,centro)
	puntos[0].y = entorno.altura(puntos[0].x, puntos[0].z, centro.y)
	puntos[1].y = entorno.altura(puntos[1].x, puntos[1].z, centro.y)
	modelo_propio = propio.duplicate() as Node3D
	modelo_propio.set_meta("paso_de_combate",paso_protagonista)
	modelo_rival = rival.duplicate() as Node3D
	# El equipo de exploración se vuelve a crear con referencias a los brazos de la copia.
	for equipo in modelo_propio.find_children("*", "Node3D", true, false):
		if is_instance_valid(equipo) and equipo is ArmaDelGuerrero:
			equipo.get_parent().remove_child(equipo)
			equipo.free()
	escenario.add_child(modelo_propio)
	escenario.add_child(modelo_rival)
	if (ArmaDelGuerrero.ARMAS.has(arma) or arma in ["mace_shield","scepter_shield"]) and modelo_propio is FiguraKlaimyr:
		arma_propia = ArmaDelGuerrero.new()
		arma_propia.instalar(modelo_propio, arma)
		if arma=="whip" and modelo_propio.has_method("activar_guardia_latigo"):modelo_propio.activar_guardia_latigo(true)
		elif modelo_propio.has_method("activar_guardia_equipo"):modelo_propio.activar_guardia_equipo(arma)
	modelo_propio.position = puntos[0]
	modelo_rival.position = puntos[1]
	modelo_propio.rotation = Vector3.ZERO
	modelo_rival.rotation = Vector3.ZERO
	modelo_propio.look_at(Vector3(puntos[1].x, puntos[0].y, puntos[1].z))
	modelo_rival.look_at(Vector3(puntos[0].x, puntos[1].y, puntos[0].z))
	if modelo_rival.has_method("activar_equipo_del_duelo"):modelo_rival.activar_equipo_del_duelo()
	if arma=="whip" and propio.get_meta("whiskerwolf_reclutado",true):
		companero_domador = load("res://fauna/companeros/figura_whiskerwolf.gd").new()
		var nombre := str(propio.get_meta("nombre_whiskerwolf", ""))
		if not nombre.is_empty():
			var rotulo := preload("res://interfaz/rotulo_de_acompanante.gd").crear()
			rotulo.text = nombre
			companero_domador.add_child(rotulo)
		companero_domador.name = "WhiskerwolfEnCombate"
		escenario.add_child(companero_domador)
		_colocar_al_lado_del_jugador(companero_domador)
	camara.position = centro + camara_del_encuentro
	camara.position.y = maxf(camara.position.y, entorno.altura(camara.position.x, camara.position.z, centro.y) + 3)
	camara.look_at(Vector3(centro.x, (puntos[0].y + puntos[1].y) * .5, centro.z) + mira_del_encuentro)
	marca.position = puntos[1] + Vector3.UP * .035
	marca.visible = true
	# El mundo de exploración sigue procesando; solo evitamos dibujarlo detrás del duelo.
	_camara_origen = propio.get_viewport().get_camera_3d()
	if _camara_origen != null:
		_capas_origen = _camara_origen.cull_mask
		_camara_origen.cull_mask = 0

func mostrar_animal_del_rescate() -> void:
	var rescatado: Node3D = load("res://fauna/companeros/figura_whiskerwolf.gd").new()
	rescatado.name = "AnimalAcorraladoEnCombate"
	crear_contexto().add_child(rescatado)
	_colocar_al_lado_del_jugador(rescatado)
	rescatado.asustarse(true)

func _colocar_al_lado_del_jugador(animal: Node3D) -> void:
	animal.position = modelo_propio.position + desplazamiento_companero
	animal.position.y = entorno.altura(animal.position.x,animal.position.z,modelo_propio.position.y)
	animal.look_at(Vector3(modelo_rival.position.x,animal.position.y,modelo_rival.position.z))

func limpiar() -> void:
	if is_instance_valid(contexto):contexto.queue_free()
	contexto=null
	if is_instance_valid(_camara_origen):
		_camara_origen.cull_mask = _capas_origen
	_camara_origen = null
	if is_instance_valid(marca):
		marca.visible = false
	for modelo in [modelo_propio, modelo_rival, companero_domador]:
		if is_instance_valid(modelo):
			modelo.get_parent().remove_child(modelo)
			modelo.queue_free()
	arma_propia = null
	modelo_propio = null
	modelo_rival = null
	companero_domador = null
	if is_instance_valid(entorno):
		entorno.limpiar()

func _exit_tree() -> void:
	if is_instance_valid(_camara_origen):
		_camara_origen.cull_mask = _capas_origen
