@tool
extends Node3D
## Dos pasos: examinar descubre el hueco; recoger entrega una sola recompensa persistente.
## Clave única por hallazgo, independiente del nombre o posición del nodo.
@export var clave := "bajios_arbusto_01"
## Recompensa editable; no se entrega al entrar al escenario ni al descubrir el hueco.
@export var recompensa: Consumible = preload("res://objetos/consumibles/curacion_prueba.tres")
## Unidades del mismo premio, sin cofre ni segundo botín.
@export_range(1, 99) var cantidad := 1
## Relieve existente: se apoya la decoración sin modificar su geometría ni colisión.
@export var terreno: Terreno
## Desvío local X/Z desde el sendero hasta el arbusto. Se puede recolocar en el Inspector.
@export var desvio: Array[Vector2] = [Vector2(-2,-11),Vector2(-3,-6),Vector2(-1,-3),Vector2.ZERO]
## Ancho del claro transitable entre las matas.
@export_range(.5, 3, .1) var ancho_del_desvio := 1.7
## Reconstruye la decoración al recolocar el desvío o el arbusto en el editor.
@export_tool_button("Actualizar decoración", "Reload") var _boton_actualizar := _regenerar

var revelado := false
var _jugador: Node3D
var _cubierta: Node3D
var _hueco: MeshInstance3D
var _premio: Node3D
@onready var _zona: Area3D = $Interactuable

func _ready() -> void:
	if terreno:global_position.y = terreno.altura_en(global_position.x,global_position.z)
	_generar_visual()
	if Engine.is_editor_hint():
		_zona.set("disponible",false)
		return
	add_to_group("persistentes")
	_jugador = get_tree().get_first_node_in_group("protagonista") as Node3D
	if _jugador!=null:_jugador.consumibles.cambiado.connect(_actualizar)
	_zona.usado.connect(_interactuar)
	_actualizar()

func _regenerar() -> void:
	if not is_inside_tree():return
	if terreno:global_position.y = terreno.altura_en(global_position.x,global_position.z)
	_generar_visual()
	if not Engine.is_editor_hint():_actualizar()

func _interactuar(jugador: Node3D) -> void:
	if not is_instance_valid(jugador) or not _zona.disponible or Interfaz.combate.visible:return
	if global_position.distance_to(jugador.global_position)>2.8:return
	if not revelado:
		revelado = true
		_actualizar()
		Guardado.solicitar_guardado()
		return
	if recompensa!=null and jugador.consumibles.reclamar(clave,recompensa.id,cantidad):
		_actualizar()
		Guardado.solicitar_guardado()
		Interfaz.mostrar_hallazgo(recompensa.nombre,cantidad)

func _actualizar() -> void:
	var recogido: bool = is_instance_valid(_jugador) and _jugador.consumibles.recogido(clave)
	if recogido:revelado = true
	_hueco.visible = revelado
	_premio.visible = revelado and not recogido
	_cubierta.position = Vector3(.85,.05,-.35) if revelado else Vector3.ZERO
	_cubierta.rotation.z = -.45 if revelado else 0.0
	_zona.disponible = not recogido and recompensa!=null
	_zona.accion = "Recoger "+recompensa.nombre if revelado and recompensa!=null else "Examinar raíces expuestas"

func a_diccionario() -> Dictionary:
	return {"revelado":revelado}

func desde_diccionario(datos: Dictionary) -> void:
	# Un recibo del jugador prevalece aunque falte el estado local del secreto.
	var estado: Variant = datos.get("revelado",false)
	revelado = estado is bool and estado
	_actualizar()

func despeja_pasto_en(punto: Vector3) -> bool:
	var local := to_local(punto)
	var plano := Vector2(local.x,local.z)
	if plano.length_squared()<2.2*2.2:return true
	for i in range(1,desvio.size()):
		var cerca := Geometry2D.get_closest_point_to_segment(plano,desvio[i-1],desvio[i])
		if cerca.distance_squared_to(plano)<pow(ancho_del_desvio*.5,2):return true
	return false

func limites_del_desvio() -> Rect2:
	var centro := Vector2(global_position.x,global_position.z)
	var limites := Rect2(centro,Vector2.ZERO)
	for punto: Vector2 in desvio:
		var mundo := to_global(Vector3(punto.x,0,punto.y))
		limites = limites.expand(Vector2(mundo.x,mundo.z))
	return limites.grow(maxf(2.2,ancho_del_desvio))

func _material(color: String) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/toon.gdshader")
	material.set_shader_parameter("color",Color(color))
	return material

func _apoyado(punto: Vector3) -> Vector3:
	if terreno:
		var mundo := to_global(punto)
		mundo.y = terreno.altura_en(mundo.x,mundo.z)+punto.y
		return to_local(mundo)
	return punto

