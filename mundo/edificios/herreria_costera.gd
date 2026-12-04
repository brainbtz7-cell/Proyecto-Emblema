extends Node3D
## Taller transitable. Reutiliza la arquitectura costera sin heredar el servicio de descanso.
const CASA := preload("res://mundo/casa_costera.gd")
const INTERIOR := preload("res://mundo/edificios/interior_de_taberna.gd")
const TALLER := preload("res://mundo/mallas_de_entorno.gd")
## Huella conservada de la casa de Junco que ahora aloja al herrero.
@export var planta := Vector2(6.3, 5.1)
@export var altura := 2.8
@export var ancho_puerta := 2.0
## Se puede adaptar al encuadre del pueblo sin alterar los talleres de otras zonas.
@export var inclinacion_camara := -55.0
var _exterior: Node3D
var _recorte: Node3D
var _jugador: Node3D
var _dentro := false

func _ready() -> void:
	var terreno := get_parent().get_node_or_null("Terreno") as Terreno
	if terreno: position.y = terreno.altura_en(global_position.x, global_position.z)
	var m := INTERIOR.materiales(Color("c5ba9b"), Color("78564c"))
	_exterior = Node3D.new()
	_exterior.name = "Exterior"
	add_child(_exterior)
	CASA.construir(_exterior, planta, altura, m, false, true, true, ancho_puerta, 2.3)
	var fisica := Node3D.new()
	fisica.name = "Colisiones"
	add_child(fisica)
	INTERIOR.colision(fisica, "Suelo", Vector3(0,-.12,0), Vector3(planta.x+.22,.70,planta.y+.22))
	var taller := TALLER.new()
	taller.bloque(Vector3(0,.225,0),Vector3(planta.x-.42,.02,planta.y-.42),m.oscura)
	for i in ceili(planta.y/.25):
		var z := -planta.y*.5+.13+i*.25
		taller.bloque(Vector3(0,.24,z),Vector3(planta.x-.45,.02,.235),m.clara if i%4 else m.madera)
	_recorte = Node3D.new()
	_recorte.name = "MurosRecortados"
	add_child(_recorte)
	for muro: Dictionary in CASA.muros_con_acceso(planta, altura, ancho_puerta, 2.3):
		INTERIOR.colision(fisica, "Muro", muro.posicion, muro.tamano)
		if muro.posicion.y-muro.tamano.y*.5 > .3: continue
		var tamano: Vector3 = muro.tamano
		tamano.y = .72
		var p: Vector3 = muro.posicion
		p.y = .23 + tamano.y*.5
		taller.bloque(p, tamano, m.pared)
	taller.terminar(_recorte, "MuroBajo")
	_recorte.hide()
	var detalle := TALLER.new()
	var inicio := Vector3(.05,0,-planta.y*.5-2.2)
	var exterior := to_global(inicio)
	if terreno: inicio.y = terreno.altura_en(exterior.x,exterior.z)-global_position.y
	var fin := Vector3(.05,.24,-planta.y*.5-.45)
	var diferencia := fin-inicio
	var giro := Vector3(-atan2(diferencia.y,diferencia.z),0,0)
	var rampa := inicio.lerp(fin,.5)-Vector3.UP*.055
	var medida := Vector3(ancho_puerta+.08,.11,diferencia.length()+.15)
	INTERIOR.colision(fisica,"Umbral",rampa,medida,giro)
	detalle.bloque(rampa,medida,m.madera,giro)
	var rellano := Vector3(.05,.185,-planta.y*.5-.10)
	INTERIOR.colision(fisica,"Rellano",rellano,Vector3(ancho_puerta+.08,.11,.8))
	detalle.bloque(rellano,Vector3(ancho_puerta+.08,.11,.8),m.madera)
	detalle.bloque(Vector3(2.2,.7,1.5),Vector3(.9,.9,.9),m.piedra)
	detalle.bloque(Vector3(2.2,1.19,1.5),Vector3(.75,.08,.7),m.oscura)
	detalle.bloque(Vector3(2.2,1.25,1.5),Vector3(.4,.05,.35),m.vidrio)
	detalle.terminar(self,"FraguaYChimenea")
	var chimenea := TALLER.new()
	chimenea.bloque(Vector3(2.2,3.2,1.5),Vector3(.58,2,.58),m.piedra)
	var salida_de_humo := Node3D.new()
	salida_de_humo.name = "ChimeneaExterior"
	add_child(salida_de_humo)
	chimenea.terminar(salida_de_humo,"Tubo")
	INTERIOR.colision(fisica,"Fragua",Vector3(2.2,.7,1.5),Vector3(.9,.9,.9))
	var cartel := Label3D.new()
	cartel.name = "CartelDeHerreria"
	cartel.text = "HERRERÍA"
	cartel.position = Vector3(0,2.7,-planta.y*.5-.18)
	cartel.font_size = 44
	cartel.pixel_size = .009
	add_child(cartel)
	_jugador = get_tree().get_first_node_in_group("protagonista") as Node3D
	var herrero := get_parent().get_node_or_null("HerreroJunco") as Node3D
	if herrero:
		herrero.global_position = to_global(Vector3(0,.28,.75))
		herrero.global_rotation.y = global_rotation.y

func contiene(punto: Vector3) -> bool:
	var p := to_local(punto)
	return absf(p.x)<planta.x*.5 and absf(p.z)<planta.y*.5 and p.y>-.2 and p.y<3.0

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(_jugador): return
	var dentro := contiene(_jugador.global_position)
	if dentro == _dentro: return
	_dentro = dentro
	_exterior.visible = not dentro
	_recorte.visible = dentro
	$CartelDeHerreria.visible = not dentro
	$ChimeneaExterior.visible = not dentro
	var camara := _jugador.get_node_or_null("Camara")
	if camara:
		if dentro: camara.entrar_en_edificio(self, 7.8, inclinacion_camara)
		else: camara.salir_de_edificio(self)

func _exit_tree() -> void:
	if is_instance_valid(_jugador):
		var camara := _jugador.get_node_or_null("Camara")
		if camara: camara.salir_de_edificio(self)
