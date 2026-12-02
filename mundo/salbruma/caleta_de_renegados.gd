extends Node3D
## Sección aparte, fuera de la vista de la ruta. La entrada y el retorno usan el bote existente.
const TALLER := preload("res://mundo/mallas_de_entorno.gd")
const INTERIOR := preload("res://mundo/edificios/interior_de_taberna.gd")
## Extensión física del recinto para el ambiente y el mapa local.
@export var radio_region := 65.0

func _ready() -> void:
	add_to_group("regiones_de_ambiente")
	set_meta("nombre_escenario", "Caleta de las Redes Rotas")
	var m := INTERIOR.materiales(Color("bfa77c"), Color("90694b"))
	var taller := TALLER.new()
	# Muelle y camino despejado hacia el claro central, con puntos de carga en los bordes.
	taller.bloque(Vector3(-27,.7,0),Vector3(14,.22,2.8),m.madera)
	INTERIOR.colision(self,"Muelle",Vector3(-27,.7,0),Vector3(14,.22,2.8))
	for x in [-33,-29,-25,-21]:
		for z in [-1.2,1.2]: taller.bloque(Vector3(x,.0,z),Vector3(.18,1.5,.18),m.oscura)
	# Barca de retorno: bordas, fondo y bancos, sin colisión en el desembarco.
	taller.bloque(Vector3(-32,.18,-2.8),Vector3(1.4,.24,3.3),m.oscura)
	for lado in [-1,1]: taller.bloque(Vector3(-32+lado*.68,.45,-2.8),Vector3(.12,.45,3.4),m.madera)
	for z in [-3.7,-2.2]: taller.bloque(Vector3(-32,.45,z),Vector3(1.3,.12,.28),m.clara)
	var juncos := StandardMaterial3D.new()
	juncos.albedo_color = Color("8d9261")
	juncos.roughness = 1.0
	for i in 36:
		var angulo := float(i)/36.0*TAU
		var p := Vector2(cos(angulo)*30,sin(angulo)*25)
		if absf(p.x)>20 and absf(p.y)<5: continue
		var h: float = $Terreno.altura_en(global_position.x+p.x,global_position.z+p.y)
		for j in 3: taller.bloque(Vector3(p.x+j*.13,h+.5,p.y),Vector3(.06,1,.06),juncos,Vector3(.12*j,0,.1))
	for p: Vector3 in [Vector3(-12,0,-11),Vector3(6,0,14),Vector3(18,0,-8)]:
		var alto: float = $Terreno.altura_en(global_position.x+p.x,global_position.z+p.z)
		for i in 3:
			taller.bloque(Vector3(p.x+(i%2)*1.2,alto+.4+(i/2)*.5,p.z),Vector3(1,.8,.8),m.madera)
		INTERIOR.colision(self,"Carga",Vector3(p.x+.6,alto+.5,p.z),Vector3(2.3,1,.9))
	var azar := RandomNumberGenerator.new()
	azar.seed = 62
	for i in 23:
		var angulo := float(i)/23.0*TAU
		var p := Vector2(cos(angulo)*29,sin(angulo)*24)
		if absf(p.x)>20 and absf(p.y)<5: continue
		var alto: float = $Terreno.altura_en(global_position.x+p.x,global_position.z+p.y)
		var tamano := Vector3(azar.randf_range(2,4),azar.randf_range(2,3.4),azar.randf_range(2,4))
		taller.bloque(Vector3(p.x,alto+tamano.y*.4,p.y),tamano,m.piedra,Vector3(.1,angulo,.1))
		INTERIOR.colision(self,"Roca",Vector3(p.x,alto+tamano.y*.4,p.y),tamano,Vector3(.1,angulo,.1))
	taller.terminar(self,"BordesYCarga")

func contiene(punto: Vector3) -> bool:
	return Vector2(punto.x-global_position.x,punto.z-global_position.z).length()<radio_region
