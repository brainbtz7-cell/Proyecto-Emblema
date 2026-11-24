@tool
extends RefCounted
## Acabado visual original de las casas existentes. La huella física se define en Elementos.
const TALLER := preload("res://mundo/mallas_de_entorno.gd")

static func construir(padre: Node3D,planta: Vector2,alto: float,m: Dictionary,albor: bool,tejas: bool,abierta := false,ancho_acceso := 1.6,alto_acceso := 2.3) -> void:
	var taller := TALLER.new()
	var ancho := planta.x
	var fondo := planta.y
	var base := alto+.20
	var cima := base+ancho*.27
	taller.bloque(Vector3(0,-.12,0),Vector3(ancho+.22,.70,fondo+.22),m.piedra)
	if abierta:
		for muro: Dictionary in muros_con_acceso(planta,alto,ancho_acceso,alto_acceso):
			taller.bloque(muro.posicion,muro.tamano,m.pared)
	else:taller.bloque(Vector3(0,.20+alto*.5,0),Vector3(ancho,alto,fondo),m.pared)
	var tejado := PrismMesh.new()
	tejado.size = Vector3(ancho+.74,ancho*.27,fondo+.72)
	taller.agregar(tejado,Transform3D(Basis.IDENTITY,Vector3(0,base+ancho*.135,0)),m.tejado)
	for lado in [-1.0,1.0]:
		var z: float = lado*(fondo*.5+.38)
		var hastial := PrismMesh.new()
		hastial.size = Vector3(ancho-.08,ancho*.255,.045)
		taller.agregar(hastial,Transform3D(Basis.IDENTITY,Vector3(0,base+ancho*.1275,z)),m.pared)
		taller.viga(Vector3(-ancho*.5-.33,base-.025,z),Vector3(0,cima+.06,z),.16,m.oscura)
		taller.viga(Vector3(0,cima+.06,z),Vector3(ancho*.5+.33,base-.025,z),.16,m.oscura)
		taller.bloque(Vector3(0,base-.02,z),Vector3(ancho+.55,.17,.16),m.madera)
		taller.viga(Vector3(0,base+.04,z-lado*.01),Vector3(0,cima-.10,z-lado*.01),.10,m.madera)
		for x in [-ancho*.5+.09,ancho*.5-.09]:
			taller.bloque(Vector3(x,alto*.5+.2,lado*(fondo*.5+.035)),Vector3(.18,alto,.16),m.madera)
		# Entramado ligero y respiradero, sin símbolos ni funciones nuevas.
		for x in [-ancho*.22,ancho*.22]:
			taller.viga(Vector3(x,base+.08,z),Vector3(x*.36,base+ancho*.14,z),.075,m.madera)
		for i in 4:
			taller.bloque(Vector3((i-1.5)*.09,base+ancho*.12,z+lado*.04),Vector3(.045,.23,.05),m.oscura)
		for x in [-ancho*.29,ancho*.29]:
			_ventana(taller,Vector3(x,alto*.59,lado*(fondo*.5+.085)),PI if lado>0 else 0.0,m,albor)
		if not albor:
			for i in 3:
				taller.bloque(Vector3(0,.34+i*.14,lado*(fondo*.5+.035)),Vector3(ancho-.24,.115,.05),m.madera if i%2 else m.clara)
	# Aleros, apoyos y cumbrera mantienen el vuelo del modelo anterior.
	for lado in [-1.0,1.0]:
		taller.bloque(Vector3(lado*(ancho*.5+.31),base-.06,0),Vector3(.17,.16,fondo+.84),m.oscura)
		for j in range(1,6):
			var z := (float(j)/6-.5)*fondo
			taller.viga(Vector3(lado*(ancho*.5-.03),base-.45,z),Vector3(lado*(ancho*.5+.30),base-.04,z),.09,m.madera)
		if albor:
			for fila in 3:
				for j in 3:
					taller.bloque(Vector3(lado*(ancho*.5+.02),.40+fila*.18,(j-1)*fondo*.32),Vector3(.08,.14,.52),m.piedra)
	taller.bloque(Vector3(0,cima+.075,0),Vector3(.20,.15,fondo+.90),m.oscura)
	for j in ceili((fondo+.8)/.42):
		var z := -fondo*.5-.4+j*.42+.20
		taller.bloque(Vector3(0,cima+.14,z),Vector3(.27,.10,.39),m.tejado)
	if abierta:_entrada_abierta(taller,Vector3(.05,.23,-fondo*.5-.10),m,ancho_acceso,alto_acceso)
	else:_puerta(taller,Vector3(.05,0,-fondo*.5-.10),m,albor)
	var detalle := Node3D.new()
	detalle.name = "ArquitecturaCostera"
	padre.add_child(detalle)
	taller.terminar(detalle,"Material")
	if tejas:
		var relieve := TALLER.new()
		_tejas(relieve,ancho,fondo,base,cima,m)
		for vista: MeshInstance3D in relieve.terminar(detalle,"RelieveTejas"):
			# La cubierta base conserva la sombra; el relieve fino evita autosombreado moteado.
			vista.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.set_meta("casa_costera",true)
	padre.set_meta("poblado_visual","Albor" if albor else "Junco")

