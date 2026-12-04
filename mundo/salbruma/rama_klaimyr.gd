extends Node3D
## Una incursión compacta. Caleta/Campamento quedan reservados para contenido propio.
const RECINTO := preload("res://mundo/salbruma/bastion_compacto.tscn")
const INCURSION := preload("res://mundo/salbruma/incursion_de_sigilo.gd")
const RESCATE := preload("res://encargos/puerto_junco_tablon_rescate.tres")
## Coordenada técnica aislada de la costa; no es su distancia cartográfica.
@export var origen := Vector3(700,0,0)
## Se conserva el embarque ya colocado en el muelle de Junco.
@export var embarque := Vector3(111,1.4,33.5)
## Retirada voluntaria antes del desenlace.
@export var retorno := Vector3(108,1.55,27)
## Aparición segura dentro del pueblo después de vencer al Capitán.
@export var retorno_del_rescate := Vector3(86,1.85,29)
var etapas: Array[Node3D] = []
var entradas_oeste: Array[Marker3D] = []
var acceso_bastion: BoteDeViaje
## Alias interno para herramientas y referencias del prototipo anterior.
var acceso_caleta: BoteDeViaje
var incursion: Node3D
var recinto: Node3D

func _ready() -> void:
	var mundo := get_parent()
	var anterior := mundo.get_node_or_null("CaletaRenegados")
	if anterior:
		anterior.remove_from_group("regiones_de_ambiente")
		anterior.queue_free()
	recinto = RECINTO.instantiate() as Node3D
	recinto.name = "BastionCompacto"
	recinto.position = origen
	add_child(recinto)
	etapas.append(recinto)
	var llegada := _entrada(recinto,"EntradaDesdeJunco",Vector3(-22,1.4,8),-PI*.5)
	entradas_oeste.append(llegada)
	var muelle := _entrada(self,"RegresoAlMuelle",retorno,0)
	var pueblo := _entrada(self,"RegresoConElJefe",retorno_del_rescate,0)
	acceso_bastion = _bote(self,"AccesoBastion",embarque,llegada,"Bastión Sumergido",RESCATE)
	acceso_bastion.aviso_antes_de_viajar = "Preparáte bien: vas a infiltrarte en el Bastión. Usá las coberturas y evitá los conos de visión. Si una patrulla te descubre, tendrás que combatir. Al encontrar al jefe te espera el Capitán antes de regresar."
	acceso_caleta = acceso_bastion
	_bote(recinto,"BoteDeRetirada",Vector3(-24,1.3,6.5),muelle,"Puerto Junco")
	var regreso := _bote(self,"RegresoTrasElCapitan",Vector3.ZERO,pueblo,"Puerto Junco")
	regreso.get_node("Interactuable").collision_layer = 0
	regreso.get_node("DestinoEnSuelo").hide()
	var rescate := mundo.get_node("Rescate") as Node3D
	rescate.global_position = recinto.to_global(Vector3(18,1.25,-4))
	var encuentro := mundo.get_node("UltimaMarea") as Area3D
	encuentro.global_position = recinto.to_global(Vector3(18,1.25,-4))
	encuentro.terreno = recinto.get_node("Terreno") as Terreno
	encuentro.puntos_desactivados.assign([&"Soldado01",&"Soldado02"])
	encuentro.set_physics_process(false)
	var forma := BoxShape3D.new()
	forma.size = Vector3(9,4,9)
	encuentro.get_node("Forma").shape = forma
	encuentro.get_node("Rivales/Capitan").position = Vector3(-4,0,-2)
	incursion = INCURSION.new() as Node3D
	incursion.name = "Incursion"
	incursion.jugador = mundo.get_node("Jugador")
	incursion.escenario = recinto
	incursion.rescate = rescate
	incursion.encuentro_final = encuentro
	incursion.regreso = regreso
	rescate.desenlace = incursion
	recinto.add_child(incursion)
	rescate.call("_actualizar")

func configurar_barcas(barcas: Array[Node3D]) -> void:
	for i in barcas.size():
		var barca := barcas[i]
		var acceso := acceso_bastion if i==barcas.size()-1 else _bote(self,"AccesoBastionNorte",Vector3.ZERO,acceso_bastion.destino,"Bastión Sumergido",RESCATE)
		acceso.embarcacion = barca
		acceso.global_position = barca.punto_de_embarque()
		acceso.aviso_antes_de_viajar = acceso_bastion.aviso_antes_de_viajar
		acceso.get_node("DestinoEnSuelo").hide()
		acceso._actualizar()

func _entrada(padre: Node3D,nombre: String,punto: Vector3,giro: float) -> Marker3D:
	var entrada := Marker3D.new()
	entrada.name = nombre
	entrada.position = punto
	entrada.rotation.y = giro
	padre.add_child(entrada)
	return entrada

func _bote(padre: Node3D,nombre: String,punto: Vector3,destino: Node3D,titulo: String,encargo: Encargo = null) -> BoteDeViaje:
	var bote := BoteDeViaje.new()
	bote.name = nombre
	bote.destino = destino
	bote.accion = "Embarcar · "+titulo
	bote.habilitado_por = encargo
	bote.position = punto
	var zona := Interactuable.new()
	zona.name = "Interactuable"
	var forma := CollisionShape3D.new()
	var esfera := SphereShape3D.new()
	esfera.radius = 1.6
	forma.shape = esfera
	zona.add_child(forma)
	bote.add_child(zona)
	var rotulo := Label3D.new()
	rotulo.name = "DestinoEnSuelo"
	rotulo.text = titulo.to_upper()
	rotulo.rotation_degrees.x = -90
	rotulo.pixel_size = .0045
	rotulo.font_size = 40
	rotulo.position = Vector3(0,.08,-2.4)
	bote.add_child(rotulo)
	padre.add_child(bote)
	return bote
