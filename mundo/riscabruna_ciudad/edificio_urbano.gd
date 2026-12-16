extends Node3D
## Edificio individual. Reutiliza la cámara y la interacción de la aventura.
const PIEZAS := preload("res://mundo/edificios/interior_de_taberna.gd")
const TALLER := preload("res://mundo/mallas_de_entorno.gd")
## Datos del solar: modelo, medidas, oficio y tipo de acceso.
@export var ficha: Dictionary = {}
## Solo se retiran cubiertas cuando el jugador cruza el umbral real.
@export var inclinacion_interior := -35.0
## La muestra genera ocupantes; la aventura conserva sus personajes y servicios originales.
@export var generar_habitantes_de_revision := true
## Copia exacta de las colisiones de las mallas; si cambia el modelo se recalculan.
@export var colisiones_preparadas: Resource
var modelo: Node3D
var interior: Node3D
var _cortes: Array[Node3D] = []
var _jugador: Jugador
var _dentro := false
var _m: Dictionary
var w := 10.0
var d := 8.0

func _ready() -> void:
	w = float(ficha.modelo_ancho)
	d = float(ficha.modelo_fondo)
	_m = PIEZAS.materiales(Color("c8bea7"),Color("a46d50"))
	modelo = get_node_or_null("ModeloIndividual") as Node3D
	if modelo==null:
		modelo = (load(ficha.modelo) as PackedScene).instantiate() as Node3D
		modelo.name = "ModeloIndividual"
		add_child(modelo)
	for visual: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
		if str(visual.name).begins_with("OficioYPatio") or str(visual.name).begins_with("Galeria"):
			var forma: ConcavePolygonShape3D=colisiones_preparadas.para_edificio(ficha.modelo,str(ficha.id)+"/"+str(visual.name)) if colisiones_preparadas else null
			if forma:
				var cuerpo:=StaticBody3D.new()
				cuerpo.name=str(visual.name)+"_col"
				visual.add_child(cuerpo)
				var colision:=CollisionShape3D.new()
				colision.shape=forma
				cuerpo.add_child(colision)
			else:visual.create_trimesh_collision()
			for cuerpo: StaticBody3D in visual.find_children("*","StaticBody3D",true,false):cuerpo.add_to_group("sin_superficie_de_apoyo")
	set_meta("planta",Vector2(w,d))
	set_meta("solar",ficha.id)
	set_meta("revision",ficha.revision)
	_fisica()
	if ficha.interior or ficha.rol=="galeria":
		add_to_group("interiores")
		for parte: Node3D in modelo.get_children():
			if str(parte.name).begins_with("Puertas"):
				parte.hide()
			elif ficha.rol=="galeria":
				if str(parte.name).begins_with("Cubierta"):_cortes.append(parte)
			elif not str(parte.name).begins_with("Basa") and not str(parte.name).begins_with("BaseDe") and not str(parte.name).begins_with("Umbral"):
				_cortes.append(parte)
		if ficha.interior:_amueblar()
		_muros_bajos()
	if generar_habitantes_de_revision:
		if ficha.rol=="taberna":_descanso()
		elif ficha.interior or ficha.id in ["A02","A14","B03","B05"]:_habitante()
	if ficha.id in ["A03","A05","A06","A07","B01","B02","B04"]:_senal()

func _colision(nombre: String, p: Vector3, tamano: Vector3, apoyo := true) -> void:
	PIEZAS.colision(self,nombre,p,tamano)
	if not apoyo:
		var cuerpo := get_child(get_child_count()-1) as StaticBody3D
		if cuerpo:cuerpo.add_to_group("sin_superficie_de_apoyo")

