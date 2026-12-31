extends RefCounted
## Ornamentación original agrupada por material; no añade colisiones al paso.
const RECIBIDOS := preload("res://mundo/kharzun/recursos_recibidos.gd")
const TALLER = preload("res://mundo/mallas_de_entorno.gd")
static func fachada(casa: Node3D,t: Vector3,m: Dictionary) -> void:
	var lote:=TALLER.new()
	var frente:=t.z*.5+.42
	for lado in [-1.0,1.0]:
		for z in [-t.z*.5,frente-.15]:
			var x: float=lado*(t.x*.5-.6)
			lote.bloque(Vector3(x,.32,z),Vector3(1.8,.64,1.8),m.piedra)
			lote.viga(Vector3(x+lado*.4,.6,z+.25),Vector3(x,t.y-.25,z),.85,m.piedra)
			lote.bloque(Vector3(x,t.y-.12,z),Vector3(1.6,.6,1.5),m.clara)
		var x: float=lado*2.65
		lote.bloque(Vector3(x,1.9,frente),Vector3(.52,3.8,.58),m.piedra)
		lote.bloque(Vector3(x,.18,frente),Vector3(.8,.36,.85),m.clara)
		lote.viga(Vector3(0,5.45,frente+.05),Vector3(lado*3.1,3.95,frente+.05),.32,m.clara)
		lote.viga(Vector3(0,5.05,frente+.08),Vector3(lado*1.85,4.15,frente+.08),.12,m.oscura)
		# Banderolas de arcilla oscura, sin emblemas narrativos nuevos.
		var bandera:=Vector3(lado*4.05,3.3,frente)
		lote.bloque(bandera,Vector3(.85,2.15,.08),m.arcilla)
		lote.viga(bandera+Vector3(-.36,1.15,0),bandera+Vector3(.36,1.15,0),.07,m.clara)
		lote.viga(bandera+Vector3(-.24,.2,.07),bandera+Vector3(0,-.22,.07),.055,m.clara)
		lote.viga(bandera+Vector3(0,-.22,.07),bandera+Vector3(.24,.2,.07),.055,m.clara)
		for r in [-.3,0.0,.3]:
			lote.bloque(Vector3(lado*t.x*.32+r,2.8,t.z*.5+.115),Vector3(.055,1.4,.055),m.oscura)
		lote.bloque(Vector3(lado*t.x*.32,2.8,t.z*.5+.13),Vector3(1.5,.07,.08),m.oscura)
		for z in [-t.z*.25,t.z*.12]:
			lote.bloque(Vector3(lado*(t.x*.5+.03),2.6,z),Vector3(.12,1.5,1),m.oscura)
			lote.bloque(Vector3(lado*(t.x*.5+.1),2.6,z),Vector3(.07,1.1,.62),m.brillo)
	# Batientes y travesaños contenidos dentro del marco.
	for lado in [-1.0,1.0]:
		lote.bloque(Vector3(lado*.78,1.8,t.z*.5+.17),Vector3(1.45,3.4,.12),m.oscura)
		for y in [1.0,2.6]:
			lote.viga(Vector3(lado*1.4,y-.6,t.z*.5+.27),Vector3(lado*.12,y+.6,t.z*.5+.27),.10,m.clara)
		lote.bloque(Vector3(lado*.17,1.8,t.z*.5+.3),Vector3(.07,.3,.07),m.brillo)
	for lado in [-1.0,1.0]:
		lote.bloque(Vector3(0,.35,lado*t.z*.5),Vector3(t.x+1,.35,1.1),m.piedra)
	lote.terminar(casa,"Relieves")
