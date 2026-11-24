extends RefCounted
## Geometría original compartida por las tabernas; separada del servicio de descanso.
const TALLER := preload("res://mundo/mallas_de_entorno.gd")
const CASA := preload("res://mundo/casa_costera.gd")
const COSTERO := preload("res://shaders/material_costero.gdshader")

static func materiales(pared: Color,teja: Color) -> Dictionary:
	return {"pared":_acabado(pared,2),"tejado":_acabado(teja,1),
		"madera":_acabado(Color("785743"),0),"clara":_acabado(Color("ad845d"),0),
		"oscura":_acabado(Color("4f443c"),0),"piedra":_acabado(Color("938c7c"),2),
		"vidrio":_color(Color("efa65e")),"tela":_color(Color("a35f48")),
		"crema":_color(Color("e4d3ad")),"ceramica":_color(Color("6c9990"))}

static func construir(padre: Node3D,planta: Vector2,alto: float,m: Dictionary,identidad: IdentidadTaberna) -> void:
	var taller := TALLER.new()
	var sala := Node3D.new()
	sala.name = "Sala"
	padre.add_child(sala)
	# El suelo físico queda en .23, igual que el zócalo de la casa reemplazada.
	taller.bloque(Vector3(0,.225,0),Vector3(planta.x-.42,.02,planta.y-.42),m.oscura)
	for i in ceili(planta.y/.25):
		var z := -planta.y*.5+.13+i*.25
		taller.bloque(Vector3(0,.24,z),Vector3(planta.x-.45,.02,.235),m.clara if i%4 else m.madera)
	_mueble(taller,sala,"Mostrador",Vector3(0,.79,.65),Vector3(2.4,1.12,.55),m.madera)
	taller.bloque(Vector3(0,1.38,.65),Vector3(2.62,.13,.73),m.oscura)
	for i in 8:taller.bloque(Vector3((i-3.5)*.29,.82,.36),Vector3(.022,1.0,.035),m.clara)
	taller.bloque(Vector3(0,.50,.30),Vector3(2.4,.09,.10),m.oscura)
	# Mobiliario lateral: queda libre el eje puerta–mostrador y el paso junto a él.
	var x := planta.x*.32
	_mueble(taller,sala,"Mesa",Vector3(-x,.71,-.35),Vector3(1.15,.96,.9),m.oscura,false)
	taller.bloque(Vector3(-x,1.18,-.35),Vector3(1.3,.13,1.03),m.clara)
	for lado in [-1.0,1.0]:
		taller.bloque(Vector3(-x+lado*.4,.68,-.35),Vector3(.12,.9,.65),m.madera)
		_mueble(taller,sala,"Banco",Vector3(-x,.49,-.35+lado*.90),Vector3(1.2,.50,.38),m.madera)
	_mueble(taller,sala,"Camastro",Vector3(x,.43,.95),Vector3(1.15,.40,2.0),m.oscura)
	taller.bloque(Vector3(x,.68,.95),Vector3(1.08,.18,1.90),m.crema)
	taller.bloque(Vector3(x,.79,.60),Vector3(1.09,.055,1.20),m.tela)
	taller.bloque(Vector3(x,.84,1.60),Vector3(.83,.20,.38),m.crema)
	for z in [.0,1.90]:taller.bloque(Vector3(x,.72,z),Vector3(1.24,.76,.09),m.madera)
	var fondo := planta.y*.5-.36
	taller.bloque(Vector3(0,1.92,fondo),Vector3(2.25,.12,.40),m.oscura)
	for lado in [-1.0,1.0]:taller.bloque(Vector3(lado*1.04,1.08,fondo),Vector3(.10,1.70,.16),m.madera)
	taller.bloque(Vector3(0,.80,fondo),Vector3(2.20,.12,.36),m.madera)
	for i in 5:_jarra(taller,Vector3((i-2)*.38,2.03,fondo-.04),m)
	for p in [Vector3(-.8,1.47,.62),Vector3(.75,1.47,.65),Vector3(-x,1.28,-.32)]:_jarra(taller,p,m)
	for lado in [-1.0,1.0]:
		var p := Vector3(lado*(planta.x*.5-.52),.23,fondo-.20)
		_barril(taller,sala,p,m)
	taller.terminar(sala,"Mobiliario")
	var recorte := Node3D.new()
	recorte.name = "MurosRecortados"
	recorte.visible = false
	padre.add_child(recorte)
	var bajos := TALLER.new()
	for muro: Dictionary in CASA.muros_con_acceso(planta,alto,identidad.ancho_acceso,identidad.alto_acceso):
		if muro.posicion.y-muro.tamano.y*.5>.3:continue
		var tamano: Vector3 = muro.tamano
		tamano.y = identidad.altura_recorte
		var p: Vector3 = muro.posicion
		p.y = .23+tamano.y*.5
		bajos.bloque(p,tamano,m.pared)
		bajos.bloque(p+Vector3(0,tamano.y*.5,0),Vector3(tamano.x+.04,.075,tamano.z+.04),m.oscura)
	bajos.terminar(recorte,"ParedBaja")