func _fisica() -> void:
	_colision("Piso",Vector3(0,.18,0),Vector3(w+.20,.36,d+.20))
	var abierta: bool = ficha.interior or ficha.rol=="galeria"
	if ficha.rol=="galeria":
		for lado in [-1,1]:
			for i in 5:
				_colision("Columna",Vector3(-w/2+.6+i*(w-1.2)/4,1.8,lado*(d/2-.4)),Vector3(.65,3.2,.65))
	elif abierta:
		var alto := minf(float(ficha.altura),3.7)
		_colision("MuroTrasero",Vector3(0,alto/2,-d/2),Vector3(w,alto,.34),false)
		for lado in [-1,1]:
			_colision("MuroLateral",Vector3(lado*w/2,alto/2,0),Vector3(.34,alto,d),false)
			var ancho := w/2-float(ficha.radio_puerta)
			_colision("Frente",Vector3(lado*(float(ficha.radio_puerta)+ancho/2),alto/2,d/2),Vector3(ancho,alto,.34),false)
		_colision("Dintel",Vector3(0,3.15,d/2),Vector3(float(ficha.radio_puerta)*2,.7,.34),false)
		_colision("CieloFisico",Vector3(0,3.7,0),Vector3(w,.15,d),false)
	else:
		_colision("CasaCerrada",Vector3(0,float(ficha.altura)/2,0),Vector3(w,float(ficha.altura),d),false)
	if ficha.galeria and ficha.rol in ["registro","jefe","archivo","cooperativa"]:
		_colision("PisoGaleria",Vector3(0,.20,d/2+1.5),Vector3(w+.4,.4,3.6))
	# El acceso se apoya sobre los peldaños visuales, con pendiente continua sin salto.
	if ficha.interior or ficha.rol=="galeria":
		var piso_galeria: bool = ficha.galeria and ficha.rol in ["registro","jefe","archivo","cooperativa"]
		_rampa(d/2+(3.4 if piso_galeria else 0),.42 if piso_galeria else .38)

func _rampa(frente: float,alto: float) -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "RampaDeAcceso"
	add_child(cuerpo)
	var forma := CollisionShape3D.new()
	var rampa := ConvexPolygonShape3D.new()
	var puntos := PackedVector3Array()
	for x in [-1.4,1.4]:
		# El rellano empieza antes del canto del piso, incluyendo el radio de la cápsula.
		for punto in [Vector2(frente+2.0,.0),Vector2(frente+.65,alto),Vector2(d/2-.5,alto),Vector2(d/2-.5,-.10),Vector2(frente+2.0,-.10)]:
			puntos.append(Vector3(x,punto.y,punto.x))
	rampa.points = puntos
	forma.shape = rampa
	cuerpo.add_child(forma)

func contiene(p: Vector3) -> bool:
	if not ficha.interior and ficha.rol!="galeria":return false
	var q := to_local(p)
	return absf(q.x)<w/2-.15 and absf(q.z)<d/2-.15 and q.y>.12 and q.y<3.5

func punto_de_entrada() -> Vector3:
	return to_global(Vector3(0,.1,d/2+(5.5 if ficha.galeria else 2.2)))

func _physics_process(_delta: float) -> void:
	if not ficha.interior and ficha.rol!="galeria":return
	if not is_instance_valid(_jugador):_jugador = get_tree().get_first_node_in_group("protagonista") as Jugador
	if _jugador==null:return
	var dentro := contiene(_jugador.global_position)
	if dentro==_dentro:return
	_dentro = dentro
	for parte in _cortes:parte.visible = not dentro
	$ParedBaja.visible = dentro
	if dentro:_jugador.camara.entrar_en_edificio(self,11.5,inclinacion_interior)
	else:_jugador.camara.salir_de_edificio(self)

func _exit_tree() -> void:
	if is_instance_valid(_jugador):_jugador.camara.salir_de_edificio(self)

func _muros_bajos() -> void:
	if ficha.rol=="galeria":
		var vacio := Node3D.new()
		vacio.name = "ParedBaja"
		add_child(vacio)
		return
	var bajos := TALLER.new()
	for lado in [-1,1]:
		bajos.bloque(Vector3(lado*w/2,.64,0),Vector3(.34,.56,d),_m.pared)
		var ancho := w/2-float(ficha.radio_puerta)
		bajos.bloque(Vector3(lado*(float(ficha.radio_puerta)+ancho/2),.64,d/2),Vector3(ancho,.56,.34),_m.pared)
	bajos.bloque(Vector3(0,.64,-d/2),Vector3(w,.56,.34),_m.pared)
	var grupo := Node3D.new()
	grupo.name = "ParedBaja"
	add_child(grupo)
	bajos.terminar(grupo,"RecorteInterior")
	grupo.hide()