static func espacio(ciudad: Node3D,m: Dictionary) -> void:
	var lote:=TALLER.new()
	for x in [-104.0,-80.0,-60.0,-25.0,31.0,97.0,121.0]:
		for z in [-22.6,48.6]:
			lote.bloque(Vector3(x,.4,z),Vector3(1,.8,1),m.piedra)
			lote.bloque(Vector3(x,1.2,z),Vector3(.65,.8,.65),m.arcilla)
			lote.bloque(Vector3(x,1.7,z),Vector3(1,.2,1),m.clara)
	for x in [-10.0,19.0]:
		lote.bloque(Vector3(x,.46,27.2),Vector3(3.6,.4,1),m.piedra)
		for lado in [-1.0,1.0]:lote.bloque(Vector3(x+lado*1.5,.22,27.2),Vector3(.5,.44,.8),m.arcilla)
	for i in 20:
		var angulo:=TAU*i/20
		var p:=Vector3(64+cos(angulo)*18.7,2.7,18+sin(angulo)*18.7)
		if p.x<47:continue
		lote.bloque(p,Vector3(.9,5.4,1.4),m.piedra,Vector3(0,-angulo,0))
	lote.terminar(ciudad,"DetalleUrbano")
	if _formaciones_recibidas(ciudad):
		return
	# Rocas de borde reutilizables, fuera de la calzada y sin tapar la circulación.
	var rocas:=TALLER.new()
	for i in 30:
		var x: float=-126+(i/2)*17.5
		var z := 63.0 + 6.0*sin(i*1.55)
		var piedra:=SphereMesh.new();piedra.radius=1;piedra.height=2;piedra.radial_segments=9;piedra.rings=5
		var escala:=Vector3(2.4+(i%3)*.7,2.0+(i%4)*.6,2.8)
		rocas.agregar(piedra,Transform3D(Basis.from_euler(Vector3(.2,i*.7,.3)).scaled(escala),Vector3(x,.1,z)),m.oscura)
	rocas.terminar(ciudad,"RocaPerimetral")
static func _formaciones_recibidas(ciudad: Node3D) -> bool:
	if not RECIBIDOS.disponible("roca_1"):
		return false
	var formas := Node3D.new()
	formas.name = "FormacionesRecibidas"
	ciudad.add_child(formas)
	# Dos bordes erosionados dejan corredores hacia el fondo de la cuenca.
	for lugar: Vector3 in [Vector3(-116,-.68,66),Vector3(-106,-.64,71),Vector3(-94,-.55,76),
			Vector3(-35,-.6,74),Vector3(-24,-.6,68),Vector3(-15,-.5,70),
			Vector3(51,-.58,70),Vector3(61,-.6,74),Vector3(102,-.6,68),Vector3(110,-.6,73)]:
		RECIBIDOS.colocar("roca_1", formas, "Afloramiento", lugar, Vector3(14,6,12), lugar.x*.113)
	for lugar: Vector3 in [Vector3(-112,-.15,48),Vector3(-91,-.15,-43),Vector3(9,-.15,49),Vector3(99,-.15,-42)]:
		RECIBIDOS.colocar("roca_2", formas, "RocaDeLaCiudad", lugar, Vector3(3.5,1.35,2.6), lugar.x*.1, true)
	for lugar: Vector3 in [Vector3(-118,-2,85),Vector3(-86,-2,96),Vector3(28,-2,103),Vector3(58,-2,91)]:
		RECIBIDOS.colocar("roca_3", formas, "EstratoDistante", lugar, Vector3(46,16,34), lugar.x*.022)
	for lugar: Vector3 in [Vector3(-145,-3,104),Vector3(78,-3,116),Vector3(118,-3,110)]:
		RECIBIDOS.colocar("roca_4", formas, "MacizoDelHorizonte", lugar, Vector3(65,25,48), lugar.x*.016)
	return true

static func reserva_de_camara(interior: Node3D,p: Vector3,t: Vector3) -> void:
	var cuerpo:=StaticBody3D.new();cuerpo.name="ReservaDeCamara";cuerpo.position=p;cuerpo.collision_layer=128;cuerpo.collision_mask=0
	var forma:=CollisionShape3D.new();var caja:=BoxShape3D.new();caja.size=t;forma.shape=caja;cuerpo.add_child(forma);interior.add_child(cuerpo)
