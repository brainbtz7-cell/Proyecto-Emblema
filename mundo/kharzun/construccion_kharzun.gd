extends RefCounted
const TALLER = preload("res://mundo/mallas_de_entorno.gd")
const RECIBIDOS := preload("res://mundo/kharzun/recursos_recibidos.gd")
const ACCESO_CUEVA := preload("res://mundo/kharzun/cueva/acceso_de_roca.gd")
static func material(color: Color) -> ShaderMaterial:
	var m:=ShaderMaterial.new();m.shader=preload("res://mundo/kharzun/piedra_y_arcilla.gdshader");m.set_shader_parameter("tono",color);return m
static func bloque(padre: Node3D,nombre: String,p: Vector3,t: Vector3,m: Material,solido := true,giro := 0.0) -> MeshInstance3D:
	var vista:=MeshInstance3D.new();vista.name=nombre;var caja:=BoxMesh.new();caja.size=t;vista.mesh=caja;vista.material_override=m;vista.position=p;vista.rotation.y=giro;padre.add_child(vista)
	if solido:
		var cuerpo:=StaticBody3D.new();var forma:=CollisionShape3D.new();var fisica:=BoxShape3D.new();fisica.size=t;forma.shape=fisica;cuerpo.add_child(forma);vista.add_child(cuerpo)
	return vista
static func rotulo(padre: Node3D,texto: String,p: Vector3) -> void:
	var l:=Label3D.new();l.text=texto;l.position=p;l.font=preload("res://interfaz/fuentes/cormorant_garamond.ttf");l.font_size=55;l.pixel_size=.014;l.billboard=BaseMaterial3D.BILLBOARD_ENABLED;padre.add_child(l)
static func edificio(padre: Node3D,nombre: String,p: Vector3,t: Vector3,m: Dictionary) -> Node3D:
	var casa:=Node3D.new();casa.name=nombre;casa.position=p;padre.add_child(casa)
	bloque(casa,"Cimiento",Vector3(0,.08,0),Vector3(t.x+.6,.16,t.z+.6),m.piedra)
	bloque(casa,"Cuerpo",Vector3(0,t.y*.5,0),t,m.arcilla)
	var lote:=TALLER.new()
	for lado in [-1.0,1.0]:
		for z in [-t.z*.5,t.z*.5]:lote.bloque(Vector3(lado*(t.x*.5-.5),t.y*.5,z),Vector3(1,t.y,.85),m.piedra)
		lote.bloque(Vector3(0,t.y+.25,lado*t.z*.5),Vector3(t.x+1,.5,.65),m.clara)
	lote.bloque(Vector3(0,t.y+.2,0),Vector3(t.x+.8,.4,t.z+.8),m.piedra)
	lote.bloque(Vector3(0,t.y+.6,0),Vector3(t.x-1,.4,t.z-1),m.arcilla)
	lote.bloque(Vector3(0,t.y+.9,0),Vector3(t.x-2,.2,t.z-2),m.clara)
	# La fachada permanece completa. La puerta usa el viaje existente hacia la cámara seca.
	lote.bloque(Vector3(0,1.8,t.z*.5+.08),Vector3(3.2,3.6,.13),m.oscura)
	for lado in [-1.0,1.0]:lote.bloque(Vector3(lado*1.9,2.0,t.z*.5+.15),Vector3(.6,4,.6),m.clara)
	lote.bloque(Vector3(0,4.1,t.z*.5+.12),Vector3(4.5,.45,.7),m.piedra)
	for i in range(1,int(t.y/1.4)):
		lote.bloque(Vector3(0,i*1.4,t.z*.5+.03),Vector3(t.x-.4,.05,.05),m.oscura)
	for lado in [-1.0,1.0]:
		lote.bloque(Vector3(lado*t.x*.32,2.8,t.z*.5+.04),Vector3(1.4,1.8,.06),m.oscura)
		lote.bloque(Vector3(lado*t.x*.32,2.8,t.z*.5+.08),Vector3(.75,1.3,.04),m.brillo)
	lote.terminar(casa,"Fachada")
	preload("res://mundo/kharzun/detalle_arquitectonico.gd").fachada(casa,t,m)
	return casa