func _mueble(t: RefCounted, nombre: String, p: Vector3, medida: Vector3, material: Material, fisico := true) -> void:
	t.bloque(p,medida,material)
	if fisico:_colision(nombre,p,medida)

func _amueblar() -> void:
	interior = Node3D.new()
	interior.name = "InteriorDeOficio"
	add_child(interior)
	var t := TALLER.new()
	var rol: String = ficha.rol
	t.bloque(Vector3(0,.38,0),Vector3(w-.35,.03,d-.35),_m.crema)
	var x := w*.33
	if rol in ["almacen","mercado"]:
		for lado in [-1,1]:
			for i in 3:
				_mueble(t,"Estante",Vector3(lado*x,1.3,-d*.29+i*.95),Vector3(1.2,1.85,.7),_m.madera)
				for k in 3:t.bloque(Vector3(lado*x,.65+k*.5,-d*.29+i*.95-.37),Vector3(1.24,.07,.85),_m.clara)
	elif rol in ["jefe","archivo","constructor"]:
		_mueble(t,"MesaDeTrabajo",Vector3(-x*.65,1.0,-d*.15),Vector3(2.3,1.1,1.25),_m.madera)
		t.bloque(Vector3(-x*.65,1.57,-d*.15),Vector3(1.65,.025,.8),_m.crema)
		for i in 4:_mueble(t,"Archivo",Vector3(x,1.35,-d*.27+i*.85),Vector3(.8,1.9,.68),_m.oscura)
	elif rol=="cuidados":
		for lado in [-1,1]:
			_mueble(t,"Camastro",Vector3(lado*x,.68,-d*.1),Vector3(1.35,.6,2.4),_m.madera)
			t.bloque(Vector3(lado*x,1.02,-d*.1),Vector3(1.3,.12,2.35),_m.crema)
	elif rol=="herreria":
		var fragua := Vector3(w/2-.8,1.0,-.7)
		_mueble(t,"Fragua",fragua,Vector3(1.4,1.2,1.4),_m.piedra)
		t.bloque(fragua+Vector3.UP*.63,Vector3(1.3,.08,1.3),_m.oscura)
		t.bloque(fragua+Vector3.UP*.69,Vector3(.65,.04,.6),_m.vidrio)
		_mueble(t,"BancoDelHerrero",Vector3(-x,1.0,-d*.2),Vector3(2.4,1.2,1.1),_m.madera)
	elif rol=="taberna":
		_mueble(t,"Mostrador",Vector3(0,.98,.30),Vector3(4.0,1.20,.65),_m.madera)
		t.bloque(Vector3(0,1.63,.30),Vector3(4.2,.12,.83),_m.oscura)
		for i in 12:t.bloque(Vector3((i-5.5)*.31,.98,.645),Vector3(.05,1.16,.035),_m.clara)
		for z in [-d*.24,d*.24]:
			for lado in [-1,1]:
				var mesa := preload("res://mundo/junco_muestra/modelos/MesaDeTaberna.glb").instantiate() as Node3D
				mesa.position = Vector3(lado*x,.38,z)
				interior.add_child(mesa)
				_colision("MesaConTaburetes",mesa.position+Vector3.UP*.40,Vector3(1.3,.8,1.3))
		for alto in [1.1,1.9,2.6]:
			t.bloque(Vector3(0,alto,-d/2+.45),Vector3(4.4,.10,.65),_m.madera)
			for i in 7:
				var jarra := CylinderMesh.new()
				jarra.top_radius = .08
				jarra.bottom_radius = .11
				jarra.height = .24
				jarra.radial_segments = 10
				t.agregar(jarra,Transform3D(Basis.IDENTITY,Vector3((i-3)*.53,alto+.17,-d/2+.40)),_m.ceramica)
	else:
		for lado in [-1,1]:
			_mueble(t,"MesaLateral",Vector3(lado*x,1.0,-d*.10),Vector3(2.0,1.1,1.2),_m.madera)
			_mueble(t,"Banco",Vector3(lado*x,.66,-d*.10+1.2),Vector3(2.0,.6,.4),_m.clara)
		if rol=="textiles":
			_mueble(t,"Telar",Vector3(x,1.5,-d*.28),Vector3(1.9,2.3,.45),_m.madera)
			t.bloque(Vector3(x,1.6,-d*.28+.24),Vector3(1.5,1.5,.025),_m.tela)
	t.terminar(interior,"Mobiliario")
	var luz := OmniLight3D.new()
	luz.name = "LuzInterior"
	luz.position = Vector3(0,2.8,0)
	luz.omni_range = maxf(w,d)
	luz.light_color = Color("ffe2b5")
	luz.light_energy = .25
	interior.add_child(luz)

