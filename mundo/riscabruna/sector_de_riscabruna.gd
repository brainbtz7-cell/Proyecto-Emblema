extends Node3D
## Composición provisional por la guía: carga, talleres, canteros y acceso minero.
const RELIEVE := preload("res://mundo/riscabruna/terreno_de_riscabruna.gd")
const TALLER := preload("res://mundo/mallas_de_entorno.gd")
const PIEZAS := preload("res://mundo/edificios/interior_de_taberna.gd")
const CASA := preload("res://mundo/casa_costera.gd")
## Nombre contextual compartido por mapa, brújula y combate.
@export var nombre_sector := "Riscabruna"
## Orden de los cuatro sectores; no es un identificador de guardado.
@export_range(0,3) var composicion := 0
## Extensión del recorte para los servicios regionales.
@export var radio_region := 65.0
## Conserva rutas e identidades de misión sin construir la arquitectura anterior.
@export var solo_identidades := false
var _taller: RefCounted
var _m: Dictionary

func _ready() -> void:
	if solo_identidades:return
	add_to_group("regiones_de_ambiente")
	set_meta("nombre_escenario",nombre_sector)
	set_meta("sentido_del_recorrido",-1)
	set_meta("color_plano",Color("a39c86"))
	var terreno := RELIEVE.new() as Terreno
	terreno.name = "Terreno"
	terreno.tamano = 100
	terreno.celdas = 96
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("99917e")
	material.roughness = 1
	terreno.material = material
	# Los servicios ya presentes buscan este suelo al comenzar.
	add_child(terreno)
	move_child(terreno,0)
	_m = PIEZAS.materiales(Color("b0aa94"),Color("626e72"))
	_taller = TALLER.new()
	for lado in [-1,1]:
		for i in 15:
			var p := Vector3(-42+i*6,3.1,lado*(15.5+sin(i*1.7)*1.2))
			bloque("Risco",p,Vector3(7,4.5,5),_m.piedra)
		# Solo queda el vano central para la transición; no hay una etapa visible detrás.
		for z in [-9.5,9.5]:bloque("Contrafuerte",Vector3(lado*36,3.2,z),Vector3(5,4,14),_m.piedra)
	for i in 31:
		var x := -33+i*2.2
		_taller.bloque(Vector3(x,1.265,0),Vector3(2.15,.025,4.7),_m.pared)
		if i%3==0:
			for lado in [-1,1]:_taller.bloque(Vector3(x,1.31,lado*2.6),Vector3(1.6,.12,.30),_m.piedra)
	match composicion:
		0:
			_casa(Vector3(7,1.25,9),Vector2(9,6),3.2)
			_casa(Vector3(-15,1.25,-10),Vector2(8,5),3)
			for x in [-17,-7,3,16]:_carga(Vector3(x,1.25,6.8),x==3)
			for lado in [-1,1]:
				bloque("PilarDeEntrada",Vector3(29,3,lado*4),Vector3(1.5,3.5,1.5),_m.piedra)
				_taller.bloque(Vector3(29,4.4,lado*3.9),Vector3(.08,.8,.6),_m.tela)
		1:
			# Los edificios atendidos están en la escena: acceso transitable y techo recortable.
			_casa(Vector3(-23,1.25,-9),Vector2(8,5),3)
			_carga(Vector3(20,1.25,7),true)
			bloque("Fuente",Vector3(0,1.7,8),Vector3(2.6,.9,2),_m.piedra)
		2:
			for x in [-22,-6,15]:_casa(Vector3(x,1.25,9),Vector2(8,6),3.2)
			_casa(Vector3(8,1.25,-9),Vector2(10,6),3.6)
			for x in [-14,-7,0]:bloque("PiedraDeCanteria",Vector3(x,1.6,-7),Vector3(2,.7,1.5),_m.piedra)
		3:
			_casa(Vector3(17,1.25,-9),Vector2(8,5),3)
			for x in [-20,-7,6]:
				_carga(Vector3(x,1.25,7),false)
				for lado in [-1,1]:_taller.bloque(Vector3(x,2.6,lado*8.8),Vector3(.22,2.7,.22),_m.oscura)
			bloque("Desprendimiento",Vector3(-29,2.4,7),Vector3(4,2.3,4),_m.piedra)
			_cartel(Vector3(-25,1.25,3.7),"CANTERAS\nPrecaución · Derrumbes")
	_taller.terminar(self,"ArquitecturaYAcopios")

func contiene(punto: Vector3) -> bool:
	return Vector2(punto.x-global_position.x,punto.z-global_position.z).length()<radio_region

func boca_de_gruta(p: Vector3) -> void:
	var taller := TALLER.new()
	for lado in [-1,1]:
		taller.bloque(p+Vector3(lado*2.2,1.65,0),Vector3(1.2,3.3,2.7),_m.piedra)
		taller.bloque(p+Vector3(lado*1.9,2.9,0),Vector3(1.2,1.5,2.7),_m.piedra,Vector3(0,0,lado*.3))
	taller.bloque(p+Vector3(0,3.4,0),Vector3(3.8,1,2.7),_m.piedra)
	taller.bloque(p+Vector3(0,1.6,-1.2),Vector3(3.4,3.2,.1),_m.oscura)
	taller.terminar(self,"BocaDeLaGruta")

func bloque(nombre: String,p: Vector3,tamano: Vector3,material: Material) -> void:
	_taller.bloque(p,tamano,material)
	PIEZAS.colision(self,nombre,p,tamano)

func _casa(p: Vector3,planta: Vector2,alto: float) -> void:
	var casa := Node3D.new()
	casa.name = "CasaDePiedra"
	casa.position = p
	add_child(casa)
	CASA.construir(casa,planta,alto,_m,true,true,false)
	PIEZAS.colision(casa,"Edificio",Vector3(0,alto*.5,0),Vector3(planta.x,alto,planta.y))
	for i in 4:_taller.bloque(p+Vector3((i-1.5)*planta.x/4,.18,-planta.y*.5-.08),Vector3(planta.x/4-.03,.36,.23),_m.piedra)

func _carga(p: Vector3,lana: bool) -> void:
	var material: Material = _m.crema if lana else _m.madera
	for lado in [-1,1]:bloque("Carga",p+Vector3(lado*.55,.52,0),Vector3(1,.95,1.15),material)
	_taller.bloque(p+Vector3(0,1.12,0),Vector3(2.3,.13,1.3),_m.oscura)
	for x in [-.6,.6]:_taller.bloque(p+Vector3(x,.58,-.59),Vector3(.06,1.02,.05),_m.oscura)

func _cartel(p: Vector3,texto: String) -> void:
	_taller.bloque(p+Vector3(0,.8,0),Vector3(.12,1.6,.12),_m.madera)
	var rotulo := Label3D.new()
	rotulo.position = p+Vector3(0,1.6,-.05)
	rotulo.text = texto
	rotulo.font_size = 36
	rotulo.pixel_size = .007
	add_child(rotulo)