static func construir(ciudad: Node3D,ajustes_cueva: Resource=null) -> Dictionary:
	var a: Resource=ciudad.ajustes
	var m: Dictionary={"piedra":material(a.color_piedra),"clara":material(a.color_arena),"arcilla":material(a.color_arcilla),"oscura":material(Color("493c2c")),"brillo":material(Color("b68b4a"))}
	var suelo: Node3D=load("res://mundo/kharzun/suelo_kharzun.gd").new();suelo.name="Terreno";ciudad.add_child(suelo)
	var tierra := RECIBIDOS.suelo("suelo_ciudad", m.piedra) as StandardMaterial3D
	var tramos := PackedVector4Array()
	for z in [-18.0,44.0]:tramos.append(Vector4(0,z,124,4))
	for x in [-95.0,-58.0,-22.0,30.0,100.0]:tramos.append(Vector4(x,-2.5,2,46.5))
	tramos.append_array(PackedVector4Array([Vector4(-72,27.5,1.5,16.5),Vector4(-45,41,2,3),
		Vector4(5,35,2.5,9),Vector4(36,31,2.5,13),Vector4(42,18,6,2.5)]))
	var superficie_urbana: Material = m.piedra if tierra==null else RECIBIDOS.lecho_de_ciudad(tierra,tramos,a.color_arena)
	bloque(suelo,"PlataformaContinua",Vector3(0,-.2,0),Vector3(a.recinto.size.x,.4,a.recinto.size.y),superficie_urbana)
	_lecho_exterior(ciudad,RECIBIDOS.suelo("suelo_ciudad",m.arcilla))
	if tierra==null:
		var calles:=TALLER.new()
		for tramo in tramos:
			calles.bloque(Vector3(tramo.x,.032,tramo.y),Vector3(tramo.z*2,.02,tramo.w*2),m.clara)
		calles.terminar(ciudad,"Calzadas")
	edificio(ciudad,"Posada",Vector3(-72,0,3),Vector3(20,9,16),m)
	edificio(ciudad,"ForjaExterior",Vector3(-45,0,30),Vector3(20,6,16),m)
	rotulo(ciudad,"Posada",Vector3(-72,4.7,11.8));rotulo(ciudad,"Forja",Vector3(-45,4.7,38.8))
	# Reservas de la capital según las plantas V2; no generan encargos o habitantes nuevos.
	var plano: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://arte_diseno/kharzun/planos_y_vinetas_v2/plano_urbano_v2.json"))
	var i:=0
	for r: Array in plano.reservas_urbanas:
		i+=1;edificio(ciudad,"ReservaUrbana%02d"%i,Vector3(float(r[0])+float(r[2])/2,0,float(r[1])+float(r[3])/2),Vector3(float(r[2]),5.0+(i%3)*2.1,float(r[3])),m)
	var patio:=Node3D.new();patio.name="PatioDeInstruccion";ciudad.add_child(patio)
	bloque(patio,"SueloPatio",Vector3(5.5,.04,13),Vector3(47,.06,26),m.clara,false)
	for indice_patio in 2:
		var centro:=Vector3(-4 if indice_patio==0 else 13,0,13)
		var nombre: String=["Primera prueba","Segunda prueba"][indice_patio]
		rotulo(patio,nombre,centro+Vector3(-1.9,2.3,5.45))
		for lado: float in [-1.0,1.0]:
			var p:=centro+Vector3(lado*1.85,0,4.9)
			bloque(patio,"PilarDeEntrada",p+Vector3.UP*.62,Vector3(.28,1.24,.28),m.arcilla,false)
			bloque(patio,"RemateDeEntrada",p+Vector3.UP*1.28,Vector3(.4,.14,.4),m.brillo,false)
		var aro:=MeshInstance3D.new();var anillo:=TorusMesh.new();anillo.inner_radius=4.65;anillo.outer_radius=4.8;anillo.rings=32;anillo.ring_segments=6;aro.mesh=anillo;aro.material_override=m.arcilla;aro.position=centro+Vector3.UP*.1;patio.add_child(aro)
		for j in 12:
			var angulo:=TAU*j/12
			if j in [2,3,4]:continue
			bloque(patio,"Poste",centro+Vector3(cos(angulo)*4.9,.4,sin(angulo)*4.9),Vector3(.16,.8,.16),m.oscura)
	for x in [-15.0,25.0]:bloque(patio,"BordePatio",Vector3(x,.45,26),Vector3(8,.9,.7),m.piedra)
	bloque(patio,"MesaInstructor",Vector3(5,.6,1),Vector3(3,1.2,1.1),m.arcilla)
	var coliseo:=Node3D.new();coliseo.name="Coliseo";coliseo.position=Vector3(64,0,18);ciudad.add_child(coliseo)
	for j in 32:
		var angulo:=TAU*j/32
		if absf(wrapf(angulo-PI,-PI,PI))<.22:continue
		var p:=Vector3(cos(angulo)*18,2.6,sin(angulo)*18)
		bloque(coliseo,"Muro%02d"%j,p,Vector3(3.7,5.2,1.0),m.arcilla,true,-angulo+PI*.5)
		bloque(coliseo,"Remate%02d"%j,p+Vector3.UP*2.7,Vector3(3.9,.4,1.3),m.clara,false,-angulo+PI*.5)
	preload("res://mundo/kharzun/graderio.gd").construir(coliseo,m.piedra)
	preload("res://mundo/kharzun/graderio.gd").espectadores(coliseo)
	for z in [-4.2,4.2]:bloque(coliseo,"Jamba",Vector3(-18,2.8,z),Vector3(1.1,5.6,1.1),m.clara)
	bloque(coliseo,"Dintel",Vector3(-18,5.8,0),Vector3(1.4,.6,9.6),m.piedra)
	var arena:=MeshInstance3D.new();var disco:=CylinderMesh.new();disco.top_radius=11.7;disco.bottom_radius=11.7;disco.height=.05;disco.radial_segments=48;arena.mesh=disco;arena.position.y=.04;arena.material_override=m.clara;coliseo.add_child(arena)
	rotulo(coliseo,"Coliseo de la prueba",Vector3(-18,6.8,0))
	# Cerco visible y volumen técnico alto: ni el salto ni el nado cruzan el perímetro.
	for lado in [-1.0,1.0]:
		if lado < 0 and ajustes_cueva != null and ajustes_cueva.modulos_recibidos != null and ajustes_cueva.modulos_recibidos.habilitados:
			var boca_x: float = ajustes_cueva.acceso_ciudad.x
			_tramo_de_muralla(ciudad,"MurallaNorteOeste",m.piedra,-130,boca_x-ACCESO_CUEVA.SEMIANCHO)
			_tramo_de_muralla(ciudad,"MurallaNorteEste",m.piedra,boca_x+ACCESO_CUEVA.SEMIANCHO,130)
		else:
			bloque(ciudad,"Muralla",Vector3(0,1.2,lado*55),Vector3(260,2.4,1),m.piedra)
		var limite:=bloque(ciudad,"LimiteTecnico",Vector3(0,5,lado*55.4),Vector3(260,10,.35),m.oscura);limite.visible=false
		bloque(ciudad,"Muralla",Vector3(lado*129,1.2,17),Vector3(1,2.4,78),m.piedra)
		bloque(ciudad,"FlancoNorte",Vector3(lado*129,3.5,-38.5),Vector3(1.45,7,35),m.piedra)
		limite=bloque(ciudad,"LimiteTecnico",Vector3(lado*129.4,5,0),Vector3(.35,10,112),m.oscura);limite.visible=false

	var interior:=Node3D.new();interior.name="CamaraSeca";interior.position=Vector3(0,-100,0);ciudad.add_child(interior)
	bloque(interior,"Piso",Vector3(0,-.15,0),Vector3(14,.3,12),m.clara)
	for lado in [-1.0,1.0]:
		bloque(interior,"Muro",Vector3(lado*7,3.5,0),Vector3(.5,7,12),m.arcilla).get_child(0).collision_layer=129
		if lado<0:bloque(interior,"Muro",Vector3(0,3.5,-6),Vector3(14,7,.5),m.piedra).get_child(0).collision_layer=129
		else:
			for costado in [-1.0,1.0]:bloque(interior,"MuroDeSalida",Vector3(costado*4.45,3.5,6),Vector3(5.1,7,.5),m.piedra).get_child(0).collision_layer=129
			bloque(interior,"Sobrepuerta",Vector3(0,5.8,6),Vector3(3.8,2.4,.5),m.piedra).get_child(0).collision_layer=129
	bloque(interior,"Techo",Vector3(0,7,0),Vector3(14,.4,12),m.piedra).get_child(0).collision_layer=129
	bloque(interior,"BancoDeForja",Vector3(0,.65,-3),Vector3(4,1.3,1.6),m.oscura)
	bloque(interior,"Yunque",Vector3(0,1.6,-3),Vector3(1.7,.6,.65),m.piedra)
	bloque(interior,"Horno",Vector3(-4,1.2,-4),Vector3(2,2.4,2),m.arcilla)
	var luz:=OmniLight3D.new();luz.position=Vector3(0,5,-1);luz.omni_range=17;luz.light_energy=2;luz.light_color=Color("ffe2b3");interior.add_child(luz)
	_puerta_interior(interior,m)
	preload("res://mundo/kharzun/detalle_arquitectonico.gd").espacio(ciudad,m)
	preload("res://mundo/kharzun/detalle_arquitectonico.gd").taller(interior,m)
	var banco := RECIBIDOS.reemplazar("mesa_forjador", interior.get_node("BancoDeForja"), Vector3(4.0,1.30,1.6))
	if banco.has_meta("medidas"):
		banco.position.x = .63
		# El tablero está 17 cm debajo del extremo superior de las herramientas de la malla.
		banco.set_meta("altura_tablero",1.131)
		RECIBIDOS.colocar("latigo", banco, "LatigoSobreLaMesa", Vector3(.43,1.131,.19), Vector3(.91,.16,.43), PI*.10)
	var original_yunque := interior.get_node("Yunque") as MeshInstance3D
	if RECIBIDOS.disponible("yunque"):
		var altura_banco := float(banco.get_meta("altura_tablero",1.30))
		var yunque := RECIBIDOS.colocar("yunque", interior, "YunqueDeTrabajo", banco.position+Vector3(-.59,altura_banco,.16), Vector3(.72,.38,.45), 0.0, true)
		var superficie: Vector3 = yunque.get_meta("medidas")
		yunque.set_meta("contacto", yunque.position + Vector3.UP * superficie.y)
		original_yunque.free()
	RECIBIDOS.reemplazar("horno", interior.get_node("Horno"), Vector3(2.35,2.65,2.15))
	if a.acabado_definido:preload("res://mundo/kharzun/acabado_visual.gd").aplicar(ciudad,m)
	preload("res://mundo/kharzun/modulos/montaje.gd").capital(ciudad,a.modulos_recibidos,m)
	return {"materiales":m,"interior":interior,"coliseo":coliseo}

