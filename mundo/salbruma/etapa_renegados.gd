extends Node3D
## Greybox de una etapa aislada; el nombre visible y la posición son datos de la rama.
const RELIEVE := preload("res://mundo/salbruma/terreno_de_caleta.gd")
const TALLER := preload("res://mundo/mallas_de_entorno.gd")
const PIEZAS := preload("res://mundo/edificios/interior_de_taberna.gd")
@export var nombre_etapa := ""
@export var interior := false
@export var variante := 0
@export var radio_region := 65.0
@export var planta := Vector2(70,24)

func _ready() -> void:
	add_to_group("regiones_de_ambiente")
	if interior: add_to_group("interiores")
	set_meta("nombre_escenario",nombre_etapa)
	var terreno := RELIEVE.new() as Terreno
	terreno.name = "Terreno"
	terreno.set("interior",interior)
	terreno.tamano = 100
	terreno.celdas = 128
	var suelo := StandardMaterial3D.new()
	suelo.albedo_color = Color("9f9785") if interior else Color("c0aa7e")
	suelo.roughness = 1
	terreno.material = suelo
	add_child(terreno)
	var agua := MeshInstance3D.new()
	agua.name = "Agua"
	var plano := PlaneMesh.new()
	plano.size = Vector2(110,110)
	agua.mesh = plano
	var azul := StandardMaterial3D.new()
	azul.albedo_color = Color("426d78")
	azul.roughness = .6
	agua.material_override = azul
	add_child(agua)
	var m := PIEZAS.materiales(Color("8b8f85"),Color("876b53"))
	var taller := TALLER.new()
	if interior:
		for lado in [-1,1]:
			var p := Vector3(0,2.3,lado*(planta.y*.5-.3))
			var medida := Vector3(planta.x,2.2,.6)
			taller.bloque(p,medida,m.piedra)
			PIEZAS.colision(self,"MuroLateral",p,medida)
			for x in [-30,-15,0,15,30]: taller.bloque(Vector3(x,3.0,lado*10.8),Vector3(.7,3.5,.7),m.oscura)
		for x in [-35,35]:
			for lado in [-1,1]:
				var p := Vector3(x,2.3,lado*8)
				taller.bloque(p,Vector3(.6,2.2,9),m.piedra)
				PIEZAS.colision(self,"MuroDelPaso",p,Vector3(.6,2.2,9))
		# La cámara semivertical lee el interior sin una cubierta que tape al personaje.
		for i in 4:
			var p := Vector3((i-1.5)*13,1.8,7 if (i+variante)%2 else -7)
			taller.bloque(p,Vector3(2.2,1.1,1.6),m.madera if variante<3 else m.piedra)
			PIEZAS.colision(self,"Acopio",p,Vector3(2.2,1.1,1.6))
	else:
		for i in 14:
			var angulo := float(i)/14*TAU
			var p := Vector3(cos(angulo)*29,1.7,sin(angulo)*19)
			if absf(p.z)<5: continue
			var medida := Vector3(2.8,2.6,2.3)
			taller.bloque(p,medida,m.piedra,Vector3(0,angulo,.1))
			PIEZAS.colision(self,"Roca",p,medida,Vector3(0,angulo,.1))
		for x in [-18,-6,6,18]:
			var z := 7.0 if (variante%2)==0 else -7.0
			if variante==1:
				for lado in [-1,1]: taller.bloque(Vector3(x,2.3,lado*6),Vector3(.2,2.1,.2),m.oscura)
			else:
				taller.bloque(Vector3(x,1.8,z),Vector3(2.4,1.1,1.4),m.madera)
				PIEZAS.colision(self,"Carga",Vector3(x,1.8,z),Vector3(2.4,1.1,1.4))
	taller.terminar(self,"GeometriaDeEtapa")

func contiene(p: Vector3) -> bool:
	return Vector2(p.x-global_position.x,p.z-global_position.z).length()<radio_region
