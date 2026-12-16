extends Node3D
## Composición del plano: catorce solares individuales por distrito, sin fundidos internos.
const EDIFICIO := preload("res://mundo/riscabruna_ciudad/edificio_urbano.gd")
const TERRENO := preload("res://mundo/riscabruna_ciudad/terreno_urbano.gd")
const PIEZAS := preload("res://mundo/edificios/interior_de_taberna.gd")
## Identificador del plano: A, Carga y Oficios; B, Canteros y Anclajes.
@export_enum("A","B") var identificador := "A"
## Datos editables del plano y de la revisión por edificio.
@export var datos: Dictionary = {}
## Desactiva ocupantes de muestra cuando se integra en Salbruma.
@export var en_aventura := false
## Calles preparadas con la misma cuadrícula, colores y malla.
@export var geometria_preparada: Resource
var terreno: Terreno
var edificios: Dictionary = {}
var recinto := Rect2()
var _centro := Vector2.ZERO
var puntos_calzada:=PackedVector3Array()

func _ready() -> void:
	var es_a := identificador=="A"
	recinto = Rect2(6,-54,130,115) if es_a else Rect2(-136,-64,130,108)
	_centro = recinto.get_center()
	add_to_group("regiones_de_ambiente")
	set_meta("nombre_escenario","Riscabruna · Carga y Oficios" if es_a else "Riscabruna · Canteros y Anclajes")
	set_meta("sentido_del_recorrido",-1)
	set_meta("plano_rect",recinto)
	set_meta("origen_plano",global_position)
	set_meta("pueblo_unificado",true)
	set_meta("color_plano",Color("bbb397"))
	var calles_del_plano: Array[Dictionary] = []
	for calle: Dictionary in datos.calles:
		if str(calle.id).begins_with(identificador+"_") or (es_a and calle.id=="ramal_cantera"):
			if calle.tipo!="enlace":calles_del_plano.append(calle)
	set_meta("calles_del_plano",calles_del_plano)
	terreno = TERRENO.new()
	terreno.name = "Terreno"
	terreno.position = Vector3(_centro.x,0,_centro.y)
	terreno.tamano = 230
	terreno.celdas = 96
	terreno.set("recinto",Rect2(-recinto.size/2,recinto.size))
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("aaa58d")
	material.roughness = 1
	terreno.material = material
	add_child(terreno)
	var ruta := "res://mundo/riscabruna_ciudad/solares/"+("carga_y_oficios" if es_a else "canteros_y_anclajes")+".tscn"
	var casas := (load(ruta) as PackedScene).instantiate() as Node3D
	for casa: Node3D in casas.get_children():
		casa.generar_habitantes_de_revision = not en_aventura
	add_child(casas)
	var plano_casas: Array[Dictionary] = []
	for casa: Node3D in casas.get_children():
		edificios[casa.ficha.id] = casa
		plano_casas.append({"posicion":Vector2(casa.position.x,casa.position.z),"planta":Vector2(casa.w,casa.d),"giro":casa.rotation.y})
	set_meta("casas_del_plano",plano_casas)
	_calzada()
	_bordes()
	if es_a:_cisterna()
	_vegetacion()
	_vida_urbana()

func contiene(p: Vector3) -> bool:
	var q := to_local(p)
	return recinto.grow(15).has_point(Vector2(q.x,q.z))

func _es_calle(p: Vector2) -> bool:
	for c: Dictionary in datos.calles:
		if not str(c.id).begins_with(identificador+"_") and not (identificador=="A" and c.id=="ramal_cantera"):continue
		if c.tipo=="enlace":continue
		var puntos: Array = c.puntos
		for i in puntos.size()-1:
			var a := Vector2(float(puntos[i][0]),float(puntos[i][1]))
			var b := Vector2(float(puntos[i+1][0]),float(puntos[i+1][1]))
			if Geometry2D.get_closest_point_to_segment(p,a,b).distance_to(p)<float(c.ancho)/2:return true
	for plaza: Dictionary in datos.plazas:
		var r: Array = plaza.rect
		if (float(r[0])>0)!=(identificador=="A"):continue
		if Rect2(float(r[0]),float(r[1]),float(r[2]),float(r[3])).has_point(p):return true
	return false

func _calzada() -> void:
	var lote:=_generar_calzada()
	var piedra:=MultiMeshInstance3D.new()
	piedra.name="CallesYPlazasSinSuperposicion"
	piedra.multimesh=lote
	piedra.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(piedra)

