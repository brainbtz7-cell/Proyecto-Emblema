extends Node3D
## Geometría original del estilo aprobado. Los servicios y NPC conservan sus nodos históricos.
const BIBLIOTECA := "res://mundo/junco_muestra/modelos/"
const EDIFICIO := preload("res://mundo/junco_muestra/edificio_muestra.gd")
const SEPARACION := preload("res://mundo/junco_muestra/separacion_de_vallas.gd")
## Índice de composición: llegada, plaza, muelle.
@export_range(0,2) var indice := 0
## Nombre contextual para mapa, HUD y combate.
@export var nombre_sector := "Puerto Junco"
## Semilla editable para las agrupaciones ambientales.
@export var semilla := 3122026
## Desplazamiento por casa en el orden de Arquitectura; permite recolocar desde el Inspector.
@export var desplazamientos_de_casas: Array[Vector3] = []
var terreno: Terreno
var arquitectura: Node3D
var vallas: Array[Node3D] = []
var solares: Array[Node3D] = []
var _azar := RandomNumberGenerator.new()
var _recursos: Dictionary = {}
func _ready() -> void:
	add_to_group("regiones_de_ambiente")
	set_meta("nombre_escenario",nombre_sector)
	set_meta("junco",indice)
	set_meta("centro_camino",8.0 if indice==0 else 0.0)
	set_meta("paso_anterior_pos",Vector2(-32,8 if indice==0 else 0))
	set_meta("paso_siguiente_pos",Vector2(32,8 if indice==0 else 0))
	set_meta("etapa_final",indice==2)
	if indice==2:set_meta("puntos_del_plano",[{"posicion":Vector2(26,6),"nombre":"Barca al Bastión"},{"posicion":Vector2(-8,-4),"nombre":"Ribera"}])
	set_meta("ambiente",preload("res://mundo/junco/ambiente_junco.tres"))
	set_meta("color_plano",Color("b7a980"))
	_azar.seed = semilla+indice
	terreno = preload("res://mundo/junco/terreno_de_junco.gd").new() as Terreno
	terreno.name = "Terreno"
	terreno.set("etapa",indice)
	terreno.tamano = 100
	terreno.celdas = 128
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://mundo/junco_muestra/suelo.gdshader")
	mat.set_shader_parameter("color_suelo",preload("res://mundo/junco_muestra/texturas/suelo_color.png"))
	mat.set_shader_parameter("normal_suelo",preload("res://mundo/junco_muestra/texturas/suelo_normal.png"))
	mat.set_shader_parameter("desfase",Vector2(global_position.x,global_position.z))
	mat.set_shader_parameter("centro_camino",8.0 if indice==0 else 0.0)
	terreno.material = mat
	add_child(terreno)
	arquitectura = _grupo("Arquitectura")
	_grupo("Vegetacion")
	_grupo("Rocas")
	_grupo("CercosYOficios")
	match indice:
		0:
			casa("CasaPrincipal",Vector2(0,-4),Vector2(12,6),0,true)
			casa("CasaOeste",Vector2(-14,-13),Vector2(6.3,4.5),.16)
			casa("CasaEste",Vector2(14,-11),Vector2(6.3,4.5),-.2)
		1:
			casa("CasaDelJefe",Vector2(13,-12),Vector2(12,6),0,true)
			casa("ViviendaSur",Vector2(-15,12),Vector2(6.3,4.5),PI)
			casa("ViviendaNorte",Vector2(1,-17),Vector2(6.3,4.5),0)
			reservar(Vector2(-14,-12),Vector2(12,8),PI,"DescansoJunco")
			reservar(Vector2(16,12),Vector2(6.3,5.1),0,"HerreriaJunco")
			for x in [-19.0,-9.0]:
				prop("MesaDeTaberna",Vector3(x,1.25,-3.2),"CercosYOficios")
				_caja(self,Vector3(x,1.65,-3.2),Vector3(1.25,.8,1.25))
		2:
			casa("CasaDePescadores",Vector2(-15,-11),Vector2(6.3,4.5),0)
			casa("AlmacenDeRedes",Vector2(1,-14),Vector2(6.3,4.5),0)
			casa("CobertizoDelMuelle",Vector2(-17,13),Vector2(6.3,4.5),PI)
			for z in [-8.0,6.0]:
				prop("Muelle",Vector3(25,1,z),"CercosYOficios")
				_caja(self,Vector3(25,1.25,z),Vector3(10.2,.18,2.8))
				prop("BarcaCostera",Vector3(31,.2,z),"CercosYOficios",1,PI/2)
			for p in [Vector3(8,1.25,-7),Vector3(6,1.25,10)]:prop("SecaderoDeRed",p,"CercosYOficios",1,.15)
	for i in mini(desplazamientos_de_casas.size(),solares.size()):solares[i].position += desplazamientos_de_casas[i]
	_ambientar()
func _grupo(nombre: String) -> Node3D:
	var grupo := Node3D.new()
	grupo.name = nombre
	add_child(grupo)
	return grupo
func contiene(p: Vector3) -> bool:
	return Vector2(p.x-global_position.x,p.z-global_position.z).length()<67
func reservar(p: Vector2,planta: Vector2,giro: float,servicio := "") -> Node3D:
	var nodo := Node3D.new()
	nodo.position = Vector3(p.x,1.25,p.y)
	if not servicio.is_empty():nodo.position = get_parent().get("ubicaciones")[servicio][1]
	nodo.rotation.y = giro+PI
	nodo.set_meta("planta",planta)
	arquitectura.add_child(nodo)
	solares.append(nodo)
	return nodo