func _descanso() -> void:
	var servicio := PuntoDeDescanso.new()
	servicio.name = "Descanso"
	servicio.nombre = "Tabernera de Riscabruna"
	servicio.modelo_visual = preload("res://personajes/modelos/caprinos/tabernera.tscn")
	servicio.posicion_del_habitante = Vector3(0,.38,-1.4)
	servicio.giro_del_habitante = 0
	servicio.apoyar_en_suelo = false
	var zona := Interactuable.new()
	zona.name = "Interactuable"
	zona.accion = "Hablar con la tabernera"
	zona.position = Vector3(0,1.1,-.2)
	var forma := CollisionShape3D.new()
	var esfera := SphereShape3D.new()
	esfera.radius = 1.4
	forma.shape = esfera
	zona.add_child(forma)
	servicio.add_child(zona)
	add_child(servicio)

func _habitante() -> void:
	if ficha.id=="B01":return
	var roles := {"almacen":"minero","cuidados":"aldeana","mercado":"mercader","herreria":"herrero","textiles":"artesano","jefe":"jefe","archivo":"minero","constructor":"artesano","familias":"aldeana","registro":"jefe","galeria":"aldeana","anclajes":"artesano","puesto":"minero"}
	var habitante := preload("res://personajes/aldeano.tscn").instantiate() as DadorDeEncargos
	habitante.set_script(preload("res://personajes/habitante_de_riscabruna.gd"))
	habitante.name = "Habitante"
	habitante.nombre = "Jefe de Riscabruna" if ficha.id=="A02" else ficha.nombre
	habitante.modelo_visual = load("res://personajes/modelos/caprinos/%s.tscn"%roles.get(ficha.rol,"minero"))
	var frases := {"herreria":"Aquí se preparan las herramientas y los anclajes de las minas.","mercado":"Lana, lino, cuero y provisiones: el comercio sostiene la ciudad.","registro":"Los derrumbes han interrumpido el trabajo. Necesitamos organizar la ayuda.","cuidados":"Dejá libre el paso para recibir a los trabajadores.","textiles":"El cuero, la lana y el lino también hacen falta en los trabajos de la ciudad.","constructor":"La mesa está lista para revisar los planos y organizar los trabajos."}
	habitante.set("conversacion",frases.get(ficha.rol,"La ciudad vive de la piedra, del comercio y del trabajo de sus vecinos."))
	habitante.position = Vector3(0,.38,-1.4) if ficha.interior or ficha.rol=="galeria" else Vector3(-2,.42,d/2+1.2)
	add_child(habitante)

func _senal() -> void:
	if ficha.rol=="taberna":
		PIEZAS.senal(self,Vector2(w,d),_m,preload("res://mundo/edificios/identidad_taberna.tres"))
		get_node("SenalDeTaberna").rotation.y = PI
		return
	var texto := Label3D.new()
	texto.name = "SenalDeOficio"
	texto.text = str(ficha.nombre).to_upper()
	texto.position = Vector3(0,3.0,d/2+.22)
	texto.pixel_size = .006
	texto.font_size = 38
	texto.modulate = Color("3b3c34")
	add_child(texto)