func _generar_calzada() -> MultiMesh:
	var puntos: PackedVector3Array=geometria_preparada.calzada_para(identificador,datos) if geometria_preparada else PackedVector3Array()
	# Una única cuadrícula impide superponer superficies en cruces de calles y plazas.
	if puntos.is_empty():
		for j in ceili((recinto.size.y+8)/.8):
			for i in ceili((recinto.size.x+12)/1.12):
				var x := recinto.position.x-5+i*1.12+(j%2)*.56
				var z := recinto.position.y-4+j*.8
				if _es_calle(Vector2(x,z)):puntos.append(Vector3(x,1.27,z))
	puntos_calzada=puntos
	var lote := MultiMesh.new()
	lote.transform_format = MultiMesh.TRANSFORM_3D
	lote.use_colors = true
	var malla := BoxMesh.new()
	malla.size = Vector3(1.08,.035,.76)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("c1b8a0")
	material.roughness = 1
	material.vertex_color_use_as_albedo = true
	malla.material = material
	lote.mesh = malla
	lote.instance_count = puntos.size()
	for i in puntos.size():
		lote.set_instance_transform(i,Transform3D(Basis.IDENTITY,puntos[i]))
		var tono := .96+.035*sin(i*4.37)
		lote.set_instance_color(i,Color(tono,tono,tono))
	return lote

func _solido(padre: Node3D,nombre: String,p: Vector3,t: Vector3,apoyo := false) -> void:
	PIEZAS.colision(padre,nombre,p,t)
	if not apoyo:(padre.get_child(padre.get_child_count()-1) as StaticBody3D).add_to_group("sin_superficie_de_apoyo")

func _bordes() -> void:
	var limite := recinto.grow(7)
	var grupo := Node3D.new()
	grupo.name = "RiscosYContenciones"
	add_child(grupo)
	var modelo := preload("res://mundo/junco_muestra/modelos/Roca.glb")
	var piedra := StandardMaterial3D.new()
	piedra.albedo_color = Color("8c8d81")
	piedra.roughness = 1
	var indice := 0
	for lado: int in [-1,1]:
		var z := limite.get_center().y+lado*limite.size.y/2
		_solido(grupo,"LimiteNorteSur",Vector3(limite.get_center().x,6,z),Vector3(limite.size.x+4,12,1.0))
		for i in ceili(limite.size.x/6):
			var x := limite.position.x+i*6
			_roca(grupo,modelo,piedra,Vector3(x,1.0,z),indice)
			indice+=1
	for lado: int in [-1,1]:
		var x := limite.get_center().x+lado*limite.size.x/2
		var abertura := 0.0 if identificador=="A" else -10.0
		# El recodo al otro distrito queda por dentro del borde; el acceso exterior se reserva.
		for tramo in [Vector2(limite.position.y,abertura-5),Vector2(abertura+5,limite.end.y)]:
			_solido(grupo,"LimiteEsteOeste",Vector3(x,6,(tramo.x+tramo.y)/2),Vector3(1,12,tramo.y-tramo.x))
		for i in ceili(limite.size.y/6):
			var z := limite.position.y+i*6
			if absf(z-abertura)<7:continue
			_roca(grupo,modelo,piedra,Vector3(x,1,z),indice)
			indice+=1
	# Umbrales exteriores cerrados en esta construcción independiente, sin huecos al vacío.
	for lado: int in [-1,1]:
		var x := limite.get_center().x+lado*limite.size.x/2
		_solido(grupo,"TopeDelRecinto",Vector3(x,4,0 if identificador=="A" else -10),Vector3(1,8,10))

func _roca(padre: Node3D,recurso: PackedScene,material: Material,p: Vector3,i: int) -> void:
	var roca := recurso.instantiate() as Node3D
	roca.name = "Risco%03d"%i
	roca.position = p
	roca.position += Vector3(sin(i*2.4)*.7,-.15,cos(i*1.9)*.7)
	roca.rotation.y = i*2.399
	roca.scale = Vector3(4.1+sin(i)*.8,6.0+cos(i*1.7)*1.5,4.0+sin(i*.6)*.7)
	for visual: MeshInstance3D in roca.find_children("*","MeshInstance3D",true,false):
		visual.material_override = material
		visual.create_trimesh_collision()
	padre.add_child(roca)