static func _tramo_de_muralla(ciudad: Node3D,nombre: String,piedra: Material,desde: float,hasta: float) -> void:
	var centro := (desde+hasta)*.5
	var ancho := hasta-desde
	bloque(ciudad,nombre,Vector3(centro,3.8,-55),Vector3(ancho,7.6,1.6),piedra)
	bloque(ciudad,"Coronamiento"+nombre,Vector3(centro,7.67,-55.1),Vector3(ancho,.22,1.9),piedra,false)

static func _lecho_exterior(ciudad: Node3D,tierra: Material) -> void:
	var malla := SurfaceTool.new()
	malla.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in range(54,198,8):
		for x in range(-192,192,8):
			for punto: Vector2 in [Vector2(x,z),Vector2(x+8,z),Vector2(x,z+8),Vector2(x+8,z),Vector2(x+8,z+8),Vector2(x,z+8)]:
				var distancia := maxf(0.0,punto.y-56)
				var ondulacion := sin(punto.x*.048+punto.y*.041)*.62 + sin(punto.x*.082-punto.y*.031)*.28
				var altura := -.36 + smoothstep(0,24,distancia)*ondulacion
				malla.set_uv(punto*.16)
				malla.add_vertex(Vector3(punto.x,altura,punto.y))
	malla.index()
	malla.generate_normals()
	var lecho := MeshInstance3D.new()
	lecho.name = "LechoRocoso"
	lecho.mesh = malla.commit()
	lecho.material_override = tierra
	lecho.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ciudad.add_child(lecho)

static func _puerta_interior(interior: Node3D,m: Dictionary) -> void:
	for lado in [-1.0,1.0]:bloque(interior,"MarcoPuerta",Vector3(lado*1.8,2.2,5.65),Vector3(.35,4.4,.5),m.clara)
	bloque(interior,"DintelPuerta",Vector3(0,4.5,5.65),Vector3(4,.35,.5),m.clara)
	bloque(interior,"PuertaSalida",Vector3(0,2.1,5.8),Vector3(3.25,4.2,.18),m.oscura)
	for y in [1.0,3.1]:bloque(interior,"RefuerzoPuerta",Vector3(0,y,5.66),Vector3(3.15,.12,.08),m.brillo,false)
	bloque(interior,"TiradorPuerta",Vector3(.8,1.8,5.55),Vector3(.10,.35,.15),m.brillo,false)
	rotulo(interior,"Salida · E",Vector3(0,4.95,5.5))
