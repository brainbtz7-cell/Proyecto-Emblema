extends Node3D
## Suelo, límites y entibaciones compartidos por los frentes de Galerías.
const RELIEVE := preload("res://mundo/riscabruna/terreno_de_riscabruna.gd")
const TALLER := preload("res://mundo/mallas_de_entorno.gd")
const PIEZAS := preload("res://mundo/edificios/interior_de_taberna.gd")
const OBRERO := preload("res://personajes/obrero_atrapado.gd")
const HABITANTE := preload("res://personajes/aldeano.tscn")
const MINERO := preload("res://personajes/modelos/caprinos/minero.tscn")
@export var rescates := false
## Variante del recinto utilizada por los frentes profundos.
@export var nombre_sector := ""
@export var ambiente: Environment = preload("res://mundo/riscabruna/ambiente_galerias.tres")
@export var cubierta_caverna := true
@export var continuidad := false

func contiene(punto: Vector3) -> bool:
	var local := to_local(punto)
	return absf(local.x)<50 and absf(local.z)<50

func _ready() -> void:
	add_to_group("regiones_de_ambiente")
	set_meta("nombre_escenario",nombre_sector if not nombre_sector.is_empty() else "Galerías Sin Luz · "+("Galerías de rescate" if rescates else "Boca de mina"))
	set_meta("sentido_del_recorrido",-1)
	set_meta("etapa_final",rescates)
	set_meta("color_plano",Color("777f83"))
	var suelo := RELIEVE.new() as Terreno
	suelo.name = "Terreno"
	suelo.tamano = 100
	suelo.celdas = 64
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("757c80")
	suelo.material = material
	add_child(suelo)
	preload("res://mundo/perfil_visual_regional.gd").registrar.call_deferred(self,contiene,ambiente,90)
	var taller := TALLER.new()
	var m := PIEZAS.materiales(Color("85847c"),Color("586773"))
	for lado in [-1,1]:
		for i in 13:
			var x := -39+i*6.5
			_bloque(taller,Vector3(x,5,lado*14.5),Vector3(7,8,4),m.piedra)
			taller.bloque(Vector3(x,9,lado*10),Vector3(7,2,6),m.oscura)
		for z in [-9,9]:
			_bloque(taller,Vector3(lado*35,5,z),Vector3(5,8,13),m.piedra)
	for x in [-24,-8,8,24]:
		for lado in [-1,1]:
			_bloque(taller,Vector3(x,3.3,lado*6.6),Vector3(.45,4.1,.45),m.madera)
		taller.viga(Vector3(x,5.5,-6.6),Vector3(x,5.5,6.6),.45,m.madera)
		taller.bloque(Vector3(x+.5,1.29,3.5),Vector3(2,.04,.22),m.crema)
		var lampara := OmniLight3D.new()
		lampara.position = Vector3(x,3.8,-6)
		lampara.light_color = Color("ffcb89")
		lampara.light_energy = 1.6
		lampara.omni_range = 12
		add_child(lampara)
	if rescates:
		var puntos := [Vector2(15,-9),Vector2(0,9),Vector2(-17,-9)]
		var plano: Array[Dictionary] = []
		for i in puntos.size():
			var obrero := HABITANTE.instantiate()
			obrero.set_script(OBRERO)
			obrero.name = "Obrero%d"%(i+1)
			obrero.set("nombre","Obrero atrapado %d"%(i+1))
			obrero.set("clave",StringName("obrero_%d"%(i+1)))
			obrero.set("modelo_visual",MINERO)
			obrero.position = Vector3(puntos[i].x,1.25,puntos[i].y)
			add_child(obrero)
			plano.append({"posicion":puntos[i],"nombre":"Señales de trabajo"})
			for j in 4:
				taller.bloque(Vector3(puntos[i].x,1.30,signf(puntos[i].y)*(2+j*1.4)),Vector3(.8,.04,.24),m.crema)
			_bloque(taller,obrero.position+Vector3(2,.6,1),Vector3(1.6,1.2,1.8),m.piedra)
		set_meta("puntos_del_plano",plano)
		if not continuidad:_bloque(taller,Vector3(-34,4.5,0),Vector3(6,7,7),m.piedra)
	taller.terminar(self,"GaleriaYEntibaciones")
	# Cubierta recortada para la cámara. Conserva la sombra interior.
	var cubierta := MeshInstance3D.new()
	var techo := BoxMesh.new()
	techo.size = Vector3(78,2,28)
	cubierta.mesh = techo
	cubierta.position.y = 9
	cubierta.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if cubierta_caverna else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cubierta.visible = cubierta_caverna
	add_child(cubierta)

func _bloque(taller: RefCounted,p: Vector3,tamano: Vector3,material: Material) -> void:
	taller.bloque(p,tamano,material)
	PIEZAS.colision(self,"RocaOEntibacion",p,tamano)