func _cisterna() -> void:
	var base := MeshInstance3D.new()
	base.name = "CisternaDeOficios"
	var cilindro := CylinderMesh.new()
	cilindro.top_radius = 2.6
	cilindro.bottom_radius = 2.8
	cilindro.height = .7
	cilindro.radial_segments = 24
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("a5a08d")
	material.roughness = 1
	cilindro.material = material
	base.mesh = cilindro
	base.position = Vector3(53,1.6,-9)
	add_child(base)
	_solido(self,"PiedraDeCisterna",base.position,Vector3(5.2,.7,5.2),true)
	var agua := MeshInstance3D.new()
	var plano := CylinderMesh.new()
	plano.top_radius = 2.25
	plano.bottom_radius = 2.25
	plano.height = .025
	plano.radial_segments = 24
	material = StandardMaterial3D.new()
	material.albedo_color = Color("6f9795")
	plano.material = material
	agua.mesh = plano
	agua.position = Vector3(53,1.96,-9)
	add_child(agua)

func _vegetacion() -> void:
	var grupo := Node3D.new()
	grupo.name = "VegetacionDeBorde"
	add_child(grupo)
	var puntos: Array = [Vector2(10,-48),Vector2(118,-48),Vector2(123,54),Vector2(83,45)] if identificador=="A" else [Vector2(-129,-55),Vector2(-11,-55),Vector2(-126,41),Vector2(-12,15)]
	var arbol := preload("res://mundo/junco_muestra/modelos/ArbolCostero.glb")
	for p: Vector2 in puntos:
		var libre := true
		for casa: Node3D in edificios.values():
			var r: Array = casa.ficha.rect
			if Rect2(float(r[0]),float(r[1]),float(r[2]),float(r[3])).grow(4).has_point(p):libre=false
		if not libre:continue
		var visual := arbol.instantiate() as Node3D
		visual.position = Vector3(p.x,1.25,p.y)
		visual.scale = Vector3.ONE*.80
		grupo.add_child(visual)
		var cuerpo := StaticBody3D.new()
		cuerpo.collision_layer = 16
		cuerpo.position = visual.position+Vector3.UP*1.5
		var forma := CollisionShape3D.new()
		var tronco := CylinderShape3D.new()
		tronco.radius = .35
		tronco.height = 3
		forma.shape = tronco
		cuerpo.add_child(forma)
		grupo.add_child(cuerpo)
	var azar := RandomNumberGenerator.new()
	azar.seed = 91226 if identificador=="A" else 91227
	var arbusto := preload("res://mundo/junco_muestra/modelos/Matorral.glb")
	for i in 55:
		var p := Vector2(azar.randf_range(recinto.position.x,recinto.end.x),azar.randf_range(recinto.position.y,recinto.end.y))
		if _es_calle(p):continue
		var libre := true
		for casa: Node3D in edificios.values():
			var r: Array = casa.ficha.rect
			if Rect2(float(r[0]),float(r[1]),float(r[2]),float(r[3])).grow(3).has_point(p):libre=false
		if not libre:continue
		var mata := arbusto.instantiate() as Node3D
		mata.position = Vector3(p.x,1.25,p.y)
		mata.rotation.y = azar.randf_range(-PI,PI)
		mata.scale = Vector3.ONE*azar.randf_range(.40,.70)
		grupo.add_child(mata)

func _vida_urbana() -> void:
	var t := preload("res://mundo/mallas_de_entorno.gd").new()
	var m := PIEZAS.materiales(Color("b9b19b"),Color("a46b4d"))
	var grupo := Node3D.new()
	grupo.name = "PatiosYTrabajo"
	add_child(grupo)
	var bancos: Array = [Vector2(48,-9),Vector2(58,-9),Vector2(53,-15)] if identificador=="A" else [Vector2(-96,-24),Vector2(-67,-24),Vector2(-113,0)]
	for p: Vector2 in bancos:
		var centro := Vector3(p.x,1.85,p.y)
		t.bloque(centro,Vector3(2.3,.14,.55),m.madera)
		for lado: int in [-1,1]:t.bloque(centro+Vector3(lado*.8,-.3,0),Vector3(.25,.6,.5),m.piedra)
		_solido(grupo,"Banco",centro-Vector3.UP*.25,Vector3(2.3,.65,.55),true)
	var acopios: Array = [Vector2(99,-9),Vector2(119,-9),Vector2(119,9)] if identificador=="A" else [Vector2(-130,4),Vector2(-109,21),Vector2(-102,21)]
	for p: Vector2 in acopios:
		for i in 3:
			var centro := Vector3(p.x+(i%2)*.85,1.65+(i/2)*.76,p.y)
			t.bloque(centro,Vector3(.8,.76,.9),m.clara)
			for lado: int in [-1,1]:t.bloque(centro+Vector3(lado*.24,0,.46),Vector3(.06,.72,.04),m.oscura)
			_solido(grupo,"Acopio",centro,Vector3(.8,.76,.9),true)
	t.terminar(grupo,"MobiliarioExterior")