func casa(nombre: String,p: Vector2,planta: Vector2,giro := 0.0,grande := false) -> Node3D:
	var nodo := EDIFICIO.new() as Node3D
	nodo.name = nombre
	nodo.set("planta",planta)
	nodo.set("abierta",grande)
	nodo.set("interior_transitable",nombre=="CasaDelJefe")
	nodo.set("distancia_camara",8.5)
	nodo.set("inclinacion_camara",-35.0)
	nodo.position = Vector3(p.x,1.25,p.y)
	nodo.rotation.y = giro
	if grande and nombre!="CasaDelJefe":nodo.set_meta("anexo",true)
	var modelo := modelo_de("CasaHabitable" if nombre=="CasaDelJefe" else "CasaPrincipal" if grande else "CasaPequena")
	nodo.add_child(modelo)
	arquitectura.add_child(nodo)
	solares.append(nodo)
	return nodo
func modelo_de(nombre: String) -> Node3D:
	if not _recursos.has(nombre):_recursos[nombre] = load(BIBLIOTECA+nombre+".glb")
	return (_recursos[nombre] as PackedScene).instantiate() as Node3D
func prop(nombre: String,p: Vector3,grupo: String,escala := 1.0,giro := 0.0) -> Node3D:
	var nodo := modelo_de(nombre)
	nodo.position = p
	nodo.scale = Vector3.ONE*escala
	nodo.rotation.y = giro
	get_node(grupo).add_child(nodo)
	return nodo
func libre_de_casas(p: Vector2,margen := .65) -> bool:
	var punto := to_global(Vector3(p.x,1.25,p.y))
	for casa_actual in solares:
		if casa_actual.has_meta("planta"):
			var local := casa_actual.to_local(punto)
			var planta: Vector2 = casa_actual.get_meta("planta")
			if Rect2(-planta.x/2-.8,-planta.y/2-.8,planta.x+1.6,planta.y+5.4).grow(margen).has_point(Vector2(local.x,local.z)):return false
		elif not SEPARACION.libre(casa_actual,punto,punto,margen):return false
	return true
func valla(p: Vector2,giro := 0.0) -> void:
	var eje := Vector2(cos(giro),-sin(giro))*1.13
	for t in [-1.0,-.5,0.0,.5,1.0]:
		if not libre_de_casas(p+eje*t,.8):return
	var h := terreno.altura_en(global_position.x+p.x,global_position.z+p.y)
	var nodo := prop("Valla",Vector3(p.x,h,p.y),"CercosYOficios",1,giro)
	vallas.append(nodo)
	_caja(nodo,Vector3(0,.6,0),Vector3(2.2,1.2,.15))
func _caja(padre: Node3D,p: Vector3,t: Vector3) -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.position = p
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = t
	forma.shape = caja
	padre.add_child(cuerpo)
	cuerpo.add_child(forma)
func _ambientar() -> void:
	var agua := MeshInstance3D.new()
	agua.name = "Agua"
	var plano := PlaneMesh.new()
	plano.size = Vector2(1200,1200)
	agua.mesh = plano
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("688c8a")
	mat.roughness = .38
	agua.material_override = mat
	add_child(agua)
	for i in 100:
		var p := Vector2(_azar.randf_range(-34,34),_azar.randf_range(19,23)*(1 if i%2 else -1))
		if indice==2 and p.x>18:continue
		var h := terreno.altura_en(p.x+global_position.x,p.y+global_position.z)
		var roca := prop("Roca",Vector3(p.x,h,p.y),"Rocas",_azar.randf_range(1.3,2.4),_azar.randf()*TAU)
		_caja(roca,Vector3(0,.25,0),Vector3(1.3,.65,1.3))
	for lado in [-1,1]:
		if indice==2 and lado==1:continue
		for z in [-16.0,-10.0,17.0]:
			var roca := prop("Roca",Vector3(lado*33,1.1,z),"Rocas",4.0)
			_caja(roca,Vector3(0,.4,0),Vector3(1.5,1.0,1.5))
	for i in 320:
		var p := Vector2(_azar.randf_range(-31,30),_azar.randf_range(-23,23))
		var calle := 8.0 if indice==0 else 0.0
		if absf(p.y-calle)<4.5 or not libre_de_casas(p,1.1):continue
		if indice==1 and absf(p.x)<10 and absf(p.y)<12:continue
		if indice==2 and (p.x>18 or (p.x> -25 and p.x< -2 and p.y> -8 and p.y<8)):continue
		var h := terreno.altura_en(global_position.x+p.x,global_position.z+p.y)
		prop("Juncal" if h<.4 else "Matorral",Vector3(p.x,h,p.y),"Vegetacion",_azar.randf_range(.55,1.3),_azar.randf()*TAU)
	for p: Vector2 in [Vector2(-26,-18),Vector2(-7,-22),Vector2(10,-22),Vector2(27,-17),Vector2(-27,20),Vector2(20,21)]:
		if indice==2 and p.x>18:continue
		prop("ArbolCostero",Vector3(p.x,terreno.altura_en(global_position.x+p.x,global_position.z+p.y),p.y),"Vegetacion",_azar.randf_range(1.3,1.7),_azar.randf()*TAU)
	for x in range(-26,27,2):
		if abs(x)<5:continue
		if indice==2 and x>0:continue
		valla(Vector2(x,-5 if indice==0 else 13))
	for p: Vector2 in [Vector2(-8,12),Vector2(9,-11),Vector2(22,-4)]:
		if libre_de_casas(p):prop("Cargas",Vector3(p.x,1.25,p.y),"CercosYOficios",.8,_azar.randf()*TAU)