## La taberna reutiliza estas mismas medidas para sus paredes físicas y visuales.
static func muros_con_acceso(planta: Vector2,alto: float,ancho: float,alto_acceso: float) -> Array[Dictionary]:
	var medio := planta*.5
	var izquierda := .05-ancho*.5
	var derecha := .05+ancho*.5
	var y := .2+alto*.5
	var dintel := .23+alto_acceso
	return [
		{"posicion":Vector3(-medio.x+.12,y,0),"tamano":Vector3(.24,alto,planta.y)},
		{"posicion":Vector3(medio.x-.12,y,0),"tamano":Vector3(.24,alto,planta.y)},
		{"posicion":Vector3(0,y,medio.y-.12),"tamano":Vector3(planta.x,alto,.24)},
		{"posicion":Vector3((-medio.x+izquierda)*.5,y,-medio.y+.12),"tamano":Vector3(medio.x+izquierda,alto,.24)},
		{"posicion":Vector3((derecha+medio.x)*.5,y,-medio.y+.12),"tamano":Vector3(medio.x-derecha,alto,.24)},
		{"posicion":Vector3(.05,(dintel+alto+.2)*.5,-medio.y+.12),"tamano":Vector3(ancho,alto+.2-dintel,.24)}]

static func _entrada_abierta(taller: RefCounted,p: Vector3,m: Dictionary,ancho: float,alto: float) -> void:
	for lado in [-1.0,1.0]:taller.bloque(p+Vector3(lado*(ancho*.5+.08),alto*.5,0),Vector3(.16,alto,.24),m.oscura)
	taller.bloque(p+Vector3(0,alto+.04,0),Vector3(ancho+.35,.17,.30),m.clara)
	taller.bloque(p+Vector3(-ancho*.5+.02,alto*.5,ancho*.48),Vector3(ancho*.94,alto-.08,.09),m.madera,Vector3(0,PI*.5,0))

static func _ventana(taller: RefCounted,p: Vector3,giro: float,m: Dictionary,albor: bool) -> void:
	var base := Transform3D(Basis(Vector3.UP,giro),p)
	_caja(taller,base,Vector3.ZERO,Vector3(1.04,.94,.15),m.oscura)
	_caja(taller,base,Vector3(0,0,-.10),Vector3(.71,.62,.075),m.vidrio)
	_caja(taller,base,Vector3(0,0,-.16),Vector3(.055,.65,.055),m.madera)
	_caja(taller,base,Vector3(0,0,-.16),Vector3(.72,.045,.055),m.madera)
	_caja(taller,base,Vector3(0,-.47,-.04),Vector3(1.16,.11,.30),m.clara)
	_caja(taller,base,Vector3(0,.49,-.03),Vector3(1.16,.12,.19),m.madera)
	for lado in [-1.0,1.0]:
		var contraventana := Transform3D(Basis(Vector3.UP,lado*.22),Vector3(lado*.70,0,-.04))
		var total := base*contraventana
		_caja(taller,total,Vector3.ZERO,Vector3(.31,.83,.06),m.madera if albor else m.clara)
		for i in 4:_caja(taller,total,Vector3(0,(i-1.5)*.18,-.04),Vector3(.32,.035,.025),m.oscura)

