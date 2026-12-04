@tool
extends Node3D
## Recinto compacto: mismo sigilo y colisiones, acabado de piedra y madera costera.
const RELIEVE := preload("res://mundo/salbruma/terreno_bastion_compacto.gd")
const TALLER := preload("res://mundo/mallas_de_entorno.gd")
const PIEZAS := preload("res://mundo/edificios/interior_de_taberna.gd")
const ACABADO := preload("res://mundo/salbruma/acabado_del_bastion.gd")
## Huella firme de esta composición, menor que una sola etapa del recorrido anterior.
const PLANTA := Vector2(52,32)
@export var radio_region := 65.0
## Perfil definido compartido con la costa, sin cambiar la cámara del jugador.
@export var ambiente: Environment = preload("res://mundo/junco/ambiente_junco.tres")
## Colores de revisión, editables sin afectar el recorrido o la detección.
@export var color_piedra := Color("aaa99b")
@export var color_madera := Color("9a8062")
var coberturas: Array[StaticBody3D] = []

func _ready() -> void:
	add_to_group("regiones_de_ambiente")
	add_to_group("interiores")
	set_meta("nombre_escenario","Bastión Sumergido")
	set_meta("sin_pasos_lineales",true)
	set_meta("color_plano",Color("9b9988"))
	set_meta("etapa_final",true)
	set_meta("ambiente",ambiente)
	set_meta("puntos_del_plano",[{"posicion":Vector2(-22,9),"nombre":"Bote · Junco"},{"posicion":Vector2(18,-4),"nombre":"Cautiverio"}])
	var terreno := RELIEVE.new() as Terreno
	terreno.name = "Terreno"
	terreno.tamano = 90
	terreno.celdas = 96
	var suelo := StandardMaterial3D.new()
	suelo.albedo_color = Color("8b8a72")
	suelo.albedo_texture = preload("res://mundo/junco_muestra/texturas/piedra_color.png")
	suelo.uv1_triplanar = true
	suelo.roughness = 1
	terreno.material = suelo
	add_child(terreno)
	if not Engine.is_editor_hint():
		var jugador := get_tree().get_first_node_in_group("protagonista") as CharacterBody3D
		preload("res://mundo/costa/agua_de_recinto.gd").crear(self,terreno,jugador,Rect2(global_position.x-45,global_position.z-45,90,90))
		_registrar_perfil.call_deferred()
	var taller := TALLER.new()
	var m := PIEZAS.materiales(Color("a6a58f"),Color("6f7771"))
	m.piedra = ACABADO.material(color_piedra,"piedra")
	m.pared = ACABADO.material(Color("898c7d"),"piedra")
	for clave in ["madera","clara","oscura"]:m[clave] = ACABADO.material(color_madera*(.6 if clave=="oscura" else 1.0),"madera")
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
	taller.terminar(self,"RiberaYCoberturas")
	ACABADO.decorar(self,m.piedra,m.madera)

func _registrar_perfil() -> void:
	preload("res://mundo/perfil_visual_regional.gd").registrar(self,contiene,ambiente,240)

func contiene(p: Vector3) -> bool:
	return Vector2(p.x-global_position.x,p.z-global_position.z).length()<radio_region

func _bloque(taller: RefCounted,nombre: String,p: Vector3,tamano: Vector3,material: Material) -> StaticBody3D:
	ACABADO.mamposteria(taller,p,tamano,material)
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