static func taller(interior: Node3D,m: Dictionary) -> void:
	var lote:=TALLER.new()
	for lado in [-1.0,1.0]:
		for z in [-4.8,0.0,4.8]:
			lote.bloque(Vector3(lado*6.65,3,z),Vector3(.6,6,.6),m.clara)
			reserva_de_camara(interior,Vector3(lado*6.65,3,z),Vector3(.65,6,.65))
		reserva_de_camara(interior,Vector3(lado*5.5,1.8,-2),Vector3(2.1,3.1,3.1))
		if lado > 0.0:
			lote.bloque(Vector3(4.8,.7,0),Vector3(1.2,1.4,2.5),m.oscura)
			reserva_de_camara(interior,Vector3(4.8,.7,0),Vector3(1.25,1.4,2.55))
		if not RECIBIDOS.disponible("repisa"):
			for y in [1.5,2.25,3.0]:lote.bloque(Vector3(lado*5.5,y,-2),Vector3(2,.13,3),m.piedra)
	for z in [-4.8,0.0,4.8]:lote.bloque(Vector3(0,6.3,z),Vector3(13.5,.45,.6),m.piedra)
	if RECIBIDOS.disponible("repisa"):
		for altura in [1.45,2.20,2.95]:
			RECIBIDOS.colocar("repisa", interior, "RepisaDeLaForja", Vector3(6.52,altura,-2), Vector3(.75,.26,2.55), PI*.5)
	# Arco de ladrillo coloreado alrededor de la boca de la fragua.
	if not RECIBIDOS.disponible("horno"):
		_decorar_horno(lote,m)
	if not RECIBIDOS.disponible("mesa_forjador"):
		_decorar_banco(lote,m)
	lote.terminar(interior,"OficioYRelieves")
	var horno:=OmniLight3D.new();horno.position=Vector3(-4,1.3,-2.5);horno.omni_range=5;horno.light_color=Color("eaa45e");horno.light_energy=.8;interior.add_child(horno)

static func _decorar_horno(lote: RefCounted,m: Dictionary) -> void:
	for i in range(7):
		var angulo:=PI*i/6.0
		var p:=Vector3(-4.0+cos(angulo)*.70,1.28+sin(angulo)*.72,-2.89)
		lote.bloque(p,Vector3(.28,.24,.16),m.piedra,Vector3(0,0,angulo))
	for lado: float in [-1.0,1.0]:
		for y: float in [.74,1.02]:
			lote.bloque(Vector3(-4+lado*.70,y,-2.89),Vector3(.28,.24,.16),m.piedra)
	lote.bloque(Vector3(-4,1.3,-2.96),Vector3(1.10,1.22,.08),m.oscura)
	lote.bloque(Vector3(-4,.9,-2.89),Vector3(1.0,.45,.08),m.brillo)

static func _decorar_banco(lote: RefCounted,m: Dictionary) -> void:
	lote.bloque(Vector3(0,.48,-2.14),Vector3(3.65,.12,.14),m.clara)
	for x: float in [-1.68,1.68]:
		lote.bloque(Vector3(x,.68,-2.13),Vector3(.14,1.27,.15),m.piedra)
	for i in 4:
		lote.bloque(Vector3(-1.5+i*.20,1.36,-2.8),Vector3(.16,.12,.38),m.clara)
	if not RECIBIDOS.disponible("yunque"):
		lote.bloque(Vector3(0,1.94,-3),Vector3(1.50,.10,.58),m.oscura)
	lote.viga(Vector3(1.3,1.4,-2.5),Vector3(2.0,1.4,-2.4),.10,m.oscura)
	lote.bloque(Vector3(1.3,1.48,-2.5),Vector3(.36,.22,.22),m.piedra)
