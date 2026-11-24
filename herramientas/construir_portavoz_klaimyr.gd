extends SceneTree
## Fuente de la maqueta histórica; conserva el protagonista nuevo al regenerar.
var figura: Node3D
var piedra: ShaderMaterial
var clara: ShaderMaterial
var oscura: ShaderMaterial
var cobre: ShaderMaterial
var tela: ShaderMaterial
var metal: ShaderMaterial
var oro: ShaderMaterial
var ojo: StandardMaterial3D
var cola_mat: ShaderMaterial
var numero := 0

func _initialize() -> void:
	call_deferred("_construir")

func nodo(nombre: String, padre: Node, posicion := Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.name = nombre
	padre.add_child(n)
	n.owner = figura
	n.position = posicion
	return n

func material(color: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/toon.gdshader")
	m.set_shader_parameter("color", Color(color))
	m.set_shader_parameter("luz_propia", .12)
	return m

func malla(nombre: String, padre: Node, mesh: Mesh, pos: Vector3, escala: Vector3, mat: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = nombre
	padre.add_child(n)
	n.owner = figura
	n.mesh = mesh
	n.position = pos
	n.scale = escala
	n.material_override = mat
	return n

func ovalo(nombre: String, padre: Node, pos: Vector3, escala: Vector3, mat: Material, segmentos := 10, anillos := 5) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radial_segments = segmentos
	s.rings = anillos
	s.radius = .5
	s.height = 1
	return malla(nombre, padre, s, pos, escala, mat)

func caja(nombre: String, padre: Node, pos: Vector3, escala: Vector3, mat: Material) -> MeshInstance3D:
	return malla(nombre, padre, BoxMesh.new(), pos, escala, mat)

func barra(nombre: String, padre: Node, a: Vector3, b: Vector3, radio: float, mat: Material) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = radio * .82
	c.bottom_radius = radio
	c.height = a.distance_to(b)
	c.radial_segments = 8
	var n := malla(nombre, padre, c, (a + b) * .5, Vector3.ONE, mat)
	n.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
	return n

func triangulo(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, tono: Color, ua := Vector2.ZERO, ub := Vector2.ZERO, uc := Vector2.ZERO) -> void:
	var normal := (c - a).cross(b - a).normalized()
	for i in 3:
		st.set_normal(normal)
		st.set_color(tono.srgb_to_linear())
		st.set_uv([ua, ub, uc][i])
		st.add_vertex([a, b, c][i])

# Placa romboidal con nervadura; se reutiliza para escamas y aletas.
func placa(nombre: String, padre: Node, pos: Vector3, ancho: float, alto: float, relieve: float, mat: Material) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var puntos: Array[Vector3] = [Vector3(-ancho * .5, alto * .16, 0), Vector3(0, alto * .5, 0), Vector3(ancho * .5, alto * .16, 0), Vector3(0, -alto * .5, -.015)]
	var centro := Vector3(0, .02, -relieve)
	for i in 4:
		triangulo(st, puntos[i], centro, puntos[(i + 1) % 4], Color.WHITE.darkened(.045 * i))
	var n := malla(nombre, padre, st.commit(), pos, Vector3.ONE, mat)
	return n

# Reflejar una oreja invierte su orientación: se invierte también el orden de sus caras.
func triangulo_cefalico(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, lado: int, tono: Color) -> void:
	var espejo := Vector3(lado, 1, 1)
	triangulo(st, a * espejo, (c if lado < 0 else b) * espejo, (b if lado < 0 else c) * espejo, tono)

func aleta_cefalica(padre: Node, lado: int) -> void:
	var contorno: Array[Vector3] = [
		Vector3(.145,-.085,.015), Vector3(.33,-.16,.145),
		Vector3(.275,-.04,.105), Vector3(.405,.015,.15),
		Vector3(.285,.055,.10), Vector3(.365,.25,.115), Vector3(.145,.13,.015)]
	var centro := Vector3(.205,.035,.045)
	var interior: Array[Vector3] = []
	for punto in contorno:
		interior.append(centro.lerp(punto,.85) - Vector3(0,0,.022))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in contorno.size():
		var siguiente := (i + 1) % contorno.size()
		var a := contorno[i]
		var b := contorno[siguiente]
		var ia := interior[i]
		var ib := interior[siguiente]
		var ra := a + Vector3(0,0,.055)
		var rb := b + Vector3(0,0,.055)
		# Frente en relieve, bisel, canto y dorso: la aleta queda cerrada, sin caras invisibles.
		triangulo_cefalico(st, centro - Vector3(0,0,.048), ia, ib, lado, Color.WHITE.darkened(.035 * (i % 3)))
		triangulo_cefalico(st, ia, a, b, lado, Color.WHITE)
		triangulo_cefalico(st, ia, b, ib, lado, Color.WHITE)
		triangulo_cefalico(st, a, ra, rb, lado, Color.WHITE.darkened(.35))
		triangulo_cefalico(st, a, rb, b, lado, Color.WHITE.darkened(.35))
		triangulo_cefalico(st, centro + Vector3(0,0,.08), rb, ra, lado, Color.WHITE.darkened(.16 + .025 * (i % 3)))
	var oreja := malla("AletaCefalica%d" % lado, padre, st.commit(), Vector3.ZERO, Vector3.ONE, cobre)
	for i in [1,3,5]:
		var raiz := centro - Vector3(0,0,.052)
		var punta := centro.lerp(contorno[i],.91) - Vector3(0,0,.025)
		barra("Nervadura%d" % i, oreja, raiz * Vector3(lado,1,1), punta * Vector3(lado,1,1),.008,oro)

func _cola(padre: Node) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centros: Array[Vector3] = [
		Vector3(0,.60,.06), Vector3(0,.45,.17), Vector3(-.02,.29,.36),
		Vector3(-.09,.20,.60), Vector3(-.21,.16,.87), Vector3(-.39,.16,1.10),
		Vector3(-.62,.20,1.25), Vector3(-.86,.27,1.27), Vector3(-1.04,.36,1.16),
		Vector3(-1.13,.44,1.01), Vector3(-1.15,.49,.87)]
	var radios := [.28,.30,.29,.27,.24,.20,.16,.125,.09,.055,.018]
	var anillos: Array[PackedVector3Array] = []
	for i in centros.size():
		var tangente: Vector3 = centros[min(i + 1, centros.size()-1)] - centros[max(0,i-1)]
		var lado := tangente.cross(Vector3.UP).normalized()
		var arriba := lado.cross(tangente.normalized()).normalized()
		var anillo := PackedVector3Array()
		for j in 12:
			var angulo := TAU * j / 12
			anillo.append(centros[i] + lado * cos(angulo) * radios[i] + arriba * sin(angulo) * radios[i] * .83)
		anillos.append(anillo)
	for i in centros.size()-1:
		for j in 12:
			var a: Vector3 = anillos[i][j]
			var b: Vector3 = anillos[i][(j+1)%12]
			var c: Vector3 = anillos[i+1][(j+1)%12]
			var d: Vector3 = anillos[i+1][j]
			var uv0 := Vector2(float(j)/12, float(i)/10)
			var uv1 := Vector2(float(j+1)/12, float(i+1)/10)
			var tono := Color("e2a15e") if j > 6 else Color("c57a3c")
			tono = tono.darkened(.04 * ((j+i)%3))
			triangulo(st,a,b,c,tono,uv0,Vector2(uv1.x,uv0.y),uv1)
			triangulo(st,a,c,d,tono,uv0,uv1,Vector2(uv0.x,uv1.y))
	# Aletas integradas en la misma malla y deformación.
	for i in range(2,9):
		var a := centros[i] + Vector3(0, radios[i] * .78, 0)
		var b := centros[i+1] + Vector3(0, radios[i+1] * .78, 0)
		var c := a + Vector3(-.025,.13 + .06 * sin(i), .09)
		triangulo(st,a,b,c,Color("e58b32"),Vector2(0,i/10.0),Vector2(0,(i+1)/10.0),Vector2(1,i/10.0))
	malla("Cola",padre,st.commit(),Vector3.ZERO,Vector3.ONE,cola_mat)
	# Placas sobre el tramo proximal, fuera de la punta flexible.
	for fila in 3:
		for lado in [-1,1]:
			var p := placa("PlacaCaudal%d_%d"%[fila,lado],padre,Vector3(lado * .20,.45-fila*.065,.18+fila*.15),.19,.23,.045,oscura)
			p.rotation.x = -.9
			p.rotation.y = lado * .65

func _construir() -> void:
	piedra = material("c77a39")
	clara = material("e5ac69")
	oscura = material("8c4725")
	cobre = material("e58b32")
	tela = material("a35c32")
	metal = material("9bada9")
	oro = material("dba05a")
	ojo = StandardMaterial3D.new()
	ojo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ojo.albedo_color = Color("88d9d6")
	cola_mat = ShaderMaterial.new()
	cola_mat.shader = load("res://shaders/cola_klaimyr.gdshader")
	cola_mat.set_shader_parameter("color", Color.WHITE)
	cola_mat.set_shader_parameter("fase", 0.0)
	cola_mat.set_shader_parameter("amplitud", .0144)
	cola_mat.resource_local_to_scene = true
	figura = Node3D.new()
	figura.name = "PortavozKlaimyr"
	figura.set_script(load("res://jugador/figura_klaimyr.gd"))
	var incl := nodo("Inclinacion",figura)
	var giro := nodo("Giro",incl)
	var falda := nodo("Falda",giro)
	_cola(falda)
	var torso := nodo("Torso",giro,Vector3(0,.68,0))
	ovalo("Abdomen",torso,Vector3(0,.10,0),Vector3(.50,.48,.40),piedra)
	ovalo("Torax",torso,Vector3(0,.42,0),Vector3(.73,.62,.43),oscura)
	for lado in [-1,1]:
		for fila in 3:
			var p := placa("Peto%d_%d"%[lado,fila],torso,Vector3(lado * (.14 - fila*.015),.59-fila*.15,-.218),.30-fila*.02,.23,.055,piedra)
			p.rotation.z = lado * -.12
		# Dos paños frontales, sin inventar un emblema.
		var pano := placa("Pano%d"%lado,torso,Vector3(lado*.19,-.04,-.26),.21,.45,.025,tela)
		pano.rotation.z = lado * -.15
	barra("Cinturon",torso,Vector3(-.24,.0,-.10),Vector3(.24,.0,-.10),.065,oscura)
	ovalo("Hebilla",torso,Vector3(0,.0,-.26),Vector3(.12,.12,.045),oro)
	var cabeza := nodo("Cabeza",torso,Vector3(0,.80,-.02))
	ovalo("Craneo",cabeza,Vector3(0,.02,0),Vector3(.39,.39,.33),piedra,16,8)
	ovalo("Mandibula",cabeza,Vector3(0,-.075,-.12),Vector3(.30,.17,.24),clara)
	caja("Hocico",cabeza,Vector3(0,-.015,-.21),Vector3(.23,.11,.15),piedra)
	caja("Boca",cabeza,Vector3(0,-.076,-.246),Vector3(.21,.012,.045),oscura)
	var ojos := nodo("Ojos",cabeza)
	for lado in [-1,1]:
		var ceja := caja("Ceja%d"%lado,cabeza,Vector3(lado*.116,.072,-.151),Vector3(.125,.048,.10),oscura)
		ceja.rotation.z = lado*.20
		ovalo("Ojo%d"%lado,ojos,Vector3(lado*.115,.037,-.195),Vector3(.049,.030,.023),ojo)
		ovalo("Nariz%d"%lado,cabeza,Vector3(lado*.06,.011,-.288),Vector3(.021,.016,.012),oscura)
		aleta_cefalica(cabeza,lado)
		placa("Pomulo%d"%lado,cabeza,Vector3(lado*.14,-.05,-.13),.12,.14,.035,oscura)
	for i in 3:
		placa("Cresta%d"%i,cabeza,Vector3((i-1)*.10,.18,-.025),.09,.17,.03,oscura)
	ovalo("PiedraFrontal",cabeza,Vector3(0,.15,-.145),Vector3(.07,.095,.045),cobre)
	for lado in [-1,1]:
		var brazo := nodo("BrazoIzquierdo" if lado < 0 else "BrazoDerecho",torso,Vector3(lado*.40,.57,0))
		ovalo("Hombrera",brazo,Vector3(lado*.02,-.02,0),Vector3(.36,.30,.38),oscura)
		for fila in 2:
			for col in 3:
				var escama := placa("EscamaHombro%d_%d"%[fila,col],brazo,Vector3((col-1)*.095,-.04-fila*.08,-.17+fila*.015),.14,.18,.035,piedra)
				escama.rotation.z = lado * -.25
		ovalo("Brazo",brazo,Vector3(lado*.045,-.25,0),Vector3(.21,.37,.22),piedra)
		ovalo("Brazal",brazo,Vector3(lado*.05,-.42,-.015),Vector3(.23,.23,.25),oscura)
		barra("RibeteBrazal",brazo,Vector3(lado*.05-.10,-.38,-.12),Vector3(lado*.05+.10,-.38,-.12),.018,oro)
		ovalo("Mano",brazo,Vector3(lado*.05,-.55,-.02),Vector3(.18,.19,.17),clara)
		for dedo in 3:
			barra("Dedo%d"%dedo,brazo,Vector3(lado*.05+(dedo-1)*.045,-.56,-.10),Vector3(lado*.05+(dedo-1)*.045,-.64,-.11),.021,piedra)
		var aleta := placa("AletaAntebrazo",brazo,Vector3(lado*.16,-.34,.045),.16,.30,.025,cobre)
		aleta.rotation.y = lado * 1.3
		if lado == 1:
			var arma := nodo("Tridente",brazo,Vector3(.06,-.55,-.10))
			barra("Asta",arma,Vector3(0,-.47,0),Vector3(0,1.15,0),.025,oscura)
			for i in 4:
				barra("Agarre%d"%i,arma,Vector3(0,-.035+i*.027,-.001),Vector3(0,-.018+i*.027,-.001),.032,oro)
			barra("Travesano",arma,Vector3(-.19,.88,0),Vector3(.19,.88,0),.036,metal)
			for i in 3:
				var x := (i-1)*.17
				barra("Diente%d"%i,arma,Vector3(x,.87,0),Vector3(x*1.25,1.17+(.09 if i==1 else 0),0),.036,metal)
				var punta := placa("Punta%d"%i,arma,Vector3(x*1.25,1.22+(.09 if i==1 else 0),0),.095,.22,.025,metal)
				punta.rotation.y = .2
	# Nodos del contrato heredado. La capa/túnica provisional no se dibuja.
	var capa := nodo("Capa",torso)
	var media := nodo("CapaMedia",capa)
	nodo("CapaBaja",media)
	DirAccess.make_dir_recursive_absolute("res://jugador/modelos")
	var escena := PackedScene.new()
	var error := escena.pack(figura)
	if error == OK:
	error = ResourceSaver.save(escena,"res://jugador/modelos/portavoz_deslizamiento_historico.tscn")
	print("PORTAVOZ_CONSTRUIDO: ",error)
	figura.free()
	quit(error)