static func _puerta(taller: RefCounted,p: Vector3,m: Dictionary,albor: bool) -> void:
	taller.bloque(p+Vector3(0,1.02,0),Vector3(1.13,1.89,.18),m.oscura)
	taller.bloque(p+Vector3(0,.98,-.10),Vector3(.86,1.60,.11),m.madera)
	for i in 5:
		taller.bloque(p+Vector3((i-2)*.16,.98,-.164),Vector3(.012,1.54,.012),m.oscura)
	for y in [.53,1.43]:taller.bloque(p+Vector3(0,y,-.18),Vector3(.83,.085,.035),m.oscura)
	taller.bloque(p+Vector3(.28,1.03,-.208),Vector3(.07,.09,.055),m.vidrio)
	taller.bloque(p+Vector3(0,1.98,.015),Vector3(1.35,.12,.31),m.clara)
	taller.bloque(p+Vector3(0,.17,-.12),Vector3(1.24,.08,.36),m.piedra)
	if albor:
		for lado in [-1.0,1.0]:
			for i in 5:
				taller.bloque(p+Vector3(lado*.61,.36+i*.32,-.01),Vector3(.16,.27,.21),m.piedra)
	else:
		taller.viga(p+Vector3(-.34,.58,-.19),p+Vector3(.34,1.38,-.19),.06,m.clara)

static func _caja(taller: RefCounted,base: Transform3D,p: Vector3,tamano: Vector3,material: Material) -> void:
	var caja := BoxMesh.new()
	caja.size = tamano
	taller.agregar(caja,base*Transform3D(Basis.IDENTITY,p),material)

static func puesto(padre: Node3D,m: Dictionary) -> void:
	var taller := TALLER.new()
	for x in [-1.6,1.6]:
		for z in [-.85,.85]:
			taller.bloque(Vector3(x,1.25,z),Vector3(.13,2.75,.13),m.oscura)
			taller.viga(Vector3(x,1.94,z),Vector3(x*.68,2.45,z),.075,m.madera)
	for z in [-.86,.86]:taller.bloque(Vector3(0,2.43,z),Vector3(3.35,.10,.12),m.madera)
	for i in 7:
		var x := (i-3)*.535
		var tono: Material = m.lona if i%3!=1 else m.cruda
		taller.bloque(Vector3(x,2.42,0),Vector3(.53,.065,2.4),tono,Vector3(-.11,0,0))
		taller.bloque(Vector3(x,2.10,1.19),Vector3(.53,.22,.035),tono)
	taller.bloque(Vector3(0,.87,.45),Vector3(2.90,.17,.75),m.clara)
	for i in 9:
		taller.bloque(Vector3((i-4)*.31,.87,.45),Vector3(.015,.18,.73),m.oscura)
	for x in [-1.0,.88]:
		taller.bloque(Vector3(x,.38,.63),Vector3(.52,.76,.48),m.madera)
	for i in 3:
		taller.bloque(Vector3(.45+i*.30,1.025,.45),Vector3(.27,.13,.39),m.lona if i%2==0 else m.cruda)
	for i in 3:
		var cuerda := TorusMesh.new()
		cuerda.inner_radius = .12+i*.025
		cuerda.outer_radius = .15+i*.025
		cuerda.rings = 18
		cuerda.ring_segments = 6
		taller.agregar(cuerda,Transform3D(Basis.IDENTITY,Vector3(-.72,.98,.45)),m.clara)
	var detalle := Node3D.new()
	detalle.name = "PuestoCostero"
	padre.add_child(detalle)
	taller.terminar(detalle,"Material")

static func _tejas(taller: RefCounted,ancho: float,fondo: float,base: float,cima: float,m: Dictionary) -> void:
	var medio := ancho*.5+.36
	var filas := ceili(medio/.39)
	var columnas := ceili((fondo+.70)/.35)
	var ancho_teja := (fondo+.70)/columnas
	for lado in [-1.0,1.0]:
		for i in filas:
			var t0 := float(i)/filas
			var t1 := minf(1,float(i+1)/filas+.018)
			for j in columnas:
				var z := (j+.5)*ancho_teja-(fondo+.70)*.5
				var vertices := PackedVector3Array()
				var indices := PackedInt32Array()
				for t: float in [t0,t1]:
					for k in 5:
						var a := float(k)*PI/4
						vertices.append(Vector3(lado*medio*t,lerpf(cima,base,t)+.045+i*.007+sin(a)*.055,z+cos(a)*ancho_teja*.48))
				for k in 4:
					var a := k
					if lado>0:indices.append_array(PackedInt32Array([a,a+1,a+5,a+1,a+6,a+5]))
					else:indices.append_array(PackedInt32Array([a,a+5,a+1,a+1,a+5,a+6]))
				taller.superficie(vertices,indices,m.tejado)
