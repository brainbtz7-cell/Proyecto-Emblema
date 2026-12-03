@tool
extends Node3D
## Desembarco, coberturas y cautiverio dentro del mismo recinto; geometría original de prueba.
const RELIEVE := preload("res://mundo/salbruma/terreno_bastion_compacto.gd")
const TALLER := preload("res://mundo/mallas_de_entorno.gd")
const PIEZAS := preload("res://mundo/edificios/interior_de_taberna.gd")
## Huella firme de esta composición, menor que una sola etapa del recorrido anterior.
const PLANTA := Vector2(52,32)
@export var radio_region := 65.0
var coberturas: Array[StaticBody3D] = []

func _ready() -> void:
	add_to_group("regiones_de_ambiente")
	add_to_group("interiores")
	set_meta("nombre_escenario","Bastión Sumergido")
	set_meta("sin_pasos_lineales",true)
	set_meta("color_plano",Color("9b9988"))
	set_meta("etapa_final",true)
	set_meta("puntos_del_plano",[{"posicion":Vector2(-22,9),"nombre":"Bote · Junco"},{"posicion":Vector2(18,-4),"nombre":"Cautiverio"}])
	var terreno := RELIEVE.new() as Terreno
	terreno.name = "Terreno"
	terreno.tamano = 90
	terreno.celdas = 96
	var suelo := StandardMaterial3D.new()
	suelo.albedo_color = Color("99978a")
	suelo.roughness = 1
	terreno.material = suelo
	add_child(terreno)
	var agua := MeshInstance3D.new()
	agua.name = "Agua"
	var plano := PlaneMesh.new()
	plano.size = Vector2(100,100)
	agua.mesh = plano
	var azul := StandardMaterial3D.new()
	azul.albedo_color = Color("406c76")
	agua.material_override = azul
	add_child(agua)
	var taller := TALLER.new()
	var m := PIEZAS.materiales(Color("a6a58f"),Color("6f7771"))
	for lado in [-1,1]:
		for i in 9:
			var p := Vector3(-24+i*6,2.85,lado*15.5)
			_bloque(taller,"MuroDeRibera",p,Vector3(6.1,3.2,1.1),m.piedra)
		for z in [-12,-6,0,6,12]:
			if lado<0 and z==6: continue
			_bloque(taller,"Contrafuerte",Vector3(lado*25.5,2.95,z),Vector3(1.1,3.4,6.1),m.piedra)
	# Coberturas con altura real para interrumpir la línea de visión; pasos alternativos en Z.
	for cuerpo: StaticBody3D in $Coberturas.get_children(): coberturas.append(cuerpo)
	# Patio de cautiverio visible desde el corredor, sin teletransporte interior.
	for x in [13.5,22.5]:
		_bloque(taller,"PilarDeCautiverio",Vector3(x,2.6,-8.5),Vector3(.65,2.7,.65),m.piedra)
		taller.bloque(Vector3(x,3.2,-8),Vector3(.1,1.7,.1),m.oscura)
	taller.bloque(Vector3(18,1.29,-4),Vector3(8,.08,7),m.pared)
	for x in [-23,-21]:taller.bloque(Vector3(x,1.32,10),Vector3(1.9,.13,3.3),m.clara)
	for lado in [-1,1]:taller.bloque(Vector3(-23+lado*.65,.7,11.5),Vector3(.13,.5,3),m.madera)
	taller.bloque(Vector3(-23,.45,11.5),Vector3(1.4,.2,3),m.oscura)
	taller.terminar(self,"RiberaYCoberturas")

func contiene(p: Vector3) -> bool:
	return Vector2(p.x-global_position.x,p.z-global_position.z).length()<radio_region

func _bloque(taller: RefCounted,nombre: String,p: Vector3,tamano: Vector3,material: Material) -> StaticBody3D:
	taller.bloque(p,tamano,material)
	var cuerpo := StaticBody3D.new()
	cuerpo.name = nombre
	cuerpo.position = p
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = tamano
	forma.shape = caja
	cuerpo.add_child(forma)
	add_child(cuerpo)
	return cuerpo