func _malla(padre: Node3D, nombre: String, forma: Mesh, material: Material, posicion := Vector3.ZERO) -> MeshInstance3D:
	var vista := MeshInstance3D.new()
	vista.name = nombre
	vista.mesh = forma
	vista.material_override = material
	vista.position = posicion
	padre.add_child(vista,true)
	return vista

func _mata(padre: Node3D, punto: Vector3, tamano: Vector3, material: Material) -> void:
	var forma := SphereMesh.new()
	forma.radial_segments = 8
	forma.rings = 4
	var vista := _malla(padre,"Follaje",forma,material,punto)
	vista.scale = tamano

func _parche(padre: Node3D, nombre: String, centro: Vector2, radio: float, material: Material, altura := .025, interior := 0.0) -> MeshInstance3D:
	var superficie := SurfaceTool.new()
	superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 24:
		var a := Vector2(cos(TAU*i/24.0),sin(TAU*i/24.0))
		var b := Vector2(cos(TAU*(i+1)/24.0),sin(TAU*(i+1)/24.0))
		var puntos := [centro+a*radio,centro+a*interior,centro+b*radio,centro+b*radio,centro+a*interior,centro+b*interior]
		if is_zero_approx(interior):puntos.resize(3)
		for p: Vector2 in puntos:
			superficie.add_vertex(_apoyado(Vector3(p.x,altura,p.y)))
	superficie.generate_normals()
	return _malla(padre,nombre,superficie.commit(),material)

func _generar_visual() -> void:
	var visual: Node3D = $Visual
	for hijo in visual.get_children():hijo.free()
	var hojas := _material("69794b")
	var sombra := _material("50633f")
	var barro := _material("78634b")
	var raiz := _material("78634d")
	var borde := _material("5d4b38")
	_cubierta = Node3D.new()
	_cubierta.name = "Arbusto"
	visual.add_child(_cubierta)
	for i in 7:
		var angulo := i*TAU/7.0
		_mata(_cubierta,Vector3(cos(angulo)*.37,.58+float(i%3)*.09,sin(angulo)*.3),Vector3(.82,.67,.76),hojas if i%2==0 else sombra)
	var contexto := Node3D.new()
	contexto.name = "MatasVecinas"
	visual.add_child(contexto)
	for p: Vector2 in [Vector2(-2.7,.8),Vector2(2.6,.7),Vector2(2,-2.8),Vector2(-3,-4.2)]:
		_mata(contexto,_apoyado(Vector3(p.x,.33,p.y)),Vector3(.95,.56,.78),sombra)
	_parche(visual,"TierraHundida",Vector2.ZERO,1.2,barro,.04,.52)
	_parche(visual,"BordeDeTierra",Vector2.ZERO,.74,borde,.095,.55)
	_hueco = _parche(visual,"Hueco",Vector2.ZERO,.58,_material("282c26"),.045)
	_hueco.visible = false
	var raices := Node3D.new()
	raices.name = "RaicesExpuestas"
	visual.add_child(raices)
	for i in 7:
		var angulo := i*TAU/7.0+.18
		for j in 2:
			var inicio := _apoyado(Vector3(cos(angulo)*(.45+j*.35),.14-j*.04,sin(angulo)*(.45+j*.35)))
			var fin := _apoyado(Vector3(cos(angulo+.18)*(.8+j*.4),.10-j*.035,sin(angulo+.18)*(.8+j*.4)))
			var forma := CylinderMesh.new()
			forma.top_radius = .035
			forma.bottom_radius = .06
			forma.height = inicio.distance_to(fin)
			forma.radial_segments = 5
			var pieza := _malla(raices,"Raiz",forma,raiz,inicio.lerp(fin,.5))
			pieza.quaternion = Quaternion(Vector3.UP,inicio.direction_to(fin))
	var camino := Node3D.new()
	camino.name = "Desvio"
	visual.add_child(camino)
	for i in range(1,desvio.size()):
		var largo := desvio[i-1].distance_to(desvio[i])
		var pasos := maxi(1,ceili(largo/.65))
		for j in pasos:
			_parche(camino,"ArenaCompactada",desvio[i-1].lerp(desvio[i],float(j)/pasos),ancho_del_desvio*.55,barro,.018)
	_premio = Node3D.new()
	_premio.name = "ConsumibleOculto"
	_premio.position = _apoyado(Vector3(0,.07,0))
	visual.add_child(_premio)
	var frasco := CylinderMesh.new()
	frasco.top_radius = .08
	frasco.bottom_radius = .12
	frasco.height = .24
	frasco.radial_segments = 8
	_malla(_premio,"EnvaseDePrueba",frasco,_material("b29763"),Vector3(0,.12,0))
	var tapa := CylinderMesh.new()
	tapa.top_radius = .085
	tapa.bottom_radius = .085
	tapa.height = .06
	tapa.radial_segments = 8
	_malla(_premio,"Tapa",tapa,borde,Vector3(0,.26,0))
	_premio.visible = false