static func senal(padre: Node3D,planta: Vector2,m: Dictionary,identidad: IdentidadTaberna) -> void:
	var taller := TALLER.new()
	var z := -planta.y*.5-.20
	var x := 1.55
	taller.bloque(Vector3(x,2.88,z-.22),Vector3(.13,.13,1.05),m.oscura)
	taller.viga(Vector3(x,2.43,z+.15),Vector3(x,2.86,z-.66),.09,m.madera)
	for lado in [-1.0,1.0]:taller.bloque(Vector3(x+lado*.38,2.61,z-.69),Vector3(.04,.44,.04),m.oscura)
	var cartel := _color(identidad.color_senal)
	var icono := _color(identidad.color_icono)
	taller.bloque(Vector3(x,2.18,z-.69),Vector3(1.18,.72,.13),m.oscura)
	taller.bloque(Vector3(x,2.18,z-.77),Vector3(1.07,.61,.035),cartel)
	# Jarra y cama: el mismo pictograma de servicio, sin inventar un emblema cultural.
	taller.bloque(Vector3(x-.24,2.22,z-.80),Vector3(.27,.29,.045),icono)
	var asa := TorusMesh.new()
	asa.inner_radius = .065
	asa.outer_radius = .10
	asa.rings = 16
	asa.ring_segments = 6
	taller.agregar(asa,Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3(x-.075,2.22,z-.80)),icono)
	taller.bloque(Vector3(x+.27,2.14,z-.80),Vector3(.36,.08,.045),icono)
	taller.bloque(Vector3(x+.11,2.22,z-.80),Vector3(.055,.24,.045),icono)
	taller.bloque(Vector3(x+.43,2.10,z-.80),Vector3(.055,.18,.045),icono)
	taller.bloque(Vector3(x+.20,2.22,z-.80),Vector3(.13,.08,.045),icono)
	var lona := _color(identidad.color_lona)
	taller.bloque(Vector3(.05,2.67,z-.35),Vector3(2.05,.065,1.04),lona,Vector3(-.15,0,0))
	taller.bloque(Vector3(.05,2.52,z-.85),Vector3(2.05,.19,.045),lona)
	var raiz := Node3D.new()
	raiz.name = "SenalDeTaberna"
	padre.add_child(raiz)
	taller.terminar(raiz,"Cartel")
	var texto := Label3D.new()
	texto.name = "Servicio"
	texto.text = identidad.servicio.to_upper()
	texto.font = preload("res://interfaz/fuentes/pixelify_sans.ttf")
	texto.font_size = 32
	texto.pixel_size = .006
	texto.position = Vector3(x,1.67,z-.81)
	texto.rotation.y = PI
	texto.outline_size = 6
	raiz.add_child(texto)
	var luz := OmniLight3D.new()
	luz.name = "LuzDeAcogida"
	luz.position = Vector3(.05,2.15,z-.35)
	luz.light_color = Color("ffc58a")
	luz.light_energy = .6
	luz.omni_range = 3.8
	padre.add_child(luz)

static func colision(padre: Node3D,nombre: String,p: Vector3,tamano: Vector3,giro := Vector3.ZERO) -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = nombre
	cuerpo.position = p
	cuerpo.rotation = giro
	padre.add_child(cuerpo)
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = tamano
	forma.shape = caja
	cuerpo.add_child(forma)

static func _mueble(taller: RefCounted,padre: Node3D,nombre: String,p: Vector3,tamano: Vector3,material: Material,mostrar := true) -> void:
	if mostrar:taller.bloque(p,tamano,material)
	colision(padre,nombre,p,tamano)

static func _jarra(taller: RefCounted,p: Vector3,m: Dictionary) -> void:
	var jarra := CylinderMesh.new()
	jarra.top_radius = .065
	jarra.bottom_radius = .075
	jarra.height = .16
	jarra.radial_segments = 12
	taller.agregar(jarra,Transform3D(Basis.IDENTITY,p+Vector3(0,.08,0)),m.ceramica)
	var asa := TorusMesh.new()
	asa.inner_radius = .025
	asa.outer_radius = .04
	asa.rings = 12
	asa.ring_segments = 5
	taller.agregar(asa,Transform3D(Basis(Vector3.RIGHT,PI*.5),p+Vector3(.08,.09,0)),m.ceramica)

static func _barril(taller: RefCounted,padre: Node3D,p: Vector3,m: Dictionary) -> void:
	var barril := CylinderMesh.new()
	barril.top_radius = .27
	barril.bottom_radius = .31
	barril.height = .85
	barril.radial_segments = 12
	taller.agregar(barril,Transform3D(Basis.IDENTITY,p+Vector3(0,.425,0)),m.madera)
	for y in [.14,.70]:
		var aro := TorusMesh.new()
		aro.inner_radius = .28
		aro.outer_radius = .315
		aro.rings = 16
		aro.ring_segments = 5
		taller.agregar(aro,Transform3D(Basis.IDENTITY,p+Vector3(0,y,0)),m.oscura)
	colision(padre,"Barril",p+Vector3(0,.425,0),Vector3(.62,.85,.62))

static func _acabado(color: Color,tipo: int) -> Material:
	var material := ShaderMaterial.new()
	material.shader = COSTERO
	material.set_shader_parameter("color",color)
	material.set_shader_parameter("acabado",tipo)
	return material

static func _color(color: Color) -> Material:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = .95
	return material
